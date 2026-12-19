# Standalone Lean 4 (`v4.33.1`) Extraction of `U(3)`, `GSp_4`, and `CorGK` from Alpöge's Original Archive (v1.1)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25281864.svg)](https://doi.org/10.5281/zenodo.25281864)
[![Lean 4.33.1](https://img.shields.io/badge/Lean-v4.33.1-blue.svg)](https://lean-lang.org/)
[![Sorry](https://img.shields.io/badge/sorry-0-brightgreen.svg)](#verification-ledger)
[![Custom Axioms](https://img.shields.io/badge/custom%20axioms-0-brightgreen.svg)](#verification-ledger)

> **Author & Provenance:** Prepared by **Kasım Emre Aksoy** (ORCID [`0009-0009-9200-5274`](https://orcid.org/0009-0009-9200-5274)) with automated Python DAG tooling and AI-assisted drafting (GEMINI).  
> **All mathematical theorems and formal Lean proofs** isolated and explained here were originally proved by **Levent Alpöge** (with Claude) in the November 20, 2026 Lean 4 (`v4.33.1`) archive (`lean.tar.gz`, SHA-256 `9631b4f020199e580ba86178cb56c6e9b09f690c2369a80dc4334aa93f49c7fc`).  
> Our contribution is strictly **minimal transitive dependency-cone isolation, independent standalone Lean `v4.33.1` verification, line-anchored human exposition, and semantic non-vacuity auditing**.

---

## Zenodo Archive (Full Standalone Lean Cones)

To respect upstream copyright hygiene, this GitHub repository hosts **only our original exposition, verification harness, audit certificates, and licensing notices** (zero redistributed third-party `.lean` files).

The complete, independently compilable 5-cone Lean `v4.33.1` release bundle (`corGK_zenodo_release_v1.1.tar.gz`, `8.9 MiB`) is archived on Zenodo under Concept DOI (always resolves to the latest version):

- **Zenodo Concept DOI:** https://doi.org/10.5281/zenodo.25281864
- **v1.0.0 Record:** https://doi.org/10.5281/zenodo.25281865

---

## What Is Included Here

| File | Description | License |
| --- | --- | --- |
| [`corGK_short_note.pdf`](./corGK_short_note.pdf) | 6-page AMS LaTeX note (v1.1): formal statements, complete line-anchored proofs, Appendix A full-path hypothesis ledger, Appendix B semantic non-vacuity audit across all 3,326 unique files, references incl. Zwanziger (2026) & Takamatsu et al. (`arXiv:2611.38669`) | `CC-BY-4.0` |
| [`corGK_short_note.tex`](./corGK_short_note.tex) | Clean AMS LaTeX source (reproducible with `tectonic`) | `CC-BY-4.0` |
| [`verify_all.sh`](./verify_all.sh) | One-command referee verification script (`0 sorry`, `0 admit`, `0 custom axiom`, `0 native_decide`, `lake build` + `#print axioms`) | `Apache-2.0` |
| [`VERIFICATION_CERTIFICATE.json`](./VERIFICATION_CERTIFICATE.json) | Machine-readable audit ledger for all 5 standalone cones | `Apache-2.0` |
| [`SHA256SUMS.txt`](./SHA256SUMS.txt) | SHA-256 checksums for Zenodo v1.1 release files | `Apache-2.0` |
| [`LICENSE`](./LICENSE), [`LICENSE-CODE-APACHE-2.0`](./LICENSE-CODE-APACHE-2.0), [`NOTICE`](./NOTICE), [`ATTRIBUTION.md`](./ATTRIBUTION.md) | Strict three-tier legal licensing separation (`CC-BY-4.0` prose, `Apache-2.0` scripts, explicit non-relicensing `NOTICE` for upstream `.lean` excerpts in Zenodo) | — |

---

## Verification Ledger (`leanprover/lean4:v4.33.1`, Mathlib `0df444a3`)

| Standalone Package | Files | Non-empty LOC | Depth | Status | `#print axioms` |
| --- | ---: | ---: | ---: | --- | --- |
| `cyclotomic_hv_quad_inertia` | 16 | 1,389 | 4 | **PASS** (`8,721` jobs) | `[propext, Classical.choice, Quot.sound]` |
| `u3_graded_lift_local_tame` | 24 | 3,242 | 4 | **PASS** (`8,729` jobs) | `[propext, Classical.choice, Quot.sound]` |
| `u3_exists_unobstructed` | 47 | 6,302 | 5 | **PASS** (`8,752` jobs) | `[propext, Classical.choice, Quot.sound]` |
| `gsp4_sha_cocycle_derivation` | 1,299 | 181,103 | 24 | **PASS** (`10,004` jobs) | `[propext, Classical.choice, Quot.sound]` |
| `u3_corGK_engine` | 3,280 | 481,441 | 25 | **PASS** (`11,985` jobs) | `[propext, Classical.choice, Quot.sound]` |
| **Unique union (5 nested cones)** | **3,326** (`4,666` pkg.) | **487,943** | **≤ 25** | **5/5 PASS** | **Standard axioms only** |

### One-Command Reproduction

```bash
# 1. Download corGK_zenodo_release_v1.1.tar.gz from https://doi.org/10.5281/zenodo.25281864
sha256sum -c SHA256SUMS.txt
tar -xzf corGK_zenodo_release_v1.1.tar.gz
cd corGK_zenodo_release_v1.1
chmod +x verify_all.sh && ./verify_all.sh
```
