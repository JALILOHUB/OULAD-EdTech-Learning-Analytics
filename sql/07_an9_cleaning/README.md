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

**AN9.00 is the only SQL package authorized for the initial execution gate.** It is SELECT-only and is executed directly from `notebooks/12_an9_controlled_cleaning.ipynb` after the canonical SQL is reviewed and the notebook's explicit authorization cell is enabled. The notebook reads this SQL file without duplicating its text, verifies a read-only PostgreSQL transaction, captures all six result sets, and retains CSV outputs plus a JSON manifest with SHA-256 hashes under the ignored `outputs/an9/continuity_inventory/` directory. Subsequent review cells reload those saved files and do not reconnect to PostgreSQL.

No C9 transformation SQL is authorized by the presence of a plan, notebook, or runner. Each later package requires a separate review and explicit execution approval. `scripts/run_an9_transform.py` is reserved for later approved C9 transformation packages and is not part of AN9.00 execution: it executes one versioned rule per transaction, supports rollback-only dry-run mode, and requires an approval reference plus `--confirm-write` for a persistent commit. Each rule SQL file must contain explicit INSERT statements into both PostgreSQL audit tables before it can be run.

## Safety, cleaning authority, and audit

- Use only the existing `oulad_an8_work` database for AN9. Do not create a separate cleaning database.
- `oulad_an8_work.source_ref` is a recoverable reference copy, not an immutable boundary. Evidence-based updates, filtering, aggregation, deduplication, and deletion are permitted when a documented rule justifies them and recovery from the protected original `oulad_analytics` database or verified backups is available.
- Do not modify `oulad_analytics` or its RAW, QUALITY, and STAGING layers.
- There is no arbitrary deletion ceiling in the working database. Do not delete by default either: every operation must follow its own evidence, semantic rationale, and validation contract.
- Keep NULL, zero, sentinel, transfer, and date-conflict states distinct unless a specific rule and evidence justify a different representation.
- Record each rule and execution step in PostgreSQL audit tables within `oulad_an8_work`. `audit.cleaning_rule_register` and `audit.cleaning_step_log` are proposed table names; inspect existing objects before creating or adapting them. They are not repository folders.
- Retain rule/version, SQL hash, approval reference, evidence, affected rows/keys, before/after counts, metric impact, transaction outcome, recovery source, and validation results.
- Local AN9 outputs are ignored by Git under `outputs/an9/`.

All SQL files must include the required Question, Expectation, Grain, Source, Safety, Runtime, and Read as headers.
