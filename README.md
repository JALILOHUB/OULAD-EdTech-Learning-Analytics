# OULAD — EdTech Learning Analytics

**Project Owner & Lead Analyst:** Abdeljalil El Khyati

## Project purpose

This project uses the Open University Learning Analytics Dataset (OULAD) to build a reproducible, client-style learning analytics workflow. The main business question is:

> **How can an online learning platform identify engagement patterns, academic risk, and factors associated with student success?**

PostgreSQL is the relational and analytical backbone. Python supports source acquisition, profiling, and additional analysis when it adds value. Power BI is reserved for communicating validated analytical outputs.

## Architecture

Official OULAD source → Python source acquisition and profiling → PostgreSQL `raw` → SQL data-quality checks and `quality.test_results` → PostgreSQL `staging` → future `analytics` views / `mart` tables → Power BI. Python statistical analysis and machine learning will be used only when justified by a defined question.

## Analytical principles

- SQL is the backbone for relational data work and analytical transformations; Python is used where it adds value (ingestion, profiling, statistics, advanced analysis); Power BI is the communication and reporting layer, not the data-processing environment.
- Preserve source evidence in RAW; do not apply business cleaning, deduplication, or aggregation there.
- Convert documented source missing tokens only in typed STAGING fields, keeping RAW unchanged.
- Define each analytical table's grain before designing joins or measures.
- Do not delete or aggregate repeated `student_vle` rows solely because a candidate key is non-unique.
- Distinguish observation, association, prediction, and causation. Do not claim causal effects from association alone.
- Document the purpose, implementation, validation, interpretation, and decision for substantive transformations.

## Repository map

- `docs/` — architecture, data dictionary, analysis log, and engineering phase closure.
- `sql/00_database/` — database and schema setup scripts.
- `sql/01_raw/` — RAW table definitions and source loading.
- `sql/02_quality/` — data-quality checks, repeated-record characterization, and results registry.
- `sql/03_staging/` — typed STAGING creation and integrity validation.
- `sql/04_analytics/` — executed and reviewed WO-1, WO-2, AN5, AN6, and AN7 investigations; AN8.01–AN8.04, AN8.10–AN8.12, AN8.20, and AN8.30–AN8.36 have been executed locally; 17 CSV result sets and integrated diagnostics are retained in Notebook 10. Part 3 diagnostic validation P3.00–P3.13 is closed within its documented scope; controlled semantic cleaning remains separate and has not started.
- `sql/05_marts/` and `sql/06_kpis/` — reserved for validated reporting marts and approved KPI definitions; neither layer is implemented yet.
- `src/` — shared Python database execution support and project utilities; source acquisition, profiling, and quality workflows are also documented in notebooks.
- `scripts/` — command-line orchestration utilities, including the guarded Part 3 source importer and the separate transaction-controlled AN9 cleaning-rule runner for later approved transformations.
- `notebooks/` — documented workflow and exploratory work, including Notebook 10 (AN8 Part 2 evidence) and Notebook 11 (AN8 Part 3 diagnostics P3.00–P3.13).
- `powerbi/` — reporting documentation and deliverables.
- `reports/` — final analytical report, to be completed after findings are validated.
- `config/` — non-secret configuration templates.

## Data and security policy

The local PostgreSQL database is the working data store. Raw OULAD CSV files, passwords, `.env` files, private connection settings, and secrets must not be committed. `.env.example` must contain placeholders only.

## Source

Open University Learning Analytics Dataset (OULAD): https://research.stem.open.ac.uk/ouanalyse/dataset/

The UCI Machine Learning Repository Dataset 349 was used for reproducible acquisition of the dataset archive. Data licensing and attribution requirements remain applicable; the repository's code licence does not replace them.

## Current status

**Last updated:** 18 December 2026

The PostgreSQL RAW, QUALITY, and STAGING engineering foundation is complete within its documented scope. WO-1 and WO-2 are complete within their approved investigative scopes. AN5 — Engagement Sensitivity, AN6 — Recorded VLE Activity Patterns, and AN7 — Outcome Associations are closed within their documented scopes. AN8 Part 3 diagnostic validation P3.00–P3.13 is closed within its documented scope. AN9 — controlled semantic cleaning and educational analysis — is active on the dedicated feature branch. AN9.00 was executed read-only on 18 December 2026 and its published evidence has been reviewed; C9.04 design is next.

- Seven RAW and seven typed STAGING tables remain preserved. The historical 29-test quality registry records 25 PASS, 4 REVIEW, and 0 FAIL; its historical executed_at values remain NULL.
- The repeated `student_vle` candidate key remains non-unique. No source rows were deleted, deduplicated, or aggregated.
- AN5 evaluated R0/R1/R2 metric sensitivity and retained eight result sets and eight visual summaries. Its 89.68% coverage is overall any-window activity coverage.
- AN6 retained six complete result sets. In-course recorded-activity coverage is 28,500 / 32,593 registered student-presentations (87.44%). Its 10,655,280 activity rows reconcile across temporal summaries; 9,966,292 are in-course and 688,988 are pre-course.
- AN7 is analytically closed within its observational scope. Its associations do not establish causation or predictive performance; the final report is retained at `reports/AN7_final_report.md`.
- **P3.08 executed and reconciled:** 19 validation checks PASS. The baseline covers 32,593 registered student-presentations, 10,655,280 VLE rows, 39,605,099 clicks, 688,988 pre-course rows, 9,966,292 in-course rows, and 173,912 assessment results. The result states include 173 missing scores, 329 observed zeros, 173,410 non-zero scores, and 1,927 `date_submitted=-1` records. Aggregate evidence is published under `reports/evidence/AN8_P3_08/`.
- **P3.10 executed:** 148 non-banked negative-day result rows comprise 130 comparable values below -1 and 18 non-comparable -1 sentinels. No sentinel is converted to zero or compared as a real day.
- **P3.11 executed:** among 1,521 eligible result rows, 969 (63.71%) were recorded on/before withdrawal and 552 (36.29%) after withdrawal. The 552 are temporal conflicts, not proof that either date is wrong. CMA contributes 252/1,176, TMA 299/344, and Exam one record only. Four 2014J presentations account for 355/552 conflicts. Aggregate evidence is published under `reports/evidence/AN8_P3_10_11/`.
- **P3.12 executed and reconciled:** five read-only result sets and 14/14 validation checks PASS. The exact 1,521 P3.11 result rows partition into 552 temporal conflicts and 969 non-conflicts across 864 learner-presentations and 842 distinct students. Post-withdrawal activity remains descriptive and retains source multiplicity.
- **P3.12/P3.13 closed:** P3.12 passed 14/14 validation checks; P3.13 passed 30/30 after cross-query reconciliation. P3.13's six result sets report 229,057 candidate opportunities, matching P3.09, and zero observed join fan-out. The 171,047 figure is the P3.09 recorded-result-row total, not the opportunity denominator. The 229,057 candidate count is not an approved production KPI.
- The 40-point threshold remains a sensitivity scenario. The candidate opportunity count is not an approved production KPI until its eligibility semantics and reporting contract are formally defined.
- AN8 Part 3 was diagnostic only; it did not apply cleaning transformations. AN9 is the next controlled semantic-cleaning workstream and uses the existing `oulad_an8_work` database only. Its `source_ref` schema is a recoverable reference copy, not an immutable boundary. Evidence-based updates, filtering, aggregation, normalization, and deletion may be applied under versioned rules and PostgreSQL audit records; there is no arbitrary deletion ceiling. The original `oulad_analytics` database and its RAW, QUALITY, and STAGING layers remain protected. AN9.00 inventory execution and review are complete; C9.04 v1.0.0 SQL is prepared and awaits static review and rollback-only dry-run. Metric contracts and curated reporting outputs, Power BI, and the final report remain downstream.

- **AN9.00 executed and reviewed:** the current `oulad_an8_work` inventory confirms seven `source_ref` tables and 43 nullable TEXT columns. The `working`, `audit`, and `derived` schemas exist but are empty; the inventory found zero constraints and zero indexes. PostgreSQL catalog row estimates are not exact counts. Evidence: `reports/evidence/AN9_00/20261218T222043328910Z/`.
- No C9 transformation or persistent database change has been executed. C9.04 v1.0.0 SQL is prepared; its audit bootstrap and temporal-anchor changes remain subject to static review, rollback-only dry-run, and separate write approval.

- **C9.04 v1.0.0 SQL prepared:** `sql/07_an9_cleaning/01_c9_04_presentation_time_anchor.sql` defines the transactional audit bootstrap and four approximate presentation anchors, validates the 22 source module-presentations, and records the rule/step. It has not been executed; its primary keys create unique indexes only on the new audit/anchor tables, subject to explicit write approval.
