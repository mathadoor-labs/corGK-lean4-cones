# Provenance, Authorship, and Attribution

## Original Mathematical Theorems & Formal Lean Proofs
- **Author:** **Levent Alpöge** (with Claude)
- **Primary Source:** November 20, 2026 Lean 4 (`v4.33.1`) archive (`lean.tar.gz`) published at https://alpo.ge/
- **Archive SHA-256:** `9631b4f020199e580ba86178cb56c6e9b09f690c2369a80dc4334aa93f49c7fc`
- **Upstream Mathlib Dependency:** `leanprover-community/mathlib4` commit `0df444a360eaa60ab8c11dca51a86af692955474` (Apache-2.0)

Every mathematical theorem isolated in this bundle (`KStar.Ram.HostDataOf.*`, `UpperTheory.V.UnitaryThreeInertia.exists_graded_lift_unitary_local_tame`, `UpperTheory.V.UnitaryThreeInertia.exists_unobstructed`, `UpperTheory.exists_quotientDerivation_of_shaCocycle`, `UpperTheory.V.U3.corGK_of`, and `UpperTheory.V.U3.caseI`) was originally proved formally by Levent Alpöge in the archive above. No Lean proof bodies inside `extracted_cones/*/src/` have been altered.

## Scope of This Independent Release (v1.1)
- **Author:** **Kasım Emre Aksoy** (ORCID `0009-0009-9200-5274`)
- **Contribution:** Minimal transitive import-cone isolation from the `175,187`-file original archive into 5 standalone, independently compiled Lean `v4.33.1` packages (`3,326` unique files / `487,943` unique LOC; `4,666` packaged files total, `0 sorry`, `0 admit`, `0 custom axiom`, `0 native_decide`), reproducible referee verification (`verify_all.sh`), semantic non-vacuity audit (Appendix B), and the line-anchored AMS LaTeX exposition (`corGK_short_note.pdf`).
- **Three-Tier Licensing:** Exposition & docs (`CC-BY-4.0`); original verification scripts & audit certificates (`Apache-2.0`, see `LICENSE-CODE-APACHE-2.0`); unmodified upstream Lean files in `extracted_cones/*/src/` remain outside both licenses under upstream authorship/terms (see `NOTICE`).
- **Disclosure of Tooling & AI Assistance:** Automated Python DAG tooling and AI-assisted drafting (**GEMINI**) were used to isolate the minimal import cones, audit Lean source-line anchors, and assist in drafting the exposition. Every mathematical claim is explicitly anchored to exact verified Lean `v4.33.1` source lines, and all formal builds and `#print axioms` checks are certified deterministically by the Lean 4 kernel.
