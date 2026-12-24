# Standalone Lean 4 (`v4.33.1`) Extraction of `U(3)`, `GSp_4`, Cyclotomic Inertia, and `CorGK` from Alpöge's Original Archive (v1.2.0)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25281864.svg)](https://doi.org/10.5281/zenodo.25281864)
[![PBOM CI](https://github.com/mathadoor-labs/corGK-lean4-cones/actions/workflows/pbom-verify.yml/badge.svg)](https://github.com/mathadoor-labs/corGK-lean4-cones/actions/workflows/pbom-verify.yml)
[![Lean 4.33.1](https://img.shields.io/badge/Lean-v4.33.1-blue.svg)](https://lean-lang.org/)
[![PBOM v1.1.0](https://img.shields.io/badge/PBOM-v1.1.0-teal.svg)](https://doi.org/10.5281/zenodo.25561538)
[![Sorry](https://img.shields.io/badge/sorry-0-brightgreen.svg)](#verification-ledger)

> **Author & Provenance:** Prepared by **Kasım Emre Aksoy** (ORCID [`0009-0009-9200-5274`](https://orcid.org/0009-0009-9200-5274)) using automated Python dependency-graph tooling and Google Gemini (December 2026) under direct human supervision.  
> **All mathematical theorems and formal Lean proofs** isolated and explained here were originally proved by **Levent Alpöge** (with Claude) in the November 20, 2026 Lean 4 (`v4.33.1`) archive (`lean.tar.gz`, SHA-256 `9631b4f020199e580ba86178cb56c6e9b09f690c2369a80dc4334aa93f49c7fc`, accompanying *Remark* at https://alpo.ge/remark.pdf).  
> Our contribution is strictly **minimal transitive dependency-cone isolation, deterministic zero-redistribution reconstruction, independent kernel verification, line-anchored human exposition, PBOM v1.1.0 certification, and semantic non-vacuity auditing**.

---

## Zero-Redistribution Copyright Hygiene (v1.2.0)

Because the upstream archive `lean.tar.gz` was published without an explicit open-source software license (`NOASSERTION`), **Version 1.2.0 redistributes zero third-party `.lean` proof files** on either GitHub or Zenodo. Instead, both GitHub and Zenodo distribute 100% original artifacts:
- the upgraded AMS LaTeX exposition (`corGK_short_note.pdf`, `corGK_short_note.tex`, `CC-BY-4.0`),
- exact file-path and SHA-256 manifests for all 5 cones (`CONE_FILE_MANIFESTS.json`, `3,326` unique files, `Apache-2.0`),
- our Lean `v4.33.1` build templates (`templates/<cone>/{lakefile.toml,lean-toolchain,PrintAxioms.lean}`, `Apache-2.0`),
- PBOM v1.1.0 manifests (`pbom_u3_exists_unobstructed.json`, `pbom_all_cones.json`, `Apache-2.0`),
- single-kernel and 6-run multi-checker certificates (`VERIFICATION_CERTIFICATE.json`, `VERIFICATION_CERTIFICATE_MULTI.json`, `Apache-2.0`),
- and the one-command deterministic reconstruction & verification script (`reconstruct_and_verify.sh`, `Apache-2.0`).

- **Zenodo Concept DOI (always latest version):** https://doi.org/10.5281/zenodo.25281864
- **Companion PBOM Standard (v1.1.0):** https://doi.org/10.5281/zenodo.25561538 ([`pbom-standard`](https://github.com/mathadoor-labs/pbom-standard))
- **Companion `abc-lean` Further Cones (v1.1.0):** https://doi.org/10.5281/zenodo.25487889 ([`abc-further-cones`](https://github.com/mathadoor-labs/abc-further-cones))

---

## Verification Ledger

### 1. Five Standalone Lean `v4.33.1` Cones (Mathlib `0df444a3`, `Intel Core Ultra 9 275HX`, `62 GiB RAM`)

| Standalone Package | Files | Non-empty LOC | Depth | Lake Jobs | PBOM v1.1.0 `tree_sha256` (prefix) | 12-Vector Scan & `#print axioms` |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| `cyclotomic_hv_quad_inertia` | 16 | 1,389 | 4 | 8,721 (`25.5 s`) | `c19b25f36c9b81bd` | **0 hits · PASS** (`propext`, `Classical.choice`, `Quot.sound`) |
| `u3_graded_lift_local_tame` | 24 | 3,242 | 4 | 8,729 (`39.3 s`) | `14d3f444a75b8435` | **0 hits · PASS** (`propext`, `Classical.choice`, `Quot.sound`) |
| `u3_exists_unobstructed` | 47 | 6,302 | 5 | 8,752 (`49.0 s`) | `39863e52bb73bf8e` | **0 hits · PASS** (`propext`, `Classical.choice`, `Quot.sound`) |
| `gsp4_sha_cocycle_derivation` | 1,299 | 181,103 | 24 | 10,004 | `67b8d67a55b287a6` | **0 hits · PASS** (`propext`, `Classical.choice`, `Quot.sound`) |
| `u3_corGK_engine` | 3,280 | 481,441 | 25 | 11,985 | `b587dd03617d558f` | **0 hits · PASS** (`propext`, `Classical.choice`, `Quot.sound`) |
| **Unique union (5 nested cones)** | **3,326** (`4,666` pkg.) | **487,943** | **≤ 25** | **5/5 PASS** | Schema-valid `PBOM v1.1.0` | **Standard axioms only** |

### 2. Multi-Kernel Independent Replay (`u3_exists_unobstructed_v435`, Lean `v4.35.0` Port)

On the Lean `v4.35.0` port of the 47-file `u3_exists_unobstructed` cone (Mathlib rev. `56a00585`, `31,224` exported declarations, `export_sha256: 98e43b22f38fd699...`), **6 verification runs across 3 independent checker implementation families** passed with 100% agreement (`VERIFICATION_CERTIFICATE_MULTI.json`):
- **Lean 4 C++ reference family:** `lean4` (`#print axioms`, `2.10 s`), `leanchecker --from-export` (`22.48 s`), `leanchecker-paranoid --from-export` (`27.42 s`)
- **Rust independent kernel family:** `nanoda_bin 0.4.17` (`14.98 s`, strict 3-axiom whitelist)
- **Verified kernel family (Lean / Rust port):** `con-leche --verified` (`6.08 s`, Lean), `con-ron --verified` (`3.87 s`, Rust port of `con-leche`)

---

## One-Command Deterministic Reproduction

```bash
# 1. Obtain the official upstream archive directly from https://alpo.ge/lean.tar.gz
#    (expected SHA-256: 9631b4f020199e580ba86178cb56c6e9b09f690c2369a80dc4334aa93f49c7fc)

# 2. Verify SHA-256, reconstruct all 5 standalone cones, check PBOM v1.1.0 tree_sha256
#    & 12-vector anti-cheat scan, build with Lean v4.33.1, and verify #print axioms:
chmod +x reconstruct_and_verify.sh
./reconstruct_and_verify.sh --tarball /path/to/lean.tar.gz

# Optional: fast reconstruction + cryptographic & 12-vector static audit without compiling:
./reconstruct_and_verify.sh --tarball /path/to/lean.tar.gz --no-build
```

---

## What Changed in Version 1.2.0

- **Zero-Redistribution Compliance:** Replaced verbatim third-party `.lean` packaging with `CONE_FILE_MANIFESTS.json` + `reconstruct_and_verify.sh` + `templates/*` (`0` unlicensed upstream files redistributed).
- **Bibliography Corrections & Expansion (9 → 23 citations):** Corrected F. Calegari's blog name (`Persiflage`), K. Takamatsu et al. (`arXiv:2611.38669`) author initial and full title, Alpöge's *Remark* URL (`https://alpo.ge/remark.pdf`), and `grh-lean` commit SHA (`72fead10...`); added Allen–Newton–Thorne (2020), Clozel–Harris–Taylor (2008), Voevodsky (2011), Milne (2006), Schiller (`arXiv:2611.37492`), Gleaner (`arXiv:2612.18066`), Sutherland MIT hubs, Rubinstein, Lean 4 / Mathlib, `nanoda_lib` (C. Bailey), `Lean4Lean` (Carneiro, TYPES 2025), and companion `PBOM v1.1.0` & `abc-further-cones`.
- **Architectural Bridge & 5th Cone Documentation:** Added explicit dependency-bridge prose connecting `OneCharOf.lean`, `OrbEquiv.lean`, `CorGSumLog.lean`, `ExistsRelations.lean`, and `ExModel.lean`, plus a dedicated section documenting `cyclotomic_hv_quad_inertia` (`HostDataOf.at_two` & `HostDataOf.card`).
- **Expanded Semantic Audit (Appendix B):** Empirically resolved the two `trivialClassCondition := True` definitions in `RegPFree.lean:16` and `ValSetAlgSubset.lean:14` (present only in `u3_corGK_engine`, widening a universally quantified conclusion domain—making `regular₂` strictly stronger, not vacuous) and expanded Table B.1 from 8 to 14 line-anchored symbols.
- **Multi-Checker Replay, Hardware Setup, Threat Model, & PBOM v1.1.0:** Added hardware telemetry, 6-run multi-checker replay results, PBOM v1.1.0 manifests + GitHub Actions CI, and a Threat Model & Conclusion section.
