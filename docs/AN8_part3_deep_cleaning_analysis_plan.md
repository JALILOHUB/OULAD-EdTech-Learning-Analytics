# Part 3 — Deep Data Cleaning and Analytical Validation Plan

**Status:** AN8 Part 3 diagnostic scope P3.00–P3.13 is closed following owner-executed read-only diagnostics, aggregate reconciliation, interpretation, and publication review. P3.12 has 14/14 PASS checks; P3.13 has 30/30 PASS checks. The six P3.13 result sets and validation CSV were independently inspected in the synchronized repository, and the Python-only export output is retained in Notebook 11. No controlled cleaning transformation or production KPI has been applied or approved.
**Dependency:** AN8 Part 2 evidence is retained in Notebook 10 and its CSV exports; Part 3 uses a separate Notebook 11 for Python analysis.  
**Source preservation:** Original OULAD files and PostgreSQL RAW, QUALITY, and STAGING remain immutable.
**AN9 boundary (current status):** AN8 Part 3 diagnostic scope P3.00–P3.13 is closed. AN9 controlled semantic cleaning and educational analysis is prepared on `feat/an9-controlled-semantic-cleaning`, using the existing `oulad_an8_work` database. AN9.00 remains pending local read-only execution and review; no transformation SQL has been executed and no persistent database change is included in this AN8 closeout. This status update does not authorize AN9 execution or persistent database changes.



## Diagnostic closure and evidence-publication checkpoint — 8 December 2026

This checkpoint supersedes the preparation-only status statements in the historical 5 December checkpoint below.

- **P3.12:** executed read-only on 2026-12-06 at 18:25:52 UTC (28.693 seconds). Five result sets returned 4, 4, 40, 37, and 6 rows. All 14 validation checks PASS. The 1,521 P3.11 result rows partition into 552 temporal conflicts and 969 non-conflicts across 864 learner-presentations and 842 distinct students. Post-withdrawal activity totals 17,723 source rows, 64,674 clicks, and 3,063 active days across 385 learner-presentations.
- **P3.13:** executed read-only on 2026-12-06 at 18:54:34 UTC (12.572 seconds). Six result sets returned 195, 48, 13, 9, 1, and 1 rows. The corrected evidence validation has 30/30 PASS checks. Candidate opportunities total 229,057 and reconcile to P3.09; the join-cardinality diagnostic reports zero fan-out.
- **Denominator correction:** 171,047 is the P3.09 sum of all_recorded_result_rows, not the candidate opportunity denominator. P3.09 and P3.13 independently report 229,057 candidate opportunities. The 58,010 arithmetic difference is not a missing-result count or join-fan-out measure.
- **Notebook 11:** 83 cells. The P3.13 execution cell retains its owner-executed SQL output; the Python-only export cell has a saved successful output. The export reports six result sets, 30 PASS checks, 229,057 joined rows, 229,057 distinct opportunity keys, and zero fan-out. It performs no database connection or SQL execution.
- **Evidence review:** all six published P3.13 result-set CSVs, the 30-row validation CSV, the P3.13 README, and the P3.09 assessment-opportunity reconciliation were inspected in the synchronized repository. All six result-set headers are aggregate-only and contain no learner identifier columns.
- **Decision:** AN8 Part 3 is closed for the approved diagnostic scope. AN9 is the next, separately scoped controlled semantic-cleaning and educational-analysis phase on the existing `oulad_an8_work` database. Its repository package and feature branch are prepared; AN9.00 has not yet been executed or reviewed, and no transformation or persistent database change is approved. This plan update does not authorize AN9 execution or persistent database changes.

## Historical execution checkpoint — 5 December 2026

This checkpoint supersedes older preparation-only status statements below where they conflict with the current repository evidence.

- **P3.08:** executed against `oulad_an8_work`; the aggregate is at module-presentation × retrospective `final_result` grain. All 19 validation checks PASS. Reconciled totals: 32,593 registered student-presentations; 10,655,280 VLE rows; 39,605,099 clicks; 688,988 pre-course rows; 9,966,292 in-course rows; zero after-course/unclassified rows; 173,912 assessment results; 173 missing scores; 329 observed zero scores; 173,410 non-zero scores; and 1,927 `date_submitted=-1` rows. Evidence: `reports/evidence/AN8_P3_08/`.
- **P3.10:** executed; 148 non-banked negative-day result rows reconcile to 130 comparable days below -1 and 18 non-comparable -1 sentinels (11 CMA, 7 TMA). No sentinel conversion is approved.
- **P3.11:** executed; the exact 1,521-row P3.09 cohort reconciles to 969 submissions on/before recorded withdrawal and 552 after it. The 552 conflicts comprise CMA 252/1,176, TMA 299/344, and one Exam record. Gap bands are 107 (1–7 days), 278 (8–30), 80 (31–90), and 87 (>90). Four 2014J presentations account for 355/552 conflicts. These are temporal conflicts, not proof of an incorrect date or a causal explanation. Evidence: `reports/evidence/AN8_P3_10_11/`.
- **P3.12 prepared:** reproduces the 1,521 P3.11 result cohort, assigns conflict-only/non-conflict-only/mixed states at learner-presentation grain, profiles retrospective outcomes, and aggregates post-withdrawal VLE rows/clicks after grouping activity at learner-presentation grain. High runtime; run alone. Not executed.
- **P3.13 prepared:** calculates opportunity and score-state counts per known-due assessment, includes threshold-40 score scenarios with explicit denominators, separates banked transfers, missing scores, observed zero, and valid numeric scores, and profiles all 18 non-banked -1 cases. It also reconciles source-wide 173,912 assessment rows and score/banked partitions. Medium runtime; not executed.
- **Notebook 11:** 81 cells; P3.12/P3.13 authorizations default to False. The runner accepts query IDs through P3.13. P3.12 and P3.13 are static/prepared only; no PostgreSQL syntax/runtime result is claimed.
- **Decision:** Part 3 is not closed. Do not create or switch to the controlled-cleaning branch until P3.12/P3.13 execute, all result sets and validation checks are reviewed, interpretations are documented, and the Part 3 documentation/PR is closed through its approved integration process.

## 1. Purpose

Part 3 converts the AN8 findings into defensible, purpose-specific derived datasets. It is not a blanket attempt to make every source table conform to one universal cleaned version.

The business risk is concrete: repeated activity records can change click totals by 3.19%–13.14% under plausible but unverified assumptions; pre-course activity can inflate course-engagement totals; missing registration dates make exposure unknown; zero recorded activity can be hidden by positive-only denominators; and assessment/profile states can be misclassified if NULL, zero, no submission, and small groups are collapsed.

The target is a reproducible set of purpose-specific derived datasets with transparent transformation lineage and sensitivity results, suitable for validated reporting contracts and the subsequent Power BI stage.

## 1.1 Analytical lineage and completed-stage reference

The current work builds on the following completed analytical stages; their saved evidence remains the reference baseline and must not be rerun merely to refresh this plan.

| Stage | Scope and retained evidence | Status |
|---|---|---|
| RAW / QUALITY / STAGING | Seven source relations; typed STAGING; historical S1–S4 checks; 29 quality tests (25 PASS, 4 REVIEW, 0 FAIL). | Complete within documented scope |
| WO-1 / AN0–AN2 | Database readiness, student-presentation grain, composite-key reconciliation, join fan-out analysis, profiles, and IMD missingness. | Complete |
| WO-2 / AN3–AN4 | Withdrawal/registration timing, outcome conflicts, assessment structure, missing due dates, score states, banked records, and assessment participation. | Complete |
| AN5 | R0/R1/R2 repeated-activity sensitivity; 10,655,280 source rows and 39,605,099 recorded clicks retained as R0. | Closed; no deduplication rule approved |
| AN6 | Course-window engagement; 9,966,292 in-course activity rows and 87.44% student-presentation coverage under the established 0..L convention. | Closed within documented scope |
| AN7 | Outcome associations across 22 presentations; binary and ordinal analyses with sensitivity outputs. | Analytically closed; observational, not causal or predictive |
| AN8 Part 1 | Validated cohort and source reconciliation: 32,593 student-presentations, 10,655,280 VLE rows, 39,605,099 clicks, and in-/pre-course activity partitions. | Complete |
| AN8 Part 2 | 15 query records, 17 CSV result sets, 37,584 exported rows, six passing gates, zero export errors; Notebook 10 Sections 19–21 retain the integrated review. | Complete and merged into main |
| AN8 Part 3 | Source-semantic diagnostics, controlled transformations, row/key impact, and metric/reporting contracts. | Diagnostic scope closed; controlled cleaning and metric contracts remain pending |

The validated analytical grain for student context is the student-presentation key: `(code_module, code_presentation, id_student)`. Assessment analysis uses the student-assessment opportunity grain. A student may appear in multiple presentations; counts must not be described as unique people unless deduplicated at that separate grain.

Key unresolved evidence carried into Part 3:
- The 3,365 student-presentations with no recorded VLE row and the 4,093 with no in-course VLE row differ by 728. P3.04 reconciled this difference as 728 pre-course-only presentations; keep this state separate from no-row and in-course activity.
- The 45 missing registration dates remain unknown; no day-zero imputation is permitted.
- The 173 NULL scores, 329 observed zero scores, and 150,013 assessment opportunities without a submission record remain separate states.
- The 18 non-banked `date_submitted = -1` records remain unresolved; 1,909 additional -1 rows are banked transfers and must not be treated as current submissions.
- R0 remains the source-faithful activity baseline. R1 and R2 are sensitivity scenarios, not approved source corrections.

**Downstream sequence:** AN8 Part 3 diagnostic scope is closed. AN9 is controlled semantic cleaning and analysis on the existing `oulad_an8_work` database. Metric contracts and curated reporting outputs follow the approved AN9 transformations. Power BI follows validated reporting outputs; its stage identifier will be confirmed separately. The final evidence-based analytical report follows reporting validation. Prediction and machine learning belong to a separate Data Science phase after analytical-phase exit criteria are met.


## 2. Entry gate

The evidence and workspace checks already completed are retained as historical/current inputs; do not repeat them without a concrete discrepancy.

1. Notebook 10 Sections 19–21 and the 17 CSV exports are the completed AN8 Part 2 evidence. Preserve Notebook 10; do not rerun its SQL or CSV-review sections to restart Part 3.
2. The owner verified all eight source/backup/working file hashes and backup-manifest comparisons on 2026-11-22. The seven working CSVs then passed the importer SHA-256 and column-set dry-run on 2026-11-24. Do not repeat either check unless source files, manifest, or importer change.
3. The owner verified 67.51 GB free on G:, PostgreSQL 18.6, the active role postgres with CREATEDB=true, existing database oulad_analytics (1269 MB), and absence of oulad_an8_work on 2026-11-24.
4. The owner created `oulad_an8_work`, verified the four approved schemas and seven empty `source_ref` tables, and imported all seven source CSVs in one transaction on 2026-11-26. The importer reported the exact expected row counts and committed successfully. Do not repeat setup or import when the notebook's state checks confirm the expected objects and counts. Do not alter `oulad_analytics`, RAW, QUALITY, or STAGING.
5. Notebook 11 is the primary auditable interface for setup, import verification, P3 execution, and Python review. Its guarded setup cell creates the database/schema/tables only when absent, skips complete existing state, and stops on partial/unexpected state. Its import cell runs the existing controlled importer only when all seven source tables are empty; it skips a complete expected import and stops on partial counts.
6. P3.00 was executed read-only on 2026-11-26 and passed: seven relations, 43 TEXT columns, and exact row counts.
7. P3.07 was executed read-only on 2026-11-26 and passed within its tested join paths: six candidate keys were unique, the registered cohort retained 32,593 rows, and all 10,655,280 student_vle rows matched one reference per tested domain.
8. Execute remaining P3 diagnostics from Notebook 11 in evidence-led order, one high-cost scan at a time. The notebook invokes the guarded runner, retains outputs and manifests, and reviews exports. Do not overwrite Notebook 10 or duplicate canonical SQL inside Notebook 11.
9. Freeze transformation rules only after source documentation, linked records, row/key impact, metric sensitivity, and alternative explanations have been reviewed.

No source CSV upload, recopy, or additional full snapshot is required. The 2026-11-26 database creation, source import, P3.00, and P3.07 are completed and evidenced. P3.01–P3.06 have retained read-only outputs; the current-SQL manifest status of P3.02/P3.05 remains a specific review gate.

## 3. Transformation register

Every operation receives a stable rule ID and records:
- source relation/file and source grain;
- target dataset and target grain;
- exact rule, SQL, and version;
- rows, keys, and categories affected;
- reason and evidence;
- before/after row counts and key counts;
- denominator and metric changes;
- alternative scenario and sensitivity result;
- approval status and rollback/rebuild procedure.

Allowed transformation classes are: classification, normalization, derived feature, scoped exclusion, aggregation, and sensitivity scenario. A rule must not be described as a correction unless source evidence supports that claim.

## 4. Work packages

### P3.01 — Repeated activity source-row semantics

**Problem:** Historical AN8.30 already quantified 1,614,505 repeated five-key groups and the R0/R1/R2 impact: R1 reduced rows by 7.39% and clicks by 3.19%; R2 reduced rows by 20.61% and clicks by 13.14%.

**Questions:** What original source values occur inside representative repeated five-key groups with conflicting click values? Do selected groups contain NULL, blank, or unexpected click tokens?

**Design:** Reuse the saved AN8.30 scenario totals and sensitivity outputs; do not recompute R0/R1/R2. P3.01 adds only a bounded sample of original rows from the largest conflicting groups, with group-level value counts and numeric ranges.

**Acceptance:** Selected source-row samples preserve original values; historical R0/R1/R2 evidence is referenced rather than rerun; no scenario is selected without source-semantic evidence.

### P3.02 — Temporal semantics and pre-course activity

**Problem:** 688,988 activity rows (6.47%) and 2,147,947 clicks (5.42%) are pre-course; course-window measures must not mix them.

**Questions:**
- Are negative relative dates valid pre-course access, source timing conventions, or anomalies?
- Do they concentrate in particular module-presentations/resources/students?
- Does resource breadth or active-day presence change under course-relative versus registration-relative windows?
- Are there post-registration observations beyond a recorded unregistration date, and what is their meaning?

**Design:** retain original relative day; classify PRE_COURSE, IN_COURSE, POST_COURSE, and UNKNOWN_COURSE_WINDOW; build separate course-relative and registration-relative features. Do not delete negative dates or truncate activity at unregistration.

**Acceptance:** preserve source offsets; report pre-start, day-zero, in-presentation, day-L boundary, and after-boundary states separately; do not present estimated calendar dates as authoritative. A cleaning-only estimate may use the declared approximate presentation anchor in a separate derived field marked is_estimated=TRUE, with anchor_rule and rule_version; never overwrite the source offset or use the estimate for day-level external event matching. P3.02 retained output reports 688,988 negative VLE rows, 76,643 day-zero rows, 9,889,649 positive rows, and a maximum VLE offset equal to presentation length in all 22 presentations.

### P3.03 — Registration missingness and exposure

**Problem:** 45 student-presentations lack date_registration, making registration-relative exposure unknown.

**Questions:** where are the 45 records concentrated by presentation, outcome, and profile? Do they have recorded activity? How sensitive are exposure-adjusted rates to explicitly bounded alternatives?

**Design:** preserve NULL; classify UNKNOWN_EXPOSURE; compare a complete-case rate with clearly labelled sensitivity bounds only if a defensible bound exists. Do not impute day zero or average registration date.

**Acceptance:** 32,593 cohort keys reconcile; 45 unknown records remain visible; rate denominator includes known positive exposure only and reports excluded counts.

### P3.04 — Zero-recorded-activity cohort

**Problem:** 3,365 student-presentations have no recorded VLE activity row, while 4,093 have no recorded in-course VLE activity. Their difference of 728 is not yet a confirmed learner segment.

**Questions:** Which of the 728 records have pre-course-only activity, and which have post-course, mixed, or unclassified temporal activity? Do no-row and outside-window states vary by presentation, outcome, or registration-date missingness?

**Design:** Aggregate student_vle once to the registered student-presentation grain and return the complete 32,593-key cohort with mutually exclusive activity state and row counts. Derive presentation/outcome summaries in Notebook 11 from this single result set.

**Acceptance:** The complete registered key set remains intact; no-row, in-course, and outside-window states reconcile exactly; no VLE state is interpreted as absence of learning.

### P3.05 — Assessment opportunity and score semantics

**Problem:** 173 NULL scores, 329 observed zeros, banked records, no-submission opportunities, and mixed states can be confused.

**Questions:** are (id_assessment, id_student) keys unique in the submitted table? How do banked rows and date_submitted=-1 affect participation? Which assessment opportunities have missing due dates but observed submissions? Can score availability be established from the dataset?

**Design:** construct an assessment-opportunity dataset at (code_module, code_presentation, id_assessment, id_student), with separate submission, score-state, banked, due-date, and timing fields. Keep NULL, zero, no submission, and mixed states distinct. Do not infer score/feedback availability from due dates.

**Acceptance:** opportunity keys and join cardinality validated; opportunity denominators reconciled; no score imputation; missing score, observed zero, no submission, banked state, and -1 submission day remain distinct. P3.05 retained four result sets show 1,927 row-level -1 records and 1,927 grouped -1 records (agreement), zero duplicate assessment-student keys, and 11 missing-due-date assessments. P3.09 result sets 3–5 now provide the richer source-grain case review, negative-day breakdown, and assessment-level reconciliation; use these instead of rerunning P3.05 solely for its fifth result set.

### P3.06 — Profile completeness, domains, and small-cell safeguards

**Problem:** profile percentages are within segment and presentation; missing categories and small cells may distort interpretation or disclose sensitive subgroup information.

**Questions:** which dimensions have missing values, inconsistent categories, or sparse cells? Are category labels stable across presentations? How much do repeated people contribute across module-presentations?

**Design:** audit missingness/domain by dimension and presentation; retain explicit missing category; quantify cell sizes; define suppression rules before publication; use presentation-aware comparisons and account for repeated people in inferential analysis.

**Acceptance:** documented category dictionary, missingness register, minimum-cell policy, and no causal/fairness claim from descriptive segments.

### P3.07 — Cross-domain analytical dataset and metric contracts

**Purpose:** assemble purpose-specific, grain-controlled datasets only after P3.01–P3.06. Reuse AN8.30 for the known non-unique student_vle five-key result; P3.07 does not repeat that full grouping.

**Candidate outputs:**
- student-presentation engagement fact;
- temporal activity scenario fact;
- assessment-opportunity fact;
- student-presentation outcome/context dimension;
- module-presentation dimension.

Each metric contract must define question, grain, population, numerator, denominator, time basis, zero/NULL treatment, scenario, known exclusions, sensitivity, refresh lineage, and permitted interpretation.

**Acceptance:** one-to-one or many-to-one join contracts are demonstrated; no unexplained row multiplication; independent SQL reconciliation passes; all transformations are reproducible.

### P3.08 — Source-faithful educational indicator baseline

**Purpose:** Provide a consistent source-faithful baseline for later comparison with validated derived representations and reporting contracts.

**Reuse gate:** First review retained AN8.35/AN8.36 outputs. Execute P3.08 only if those saved outputs do not contain the required measures at the required grain, denominator, and time basis. Do not repeat an existing extract merely to create another copy.

**Design:** If required, aggregate source activity and assessment states to student-presentation grain, then report by module-presentation and retrospective outcome. Keep all-source and in-course measures, assessment submission records, NULL/zero/nonzero scores, and unresolved -1 submission days distinct.

**Acceptance:** No join fan-out; complete registered denominator; exact lineage and metric definitions; retrospective outcomes remain descriptive group labels, never early predictors.

## 5. Order and stop/go controls

| Order | Package | Dependency | Stop condition |
|---|---|---|---|
| 1 | P3.00 source/import reconciliation | Successful seven-table import | Any missing/extra relation, column mismatch, or row-count mismatch |
| 2 | P3.07 grain and join gate | P3.00 passed | Duplicate or unmatched keys create unexplained fan-out |
| 3 | P3.01 repeated activity source-row samples | P3.00/P3.07 reviewed; AN8.30 sensitivity evidence reused | Source rows cannot support a defensible interpretation of conflicting groups |
| 4 | P3.02 temporal semantics | Key gate passed | Temporal partitions or source boundaries do not reconcile |
| 5 | P3.03 registration missingness/exposure | P3.07 and temporal definitions | Unknown registration is imputed or cohort grain changes |
| 6 | P3.04 zero-activity cohort | P3.02 and P3.07 | The full registered cohort does not reconcile; 728 difference remains unexplained |
| 7 | P3.05 assessment semantics | P3.07 and AN8.12/AN8.35 evidence | Assessment key fan-out or -1 semantics remain misrepresented |
| 8 | P3.06 source domains | P3.00 and P3.07 | Observed categories/tokens are silently normalized |
| 9 | P3.08 source-faithful indicator baseline (conditional) | Review AN8.35/AN8.36 first; run only if required measures are missing | Baseline changes grain, cohort, time basis, or score/activity states |

The order intentionally places P3.07 before cross-domain diagnostics. Its activity-reference reconciliation is a high-volume scan and must run alone. P3.01, P3.02, P3.03, P3.04, P3.06, and P3.08 also include high-cost activity scans; never run them concurrently.

## 6. Deliverables

- Evidence-reviewed P3.00–P3.13 query outputs with execution IDs, runtimes, row counts, and interpretations; each query remains subject to its own execution and review gate.
- A versioned semantic/transform decision register with source lineage and explicit approval state.
- A new Python notebook, notebooks/11_an8_part3_semantic_analysis.ipynb, preserving Notebook 10 as the Part 2 record.
- Purpose-specific derived datasets and export manifests, with no raw data committed.
- Before/after reconciliation of rows, keys, missingness, denominators, and metric impact for every accepted transformation.
- Updated data dictionary, analysis log, progress ledger, and Part 3 findings report.
- Approved metric contracts and reporting-source specification for the downstream Power BI stage.
- Power BI readiness gate based on validated reporting outputs.

## 7. Explicit non-goals

- No edits/deletes in original files or RAW/STAGING.
- No blanket deduplication, imputation, or outlier deletion.
- No assumption that R1/R2 is the correct source representation.
- No index, persistent view/table, or mart DDL without a separate approved change.
- No Power BI dashboard on unapproved metrics.
- No prediction, model training, or ML feature-selection phase during AN8 Part 3.
- No causal, demographic-fairness, or intervention claim based only on descriptive group differences.
- No claim of an exact or authoritative calendar date and no day-level external event matching from an approximate anchor. A separately labelled estimated date may be derived for cleaning only, with is_estimated=TRUE, anchor_rule, and rule_version; it must not overwrite source offsets or become an approved reporting date without sensitivity review.

## 8. Exit criteria

Part 3 closes when:

1. Source import and P3.00 reconciliation pass.
2. Key/grain/join checks are reviewed and unexplained fan-out is resolved or explicitly bounded.
3. P3.12 and P3.13 have been executed read-only; their result-set counts, grains, source totals, aggregate-only publication gates, and cross-query opportunity reconciliation pass.
4. Interpretations for withdrawal conflicts, post-withdrawal activity, eligible opportunities, score states, and threshold-40 scenarios are recorded with explicit denominators.
5. Every accepted semantic rule has source evidence, a stable rule ID, preserved raw value, affected rows/keys, before/after impact, sensitivity alternatives, and reproducible implementation.
6. Purpose-specific datasets reconcile to their declared grains and populations.
7. Metric contracts define question, grain, cohort, numerator, denominator, time basis, missing/zero handling, scenario, lineage, and limitations.
8. The source-faithful and validated representations can be compared without changing cohort or definitions unintentionally.
9. Reporting outputs are approved as the source for the downstream Power BI stage.

The diagnostic conditions are now satisfied and Part 3 is closed for its approved scope. Controlled cleaning, metric contracts, curated reporting outputs, and Power BI remain downstream gates. The separate Data Science / Machine Learning phase begins after the analytical reporting phase; it is not part of this Part 3 workstream.

## 9. Source semantics and representation-first cleaning

### 9.1 Governing rule

The objective is to understand and represent each source field correctly, not to force values into familiar shapes. Source files in `data/raw/` and the PostgreSQL RAW/STAGING layers remain unchanged. All changes occur in a separately versioned working copy and, after approval, in derived relations in the isolated `oulad_an8_work` database.

For every candidate field, the workflow is:

1. Read the official OULAD data descriptor and record the exact source definition.
2. Inspect actual values, frequencies, NULL/sentinel tokens, boundaries, and representative rows, including linked records.
3. Compare source documentation with observed data and identify unresolved contradictions.
4. Propose a semantic representation and typed derived columns without overwriting the source value.
5. Reconcile row counts, keys, value distributions, and downstream metric effects.
6. Record the decision and alternatives in the transformation register; approve before applying it to the working dataset.

A value is not an error merely because it is negative, zero, unusually large, or non-calendar-shaped.

### 9.2 Relative-day semantics — confirmed source definition

The OULAD data descriptor (Kuzilek, Hlosta & Zdrahal, 2017; Scientific Data 4, 170171, DOI: 10.1038/sdata.2017.171) defines course-related date fields as day offsets from the start of a module-presentation. Day 0 is the presentation start. The descriptor identifies presentation labels such as 2013J as October 2013, but a year/month label alone is not an exact calendar-day anchor.

Relevant source fields include:

- `student_vle.date`: day of VLE interaction relative to presentation start.
- `student_registration.date_registration`: registration day relative to presentation start; negative values mean registration before day 0.
- `student_registration.date_unregistration`: unregistration day relative to presentation start; NULL indicates no recorded unregistration in the source.
- `assessments.date`: assessment due/submission-deadline day relative to presentation start.
- `student_assessment.date_submitted`: submission day relative to presentation start.

Official source: https://doi.org/10.1038/sdata.2017.171  
Dataset landing page: https://research.stem.open.ac.uk/ouanalyse/dataset/

Negative values in these documented relative-day fields are valid temporal offsets unless row-level evidence establishes a separate anomaly. They must not be sign-flipped, deleted, clipped to zero, or converted to absolute values.

### 9.3 Temporal representation and calendar-date conversion

For each module-presentation, retain the integer source offset and derive:

- `relative_day`: exact source day offset.
- `temporal_phase`: PRE_COURSE (day < 0), COURSE_START (day = 0), IN_COURSE (day > 0 and within the validated course boundary), POST_COURSE (after the validated course boundary), or UNKNOWN_BOUNDARY.
- `calendar_date`: reserved for a verified exact presentation start date; otherwise keep it NULL.
- `estimated_calendar_date`: optional cleaning-only date derived from the declared approximate anchor below; always set is_estimated=TRUE and retain anchor_rule and rule_version.
- `days_from_registration`: event relative day minus registration relative day, only when registration date is known.
- `days_to_unregistration`: unregistration relative day minus event relative day, only when an unregistration date exists.
- `days_to_course_end`: validated course end relative day minus event relative day, only when the course-end convention is established.

Do not infer an exact start day from the presentation code alone. The authoritative calendar_date field remains NULL with an explicit reason/state until an exact source-backed anchor is established. For cleaning-only temporal normalization, use the following declared approximate first-of-month anchors in a separate estimated_calendar_date field: 2013B = 2013-02-01; 2013J = 2013-10-01; 2014B = 2014-02-01; 2014J = 2014-10-01. Set is_estimated=TRUE for every derived date and record anchor_rule and rule_version. Because the true start may occur later in the month, these estimates are biased early by up to approximately 30 days; use them only for month/season-level grouping during cleaning, not day-level joins, event matching, or claims about exact dates. A mid-month sensitivity anchor may be evaluated later. Preserve valid negative offsets below -1 and apply the estimate to them without sign changes; retain -1 as a non-comparable sentinel with estimated_calendar_date NULL. Withdrawals before day zero may be represented with the same estimate and an explicit pre-course state. Course length in `courses.module_presentation_length` must be checked against the source definition before deciding whether the final included day is L or L-1; the existing AN5 operational window 0 through L inclusive must be treated as an established analysis convention, not silently re-described as the official calendar convention.

### 9.4 Sentinel and missing-value investigation

`student_assessment.date_submitted=-1` is not comparable as a literal relative day in the P3.10 temporal checks. P3.08/P3.09 reconcile 1,927 such rows: 1,909 are banked transfers and 18 are non-banked (11 CMA and 7 TMA). The 18 non-banked cases remain semantically unresolved; P3.13 is prepared to profile them by score, assessment, and registration/deadline context, including four BBB 2014J TMA cases with score 1. Preserve the raw -1 value and use a separate status such as `SENTINEL_MINUS_ONE_NOT_COMPARABLE`; do not convert it to zero, day 1, or a calendar date. For estimated calendar dates, keep the derived date NULL for this sentinel.

Apply the same source-led process to every field, not only dates. Audit source tokens such as `?`, empty strings, whitespace, categorical variants, booleans encoded as Y/N or 0/1, numeric text, percentages, week boundaries, and identifiers. Preserve original values and introduce typed/canonical fields only when their domains and semantics are verified.

### 9.5 Candidate field inventory

The initial profiling scope covers all seven source files:

| Source file | Candidate fields / questions |
|---|---|
| `courses.csv` | module/presentation codes; `module_presentation_length` integer semantics and course-end boundary |
| `assessments.csv` | `date` relative-day semantics and missing values; `weight` numeric percentage and assessment-type rules |
| `studentInfo.csv` | category domains and labels; age/education/region/disability/IMD missingness; attempts and studied credits numeric ranges; retrospective outcome semantics |
| `studentRegistration.csv` | both relative-day fields; empty unregistration state; negative/positive ranges; registration/unregistration ordering |
| `studentAssessment.csv` | `date_submitted=-1`; `is_banked` domain and transfer meaning; score NULL/zero/range; repeated assessment-student key checks |
| `vle.csv` | activity-type domain; `week_from`/`week_to` missingness, range, overlap, and relationship to course length |
| `studentVle.csv` | negative/zero/positive relative days; repeated five-key groups; `sum_click` distribution and extreme values; site/presentation consistency |

This is an investigation inventory, not a declaration that all listed fields require modification. Some source columns may already be correctly typed in STAGING; Part 3 determines which additional semantic fields are valuable for reporting or machine-learning feature construction.

## 10. Data workspace, snapshots, and isolated database

### 10.1 File layout

- `data/raw/`: immutable acquired source files; never edit in place.
- `data/Backup/raw/`: verified recovery copy of the original source files.
- `data/working/raw/`: active mutable working copy used for controlled cleaning experiments.
- `data/Backup/working/<snapshot_id>/raw/`: frozen snapshots of the working copy at named checkpoints.

**Owner-approved operating decision (2026-11-22):** PowerShell SHA-256 verification confirmed that all eight files in `data/raw/`, `data/Backup/raw/`, and `data/working/raw/` are identical. All eight backup-manifest checks passed, including the manifest-to-source hash comparison. `data/working/raw/` is the sole operational file input for Part 3. The original and backup folders remain read-only. `oulad_dataset.zip` is intentionally retained in all three folders; the Part 3 source import uses the seven CSV files only. No copy is to be deleted and no additional full snapshot is to be created at this stage.

The working copy is not a replacement for RAW and must never be treated as the source-of-record. No raw CSV is committed to Git.

### 10.2 Snapshot protocol

A snapshot ID is a human-chosen immutable label, not a PowerShell feature. PowerShell is simply one way to create the folder, copy files, and generate/verify a manifest. A snapshot may duplicate the full working CSV set and therefore consume substantial disk space.

Before creating the first snapshot, inspect the existing backup and working folders, measure their sizes, and decide whether a full copy is justified. Do not copy only selected CSVs into a folder named as though it were a complete snapshot. If storage cost is unacceptable, retain the verified original backup and use versioned transformation outputs plus manifests until a full checkpoint is approved.

At each approved full-snapshot checkpoint:

1. Stop transformations and close applications writing to the working files.
2. Choose a descriptive immutable snapshot ID, for example `2026-11-22_p3-baseline-v1` or `2026-11-22_p3-after-temporal-rules-v1`.
3. Copy the entire `data/working/raw/` directory to `data/Backup/working/<snapshot_id>/raw/`.
4. Generate a manifest containing relative path, file size in bytes, SHA-256, row count, and column count for each CSV. Record the tool/version and timestamp.
5. Verify source and snapshot file counts, sizes, and SHA-256 hashes match exactly.
6. Never modify an existing snapshot. Create a new ID for every subsequent full checkpoint.

Do not use a mutable folder named only `latest` as the sole backup.

### 10.3 Existing PostgreSQL work database — current decision

`oulad_an8_work` is the designated database for AN9 controlled semantic cleaning and analysis. No other cleaning database is part of the approved architecture.

Do not create, recreate, copy, or rename a database for AN9. Before proposing transformations, inspect the actual schemas, tables, columns, row counts, keys, constraints, indexes, and existing audit/derived objects in `oulad_an8_work`. Do not assume that `working`, `audit`, or `derived` schemas already exist. The `source_ref` representation, where verified, is a recoverable reference copy within the working database; it may be modified under an evidenced, audited rule. The protected original `oulad_analytics` database and verified backups provide recovery.

No persistent object may be created or altered until the actual structure has been inspected, the first AN9 work order and SQL have been reviewed, and the user has explicitly approved the proposed database changes. The original `oulad_analytics` database and its RAW, QUALITY, and STAGING layers remain protected.

## 11. AN9 controlled-cleaning and educational comparison design

AN9 should compare three clearly labelled analytical perspectives, not imply that a cleaned copy is automatically more truthful:

- **AN9-A — Source-faithful baseline:** measures computed from the original, unmodified source representation, with documented source semantics and known limitations.
- **AN9-B — Validated working representation:** the same questions and metric definitions computed from approved, versioned derived fields in the working dataset.
- **AN9-C — Educational impact comparison:** shows which learner-facing conclusions change, remain stable, or become more interpretable after each justified transformation.

For every comparison, hold cohort, grain, denominator, presentation scope, time window, and metric definition constant. If any of these changes, disclose it as a separate comparison rather than attributing the difference to cleaning.

The dashboards should prioritize educational questions: platform access and recorded participation, course persistence and withdrawal, assessment participation and score states, outcome distribution, pre-course access, resource use, and variation between module-presentations. Technical row/key reconciliation belongs in a methodology appendix, not as the main stakeholder narrative.

The dashboard must not equate VLE activity with learning, interpret missing activity as non-study, present retrospective outcomes as early-warning predictions, or claim that cleaning caused better student outcomes. No dashboard implementation begins until AN9 transformations are validated, metric contracts and reporting sources are approved, and reporting outputs reconcile.

## 12. Part 3 query and execution plan

**Historical planning snapshot (superseded):** this paragraph described the initial P3.00–P3.08 preparation state before the isolated work database and subsequent local execution. The current execution record is documented in Sections 12–14 below and must be reconciled with the live repository and local manifests before any query is rerun. The intended target remains `oulad_an8_work.source_ref`, containing the seven source CSVs with original column names and TEXT values.

| Query | File | Investigation / output |
|---|---|---|
| P3.00 | sql/05_part3/P3.00_source_inventory_and_profile.sql | Column inventory, exact row counts, and source_ref relation inventory |
| P3.01 | sql/05_part3/P3.01_student_vle_repeated_event_semantics.sql | Bounded representative raw rows from the largest conflicting five-key groups; reuse AN8.30 for R0/R1/R2 sensitivity |
| P3.02 | sql/05_part3/P3.02_relative_day_semantics.sql | Relative-day sign/range distributions, source boundaries, and representative rows |
| P3.03 | sql/05_part3/P3.03_registration_missingness_and_exposure.sql | Unknown-registration records linked to outcome/profile and activity context |
| P3.04 | sql/05_part3/P3.04_zero_activity_cohort_semantics.sql | One row per registered student-presentation with activity counts and mutually exclusive temporal state; derive grouped reconciliation in Notebook 11 |
| P3.05 | sql/05_part3/P3.05_assessment_sentinel_and_score_semantics.sql | -1 submission context, banked/score states, candidate-key duplicates, missing due-date links |
| P3.06 | sql/05_part3/P3.06_categorical_and_numeric_domain_audit.sql | Observed categorical tokens and numeric ranges, including VLE date and click fields |
| P3.07 | sql/05_part3/P3.07_cross_domain_grain_and_join_validation.sql | Candidate-key duplicates, registration/profile key-set reconciliation, activity reference-match cardinality |
| P3.08 | sql/05_part3/P3.08_educational_indicator_baseline.sql | Source-faithful educational baseline by presentation and retrospective outcome |
| P3.09 | sql/05_part3/P3.09_assessment_opportunity_and_temporal_semantics.sql | Assessment opportunity, banked transfer, score state, and deadline reconciliation |
| P3.10 | sql/05_part3/P3.10_negative_day_registration_order.sql | Case-level registration ordering for non-banked negative submission days; -1 sentinel is not comparable |
| P3.11 | sql/05_part3/P3.11_submission_vs_withdrawal_timing.sql | Case-level submission-versus-withdrawal timing for the exact P3.09 1,521-row cohort |
| P3.12 | sql/05_part3/P3.12_withdrawal_conflict_profile.sql | Learner-presentation conflict states, outcome profile, and post-withdrawal VLE activity |
| P3.13 | sql/05_part3/P3.13_assessment_score_state_scenarios.sql | Per-assessment opportunity/score reconciliation and threshold-40 scenarios |

All query files must carry Question, Expectation, Grain, Source, Safety, Runtime, and Read as headers. P3.00 is the import gate; P3.07 is the grain/join gate. Neither a prepared SQL file nor a dry-run is evidence of database query execution.

The importer dry-run was executed successfully by the owner on 2026-11-24 using the project virtual environment. All seven working CSVs passed SHA-256 and column-set validation. It made no PostgreSQL connection and changed no database.

The 2026-11-24 database preflight also verified:
- G: drive free space: 67.51 GB.
- PostgreSQL 18.6; current role postgres; CREATEDB=true.
- oulad_analytics exists (1269 MB).
- oulad_an8_work does not exist.

**Next local execution sequence:** create oulad_an8_work from a maintenance connection; create the four approved schemas and seven empty source_ref tables; run the guarded importer; execute P3.00 once; review its complete result sets; execute P3.07 as the key/join gate. Do not rerun the successful importer dry-run unless its inputs or code change.

## 13. AN8/Part 3 closure and branch integration gates

### 13.1 Diagnostic closure — 7 December 2026

P3.12 and P3.13 execution evidence is retained under `reports/evidence/AN8_P3_12/` and `reports/evidence/AN8_P3_13/`. P3.12 passed 14 validation checks; P3.13 passed 30 checks after its candidate-opportunity total was reconciled to the P3.09 evidence. The 171,047 P3.09 result-row total is distinct from the 229,057 candidate-opportunity denominator. The latter matches P3.13, with zero observed join fan-out.

**Closure decision:** Part 3 diagnostic analysis is complete within its approved scope. The next workstream is controlled semantic cleaning. No cleaning transformations, persistent analytical objects, production KPIs, or reporting marts are included in this closure. The original `oulad_analytics` database and its RAW, QUALITY, and STAGING layers remain protected.

**Repository integration:** PR #28 was merged into `main` on 2026-12-07 (merge commit `8a85f2a31a1459a5196cf59fbe2cc5f76e766c9d`). The separate `feat/an8-part3-semantic-cleaning` branch was not modified; its current divergence from `main` must be reviewed before the next workstream begins.


**Historical integration note:** Part 2 was merged through PR #27 and the initial Part 3 package was created from that integration point. Branch names and commit identifiers in this historical note are not current-state instructions. Subsequent Part 3 execution and evidence are recorded below; inspect the live repository, default branch, active PRs, and local manifests before resuming.


## 12. Latest Part 3 execution review — 2026-11-26

P3.00 and P3.07 passed their read-only structural gates. P3.01–P3.06 were executed in the isolated work database; their outputs are retained in Notebook 11. P3.02 reports 688,988 pre-start VLE rows (6.466%), 76,643 day-zero rows (0.719%), and 9,889,649 positive rows (92.815%). All 22 module-presentations have a maximum VLE relative day equal to the recorded presentation length. This is a boundary observation, not evidence that the last day is an error.

P3.05's retained export contains four result sets. The direct row-level and grouped outputs both count 1,927 `date_submitted = -1` records; therefore, the earlier wording that described a numerical discrepancy was incorrect and is superseded. The revised SQL adds a fifth source-grain reconciliation result set, which is not present in the retained four-set export. The semantic meaning of -1 remains unresolved. No recoding is approved.

A notebook review found and corrected a duplicate loader definition that bypassed SQL-hash validation. P3.02/P3.05 outputs and dependent review-cell outputs were cleared after this correction. Their exports must be reloaded only through the hash-aware function; a stale manifest must remain explicitly historical. No source data, original database layers, or persistent derived objects were modified.


## 14. Assessment opportunity and temporal semantics — P3.09 (executed; interpretation and validation remain open)

The retained P3.05 result set shows 1,927 records with `date_submitted = -1`: 1,909 have `is_banked = 1` and 18 have `is_banked = 0`. The strong concentration among banked records is consistent with transferred assessment results, not current-presentation submissions. The 18 non-banked cases (11 CMA and 7 TMA in the retained grouped output) remain unresolved and require row-level review. The other 130 negative-day records below -1 comprise 59 CMA, 70 TMA, and one TMA record with a missing score. These are not interchangeable with the -1 banked-transfer pattern. P3.09 keeps non-banked negative dates out of current-submission coverage until reviewed.

P3.09 extends the assessment analysis with five result sets:
1. Assessment catalogue and weighting by module-presentation and assessment type, including assessments without a usable due day.
2. Per-assessment score, banked, submission-day, and due-date timing states.
3. All `date_submitted = -1` records linked to registration/unregistration, assessment deadline, prior attempts, and retrospective outcome.
4. All negative submission days by assessment type, banked state, and score state.
5. Per-assessment candidate eligible population at the due date, with current non-banked result coverage and explicit categories for withdrawal on the deadline, withdrawal before it, registration after it, and unknown registration date.

The candidate eligible population is defined provisionally as students registered on or before the known assessment due day and not recorded as withdrawn before that day. Withdrawal exactly on the deadline is separate. A Withdrawn final outcome with no usable unregistration day is also reported separately rather than treated as still enrolled. Unknown registration dates remain unknown. Current-result coverage counts only non-banked rows with a non-negative submission day. Assessments without a known due day (including exams with missing due dates) cannot enter a deadline-based denominator and must be reported separately. This candidate population is not an approved KPI until source-grain counts, join cardinality, result coverage, and denominator reconciliation pass.

**Execution state:** P3.09 was executed locally as a read-only diagnostic on 2026-11-27T19:19:11Z (10.577 seconds; five result sets: 57, 920, 1,927, 22, and 195 rows). Eight aggregated/assessment-level evidence products are published under `reports/evidence/AN8_P3_09/`; learner-level exports and the manifest remain in ignored local outputs. The Result Set 2 validation key in Notebook 11 was corrected to include `deadline_timing_state`, matching the SQL GROUP BY. The corrected cell still requires local execution. No derived or persistent database object has been created.

**Next analysis decisions after execution:** determine whether non-banked -1 records are invalid/missing timestamps or another source state; assess whether negative days below -1 are legitimate or anomalous in context; quantify the assessment opportunity denominator by assessment type/presentation; reconcile current non-banked results to eligible students; separate transfer-credit/previous-attempt outcomes from current assessment participation; and define stakeholder-facing measures only after these tests.




### P3.09 validation repair

The original Python duplicate-grain check for Result Set 2 used only four columns and omitted `deadline_timing_state`, although the SQL groups by that fifth dimension. This generated false duplicate findings. The notebook check was corrected to use the full five-column grain. The correction does not change SQL or exported source rows; rerun the local validation cell against the retained hash-verified exports before accepting the repaired result.

P3.08's two score-decimal regex expressions were corrected to use a literal decimal point. The assessment aggregation was also corrected to separate all result rows, non-banked result rows, banked result rows, and other/unrecognized banked states. The student-level participation indicator now counts non-banked result rows only; banked transfer records are exposed separately. This remains a source-faithful diagnostic, not an approved KPI, and requires local execution validation.

### P3.10 — Non-banked negative submission-day registration order

P3.10 is a read-only case-level follow-up over all non-banked rows with negative `date_submitted`. It compares the recorded relative submission day with the student's registration day and returns the assessment, presentation, due day, score, registration day, unregistration day, and a registration-versus-submission classification.

The expected count is 148 cases (130 with a day below -1 and 18 with day -1), derived from retained P3.05/P3.09 summaries. This is an expectation, not a verified P3.10 result. If all 148 cases are classified as registered before/on the recorded submission day, the negative values are temporally consistent with early submission relative to the presentation start; they must not be recoded solely because they are negative. Any `SUBMITTED_BEFORE_REGISTRATION` case or unknown registration date remains a separate review state.

P3.10 does not resolve the separate withdrawal-timing hypothesis. P3.11 has now been prepared to compare `date_submitted` with `date_unregistration` for the exact 1,521-row P3.09 cohort. Its execution and case-level review remain pending.

**Execution state:** P3.10 SQL is prepared and the runner now accepts two-digit IDs through P3.10. Local execution and result review are pending.



### P3.10 sentinel-aware negative-day review

P3.10 returns the 148 expected non-banked negative-day cases (130 below -1 and 18 equal to -1). The value -1 is explicitly classified as `SENTINEL_MINUS_ONE_NOT_COMPARABLE`; it is not compared to registration or withdrawal days as if it were a real relative date. Other negative offsets are compared with registration day. The query also returns withdrawal-order and day-distance fields, with NULL where comparison is not semantically valid.

The Notebook 11 review cell enforced the expected 148-row count and zero duplicate `(id_assessment, id_student)` keys. P3.10 execution evidence and aggregate reconciliation are published under `reports/evidence/AN8_P3_10_11/`.

### P3.11 submission-versus-withdrawal review

P3.11 tests the hypothesis that the 1,521 non-banked result rows which P3.09 classified as linked to students registered by the known due day and withdrawn before that day were submitted on/before or after the recorded unregistration day.

Its cohort filters deliberately match P3.09: non-banked rows with a non-negative integer submission day, known due day, known registration day on/before due day, and known unregistration day before due day. Therefore the expected output is exactly 1,521 rows. Any different count or duplicate assessment-student key blocks interpretation and requires reconciliation. The query is read-only and case-level; it does not revise the retrospective Withdrawn outcome or prove the exact administrative event time.

Notebook 11 includes a guarded P3.11 execution/review cell with authorization defaulting to False and strict row-count/grain checks. P3.11 has been executed; its aggregate timing, presentation, gap-band, score-state, and validation evidence is published under `reports/evidence/AN8_P3_10_11/`.

### Additional assessment findings from the published P3.09 evidence

The assessment catalogue and opportunity reconciliation products support the following descriptive findings:

- There are 13 Exam assessment items with known due days. Three (all in DDD: 2013B, 2013J, and 2014B) have recorded result rows (602, 968, and 524 respectively); the other ten known-due Exam items (EEE, FFF, and GGG presentations) have zero linked result rows in `student_assessment`. This is **absence of recorded result rows**, not proof that learners did not attend or attempt the exam.
- The catalogue contains 11 Exam items without a known due day. Three of these have linked result rows (CCC 2014B: 747; CCC 2014J: 1,168; DDD 2014J: 950); the other eight have none.
- For current non-banked, non-negative dated results with known due days, TMA timing is 52,371 before (53.98%), 28,319 on (29.19%), and 16,320 after (16.82%), out of 97,010 records. CMA timing is 35,745 before (51.14%), 1,150 on (1.65%), and 32,991 after (47.21%), out of 69,886 records. Negative-day review rows are excluded from these timing percentages. These distributions support reporting TMA and CMA separately; they do not establish a single universal notion of deadline compliance.
- The source paper states that when a final-exam cut-off day is missing, the exam takes place during the last week of the module-presentation, and that final-exam results are usually absent because they are scored and used for final marking immediately at the end of the module. This supports a **last-week timing window as a documented source convention**, not a fabricated exact due day. Keep the original due day missing; if an analytical estimate is needed, store a separate inferred window and provenance flag. Source: Kuzilek, Hlosta & Zdrahal (2017), *Open University Learning Analytics dataset*, Scientific Data 4, 170171, https://doi.org/10.1038/sdata.2017.171.

The percentages above are derived from the published aggregated P3.09 timing summary and are descriptive, not approved KPI definitions. The exam-result absence finding is based on the assessment-level reconciliation export. Recheck these products if their generating SQL or evidence files change.


### Provisional stakeholder metric contracts (pending final P3.09 reconciliation and P3.10 review)

| Stakeholder question | Proposed measure | Population / denominator | Numerator or classification | Exclusions and disclosure |
|---|---|---|---|---|
| How many learners had a fair opportunity to submit this assessment? | **Eligible learners** (count, not a rate) | Registered by the known due day; no recorded withdrawal before that day | Count distinct student-presentation registrations meeting the rule | Unknown registration day, withdrawal on due day, and Withdrawn outcome with unknown unregistration day are separate; no-due-date exams excluded |
| How many eligible learners submitted a current result? | **Recorded submission coverage** | Candidate eligible learners for a known-due assessment | Distinct eligible learners with `is_banked=0` and a non-negative `date_submitted` | Banked transfers and negative/unknown dates excluded from confirmed current submissions; report unresolved cases separately |
| Were submissions on time? | **On-time submission rate** | Same eligible population, known due date | Distinct eligible learners with a confirmed current submission day less than or equal to the due day | Late submissions are shown separately; transferred results and unresolved negative dates are not timed; no-due-date exams excluded |
| How did learners perform when a current score was recorded? | **Pass rate among valid current scores** | Distinct eligible learners with a non-banked numeric score in 0–100 | Scores >=40 divided by valid current scores; scores <40 are below threshold | A score of 0 is valid and below threshold; missing/unparseable scores are separate; banked results reported separately; exam score reporting may remain possible even when due-date timeliness is not |
| How much of the recorded result history is transferred? | **Banked-result share** (context measure) | All student-assessment result rows for the assessment | Rows with `is_banked=1` | Not a current submission or participation measure; show counts alongside share |

These are proposed definitions in stakeholder language, not approved KPIs or implemented derived tables. Final approval depends on corrected P3.09 validation, source-grain reconciliation, one-to-one student-registration joins, assessment-specific denominator totals, the treatment of the 18 non-banked -1 records, and P3.10 review. For TMA/CMA, the OULAD descriptor states that a learner who does not submit has no result recorded; absence of a result row can therefore support a "no recorded submission" category once the eligible population is validated. Exam records require separate handling because the descriptor notes that final-exam results are often absent and the retained data has 11 Exam items with unknown due dates.

**Derived-output design after approval:** preserve the source result row as the audit anchor; create one assessment-opportunity row per `(code_module, code_presentation, id_assessment, id_student)`; store separate fields for eligibility, banked transfer, current submission date state, timeliness, score validity, and score attainment. Keep the original source columns and add a rule/version identifier. Do not compress these states into one "participated" or "engaged" flag.
