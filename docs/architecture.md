# Project Architecture

**Project Owner & Lead Analyst:** Abdeljalil El Khyati  
**Updated:** 2026-12-08

## 1. Business-to-technical flow

Official OULAD source → Python source acquisition and profiling → PostgreSQL `raw` → SQL data-quality checks and `quality.test_results` registry → PostgreSQL `staging` → read-only SQL extraction → retained, validated CSV/manifest outputs → controlled Python/Psycopg deployment into approved reporting objects → Python analysis and Power BI. The deployment path is separate from read-only extraction; pgAdmin is optional and is not a runtime dependency. Statistical analysis and machine learning are reserved for questions that justify them.

## 2. Why SQL is the backbone

The project demonstrates real relational-data work: joins, aggregation, CTEs, subqueries, `CASE` expressions, window functions, date logic, quality checks, and analytical views.

Python is not used to hide SQL work. It is used where it adds value: ingestion, profiling, statistical analysis, advanced transformations, and later machine learning when justified.

Power BI is the communication layer, not the raw-data storage layer.

## 3. Responsibilities by layer

### Source acquisition and profiling

Python handles reproducible source acquisition, archive extraction, path resolution, source-header checks, and pre-ingestion profiling. The ingestion workflow resolves paths from the project location and avoids needless downloads or extraction when source files already exist.

### RAW

The seven source tables are loaded into PostgreSQL `raw`. Source values and documented `?` markers are preserved. Data types were selected from observed source values, but RAW does not perform business cleaning, aggregation, deduplication, or analytical rewriting. Six tables have validated primary keys; `raw.student_vle` intentionally has no primary key because the tested five-column candidate key is not unique.

### Data quality

SQL checks cover table volumes, candidate keys, parent/reference consistency, completeness, numeric bounds, categorical domains, temporal diagnostics, and duplicate patterns. Results are recorded in `quality.test_results`. A `REVIEW` status is retained when an observation needs interpretation; it does not automatically mean rows are invalid.

### STAGING

Seven typed tables have been created from RAW. Documented `?` values were converted to SQL `NULL` in the selected fields only. Checks C2 and S1–S4 confirmed the conversions examined, row-count reconciliation, missing-value reconciliation, numeric score bounds, VLE week ranges, and preservation of the `student_vle` repeated-key pattern. STAGING was created with `CREATE TABLE AS SELECT`; constraints and indexes should not be assumed to have been copied from RAW.

### ANALYTICS and DATA MART

AN8 Part 2 retains its validated descriptive extracts and Notebook 10 evidence. AN8 Part 3 completed its approved read-only semantic diagnostics in Notebook 11. P3.12 returned five result sets with 14/14 validation checks PASS; P3.13 returned six result sets with 30/30 checks PASS. The P3.13 candidate-opportunity total reconciles to 229,057 across P3.09/P3.13, and the sixth result set reports zero join fan-out. No cleaning transformation or production KPI was approved by diagnostic closure.

Curated reporting objects do not yet exist. Their grain, relationship paths, columns, data types, constraints, lineage, refresh policy, and access rules will be determined from reconciled AN8 outputs and approved before deployment. The future write path will be a separate, least-privilege Python/Psycopg component with an explicit object allowlist, validated input manifest, transactional load, rollback on failure, and post-load reconciliation. The shared read-only database helper will remain strictly read-only. No persistent DDL or data load is authorized by the current preparation work.

### Power BI

Power BI will consume validated curated reporting outputs. Retained CSV extracts are controlled intermediate evidence and fallback analytical inputs, not the intended long-term dashboard source. Dashboard work should begin after metric definitions and reporting objects are reconciled and approved.

### Python advanced analytics

Statistical tests, segmentation, predictive modelling, and machine learning are optional. They will be introduced only when they answer a defined analytical question and can be validated against an appropriate baseline.

## 4. Reproducibility requirements

Each substantive transformation or metric should have: (1) a stated purpose, (2) a version-controlled implementation, (3) a validation check, (4) an evidence-based interpretation, and (5) a recorded decision in `docs/analysis_log.md`.

## 5. Current implementation and analytical state

Source acquisition and profiling, RAW table creation and loading, quality checks and registry setup, and STAGING table creation are complete within the documented engineering scope. The four recorded engineering `REVIEW` items remain visible in `docs/data_engineering_phase_closure.md`; analytical consistency checks do not automatically close their source-semantics questions.

WO-1 and WO-2 investigative work is complete within its recorded scope. AN5 — Engagement Sensitivity, AN6 — Recorded VLE Activity Patterns, and AN7 — Outcome Associations are closed within their approved analytical boundaries. Their observational findings and limitations remain documented in their notebooks, plans, reports, and the analysis log.

AN8 Part 2 retains its saved evidence in Notebook 10. AN8 Part 3 is closed for its approved diagnostic scope. P3.12 returned five result sets and 14/14 validation checks PASS. P3.13 returned six result sets (195, 48, 13, 9, 1, and 1 rows) and 30/30 validation checks PASS. The candidate-opportunity total of 229,057 reconciles between P3.09 and P3.13. The separate 171,047 total represents recorded result rows; their 58,010 arithmetic difference is not a missing-result count or join fan-out. The P3.13 cardinality diagnostic reports 229,057 joined rows, 229,057 distinct opportunity keys, and zero fan-out. Its first five result sets are analytical outputs; the sixth is a structural join-cardinality control.

AN9 — Controlled Semantic Cleaning and Educational Analysis is the current workstream on the existing `oulad_an8_work` database. AN9.00 was executed read-only on 2026-12-18 and reviewed from six retained result sets. The inventory confirms seven `source_ref` tables with 43 nullable TEXT columns; `working`, `audit`, and `derived` exist but contain no relation objects; the catalog reports zero constraints and zero indexes. The `student_vle` catalog row estimate is not exact. No separate cleaning database is to be created. Evidence-based transformations remain subject to versioned rules, PostgreSQL audit records, rollback-only dry-runs, and explicit write approval. The original `oulad_analytics` database and its RAW, QUALITY, and STAGING layers remain protected.

The investigative SQL layer is not the production analytical model. The `analytics` views and `mart` tables have not yet been implemented; validated KPI definitions and curated reporting outputs are not yet approved. Power BI follows the approval and reconciliation of reporting outputs. Its roadmap stage identifier will be confirmed separately rather than inferred from the previous AN9 label. The final analytical report follows reporting validation. The separate Data Science / Machine Learning phase remains deferred until the analytical phase is complete and its exit criteria are met.


## 6. AN9 workspace and controlled-cleaning design

The existing PostgreSQL database `oulad_an8_work` is the sole AN9 cleaning and transformation workspace. Do not create, recreate, copy, rename, or migrate another database for this phase.

The actual database structure was inspected in AN9.00. The `working`, `audit`, and `derived` schemas exist but are empty; the seven source-reference tables have no recorded constraints or indexes. Exact row counts were not queried by AN9.00, and catalog estimates must not be treated as exact. `source_ref` is a recoverable source-reference copy, not an immutable boundary. It may be modified or cleaned when an evidence-backed rule justifies the operation and recovery from the protected `oulad_analytics` database or verified backups is available. Preserve lineage where it remains analytically useful, but do not preserve rows solely to avoid deletion.

The PostgreSQL audit design belongs inside `oulad_an8_work`. `audit.cleaning_rule_register` and `audit.cleaning_step_log` are proposed table names, not local folders. Inspect the existing `audit` schema before reusing or creating any audit structures. Each modifying rule must record its rationale, evidence, SQL hash, affected rows/keys, before/after counts, metric impact, transaction result, recovery path, and validation outcome. There is no arbitrary deletion ceiling; auditability is a record of what happened, not a constraint against justified cleaning.

AN9 should compare three analytical perspectives: (A) a source-faithful baseline, (B) a validated working representation using approved versioned transformations, and (C) the educational impact of those transformations. Comparisons should hold cohort, grain, denominator, presentation scope, time window, and metric definition constant. If any of these changes, disclose the difference rather than attributing it to cleaning.

AN9 repository work is maintained on its dedicated feature branch. The AN8 diagnostic closeout did not itself authorize database writes; any AN9 transformation execution remains separately gated by reviewed rules and explicit execution approval.
## 7. Execution and change-control boundary

AN8 Part 3 diagnostic execution is complete. No additional P3.12/P3.13 execution is required for documentation closeout. The executed P3.13 SQL and its fingerprint remain unchanged.

The next work order is static review of C9.04 v1.0.0 and runner compatibility, followed by a rollback-only dry-run after local synchronization. Write mode remains separately gated. Do not repeat completed AN5–AN8 investigations. No database write is authorized merely by repository preparation; each transformation must have an evidence-backed rule, a reviewed SQL package, a transaction-level dry-run, an audit record, and explicit execution approval.

The original `oulad_analytics` database and its RAW, QUALITY, and STAGING layers remain protected. No Power BI implementation begins until validated metric contracts and curated reporting outputs are available.

C9.04 v1.0.0 is now prepared as a repository SQL artifact. It bootstraps the audit register and step log in the same transaction, creates the approximate presentation-anchor reference, and validates source coverage. The SQL is prepared only; no PostgreSQL syntax check, dry-run, write execution, or persistent database change has occurred. Its primary keys create unique indexes on the new control/reference tables, and any write execution remains separately approval-gated.
