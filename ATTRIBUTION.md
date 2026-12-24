# Provenance, Authorship, and Attribution (v1.2.0)

## Original Mathematical Theorems & Formal Lean Proofs
- **Author:** **Levent Alpöge** (with Claude)
- **Primary Source:** November 20, 2026 note *Remark* (`https://alpo.ge/remark.pdf`) and Lean 4 (`v4.33.1`) archive (`https://alpo.ge/lean.tar.gz`)
- **Archive SHA-256:** `9631b4f020199e580ba86178cb56c6e9b09f690c2369a80dc4334aa93f49c7fc`
- **Upstream License Status:** `NOASSERTION` (no open-source license file present in `lean.tar.gz`)
- **Upstream Mathlib Dependency:** `leanprover-community/mathlib4` commit `0df444a360eaa60ab8c11dca51a86af692955474` (`Apache-2.0`)

Every mathematical theorem isolated and explained in this release (`KStar.Ram.HostDataOf.at_two`, `KStar.Ram.HostDataOf.card`, `UpperTheory.V.UnitaryThreeInertia.exists_graded_lift_unitary_local_tame`, `UpperTheory.V.UnitaryThreeInertia.exists_unobstructed`, `UpperTheory.exists_quotientDerivation_of_shaCocycle`, `UpperTheory.V.U3.corGK_of`, and `UpperTheory.V.U3.caseI`) was originally proved formally by Levent Alpöge in the archive above.

## Scope of This Independent Release (v1.2.0)
- **Author:** **Kasım Emre Aksoy** (ORCID `0009-0009-9200-5274`)
- **Contribution:** Minimal transitive import-cone isolation from the `175,187`-file archive into 5 standalone Lean `v4.33.1` packages (`3,326` unique files / `487,943` unique non-empty LOC; `4,666` packaged file entries across the 5 nested cones), zero-redistribution SHA-256 reconstruction harness (`reconstruct_and_verify.sh` + `CONE_FILE_MANIFESTS.json`), PBOM v1.1.0 machine-readable manifests, 6-run / 3-checker-family multi-kernel replay certification on the Lean `v4.35.0` port of `u3_exists_unobstructed`, expanded semantic non-vacuity and `trivialClassCondition` reachability audit (Appendix B), and the line-anchored AMS LaTeX exposition (`corGK_short_note.pdf`).
- **Licensing Separation:** Exposition & docs (`CC-BY-4.0`); original reconstruction scripts, templates, manifests, PBOM files, and verification certificates (`Apache-2.0`). Zero unlicensed third-party `.lean` proof files are redistributed in v1.2.0 (see `NOTICE`).
- **Disclosure of Tooling & AI Assistance:** Automated Python dependency-graph tooling and AI-assisted drafting were used under direct human supervision to extract minimal import cones, audit source-line anchors, and assist in preparing the exposition. All mathematical statements are verified directly against the underlying Lean `v4.33.1` source lines, all builds and `#print axioms` checks are certified deterministically by the Lean 4 kernel and independent external checkers, and the author assumes sole responsibility for the accuracy of the presentation.
