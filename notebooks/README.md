# Notebooks

Project notebooks preserve analytical reasoning, reproducible procedures, evidence, and interpretation. Canonical SQL definitions for database objects, ingestion, quality checks, STAGING validation, and analytical queries are maintained under `sql/`.

## Notebook standards

- Each substantive code cell is preceded by a concise explanation of its purpose and method.
- Code cells remain reproducible and contain no hard-coded secrets.
- Execution claims are supported by retained, reviewable outputs.
- RAW remains unchanged; the full `student_vle` table is not loaded into memory without a documented technical justification.
- Exploratory observations are distinguished from validated findings.
- Substantive decisions and outcomes are recorded in `docs/analysis_log.md`.
- Project notebooks and code use English for consistent technical documentation.

## SQL analytics notebook

`04_sql_analytics.ipynb` resolves canonical SQL files by work-order ID through `src/analytics/db.py`. The helper uses read-only sessions, a statement timeout, and bounded result retrieval. SQL files remain the single source of truth; query text is not duplicated in notebook code cells.

The saved `04_sql_analytics.ipynb` is the historical WO-1 evidence notebook. Its outputs are evidence of prior local PostgreSQL execution, not fresh execution during later documentation work. The owner completed the focused reconciliation for AN2.02, AN2.04, and AN2.05 across 132 groups; see `docs/analysis_log.md` and `docs/analysis_progress_ledger.md`. Do not rebuild or repurpose this notebook for WO-2.


## WO-2 notebook organization

WO-2 uses one dedicated notebook: `05_wo2_analytical_investigation.ipynb`. It orchestrates all 21 canonical SQL files across WO2-A–WO2-E, displays every result set, preserves query outputs in `query_results`, and provides explicit review gates between dependent investigations.

The notebook is deliberately separate from `05_python_advanced_analytics.ipynb`; the filename is distinct and does not replace that notebook. The historical `04_sql_analytics.ipynb` remains the WO-1 evidence record and is not modified.

The notebook's live-execution flag defaults to disabled and is enabled only through an explicit authorization prompt after the AN0.01 preflight. It must not be used with Run All; each query is run individually after explicit authorization and the required review checkpoint. A closed review gate prints a clear NOT EXECUTED message and returns without sending SQL or raising a traceback. Review checkpoints return REVIEW BLOCKED when prerequisites are missing. The AN1.01 dependency refresh is also protected by the preflight, authorization, and AN0.07 review gates. AN3.06 is a high-runtime scan and must run alone. AN4.06 is reviewed before AN4.03. WO2-F is evidence review and documentation closeout, not a separate execution notebook.


### WO-2 execution flow

The WO-2 notebook follows the WO-1-style sequence: repository/import setup, environment-readiness checks, a separate AN0.01 database-identity and read-only preflight, execution-helper validation, then one query cell followed by interpretation and manual review. The AN0.01 preflight must confirm `oulad_analytics` and both read-only settings before live WO-2 execution is enabled.

The live-execution switch defaults to `False` and is deliberately enabled in a separate cell only after the preflight passes. The helper checks expected result-set counts for all 21 canonical WO-2 query IDs, displays every result set, reports row caps/truncation and batch runtime, and stores returned outputs in `query_results`. A current AN1.01 student-presentation key check is retained as a dependency before AN1.10. Each query is executed individually; do not use Run All. AN3.06 remains a standalone high-runtime scan, and AN4.06 is reviewed before AN4.03.


## 2026-11-05 — Local WO-2 execution and checkpoint behavior

The corrected AN0.07 SQL was executed locally and returned three complete result sets in 0.191 seconds. The output showed six matching validated RAW primary keys, the expected absence of a primary key on `student_vle`, six primary-key constraints in total, no other constraint types, and no indexes on `raw.student_vle`. See the progress ledger and analysis log for the complete evidence boundary and interpretation.

The notebook's review controls were adjusted after the owner encountered a closed-gate traceback. Expected workflow conditions (missing review approval, missing authorization, or missing preflight) now produce explicit status messages and skip the query without raising an exception. Actual SQL/database errors remain visible. The AN1.01 current key refresh now checks the same preflight and authorization requirements as WO-2 queries.

The saved notebook now contains the WO-2 execution outputs and interpretation/checkpoint records. AN4.07–AN4.10 passed result-count checks, but separate human review checkpoints are not recorded for each of those four queries; their interpretations retain this limitation.


## WO-2 execution closure

The saved `05_wo2_analytical_investigation.ipynb` contains the retained execution record for all 21 canonical WO-2 queries: 28 result sets, 857 displayed rows, 34 executed code cells, no saved tracebacks, and no runner row-cap truncation. The review of this saved artifact did not reconnect to PostgreSQL or rerun SQL. AN4.07–AN4.10 do not each have a separate human review checkpoint.

## AN5 — Engagement Sensitivity

AN5 — Engagement Sensitivity is **closed**. Its five canonical SQL investigations, Python execution script (`scripts/run_an5.py`), and direct-cell notebook are retained in the repository. The five queries returned eight result sets; quantitative review/export and eight visualizations are retained in `07_an5_engagement_sensitivity.ipynb`. The accepted definition and closure decision are documented in `docs/AN5_engagement_sensitivity_plan.md` Section 17. The former `reports/AN5_engagement_sensitivity_report.md` was intentionally not retained; its evidence is preserved in the plan, analysis log, progress ledger, and notebook, avoiding a second report with overlapping content.


## AN5 notebook

`07_an5_engagement_sensitivity.ipynb` orchestrates AN5.01–AN5.05. It verifies the `oulad_analytics` database identity and read-only session settings, then executes each query directly in its own cell without an interactive authorization prompt. The notebook's cells are sequenced for individual execution from top to bottom; its read-only preflight and per-query dependencies make a blanket Run All execution inappropriate. `scripts/run_an5.py` provides the equivalent sequential command-line path, supports selecting query IDs, and can export bounded CSV result sets plus a non-sensitive JSON manifest.

The five-query package has been executed locally and its saved outputs reviewed. The notebook retains all eight result sets, Python-only summary/export outputs, and eight visualizations. The review and plotting cells use retained DataFrames only and do not rerun SQL. The review and plotting cells operate on retained DataFrames and do not rerun SQL. AN5 is closed; no further AN5 SQL scan is required. The final analytical report remains a downstream deliverable and is not represented as complete.


## Validation approach

GitHub Actions and synthetic runner tests were retired on 2026-11-06. The disposable PostgreSQL fixture and mocked tests did not validate the actual OULAD data or analytical outputs and are not project acceptance gates. Validate canonical SQL through controlled read-only execution against `oulad_analytics`, inspect actual result sets, reconcile grain, joins, denominators and row counts, and retain reviewed notebook outputs. Historical workflow attempts and runner shutdowns are not analytical failures and are not to be retried.


## Notebook naming and execution conventions for new work

New analytical notebooks use the next available two-digit sequence and a work-order identifier, for example `08_an6_recorded_vle_activity_patterns.ipynb`. Existing historical filenames are not renamed because they are evidence references.

Execution controls are work-order-specific rather than forced into one incompatible pattern. WO-2 retains explicit live-execution authorization and review gates. AN5 retains direct-cell orchestration after the AN0.01 read-only preflight. For AN6, use a fresh read-only preflight, execute one canonical SQL investigation at a time, preserve every result set, document observed counts and interpretation immediately below the output, and do not use Run All or concurrent large scans. A query is not marked executed merely because its SQL file or notebook cell exists. Any SQL revision after execution must be recorded with its query version and rerun evidence; query inventories and documentation must be updated together.


## AN6 notebook

`08_an6_recorded_vle_activity_patterns.ipynb` is the retained execution and evidence notebook for AN6 — Recorded VLE Activity Patterns. **AN6 is closed** for its approved descriptive scope. The notebook contains 12 executed code cells, all six complete SQL result sets, Python-only reconciliation outputs, visual summaries, and the analytical closeout review.

The AN0.01 read-only preflight passed. AN6.01 returned three result sets and passed readiness; AN6.02 returned 88 rows and passed the registered-population partition; AN6.03 returned 971 rows without truncation and passed temporal, denominator, reach, and boundary reconciliation; AN6.04 returned 254 rows without truncation and passed resource metadata and activity-type reconciliation. The recorded batch runtimes and findings are documented in the AN6 plan and analysis log.

The notebook's final closeout note records the project-lead decision to close AN6 after review. Its saved SQL outputs and figures are retained; documentation cleanup removed one duplicated Section 13 Markdown cell and one final empty code cell without rerunning SQL or changing executed outputs. The Figure 1 note now reflects the saved diagnostic of 22 distinct module-presentations; no rerun is required for that note correction.

AN6 describes recorded platform activity only. It does not establish learning quality, approve a KPI or composite score, support causal claims, define intervention thresholds, or approve predictive features. AN7 is now analytically closed within its approved observational scope. Do not use Run All or concurrent large scans for future notebooks.


## AN7 notebook — execution evidence and analytical closeout

`09_an7_outcome_associations.ipynb` is the retained execution and interpretation notebook for AN7 — Outcome Associations. It preserves five read-only investigations, seven complete result sets, 32 executed Python code cells, the one-to-one 32,593-row analytical merge, 264 binary effect estimates, 132 ordinal estimates, 660 sensitivity rows, and 24 visualizations (15 original figures plus nine sensitivity figures). The sensitivity interpretation explains the rationale, effect comparisons, estimability, and limitations of the 93/9 anomaly checks and registration-timing strata.

AN7 is analytically closed for its approved observational scope. The notebook distinguishes execution evidence from interpretation, preserves all saved outputs, and does not rerun SQL during closeout. Its primary features are post-registration active-day rate and resource breadth; course-relative activity remains separate. `final_result` is an outcome only, score availability is not inferred from due dates, and no activity is truncated at unregistration. The full stage report is `reports/AN7_final_report.md`.


## Revised downstream sequence

After AN7, AN8 completed its validated extracts and Part 3 diagnostic scope. AN9 is the next controlled semantic-cleaning and analysis phase on the existing `oulad_an8_work` database. Metric contracts and curated reporting outputs follow approved AN9 transformations; Power BI follows those validated reporting outputs. The predictive-readiness gate and final report remain downstream roadmap items, and model training belongs to the separate Data Science / Machine Learning phase after analytical-phase exit criteria are met.


## AN8 — Validated Metrics and Curated Reporting Tables

`10_an8_validated_metrics_and_marts.ipynb` is a preparation-only staged execution guide. AN8 has not started; no SQL execution evidence is retained in this notebook. The first gate is AN0.01 read-only preflight, followed by AN8.01–AN8.03. AN8.02 must pass before downstream queries.

The activity source measures are consolidated into one high-cost AN8.20 extract. AN8.21–AN8.23 are retired as separate scans. The complete reviewed query results are exported once to `outputs/an8/extracts/` with a non-sensitive manifest. Python visualizations must consume these retained exports or the future curated PostgreSQL reporting tables; visualization cells must not execute SQL or rescan `staging.student_vle`.

Persistent reporting tables are planned but not yet created. Their DDL, load process, refresh policy, and access rules require a separate specification and explicit owner approval. Do not use Run All.


## AN8 — Validated Metrics and Curated Reporting Tables

`10_an8_validated_metrics_and_marts.ipynb` is a preparation-only staged workflow. It must not be run with Run All. The read-only runner enforces AN0.01 preflight, AN8.01 source readiness, AN8.02 cohort grain, AN8.03 denominator reconciliation, AN8.04 course/assessment context, and the AN8.10–AN8.12 descriptive-context sequence before permitting the single AN8.20 activity scan.

AN8.20 is the only high-cost source scan and is protected against accidental repeat attempts by a local ignored sentinel under `outputs/an8/`. Do not clear that sentinel or retry after failure without reviewing the diagnostic and obtaining a separate decision. Export is blocked until the complete required result set has passed the runner gates; the manifest records query-file SHA-256 values and non-sensitive execution metadata.

Subsequent reconciliation and visualization cells use retained CSV outputs only. They must not import or call the database runner, execute SQL, or reconnect to PostgreSQL. AN8 execution evidence, CSV outputs, and metrics remain pending until supplied from the owner's local run.


## AN8 — Validated Metrics and Curated Reporting Tables

`10_an8_validated_metrics_and_marts.ipynb` is the retained AN8 evidence and review notebook. It contains saved owner-executed SQL outputs for AN8.01–AN8.04, AN8.10–AN8.12, AN8.20, and AN8.30–AN8.36, plus the 17-result-set CSV review and visualizations.

- Sections 17–18 load and review retained CSV exports and do not rerun SQL.
- Sections 19.01–19.07 contain saved integrated diagnostics (execution counts 37–43).
- Section 20 is the evidence-to-decision register.
- Section 21 is the educational findings summary.

The saved notebook is evidence of prior local execution; updating its documentation metadata did not reconnect to PostgreSQL. Do not rerun the earlier SQL cells solely to refresh documentation. Part 3 semantic profiling and cleaning will use a dedicated notebook and isolated work database after the integration gate. No production KPI, mart, or Power BI dashboard is approved by the presence of these extracts.


## AN8 Part 3 — Semantic analysis and controlled transformations

`11_an8_part3_semantic_analysis.ipynb` is the dedicated Python review and transformation workbench for AN8 Part 3. It preserves Notebook 10 as the AN8 Part 2 execution record. The notebook loads timestamped, hash-verified SQL exports; it does not duplicate SQL or connect to PostgreSQL.

The isolated read-only SQL runner is `scripts/run_part3.py`. It accepts exactly one query ID per invocation, connects only to `oulad_an8_work`, enforces a read-only transaction, exports all result sets without a row cap, and writes a query manifest under the ignored `outputs/an8/part3/` directory. High-cost scans must be run individually and reviewed before the next query.

P3.00 is the import reconciliation gate and P3.07 is the key/join gate; both passed and their current read-only manifests are reused. P3.08, P3.09, P3.10, and P3.11 have owner-returned execution evidence. The AN8.30 R0/R1/R2 sensitivity results are reused; P3.01 is limited to source-row examples from conflicting groups and does not repeat those calculations.


## AN8 Part 3 notebook

`11_an8_part3_semantic_analysis.ipynb` is the primary auditable execution interface for AN8 Part 3. It includes guarded database/schema/table setup, guarded source import, P3.00 reconciliation, P3.07 key/join validation, manifest/hash verification, P3.04 cohort reconciliation, P3.09 complete-export validation and visual review, and guarded P3.10/P3.11 case-level review cells. P3.10 enforces the expected 148-row count and unique assessment-student grain; P3.11 enforces the exact 1,521-row P3.09 withdrawal-before-deadline cohort and the same grain. P3.10/P3.11 execution evidence is retained; the P3.12/P3.13 execution authorizations default to False. The setup and import cells verify existing state and skip completed work; partial or unexpected states stop without dropping or overwriting objects. SQL remains canonical under `sql/05_part3`; the notebook invokes the read-only runner from individual cells and retains execution outputs plus manifest-linked CSV exports. Do not use Run All across setup/import/query gates. Notebook 10 remains the preserved AN8 Part 2 evidence record. P3.08 aggregate evidence (19 PASS checks) is published under `reports/evidence/AN8_P3_08/`; P3.10/P3.11 aggregate evidence (19 PASS checks) is published under `reports/evidence/AN8_P3_10_11/`.


## Current Notebook 11 checkpoint — AN8 Part 3

Notebook 11 contains 83 cells, including the final integrated diagnostic closeout report. It remains the primary auditable record for the Part 3 source snapshot, SQL investigations, result interpretation, and evidence exports. The setup/import and SQL execution gates remain guarded; execution authorizations default to False. The final closeout cell summarizes P3.00–P3.13 sequentially and records the diagnostic-scope closure decision.

P3.08 aggregate evidence is published under `reports/evidence/AN8_P3_08/` with 19/19 reconciliation checks PASS. P3.10/P3.11 aggregate evidence is published under `reports/evidence/AN8_P3_10_11/`; the 148-row P3.10 and 1,521-row P3.11 cohorts retain their separate sentinel and temporal-conflict interpretations.

P3.12 was executed read-only against `oulad_an8_work` on 2026-12-06 at 18:25:52 UTC (28.693 seconds). Its five result sets contain 4, 4, 40, 37, and 6 rows, and all 14 validation checks PASS. The 552 conflict result rows and 969 non-conflict result rows resolve to 864 learner-presentations and 842 distinct students. The post-withdrawal activity output contains 17,723 source rows, 64,674 clicks, and 3,063 active days across 385 learner-presentations. These are recorded interactions, not proof of continued study or corrected withdrawal dates.

P3.13 was executed read-only against `oulad_an8_work` on 2026-12-06 at 18:54:34 UTC (12.572 seconds). Its six result sets contain 195, 48, 13, 9, 1, and 1 rows. The published validation file contains 30/30 PASS checks after reconciling the candidate opportunity denominator against P3.09. Both queries report 229,057 candidate opportunities; the cardinality diagnostic reports 229,057 joined rows, 229,057 distinct opportunity keys, and zero fan-out. The 171,047 historical reference is the P3.09 recorded-result-row total, not the opportunity denominator.

The P3.13 execution cell retains its owner-executed SQL output. The Python-only export cell was subsequently executed locally and its saved output is retained in the synchronized notebook (execution count 4). It reports six result sets, 30 validation checks (30 PASS, 0 REVIEW, 0 FAIL), 229,057 joined opportunity rows, 229,057 distinct opportunity keys, and zero fan-out. It reads retained result frames and the P3.09 aggregate CSV; it does not connect to PostgreSQL or execute SQL.

AN8 Part 3 is closed for its approved diagnostic scope. No source data was modified, no repeated student_vle rows were deduplicated, no transformation was applied, and no production KPI, analytical mart, Power BI model, or ML feature was approved. Controlled semantic cleaning and metric-contract approval remain separate downstream work.

The P3.13 interpretation cell explains the evolution from five analytical result sets to six total outputs. The first five remain the analytical interpretation and visualization targets; the sixth is a join-cardinality control and is not an educational KPI or separate chart target. The final closeout records the independently inspected aggregate evidence and keeps the AN9 cleaning workstream separate.


## AN9 — Controlled semantic cleaning and reconciliation

`12_an9_controlled_cleaning.ipynb` is the AN9 phase notebook for retained execution evidence, catalog review, reconciliation, and transformation decision records. The initial notebook validates the AN9.00 execution manifest and exported CSV hashes, loads each catalog result set at its native grain, and presents the database identity, relation, column, constraint, and index inventories for review. It does not open a database connection or execute SQL.

AN9.00 is executed separately through `scripts/run_an9.py` and its canonical SQL file under `sql/07_an9_cleaning/`. Run the runner only after reviewing the SQL and explicitly authorizing the command. Do not use notebook **Run All** as an execution mechanism. No C9 transformation SQL or persistent database object is authorized by the initial notebook. C9.04, C9.01–C9.03, C9.05–C9.07 remain gated by AN9.00 review and separate implementation approval.

`13_an9_educational_findings.ipynb` is a downstream planned notebook for validated educational subgroup findings. It must not be populated with unvalidated or pre-transformation metrics. See `docs/AN9_controlled_semantic_cleaning_plan.md` for the phase sequence, semantic constraints, and acceptance gates.


## AN9.00 — Notebook-native execution and evidence

`12_an9_controlled_cleaning.ipynb` is the execution, evidence-retention, review, and reconciliation workspace for the AN9.00 read-only catalog inventory. It reads the canonical six-statement SQL file from `sql/07_an9_cleaning/00_an9_continuity_inventory.sql`, verifies the target database and read-only transaction, and executes the statements directly from the notebook after an explicit authorization cell is enabled.

The notebook retains all six result sets as CSV files and writes an execution manifest containing the query hash, database/session identity, row counts, result-set columns, and file SHA-256 hashes under `outputs/an9/continuity_inventory/`. The directory is local evidence and is ignored by Git. Later notebook cells verify and reload the retained outputs; they do not reconnect to PostgreSQL or rerun the inventory. A matching valid manifest is reused rather than triggering an unnecessary repeat execution.

Run cells individually in sequence; do not use Run All. The notebook's execution transaction is read-only and does not authorize C9 transformations or persistent database changes. Each later C9 package remains subject to its own review and explicit approval.
