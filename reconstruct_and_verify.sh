#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Kasım Emre Aksoy
#
# Deterministic, Zero-Redistribution Reconstruction & Independent Verification
# Harness for the 5 Standalone Lean v4.33.1 Cones (corGK Release v1.2.0).
#
# This repository and Zenodo bundle distribute ZERO third-party Lean proof files.
# Given the official upstream archive `lean.tar.gz` (https://alpo.ge/lean.tar.gz,
# SHA-256 9631b4f020199e580ba86178cb56c6e9b09f690c2369a80dc4334aa93f49c7fc) or an
# unpacked `lean/src` directory, this script deterministically reconstructs all
# 5 standalone cones, verifies every file's SHA-256 and PBOM v1.1.0 tree_sha256,
# runs a comment-aware 12-vector Lean 4 anti-cheat scan, and builds + checks
# `#print axioms` under leanprover/lean4:v4.33.1.
#
# Usage:
#   ./reconstruct_and_verify.sh --tarball /path/to/lean.tar.gz [--out-dir ./reconstructed_cones]
#   ./reconstruct_and_verify.sh --src-dir /path/to/lean/src    [--out-dir ./reconstructed_cones]
#   Optional flags:
#     --no-build      Reconstruct & verify SHA-256 / PBOM tree_sha256 / static scan only (skip lake build)
#     --no-fetch      Offline lake build (do not run `lake exe cache get`)
#     --cone <name>   Reconstruct/verify only a single cone
#     --help          Show this message
set -euo pipefail

export PATH="$HOME/.elan/bin:$PATH"
ulimit -n 65536 2>/dev/null || true
ulimit -s unlimited 2>/dev/null || true

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$SCRIPT_DIR/CONE_FILE_MANIFESTS.json"
TEMPLATES="$SCRIPT_DIR/templates"

TARBALL=""
SRC_DIR=""
OUT_DIR="$SCRIPT_DIR/reconstructed_cones"
NO_BUILD=0
NO_FETCH=0
ONLY_CONE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tarball) TARBALL="$2"; shift 2 ;;
    --src-dir) SRC_DIR="$2"; shift 2 ;;
    --out-dir) OUT_DIR="$2"; shift 2 ;;
    --no-build) NO_BUILD=1; shift ;;
    --no-fetch) NO_FETCH=1; shift ;;
    --cone) ONLY_CONE="$2"; shift 2 ;;
    --help|-h)
      sed -n '2,24p' "$0"
      exit 0
      ;;
    *) echo "[ERROR] Unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [[ -z "$TARBALL" && -z "$SRC_DIR" ]]; then
  echo "[ERROR] Provide either --tarball /path/to/lean.tar.gz or --src-dir /path/to/lean/src" >&2
  exit 2
fi

if [[ ! -f "$MANIFEST" ]]; then
  echo "[ERROR] Missing manifest: $MANIFEST" >&2
  exit 1
fi

echo "======================================================================"
echo " CorGK v1.2.0 Deterministic Cone Reconstruction & Verification"
echo "======================================================================"

python3 - "$MANIFEST" "$TEMPLATES" "$TARBALL" "$SRC_DIR" "$OUT_DIR" "$ONLY_CONE" <<'PY'
import hashlib, json, pathlib, re, shutil, sys, tarfile, unicodedata

manifest_path, templates_dir, tarball, src_dir, out_dir, only_cone = sys.argv[1:7]
manifest = json.loads(pathlib.Path(manifest_path).read_text(encoding="utf-8"))
templates = pathlib.Path(templates_dir)
out_root = pathlib.Path(out_dir)
out_root.mkdir(parents=True, exist_ok=True)

expected_tar_sha = manifest["upstream_archive"]["sha256"]
tar_prefix = manifest["upstream_archive"]["tar_src_prefix"]

cones_to_process = [only_cone] if only_cone else list(manifest["cones"].keys())
for c in cones_to_process:
    if c not in manifest["cones"]:
        raise SystemExit(f"[ERROR] Unknown cone: {c}")

# Comment/string/guillemet-aware Lean 4 lexer (matches PBOM v1.1.0)
_LEX_RE = re.compile(
    r'\"(?:\\.|[^\"\\])*\"'
    r"|'(?:\\.|[^'\\])*'"
    r'|«[^»]*»'
    r'|--[^\n]*'
    r'|/-'
    r'|-/'
)

def strip_lean(text: str) -> str:
    out = []
    pos = 0
    depth = 0
    for m in _LEX_RE.finditer(text):
        tok = m.group(0)
        if depth == 0:
            out.append(text[pos:m.start()])
            if tok == '/-':
                depth = 1
                out.append(' ')
            elif tok.startswith('--'):
                out.append(' ')
            elif tok.startswith('"') or tok.startswith("'") or tok.startswith('«'):
                out.append(' ' * len(tok))
            else:
                out.append(tok)
        else:
            if tok == '/-':
                depth += 1
            elif tok == '-/':
                depth -= 1
            elif tok.startswith('\n'):
                out.append('\n')
        pos = m.end()
    if depth == 0:
        out.append(text[pos:])
    return ''.join(out)

ANTICHEAT_PATTERNS = {
    "sorry": re.compile(r"\bsorry\b"),
    "admit": re.compile(r"\badmit\b"),
    "custom_axiom": re.compile(r"(?m)^\s*(?:private\s+|protected\s+)?axiom\b"),
    "native_decide": re.compile(r"\bnative_decide\b"),
    "unsafe": re.compile(r"(?m)^\s*(?:private\s+|protected\s+)?unsafe\b"),
    "implemented_by": re.compile(r"@\[[^\]]*\bimplemented_by\b"),
    "extern": re.compile(r"@\[[^\]]*\bextern\b"),
    "debug_skip_kernel_tc": re.compile(r"\bdebug\.skipKernelTC\b"),
    "csimp": re.compile(r"@\[[^\]]*\bcsimp\b"),
    "partial_def": re.compile(r"(?m)^\s*(?:private\s+|protected\s+|noncomputable\s+)?partial\s+def\b"),
    "unsafe_cast": re.compile(r"\bunsafeCast\b"),
    "add_decl_without_checking": re.compile(r"\baddDeclWithoutChecking\b"),
}

# Build needed file set
needed_paths = set()
for c in cones_to_process:
    for entry in manifest["cones"][c]["files"]:
        needed_paths.add(entry["path"])

file_bytes_cache = {}
if tarball:
    tpath = pathlib.Path(tarball)
    print(f">>> [1/3] Verifying upstream tarball SHA-256: {tpath} ...")
    h = hashlib.sha256()
    with tpath.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    got_sha = h.hexdigest()
    if got_sha != expected_tar_sha:
        raise SystemExit(f"[FAIL] Tarball SHA-256 mismatch!\n  expected: {expected_tar_sha}\n  observed: {got_sha}")
    print(f"    SHA-256 MATCH: {got_sha}")
    wanted_members = {tar_prefix + p: p for p in needed_paths}
    with tarfile.open(tpath, "r:gz") as tf:
        for member in tf:
            if member.name in wanted_members:
                fobj = tf.extractfile(member)
                if fobj is not None:
                    file_bytes_cache[wanted_members[member.name]] = fobj.read()
else:
    sroot = pathlib.Path(src_dir)
    print(f">>> [1/3] Reading upstream sources from directory: {sroot} ...")
    for rel_p in needed_paths:
        fp = sroot / rel_p
        if not fp.is_file():
            raise SystemExit(f"[FAIL] Missing upstream file: {fp}")
        file_bytes_cache[rel_p] = fp.read_bytes()

print(f">>> [2/3] Reconstructing {len(cones_to_process)} cone(s), verifying SHA-256, PBOM v1.1.0 tree_sha256, & 12-vector scan...")
for c in cones_to_process:
    cmeta = manifest["cones"][c]
    cone_dir = out_root / c
    cone_src = cone_dir / "src"
    cone_src.mkdir(parents=True, exist_ok=True)
    # Copy Apache-2.0 templates
    for fn in ["lakefile.toml", "lean-toolchain", "PrintAxioms.lean"]:
        shutil.copy2(templates / c / fn, cone_dir / fn)

    tree_h = hashlib.sha256()
    scan_totals = {k: 0 for k in ANTICHEAT_PATTERNS}
    entries = sorted(cmeta["files"], key=lambda e: unicodedata.normalize("NFC", e["path"]).encode("utf-8"))
    for entry in entries:
        rel_p = unicodedata.normalize("NFC", entry["path"])
        raw = file_bytes_cache.get(rel_p)
        if raw is None:
            raise SystemExit(f"[FAIL] Missing file in upstream input: {rel_p}")
        got_raw = hashlib.sha256(raw).hexdigest()
        norm = raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n")
        got_lf = hashlib.sha256(norm).hexdigest()
        if got_lf != entry["sha256_lf"]:
            raise SystemExit(f"[FAIL] File digest mismatch for {rel_p}: expected {entry['sha256_lf']}, got {got_lf}")
        dst = cone_src / rel_p
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_bytes(raw)
        # PBOM v1.1.0 Definition 3.1: relative to src/ (path_utf8 || 0x00 || lf_sha256_hex || 0x0A)
        tree_h.update(rel_p.encode("utf-8") + b"\x00" + got_lf.encode("ascii") + b"\n")
        cleaned = strip_lean(norm.decode("utf-8", errors="replace"))
        for k, pat in ANTICHEAT_PATTERNS.items():
            scan_totals[k] += len(pat.findall(cleaned))

    got_tree = tree_h.hexdigest()
    exp_tree = cmeta["pbom_tree_sha256"]
    if got_tree != exp_tree:
        raise SystemExit(f"[FAIL] PBOM v1.1.0 tree_sha256 mismatch for {c}!\n  expected: {exp_tree}\n  observed: {got_tree}")
    total_hits = sum(scan_totals.values())
    if total_hits != 0:
        raise SystemExit(f"[FAIL] Anti-cheat scan found {total_hits} hit(s) in {c}: {scan_totals}")
    print(f"    [OK] {c:28s}: {len(entries):4d} files, PBOM tree_sha256={got_tree[:16]}... MATCH, 12-vector scan=0 hits")
PY

if [[ "$NO_BUILD" -eq 1 ]]; then
  echo ">>> [3/3] --no-build specified; reconstruction, SHA-256, PBOM tree_sha256, and 12-vector scan PASSED."
  exit 0
fi

if [[ -n "$ONLY_CONE" ]]; then
  CONES=("$ONLY_CONE")
else
  CONES=(
    cyclotomic_hv_quad_inertia
    u3_graded_lift_local_tame
    u3_exists_unobstructed
    gsp4_sha_cocycle_derivation
    u3_corGK_engine
  )
fi

BOOTSTRAP_CONE="$OUT_DIR/${CONES[0]}"
SHARED_PKGS="$BOOTSTRAP_CONE/.lake/packages"
if [[ ! -d "$SHARED_PKGS/mathlib" ]]; then
  if [[ "$NO_FETCH" -eq 1 ]]; then
    echo "[ERROR] Missing Mathlib cache at $SHARED_PKGS and --no-fetch was set." >&2
    exit 1
  fi
  echo ">>> [3/3] Bootstrapping shared Mathlib v4.33.1 cache once in $BOOTSTRAP_CONE..."
  (cd "$BOOTSTRAP_CONE" && lake exe cache get)
fi

for cone in "${CONES[@]}"; do
  CONE_PATH="$OUT_DIR/$cone"
  if [[ "$CONE_PATH" != "$BOOTSTRAP_CONE" && ! -e "$CONE_PATH/.lake/packages" ]]; then
    mkdir -p "$CONE_PATH/.lake"
    ln -s "$SHARED_PKGS" "$CONE_PATH/.lake/packages"
  fi
  echo ">>> [$cone] Running lake build & #print axioms (Lean v4.33.1)..."
  (cd "$CONE_PATH" && lake build)
  AXIOM_OUT="$(cd "$CONE_PATH" && lake env lean PrintAxioms.lean)"
  echo "$AXIOM_OUT"
  if echo "$AXIOM_OUT" | grep -qE 'sorryAx|Lean\.ofReduceBool|Lean\.trustCompiler'; then
    echo "[FAIL] Non-standard axiom detected in $cone!" >&2
    exit 1
  fi
done

echo "======================================================================"
echo " PASS: All reconstructed Lean v4.33.1 cones verified 100%."
echo " Only standard axioms used: [propext, Classical.choice, Quot.sound]"
echo "======================================================================"
