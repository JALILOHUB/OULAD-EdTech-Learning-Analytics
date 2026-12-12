# AN9 Controlled Semantic Cleaning — SQL Package

This directory contains the canonical SQL source for the AN9 database work packages.

## Execution order and dependencies

1. **AN9.00 — Continuity inventory:** read-only catalog inspection of the existing `oulad_an8_work` database. It reports database/session identity, schemas and privileges, relations, columns, constraints, and indexes.
2. **C9.04 — Presentation temporal foundation:** dependent on reviewed AN9.00 evidence and explicit approval.
3. **C9.01 — Registration and withdrawal semantics:** depends on the approved temporal foundation.
4. **C9.02 — Assessment opportunity, result, and timing states:** depends on the temporal foundation and reviewed source semantics.
5. **C9.03 — Recorded VLE activity representation:** depends on the approved temporal foundation and R0/R1/R2 definitions.
6. **C9.05 — Learner profile semantics:** preserves source categories and missingness.
7. **C9.06 — Integrated learner–presentation representation:** depends on validated domain outputs.
8. **C9.07 — Reconciliation and educational subgroup analysis:** depends on the integrated representation and all three acceptance gates.

The detailed dependencies, grains, denominators, semantic decisions, and acceptance criteria are maintained in `docs/AN9_controlled_semantic_cleaning_plan.md`.

## Authorization boundary

**AN9.00 is the only SQL package authorized for the initial execution gate.** It is SELECT-only and must be executed only through `scripts/run_an9.py` with the explicit `--authorize` flag, after reviewing the canonical SQL.

No C9 transformation SQL is authorized by the presence of a plan, notebook, or runner. Each later package requires a separate review and explicit approval before any persistent DDL/DML, index, or derived object is created.

## Safety and source preservation

- Target only the existing `oulad_an8_work` database.
- Keep `source_ref` immutable.
- Do not modify `oulad_analytics` or its RAW, QUALITY, and STAGING layers.
- Do not recreate databases, reload source files, or blindly deduplicate `student_vle`.
- Preserve NULL, zero, sentinel, transfer, and date-conflict states as separate semantics.
- Retain query hashes, execution manifests, row counts, and result-set evidence.
- Local AN9 outputs are ignored by Git under `outputs/an9/`.

All SQL files must include the required Question, Expectation, Grain, Source, Safety, Runtime, and Read as headers.
