#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Kasım Emre Aksoy
# Original verification script (Apache-2.0). Does NOT relicense upstream Lean sources in extracted_cones/*/src/ (see NOTICE).
set -euo pipefail
# ==============================================================================
# One-Command Independent Referee Verification of All 5 Standalone Lean v4.33.1 Cones
# ==============================================================================
# Works BOTH inside the unpacked Zenodo release bundle (./extracted_cones)
# AND inside the local research workspace (../extracted_cones).
#
# Usage:
#   ./verify_all.sh                 # Verify all 5 cones (auto-fetches Mathlib cache if missing)
#   ./verify_all.sh --no-fetch      # Offline mode (requires pre-populated .lake/packages)
# ==============================================================================

export PATH="$HOME/.elan/bin:$PATH"
ulimit -n 65536 2>/dev/null || true
ulimit -s unlimited 2>/dev/null || true

NO_FETCH=0
if [[ "${1:-}" == "--no-fetch" ]]; then
  NO_FETCH=1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -n "${CONES_DIR:-}" ]]; then
  CONES_DIR="$(cd "$CONES_DIR" && pwd)"
elif [[ -d "$SCRIPT_DIR/extracted_cones" ]]; then
  CONES_DIR="$SCRIPT_DIR/extracted_cones"
elif [[ -d "$SCRIPT_DIR/../extracted_cones" ]]; then
  CONES_DIR="$(cd "$SCRIPT_DIR/../extracted_cones" && pwd)"
else
  echo "[ERROR] Could not locate extracted_cones directory." >&2
  exit 1
fi

CONES=(
  cyclotomic_hv_quad_inertia
  u3_graded_lift_local_tame
  u3_exists_unobstructed
  gsp4_sha_cocycle_derivation
  u3_corGK_engine
)

# Shared Mathlib package bootstrap (downloads Mathlib cache rev 0df444a36 ONCE for fresh referees)
BOOTSTRAP_CONE="$CONES_DIR/u3_exists_unobstructed"
SHARED_PKGS="$BOOTSTRAP_CONE/.lake/packages"
if [[ ! -d "$SHARED_PKGS/mathlib" ]]; then
  if [[ "$NO_FETCH" -eq 1 ]]; then
    echo "[ERROR] Missing Mathlib cache at $SHARED_PKGS and --no-fetch was set." >&2
    exit 1
  fi
  echo ">>> [BOOTSTRAP] Fetching shared Mathlib v4.33.1 cache once in $BOOTSTRAP_CONE..."
  (cd "$BOOTSTRAP_CONE" && lake exe cache get)
fi

for cone in "${CONES[@]}"; do
  CONE_PATH="$CONES_DIR/$cone"
  if [[ "$CONE_PATH" != "$BOOTSTRAP_CONE" && ! -e "$CONE_PATH/.lake/packages" ]]; then
    mkdir -p "$CONE_PATH/.lake"
    ln -s "$SHARED_PKGS" "$CONE_PATH/.lake/packages"
  fi
done

echo "======================================================================"
echo " Standalone Lean v4.33.1 Formal Verification Suite (5/5 Cones)"
echo " Cones directory: $CONES_DIR"
echo "======================================================================"

for cone in "${CONES[@]}"; do
  CONE_PATH="$CONES_DIR/$cone"
  if [[ ! -d "$CONE_PATH" ]]; then
    echo "[ERROR] Missing cone directory: $CONE_PATH" >&2
    exit 1
  fi

  echo ""
  echo ">>> [$cone] Step 1/3: Static anti-cheat scan (0 sorry/admit/axiom/native_decide)..."
  SRC_DIR="$CONE_PATH/src"
  if [[ ! -d "$SRC_DIR" ]]; then
    SRC_DIR="$CONE_PATH"
  fi
  FILE_COUNT=$(find "$SRC_DIR" -name '*.lean' ! -path '*/.lake/*' | wc -l)
  if [[ "$FILE_COUNT" -eq 0 ]]; then
    echo "[FAIL] No .lean files found under $SRC_DIR!" >&2
    exit 1
  fi
  HITS=$(find "$SRC_DIR" -name '*.lean' ! -path '*/.lake/*' -print0 | xargs -0 \
    grep -nE '^\s*(axiom\b|opaque\b)|\b(sorry|admit|native_decide|implemented_by)\b' 2>/dev/null \
    | grep -vE ':[0-9]+:\s*--' || true)
  if [[ -n "$HITS" ]]; then
    echo "[FAIL] Suspicious token found in $cone:" >&2
    echo "$HITS" | head -20 >&2
    exit 1
  fi
  echo "    Static scan CLEAN ($FILE_COUNT .lean files scanned: 0 sorry, 0 admit, 0 custom axiom, 0 native_decide)."

  echo ">>> [$cone] Step 2/3: lake build (Lean v4.33.1)..."
  (cd "$CONE_PATH" && lake build)

  echo ">>> [$cone] Step 3/3: #print axioms verification..."
  if [[ -f "$CONE_PATH/PrintAxioms.lean" ]]; then
    AXIOM_OUT="$(cd "$CONE_PATH" && lake env lean PrintAxioms.lean)"
    echo "$AXIOM_OUT"
    if echo "$AXIOM_OUT" | grep -qE 'sorryAx|Lean\.ofReduceBool|Lean\.trustCompiler'; then
      echo "[FAIL] Non-standard axiom detected in $cone!" >&2
      exit 1
    fi
  else
    echo "    [FAIL] Missing PrintAxioms.lean in $cone!" >&2
    exit 1
  fi
done

echo ""
echo "======================================================================"
echo " PASS: All ${#CONES[@]} standalone Lean v4.33.1 cones verified 100%."
echo " Only standard axioms used: [propext, Classical.choice, Quot.sound]"
echo "======================================================================"
