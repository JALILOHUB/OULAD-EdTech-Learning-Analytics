# AN9 Controlled Semantic Cleaning — SQL Package

This directory contains the canonical SQL source for the AN9 database work packages.

## Execution order and dependencies

1. **AN9.00 — Continuity inventory:** EXECUTED read-only on 2026-12-18 and reviewed from six retained result sets. It confirms seven `source_ref` tables, 43 nullable TEXT columns, empty `working`/`audit`/`derived`/`public` schemas, zero constraints, and zero indexes. Catalog row estimates are not exact counts.
2. **C9.04 — Presentation temporal foundation:** `01_c9_04_presentation_time_anchor.sql` v1.0.0 passed its rollback-only dry-run on 2026-12-23. The transaction rolled back; no anchor or audit table was persisted. A separate write approval is still required. The public manifest is retained under `reports/evidence/C9_04/20261223T004619428773Z/`; verify its referenced result CSV against the declared SHA-256 before closing evidence publication.
3. **C9.01 — Registration and withdrawal semantics:** read-only semantic profiling is the next step and can use relative-day offsets plus presentation lengths without a persisted C9.04 anchor. Any persistent C9.01 transformation remains dependent on a separately approved temporal foundation.
4. **C9.02 — Assessment opportunity, result, and timing states:** depends on the temporal foundation and reviewed source semantics.
5. **C9.03 — Recorded VLE activity representation:** depends on the approved temporal foundation and R0/R1/R2 definitions.
6. **C9.05 — Learner profile semantics:** preserves source categories and missingness.
7. **C9.06 — Integrated learner–presentation representation:** depends on validated domain outputs.
8. **C9.07 — Reconciliation and educational subgroup analysis:** depends on the integrated representation and all three acceptance gates.

The detailed dependencies, grains, denominators, semantic decisions, and acceptance criteria are maintained in `docs/AN9_controlled_semantic_cleaning_plan.md`.

## Authorization boundary

**AN9.00 was executed from `notebooks/12_an9_controlled_cleaning.ipynb` in a PostgreSQL read-only transaction.** Its six result sets and sanitized public manifest are retained under `reports/evidence/AN9_00/20261218T222043328910Z/`; the private original manifest and local execution outputs remain under the Git-ignored `outputs/an9/continuity_inventory/` directory. The notebook review uses retained files and does not reconnect to PostgreSQL.

C9.04 v1.0.0 was executed from `notebooks/an9_c9_04_presentation_time_anchor.ipynb` in rollback-only dry-run mode and passed validation. The transaction was rolled back. Its saved authorization switch is `False`; the notebook is not an authorization to rerun the rule or perform a persistent write. The local runner transcript and manifest remain under ignored `outputs/an9/transformations/`; the sanitized public evidence is under `reports/evidence/C9_04/20261223T004619428773Z/`. PowerShell/Terminal is not the execution record. Its primary keys create supporting unique indexes on the new audit/anchor tables; no source-table index is included. A plan, notebook, or runner does not authorize database writes. Each later package requires a separate review and explicit execution approval. `scripts/run_an9_transform.py` is reserved for later approved C9 transformation packages and is not part of AN9.00 execution: it executes one versioned rule per transaction, supports rollback-only dry-run mode, and requires an approval reference plus `--confirm-write` for a persistent commit. Each rule SQL file must contain explicit INSERT statements into both PostgreSQL audit tables before it can be run.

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
