# Part 3 — Source Semantics and Controlled Cleaning

**Status:** P3.00/P3.07 passed the structural gates. P3.01–P3.06 retain reviewed diagnostic outputs; P3.02/P3.05 remain explicitly historical where current SQL-hash validation is not established. P3.08–P3.13 have reviewed read-only execution evidence and aggregate outputs. P3.12 has five result sets and 14/14 validation checks PASS. P3.13 has six result sets and 30/30 evidence-level validation checks PASS after reconciliation with P3.09. No controlled cleaning transformation or production KPI is approved. Notebook 11 is the primary auditable execution record.

## Execution contract

The scripts target the isolated oulad_an8_work database and the source_ref schema. They assume the seven source CSVs have been imported with their original column names and all source fields retained as TEXT. Empty strings and the literal question-mark token remain distinguishable. Numeric parsing uses guarded regular-expression checks so unexpected tokens are not silently cast or discarded.

The P3 diagnostic SQL is read-only. Do not run these files against oulad_analytics, RAW, QUALITY, or STAGING. No script in this package approves deletion, deduplication, imputation, or source correction.

## Query inventory

| Query | File | Purpose | Runtime |
|---|---|---|---|
| P3.00 | P3.00_source_inventory_and_profile.sql | Relation/column inventory and exact row counts | HIGH |
| P3.01 | P3.01_student_vle_repeated_event_semantics.sql | Bounded representative raw rows from conflicting five-key groups; reuse AN8.30 for R0/R1/R2 sensitivity | HIGH |
| P3.02 | P3.02_relative_day_semantics.sql | Negative/zero/positive offsets, boundaries, linked source rows | HIGH |
| P3.03 | P3.03_registration_missingness_and_exposure.sql | Missing registration records with linked learner/activity context | HIGH |
| P3.04 | P3.04_zero_activity_cohort_semantics.sql | Full registered cohort with one mutually exclusive temporal state and row-level activity counts | HIGH |
| P3.05 | P3.05_assessment_sentinel_and_score_semantics.sql | date_submitted=-1, banked/score states, candidate keys, missing due-date links | MEDIUM |
| P3.06 | P3.06_categorical_and_numeric_domain_audit.sql | Category tokens/domains and numeric ranges, including VLE day/click fields | HIGH |
| P3.07 | P3.07_cross_domain_grain_and_join_validation.sql | Candidate-key uniqueness, cohort reconciliation, and activity reference-match cardinality | HIGH |
| P3.08 | P3.08_educational_indicator_baseline.sql | Source-faithful educational indicator baseline by presentation/outcome | HIGH |
| P3.09 | P3.09_assessment_opportunity_and_temporal_semantics.sql | Assessment transfer states, negative submission dates, deadline timing, and candidate eligible denominators | MEDIUM |
| P3.10 | P3.10_negative_day_registration_order.sql | Case-level registration ordering for non-banked negative days; -1 retained as a non-comparable sentinel | LOW–MEDIUM |
| P3.11 | P3.11_submission_vs_withdrawal_timing.sql | Case-level submission-versus-withdrawal timing for the exact P3.09 cohort of 1,521 result rows | LOW–MEDIUM |
| P3.12 | P3.12_withdrawal_conflict_profile.sql | Reconcile 552 temporal conflicts at result, learner-presentation, and distinct-student grains; profile post-withdrawal VLE activity | HIGH |
| P3.13 | P3.13_assessment_score_state_scenarios.sql | Per-assessment eligible opportunities, score states, threshold-40 scenarios, and 18 non-banked -1 cases | MEDIUM |

## Required operating rules

1. Execute P3.00 once after import. Confirm all seven source relations, column names, and exact row counts.
2. Execute P3.07 next as the key/join gate. Review duplicate keys, cohort key-set differences, join row counts, and activity reference-match cardinalities before relying on cross-domain joins.
3. Run high-cost queries individually; do not run multiple full student_vle scans concurrently.
4. Review actual source rows before deciding the meaning of any negative or sentinel value.
5. Preserve every source value. These queries are SELECT-only and do not create derived tables.
6. Keep R0 as source-faithful. R1 and R2 are sensitivity scenarios only; neither is approved as source truth.
7. Do not convert relative days into calendar dates until an exact authoritative presentation start date is established.
8. Do not interpret absence of VLE records as absence of learning.
9. Record every later approved transformation in an audit register with rule ID, evidence, affected keys/rows, before/after impact, alternatives, and approval.
10. No persistent DDL, index, data update, or deletion is authorized by this package.

All query files contain the required Question, Expectation, Grain, Source, Safety, Runtime, and Read as headers.

## Isolated source workspace

- Original source: data/raw/ (immutable).
- Recovery copy: data/Backup/raw/ (immutable).
- Part 3 import input: data/working/raw/ (sole operational input).
- oulad_dataset.zip remains in all three locations; only the seven CSV files are imported.

The owner verified the eight-file SHA-256 comparison and backup-manifest checks on 2026-11-22. The importer dry-run was subsequently executed successfully on 2026-11-24 using the project virtual environment. All seven CSV files passed SHA-256 and column-set validation. The dry-run did not connect to PostgreSQL or change any database.

## Notebook-led setup and execution sequence

1. Synchronize `feat/an8-part3-diagnostic-interpretation` locally and open `notebooks/11_an8_part3_semantic_analysis.ipynb` in JupyterLab.
2. Run the notebook's guarded setup cell. It checks for `oulad_an8_work`; it creates the database only if absent. It creates the four schemas and seven source tables only if the complete expected setup is absent. A complete existing setup is verified and skipped; partial or unexpected state stops without dropping or overwriting anything.
3. Run the notebook's guarded import cell. It checks all seven table row counts. If every table is empty, it invokes the existing controlled importer from the notebook kernel. If all expected counts are already present, it skips import. Partial counts stop for inspection. The importer validates source hashes/headers and commits all seven CSVs in one transaction.
4. Run the P3.00 notebook cell. It invokes the read-only runner against `oulad_an8_work`, captures the execution output, and stores complete CSV result sets plus a manifest under `outputs/an8/part3/`.
5. Run the P3.00 validation cell. It checks the exact seven-table column inventory, all-TEXT types, exact row counts, and exact relation inventory. P3.07 is blocked unless this gate passes.
6. Run P3.07 from its notebook cell. Review all three result sets before proceeding.
7. Reuse the accepted P3.01/P3.03/P3.04/P3.06 evidence; do not rerun them for confirmation. P3.02/P3.05 are historical until their current SQL hashes are validated. Do not rerun P3.05 solely to obtain its fifth audit result: P3.09 now provides the fuller source-grain -1 case list, total count, negative-day breakdown, and assessment-level opportunity reconciliation. Run P3.09 for the assessment opportunity/temporal interpretation. Run P3.08 has been executed once and its 19-check aggregate reconciliation is published under `reports/evidence/AN8_P3_08/`; do not rerun it without a specific evidence discrepancy.
8. Do not use Run All across setup, import, or query gates. Execute cells individually in order and retain the saved notebook outputs as the auditable record. The canonical SQL remains in this directory; the notebook invokes the runner rather than duplicating SQL text.

No manual Python code needs to be pasted into PowerShell or a terminal. The notebook kernel calls the existing importer and query runner as controlled subprocesses, captures their outputs, and retains the CSV/manifest evidence.
The importer uses the existing local .env connection settings for host, port, user, and password, but hard-codes the target database name as oulad_an8_work; it deliberately ignores DB_NAME to prevent accidental connection to oulad_analytics. Empty CSV fields are retained as empty strings using the explicit COPY NULL marker \N; literal question-mark values are preserved. All imported columns are TEXT. The ZIP archive is not imported.

**Execution boundary:** the owner-returned Notebook 11 outputs and published aggregate evidence confirm execution of the in-scope P3 diagnostics. The documentation closeout did not rerun SQL or modify the database. Database creation, source import, and the original RAW/QUALITY/STAGING layers remain protected.


## Assessment-analysis extension — P3.09

P3.05's retained four-result export reports 1,927 `date_submitted = -1` records: 1,909 banked and 18 non-banked. This pattern is consistent with transferred results for the banked majority, but the 18 non-banked records remain unresolved. P3.09 is a new read-only investigation designed to determine assessment opportunity and timing states without treating every result row as a current submission.

P3.09 returns five result sets: (1) assessment catalogue/weighting by presentation and type; (2) per-assessment banked, score, submission-day and deadline-timing states; (3) all -1 records with registration, withdrawal, prior-attempt and outcome context; (4) every negative submission day by assessment type, banked status and score state; and (5) per-assessment candidate opportunity denominators reconciled to banked and non-banked results and enrollment states. Assessments with unknown due dates are excluded from deadline-based denominators and must be reported separately. Withdrawals on the deadline, Withdrawn outcomes with unknown unregistration dates, and unknown registration dates remain explicit review categories. Current-result coverage counts only non-banked records with non-negative submission days.

P3.09 was executed locally as a read-only diagnostic on 2026-11-27T19:19:11Z (10.577 seconds; five result sets containing 3,121 rows in total). Its eight aggregated/assessment-level evidence CSVs and README are published under `reports/evidence/AN8_P3_09/`; complete case-level exports and the execution manifest remain in ignored local outputs. The Result Set 2 Python grain check was corrected to include `deadline_timing_state`; the corrected cell still requires local execution against the retained exports. The candidate denominator remains provisional and is not an approved production KPI.\n\nP3.10 was executed read-only and returned 148 non-banked negative-day rows: 130 values below -1 were compared with registration timing, while 18 values equal to -1 were classified as SENTINEL_MINUS_ONE_NOT_COMPARABLE (11 CMA and 7 TMA). No sentinel conversion is approved.

P3.11 was executed read-only and returned the exact 1,521-row P3.09 cohort: 969 submissions on/before recorded withdrawal and 552 after it. The latter are temporal conflicts, not proof of an erroneous date. Aggregate evidence is published under reports/evidence/AN8_P3_10_11/. The P3.10/P3.11 aggregate-export validation cell has been clarified; rerunning that cell only regenerates aggregate CSVs and does not execute SQL.

P3.12 was executed read-only on 2026-12-06 at 18:25:52 UTC (28.693 seconds). Its five result sets contain 4, 4, 40, 37, and 6 rows; all 14 validation checks PASS. The exact P3.11 cohort remains 1,521 result rows, 552 conflicts, and 969 non-conflicts. At learner-presentation grain, the cohort contains 864 presentations and 842 distinct students. The post-withdrawal activity summary records 17,723 source rows, 64,674 clicks, and 3,063 active days across 385 learner-presentations. These counts retain source multiplicity and do not establish continued study or date correctness.

P3.13 was executed read-only on 2026-12-06 at 18:54:34 UTC (12.572 seconds). Its six result sets contain 195, 48, 13, 9, 1, and 1 rows. The corrected aggregate evidence contains 30/30 PASS checks. The P3.13 SQL header's Grain summary still lists the original five result sets, while the executed file includes the appended sixth cardinality diagnostic. The SQL file was not edited after execution so the retained execution hash remains intact. Correct this header in a versioned SQL revision and obtain matching execution evidence before the next P3.13 run. The 195 known-due assessments reconcile to 229,057 candidate opportunities in both P3.09 and P3.13. Registration and student_info each contain 32,593 source rows and 32,593 distinct presentation keys; joined opportunity rows and distinct opportunity keys are both 229,057, with zero observed fan-out.

The previous P3.13 REVIEW compared 229,057 candidate opportunities with 171,047 recorded result rows. These are different measures. P3.09 confirms that 171,047 is the sum of all_recorded_result_rows, while its candidate_opportunity_denominator sums to 229,057. The 58,010 legacy difference is not a join-fan-out measure or a count of missing submissions.

The six-result P3.13 output also reconciles 173,912 source result rows, 1,909 banked transfers, 172,003 non-banked rows, 173 missing scores, 329 observed zero scores, 173,410 valid non-zero scores, and 1,927 minus-one records (1,909 banked and 18 non-banked). The threshold-40 results remain analytical scenarios, not approved grading policy or production KPIs. All P3.12/P3.13 outputs are aggregate-only; learner identifiers are not published.
