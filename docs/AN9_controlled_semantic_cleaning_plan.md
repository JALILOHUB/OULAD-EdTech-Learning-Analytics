# AN9 — Controlled Semantic Cleaning and Educational Analysis

**Status:** AN9.00 was executed read-only on 2026-12-18 and is closed after review of its six retained result sets and sanitized public manifest. C9.04 v1.0.0 completed a passing rollback-only dry-run on 2026-12-23; no persistent write was performed or approved. C9.01 read-only registration/withdrawal profiling is next.
**Branch:** `feat/an9-controlled-semantic-cleaning`
**Target workspace:** existing PostgreSQL database `oulad_an8_work`
**Source boundary:** `source_ref` is a recoverable reference copy inside `oulad_an8_work`, not an immutable or protected layer. Evidence-based, audited modification or deletion is permitted when justified; recovery is available from the protected original `oulad_analytics` database or verified source backups.

## 1. Purpose and scope

AN9 converts the reviewed diagnostic evidence from AN5–AN8 into auditable analytical representations that support educational interpretation. It does not repeat closed investigations, approve production KPIs, implement Power BI, or begin predictive modelling.

The work separates:

1. source observations;
2. versioned semantic transformations using the method justified by each rule;
3. documented population and exception treatment;
4. descriptive educational findings;
5. unresolved source semantics that must remain unresolved.

The registered learner–presentation population remains the analytical cohort. Historical evidence contains 32,593 learner–presentation registrations and 28,785 distinct people. These are different grains and must never be interchanged.

## 2. Operating principles and protected boundaries

- Use the existing `oulad_an8_work` database. Do not create, recreate, copy, rename, or migrate databases.
- Treat `source_ref` as a source-faithful reference copy, not as an immutable boundary. It may be modified, filtered, deduplicated, or deleted when a documented rule demonstrates why the operation is analytically necessary and recovery from `oulad_analytics` or verified backups is available.
- Do not modify the original `oulad_analytics` database or its RAW, QUALITY, and STAGING layers.
- Do not assume that `working`, `audit`, or `derived` schemas or their objects exist. AN9.00 inspects the actual catalog first.
- Do not impose a blanket row-preservation rule on `oulad_an8_work`. A transformation may retain, update, filter, aggregate, or physically delete rows according to its evidenced purpose. There is no arbitrary deletion ceiling; the acceptance test is semantic correctness, reproducibility, and a complete impact record.
- Select the representation method that best answers the analytical question. Use status fields or scope flags where they preserve meaningful distinctions; use filtering, aggregation, normalization, or deletion where the evidence justifies them. Do not add flags merely to avoid a necessary cleaning decision.
- Record each operation in PostgreSQL audit tables inside `oulad_an8_work`. Proposed names are `audit.cleaning_rule_register` and `audit.cleaning_step_log`; these are database tables, not repository folders or local files. Inspect the existing `audit` schema before deciding whether to reuse, adapt, or create them. The audit trail documents the operation and does not restrict justified deletion.
- Each destructive or modifying step records its evidence, rationale, exact operation, affected rows and keys, before/after row and distinct-key counts, metric impact, transaction outcome, reversibility/recovery source, SQL hash, execution timestamp, and validation result.
- Use one transaction per approved rule. A dry-run executes the proposed statements and rolls back, reporting transactional impact where PostgreSQL supports it. A write run commits only when its approval reference and audit record are present.
- AN9.00 remains a read-only inventory executed directly from Notebook 12 against the existing `oulad_an8_work` database. The notebook reads the canonical SQL file, enforces a read-only transaction and database identity check, captures six result sets, and persists a manifest plus hashed CSV evidence. Later review cells use the retained files without reconnecting to PostgreSQL. Transformation execution is notebook-orchestrated through the repository runner and uses a write-capable transaction with an explicit rollback-only dry-run mode and a strict `oulad_an8_work` database guard. PowerShell/Terminal output is not the evidence record; the dedicated notebook retains the runner transcript, manifest, validation output, and sanitized repository evidence.
- Every transformation has a stable rule ID, version, source definition, target grain, exclusion semantics, alternative rule, expected impact, and validation contract.
- Existing evidence is reused. Completed AN5–AN8 queries are not rerun merely to refresh documentation.
- Read-only inventory is distinct from transformation execution. AN9.00 authorizes no persistent change; each later transformation requires its own reviewed implementation package and explicit execution approval.

## 3. Evidence baseline and reconciliation controls

The following are historical verified controls from the completed analytical work. They are not new execution results from AN9.

| Control | Historical value | Interpretation |
|---|---:|---|
| Registered learner–presentation rows | 32,593 | Registration grain, not unique people |
| Distinct people | 28,785 | Person grain |
| Source VLE rows | 10,655,280 | Source multiplicity retained |
| Source-faithful clicks (R0) | 39,605,099 | Sum of source `sum_click` |
| R1 clicks | 38,343,063 | Sum of distinct click values within candidate-key groups |
| R2 clicks | 34,402,738 | Maximum click value within candidate-key groups |
| Five-column candidate-key groups | 8,459,320 | Candidate grouping, not a proven unique event grain |
| Pre-course VLE rows | 688,988 | Relative-day classification |
| In-course VLE rows | 9,966,292 | Relative days 0 through presentation length inclusive |
| Post-course VLE rows | 0 | Historical P3.08 partition |
| Assessment result rows | 173,912 | Result-row grain |
| Candidate known-due assessment opportunities | 229,057 | Candidate opportunity denominator, not an approved KPI |
| All recorded assessment result rows in P3.09 | 171,047 | Different population/grain from opportunities |
| P3.13 validation | 30/30 PASS | P3.13 evidence-level validation only |

The arithmetic difference between 229,057 candidate opportunities and 171,047 recorded result rows is not a missing-result count and is not join fan-out. P3.13 independently reconciled the candidate opportunity count and reported zero join fan-out.

### 3.1 Assessment score-state reconciliation

The 173,912 assessment result rows partition into four mutually exclusive score/transfer states:

- banked / transferred result: 1,909;
- non-banked missing score: 172;
- non-banked observed zero: 328;
- non-banked valid non-zero score: 171,503.

The 18 non-banked `date_submitted = -1` sentinel cases are a separate temporal-status dimension and must not be added as a fifth score-state slice. The total 1,927 values of -1 comprise 1,909 banked and 18 non-banked records.

### 3.2 Withdrawal and date evidence

- `final_result = 'Withdrawn'`: 10,156 learner–presentation outcomes. Reports must call this **recorded final withdrawal outcome**, not an administrative unregistration fact.
- Among these, 10,063 have an unregistration date and 93 do not.
- Nine records have a Fail outcome and a non-null unregistration date.
- In AN3.02, 87 of the 93 withdrawal outcomes without a date are in 2014J: CCC 28, FFF 24, DDD 16, BBB 13, EEE 4, and GGG 2. This is distinct from the 87 cases with a greater-than-90-day gap among the 552 P3.11 temporal conflicts.
- P3.11 contains 1,521 result rows: 969 submitted on/before recorded withdrawal and 552 after it. These are date conflicts, not proof that either date is wrong.

### 3.3 VLE cohort states

The 32,593 registered learner–presentation rows partition into:

- 28,500 with recorded in-course VLE activity;
- 728 with pre-course-only activity;
- 3,365 with no VLE record in any observed window.

Absence of a VLE row is not evidence that no learning occurred. Recorded platform activity is not attendance, learning quality, or learning achievement.

### 3.4 AN9.00 — executed workspace inventory (2026-12-18)

**Execution evidence:** Run ID `20261218T222043328910Z`; database `oulad_an8_work`; PostgreSQL 18.6; read-only transaction `on`; runtime 0.489 seconds. Canonical SQL SHA-256: `242DD9292577C6B20962C9163CDF92F76B91AF97C92D6032302E363F17531831`. Published result-set row counts: 1, 8, 7, 43, 0, 0; all six CSV hashes match the sanitized public manifest.

| Area | Verified result | Design consequence |
|---|---|---|
| `source_ref` | Seven permanent tables; 43 nullable TEXT columns | Preserve source values; use explicit guarded casts |
| `working` | Schema exists; zero relation objects | No working tables to reuse |
| `audit` | Schema exists; zero relation objects | First approved rule must bootstrap audit register and step log transactionally |
| `derived` | Schema exists; zero relation objects | No derived objects to reuse |
| `public` | Zero relation objects | Do not rely on public-schema objects |
| Constraints | Zero rows | Validate key uniqueness and join cardinality in every rule |
| Indexes | Zero rows | Inspect plans/runtime before any index proposal |

The seven `source_ref` relations are `assessments`, `courses`, `student_assessment`, `student_info`, `student_registration`, `student_vle`, and `vle`. All 43 columns are `text`, nullable, with no defaults or column comments.

PostgreSQL `reltuples` estimates: assessments 206; courses -1 (no statistics); student_assessment 173,912; student_info 32,593; student_registration 32,593; student_vle 10,656,692; vle 6,364. These are estimates, not exact counts. The `student_vle` estimate is 1,412 above the historical exact count 10,655,280; this does not establish changed rows. AN9.00 did not run exact row-count queries.

The current role has schema USAGE and CREATE privileges; these describe capability, not approval. Search path `"$user", public` excludes `source_ref`, so C9 SQL must schema-qualify source relations.

**Manifest provenance limitation:** execution-time metadata records branch `feat/an9-controlled-semantic-cleaning`, Git HEAD `bfc0108`, and `git_worktree_clean = false`; this is not a clean commit-level provenance claim. The SQL fingerprint and public CSV hashes are independently validated. The public identity CSV and manifest were later sanitized to omit the database login identifier; the original local manifest remains private.

**Disposition:** AN9.00 is reviewed and closed as an inventory gate. No source data or persistent object was modified. C9.04 design may proceed; write execution remains separately gated.
## 4. Transformation rule register

### C9.04 — Presentation temporal foundation

**Purpose:** establish one versioned relative-time interpretation shared by registration, assessment, and VLE representations. The implementation package is `sql/07_an9_cleaning/01_c9_04_presentation_time_anchor.sql` (version 1.0.0). Its rollback-only dry-run passed on 2026-12-23; the transaction was rolled back, so no anchor or audit object was persisted. Persistent write execution remains unapproved.

- Create a presentation anchor reference for 2013B, 2013J, 2014B, and 2014J using the documented approximate month anchors: 2013B = 2013-02-01; 2013J = 2013-10-01; 2014B = 2014-02-01; 2014J = 2014-10-01.
- These are approximate analytical anchors, not verified official course start dates.
- Retain original relative-day values unchanged.
- Store `anchor_rule`, `rule_version`, and `is_estimated`.
- Preserve temporal classes `PRE_COURSE`, `IN_COURSE`, `POST_COURSE`, `UNKNOWN`, `SENTINEL`, and `UNRESOLVED` as applicable to each source field.
- The in-course interval is relative day 0 through presentation length L, inclusive.
- Do not turn -1 into a calendar date or ordinary relative day.
- Small dimensions and facts may carry `estimated_calendar_date`; the large VLE fact should carry `estimated_month` only. Do not join daily external events to estimated dates.
- Sensitivity to a mid-month anchor may be documented as optional and must not silently replace the baseline anchor.
- The first C9.04 transaction bootstraps `audit.cleaning_rule_register` and `audit.cleaning_step_log` because AN9.00 found the `audit` schema empty. It creates `working.presentation_time_anchor` at one row per presentation code, validates all 22 source module-presentations map to the four anchors, and records the rule and execution.
- The three primary keys in the new audit/anchor tables create supporting unique indexes. They apply only to newly created control/reference tables; no source-table index is proposed. These persistent DDL effects require explicit write approval after a successful rollback-only dry-run.
- The SQL refuses to run if its target tables already exist, the source course grain differs from the validated 22-row baseline, or the observed presentation-code domain differs from the four expected codes. The runner also rejects blank approval references and the reserved `DRY_RUN_NOT_APPROVED` sentinel in write mode.

**Acceptance:** all four anchors are present, original relative days are preserved, sentinel and unknown states remain distinct, and temporal classifications reconcile to historical P3.02/P3.08 evidence.

**Dry-run evidence (2026-12-23):** run ID `20261223T004619428773Z`; database `oulad_an8_work`; outcome `DRY_RUN_ROLLED_BACK`; one result row; runtime 0.863 seconds. Validation returned four anchor rows, 22 source course rows, zero source rows without an anchor, 22 mapped module-presentations, `PASS`, and `source_ref_modified = false`. The public manifest is retained under `reports/evidence/C9_04/20261223T004619428773Z/`. It references `result_set_01.csv`; the CSV must be verified locally against the manifest hash before the evidence package is considered fully published. The dry-run does not create persistent database objects and does not authorize write mode.

**Dependency clarification:** C9.04's anchor table was created only inside the rolled-back transaction and is not available for subsequent queries. C9.01 read-only profiling may proceed directly from the source relative-day offsets and `module_presentation_length`; it must not assume a persisted anchor or convert relative days to calendar dates. Any persistent C9.01 representation must separately satisfy the temporal-foundation dependency before commit.

### C9.01 — Registration and withdrawal semantics

**Purpose:** separate outcome labels from administrative registration dates.

- Retain the 45 missing registration dates as NULL.
- Exclude unknown registration dates only from measures that require a valid exposure interval; do not remove the learner–presentation row from the cohort.
- Represent the administrative date/outcome relationship using distinct statuses: withdrawn outcome with date (10,063), withdrawn outcome without date (93), Fail outcome with date (9), and other combinations.
- Use the label **recorded final withdrawal outcome** for `final_result = 'Withdrawn'` (10,156).
- Restrict withdrawal-timing calculations to records with a valid date basis.
- Preserve 87/93 in 2014J with the explicit AN3.02 context; never conflate it with 87/552 greater-than-90-day conflicts.

**Acceptance:** outcome and administrative-date counts remain separate; missing dates remain NULL; exposure denominators identify exclusions explicitly.

### C9.02 — Assessment opportunity, result, and timing states

**Purpose:** represent opportunity, current result, transfer, score, and timing as separate dimensions.

Canonical opportunity grain: `(code_module, code_presentation, id_assessment, id_student)`.

Historical controls:
- 323,925 total candidate opportunities under the full opportunity definition;
- 229,057 candidate opportunities linked to assessments with known due dates;
- 171,047 recorded result rows in the P3.09 population;
- 173,912 rows in the separate P3.08 assessment-result baseline.

These counts must not be interchanged. The precise population and join path are recorded with each output.

Use separate fields such as `opportunity_status`, `result_status`, `score_status`, `transfer_status`, and `timing_status`. Their exact enumerations must be documented against the existing P3.09/P3.13 source evidence before transformation SQL is approved; do not collapse orthogonal states into a single status.

Rules:
- Keep 1,909 transferred/banked results represented but outside current participation and timing metrics.
- Keep 18 non-banked -1 values as `UNRESOLVED_SENTINEL`; do not count them as current submissions or timing observations.
- Preserve 130 other negative submission-day values as pre-course submissions. Historical P3.10 established that all 130 occurred after registration; retain the original values.
- A numeric zero is a valid observed score (329 overall result rows); NULL is missing (173 overall result rows).
- Keep 552 post-withdrawal-date submissions as flagged conflicts; do not delete or overwrite them.
- Threshold 40 is a labelled sensitivity scenario, not a universal grading rule.
- Ten known-due exam items in EEE, FFF, and GGG have no recorded result; exclude them from performance claims and report their opportunity context separately.
- Eleven exams have no recorded due date. Keep due date NULL. `exam_timing_convention` may be retained as source-context metadata only; it must not create a date or enter lateness calculations.
- Retain raw CMA/TMA deadline differences, but do not publish CMA lateness as a behavioural interpretation until deadline semantics are established.

**Acceptance:** opportunity and result grains reconcile independently; banked, missing, zero, non-zero, sentinel, and conflict states remain distinct; denominators are explicit.

### C9.03 — Recorded VLE activity representation

**Purpose:** preserve source multiplicity while enabling controlled activity analysis.

The five-column `student_vle` grouping is a candidate analytical key, not a proven unique event key. Use three alternative click scenarios:

- R0: sum of all source `sum_click` values in the candidate-key group;
- R1: sum of distinct `sum_click` values in the group;
- R2: maximum `sum_click` value in the group.

The grouped representation should contain:
`n_source_rows`, `clicks_r0`, `clicks_r1`, `clicks_r2`, and `n_distinct_click_values`, plus a group classification (single row, repeated identical values, repeated conflicting values).

Historical controls: 10,655,280 source rows; 8,459,320 candidate-key groups; R0 39,605,099; R1 38,343,063; R2 34,402,738.

R0/R1/R2 are alternative calculations, not confidence bounds or competing truths. Do not label R2–R0 a confidence interval or a range of true activity. These scenario definitions do not themselves authorize row deletion; any separate filtering or deletion must be specified and justified by its own cleaning rule. Do not materialize a duplicate full R0 copy unless a later operational requirement justifies it.

The registered learner–presentation activity states remain mutually exclusive: in-course activity 28,500; pre-course-only activity 728; no VLE record 3,365.

The derived daily/site activity fact must include `temporal_phase` so that pre-course, in-course, post-course, unknown, and sentinel records cannot be silently mixed. For the large activity representation, use `estimated_month`, not an estimated day-level calendar date.

Primary descriptive activity measures: recorded activity presence/coverage, distinct active days, and distinct resource breadth. Click totals remain secondary and scenario-labelled.

**Acceptance:** source row multiplicity reconciles through `n_source_rows`; R0/R1/R2 totals match the historical controls under identical definitions; temporal phase and cohort-state partitions reconcile.

### C9.05 — Learner profile semantics

**Purpose:** preserve source categories and support careful subgroup analysis.

Retain original categories for `gender` (F/M), `age_band` (0-35, 35-55, 55<=), `disability`, `region`, `highest_education`, and `imd_band`. Retain 1,111 missing IMD values as an explicit missing category, not an imputed band.

For analytical grouping:
- previous attempts may be grouped as 0, 1, 2, and 3+ while preserving the original count;
- studied credits may be banded for display while preserving the source value, including the observed upper value 655;
- add an explicit age-band ordering column without changing source labels.

Interpretation limits:
- age bands are broad source categories, not exact ages or developmental stages;
- F/M are the source's recorded categories, not a comprehensive measure of gender identity;
- highest education means prior education, not the current course level;
- studied credits represent recorded study volume, not a direct measure of course difficulty;
- no causal, ability, discrimination, or fairness claim is supported by these descriptive categories.

AN8.36 already provides eight profile dimensions and final-outcome distributions by presentation. It is a baseline for final outcomes only; it does not provide assessment participation or VLE engagement by profile. Do not rerun AN8.36 merely to recreate its existing output.

**Acceptance:** original categories and NULL states are retained; any grouped field is accompanied by its source value and explicit rule.

### C9.06 — Integrated learner–presentation representation

**Purpose:** integrate profile, registration, activity, assessment, and outcome data without changing their native denominators.

- Target grain: one row per registered learner–presentation (32,593 historical rows).
- Do not use inner joins that remove registered learners.
- Keep person grain distinct from learner–presentation grain (28,785 people vs 32,593 registrations).
- Add `first_registration_flag` to support a sensitivity analysis using only each person's first observed registration.
- The first-registration rule must be deterministic and documented. Order using the approved presentation anchor; resolve ties with stable module/presentation identifiers. Retain the original registration rows and flag rather than filtering them.
- Keep opportunity-level participation measures at opportunity grain. A learner-level participation measure must have its own explicit numerator, denominator, and aggregation rule.
- Keep the VLE cohort states separate from temporal activity phases.

**Acceptance:** 32,593 learner–presentation rows reconcile; no registered row is lost; one-to-many assessment and activity relationships are aggregated before joining to the learner–presentation fact; first-registration flags reconcile to the person population.

### C9.07 — Reconciliation and educational subgroup analysis

**Purpose:** test the integrated representation and answer the educational questions that have not yet been answered in the retained evidence.

Use the matrix:

**Learner characteristics × recorded behaviour × recorded outcomes × presentation context**

New subgroup outputs:
- final outcomes and recorded withdrawal outcomes by gender and age band;
- assessment opportunity participation by gender and age band;
- recorded VLE activity coverage, active days, and resource breadth by gender and age band;
- selected comparisons by prior education, previous attempts, disability, region, and IMD where cell sizes permit;
- presentation-specific comparisons first, followed by carefully defined summaries across the 22 presentations.

AN8.36 is the baseline for final outcomes across eight profile dimensions. It does not contain participation or VLE activity. AN9 must add those missing relationships rather than repeat the existing profile-outcome distribution.

Comparison rules:
- perform comparisons within each module-presentation before any pooled summary because learner composition differs across presentations;
- report percentage-point differences for rates;
- use Cliff's delta for activity-distribution differences, with confidence intervals using the established AN7 approach and an explicit repeated-learner treatment;
- report the unweighted median presentation-level difference and a registration-volume-weighted pooled estimate as a sensitivity comparison;
- for gender/age intersections, identify small cells before interpreting or displaying results;
- assessment participation denominator is assessment opportunities (not distinct learners) unless a separate learner-level measure is explicitly defined;
- run first-registration-only sensitivity using `first_registration_flag`.

Cell policy:
- fewer than 10: suppress;
- 10–29: internal exploratory only, not ranked and not presented as a strong finding;
- apply complementary suppression to prevent arithmetic back-calculation;
- this is a cautious internal reporting policy, not a legal privacy guarantee.

**Acceptance:** all reported rates show numerator and denominator; repeated learners and presentation mix are addressed; suppressed cells cannot be reconstructed from displayed totals; findings remain descriptive and non-causal.

## 5. Historical educational evidence: use, limits, and provenance

The following figures were derived from retained AN7/AN8 outputs and are historical reference values, not newly executed AN9 results. AN9 must record each source file, grain, numerator, denominator, aggregation method, and any limitation when reusing them.

| Finding | Historical reference | Provenance / limitation |
|---|---:|---|
| Withdrawn cohort without in-course VLE activity | 35.7% | Derived as 1 − 64.3%; 64.3% is the ratio of summed `with_in_course_vle_activity` to summed `registered_student_presentations` for Withdrawn rows in `p308_baseline_by_presentation_outcome.csv` |
| Registrations with pre-course activity | 23,809 (about 73%) | AN7 report Section 4; registration grain, not unique people |
| Mean in-course active days by outcome | Distinction 104.8; Pass 82.9; Fail 30.6; Withdrawn 14.0 | Weighted by registered learner–presentation counts from `mean_in_course_active_days` in the P3.08 baseline; includes zero-activity registrations |
| Success by previous attempts | 49.3% for 0; 34.6% for 1 (1,140 / 3,299); 28.4% for 2 (192 / 675); 24.2% for 3+ | AN3.07 historical pooled values; exploratory until recomputed within presentations |
| Success by prior education | 65.5% postgraduate; 56.2% university; 52.0% A-level; 38.9% below A-level; 29.7% no formal education | AN3.07 historical pooled values; no-formal-education group n=347; exploratory until presentation-specific comparison |
| TMA/CMA recorded scores >=40 | 94.6% / 97.6% | `p313_result_set_02.csv`; among recorded results only; threshold 40 is a sensitivity scenario |
| TMA/CMA opportunities without current result | 22.7% / 24.8% | `p313_result_set_02.csv`; denominator is assessment opportunities, not learners |
| CCC TMA opportunities without current result | 38.1% | `p313_result_set_02.csv`; opportunity grain |

Never describe these results as proving that the issue is participation rather than ability. Separate (a) whether an opportunity has a current result and (b) the score distribution among the selected subset with a recorded result.


### 5.2 Early engagement, registration timing, and activity coverage

**Question:** Which learner–presentations have no recorded in-course activity, and how do registration timing and pre-course activity relate to later recorded participation and retrospective outcomes?

**Historical evidence:** 23,809 registrations (about 73%) had pre-course activity. Within the recorded Withdrawn outcome group, 35.7% had no recorded in-course VLE activity, derived from the P3.08 outcome baseline. These are registration-level observations, not proof of learning or non-learning.

**Proposed educational experiment:** pilot an early orientation and platform-navigation resource, with an optional check-in, for a clearly defined cohort. Evaluate reach, subsequent recorded in-course activity coverage, active days, and assessment-opportunity participation against a comparable presentation/cohort or a pre-specified phased rollout. Do not use absence of VLE records as an automatic risk label.

### 5.3 Recorded activity patterns and retrospective outcomes

**Question:** Are active days and resource breadth associated with final outcomes within each module-presentation, and does the pattern persist under the approved R0/R1/R2 click scenarios?

**Historical evidence:** AN7 found lower active-day rates and resource breadth among Fail than Pass/Distinction groups in all 22 presentations at L28, L56, and L84. Active-day rate generally showed stronger median presentation-level associations. These are observational associations, not causal effects. Click totals remain sensitive to unresolved source repetition.

**Proposed educational experiment:** test a low-stakes, learner-controlled study-planning prompt or resource-discovery guide. Evaluate changes in active-day distribution, resource breadth, and opportunity participation separately; do not optimize raw click totals or claim that more clicks mean more learning.

### 5.4 Assessment opportunity participation and result states

**Question:** How does the presence of a recorded current result vary by assessment type, presentation, and learner subgroup, after separating opportunity eligibility, transferred results, unresolved sentinels, missing scores, and observed zero scores?

**Historical evidence:** P3.13 reports TMA/CMA opportunities without a current result of 22.7% and 24.8%, respectively, and 38.1% for CCC TMA opportunities. Among recorded results, 94.6% of TMA and 97.6% of CMA scores were at least 40; this is a selected result-bearing population and threshold 40 is only a sensitivity scenario. The denominators are assessment opportunities, not unique learners.

**Proposed educational experiment:** review the assessment instructions, scheduling, and learner-facing submission guidance for assessment groups with persistently high no-current-result shares. Pilot a clearer reminder or submission-navigation intervention and evaluate opportunity-level participation separately from score distributions among recorded results. Do not call the opportunity/result difference a missing-submission count without matching grains and eligibility rules.

### 5.5 Previous attempts and recorded outcomes

**Question:** How do final outcomes vary by previous-attempt count within each presentation, and are pooled patterns robust to repeated learners and course mix?

**Historical evidence:** AN3.07 pooled success references are 49.3% for zero previous attempts, 34.6% for one attempt (1,140 / 3,299), 28.4% for two attempts (192 / 675), and 24.2% for three or more attempts. These are pooled, unadjusted student–presentation rates and must remain exploratory until presentation-specific analysis and repeated-learner sensitivity are completed.

**Proposed educational experiment:** pilot an optional refresher or study-skills support pathway for repeat-attempt learners, based on stated learning needs rather than an assumed ability deficit. Evaluate participation, assessment opportunity completion, and outcomes within presentation, with prior-attempt groups reported separately and small cells suppressed.

### 5.6 Prior education and study context

**Question:** How do outcomes and recorded participation vary by prior education and study volume within comparable module-presentations?

**Historical evidence:** AN3.07 pooled success references are 65.5% postgraduate, 56.2% university, 52.0% A-level, 38.9% below A-level, and 29.7% for no formal education (n=347). These are descriptive pooled values; the smallest group is especially sensitive to presentation mix and cell size. studied_credits represents recorded study volume, not course difficulty.

**Proposed educational experiment:** co-design optional bridging materials and subject-orientation resources with learners who request them. Evaluate uptake and subsequent opportunity participation/outcomes within presentation. Do not treat prior education as a proxy for ability or prescribe support solely from demographic categories.

### 5.7 Gender, age, disability, and socioeconomic context

**Question:** Within each presentation, do recorded outcomes, assessment opportunity participation, and VLE activity coverage differ across the source profile categories, and are any observed differences stable under first-registration sensitivity?

**Historical evidence:** AN2.04 already provides gender, age-band, and disability distributions by presentation; AN8.36 provides final-outcome distributions across eight profile dimensions. Neither is a substitute for the missing gender/age participation and engagement analysis. Age bands are broad categories; the source gender categories are F/M; missing IMD values remain explicit. No fairness, discrimination, or causal conclusion follows from descriptive differences.

**Proposed educational experiment:** evaluate accessibility and learner-choice improvements—such as alternative resource formats, clearer navigation, and optional support routes—through voluntary uptake and within-presentation participation measures. Do not target, rank, or automatically flag individuals by gender, age, disability, region, or IMD.

### 5.8 AN9-A / AN9-B / AN9-C comparison framework

- **AN9-A — Source-faithful baseline:** retain the original source representation and the historical R0/NULL/zero/sentinel distinctions.
- **AN9-B — Validated working representation:** calculate the same defined measures from approved, versioned, lineage-preserving representations.
- **AN9-C — Educational impact comparison:** identify which estimates change, remain stable, or become more interpretable after each approved transformation.

Where possible, hold cohort, grain, denominator, presentation, time window, and metric definition constant. If any dimension changes, report it as a distinct comparison and do not attribute the difference solely to cleaning.

### 5.9 Metric and transformation contract — required fields

Every metric or transformation record must carry these 14 documented field groups:

1. Stable identifier, rule/metric version, and approval state.
2. Analytical purpose and business/educational question.
3. Source relations and source fields.
4. Source grain and candidate key.
5. Target relation/output and target fields.
6. Target grain and key contract.
7. Original-value preservation and lineage method.
8. Transformation or calculation logic, including scenario.
9. Population, eligibility, numerator, and denominator.
10. Time basis, window, and exposure definition.
11. NULL, zero, sentinel, transfer, and exception treatment.
12. Records/keys affected and before/after row and distinct-key counts.
13. Metric impact, alternative assumptions, and sensitivity results.
14. Validation evidence, rebuild/rollback method, reviewer, and approval decision.

### 5.10 Risk register and open decisions

| Risk / open decision | Consequence | Control or required decision | Status |
|---|---|---|---|
| Empty analytical schemas | Incorrect assumption about reusable objects | AN9.00 confirms working/audit/derived exist but contain zero relation objects; bootstrap audit tables transactionally in the first approved rule | Resolved for inventory; bootstrap design required |
| Approximate presentation anchors | Calendar-date bias | Preserve relative days; flag estimates and prohibit day-level external joins | Rule proposed; review required |
| Repeated VLE candidate keys | Click totals depend on scenario | Retain R0/R1/R2 and group lineage; no universal deduplication | Open semantic limitation |
| Banked-result meaning | Participation may be misclassified | Keep separate as transferred result pending source wording verification | Open |
| date_submitted = -1 | Invalid temporal arithmetic | Retain as unresolved sentinel, outside timing calculations | Rule proposed |
| Opportunity/result grain mismatch | False missing-result rates | Publish separate denominators and matched eligibility only | Mandatory control |
| Repeated learners across presentations | Understated uncertainty / course-mix bias | Presentation-specific estimates and first-registration sensitivity | Mandatory control |
| Small subgroup cells | Disclosure and unstable estimates | Suppression below 10; 10–29 exploratory only; complementary suppression | Mandatory control |
| P3.13 header says five result sets; execution returned six | Documentation drift | Correct only in a versioned new SQL revision; preserve executed SQL fingerprint | Documentation debt |
| AN11 identifier changes meaning | Historical report references may be misread | Preserve historical labels; update only explicitly approved current-roadmap prose | Open until map review |

### 5.11 AN9 closure criteria

AN9 is complete only when all of the following are evidenced:

1. AN9.00 inventory is reviewed and its manifest, six result sets, and repository provenance are validated.
2. Actual schema/object reuse decisions are recorded; no object is assumed to exist.
3. Every approved C9 rule has a versioned specification and explicit approval.
4. Source lineage and original values remain recoverable.
5. Source and target grains, keys, join cardinality, row counts, and distinct-key counts reconcile.
6. NULL, zero, sentinel, transfer, date-conflict, and exception populations are quantified and documented.
7. Before/after metric impacts and AN9-A/B/C comparisons are reproducible.
8. Presentation mix, repeated learners, denominator changes, and small-cell controls are addressed.
9. Educational findings remain descriptive; proposed interventions are framed as experiments with measurable evaluation plans.
10. Rebuild/rollback procedures and unresolved limitations are documented.
11. The final educational report and progress ledger agree with the validated evidence.
12. The three acceptance gates—engineering integrity, semantic correctness, and educational interpretability—pass.

AN9 closure does not itself approve AN10 production metrics. Each metric still requires its own approval under the downstream metric-contract phase.


## 6. Acceptance gates

Every derived output must pass three gates, in order.

### Gate 1 — Engineering integrity
- correct and documented grain;
- join cardinality and key uniqueness verified;
- row counts and cohort preservation reconciled;
- numerator/denominator and missingness accounted for;
- source lineage retained;
- no unintended fan-out or loss.

### Gate 2 — Semantic correctness
- NULL, zero, sentinel, banked/transfer, negative-day, missing-date, and conflict states remain distinct;
- transformations are versioned and reversible through retained source values and flags;
- temporal classifications follow one approved anchor rule;
- scenario assumptions are labelled and alternatives remain available.

### Gate 3 — Educational interpretability
- denominator and time basis explicit;
- comparisons stratified by presentation before pooling;
- repeated people addressed;
- small cells suppressed with complementary suppression;
- no causal, ability, attendance, teacher-effect, or fairness claims beyond the data.

A failed gate blocks downstream promotion. A REVIEW state must be explained and cannot be silently treated as PASS.

## 7. Proposed database outputs — not yet created or approved

The following are proposed designs informed by the completed AN9.00 inventory; none has been created or approved for database execution:

- `audit.cleaning_rule_register` — proposed PostgreSQL table in the existing `audit` schema; one record per rule/version, including purpose, evidence, source/target grain, operation class, expected impact, alternatives, and approval state.
- `audit.cleaning_step_log` — proposed PostgreSQL table in the existing `audit` schema; one record per execution step, including execution ID, rule/version, approval reference, SQL hash, dry-run/write mode, affected rows and keys, before/after counts, transaction outcome, metric impact, recovery source, and validation status.
- `working.presentation_time_anchor`
- typed working representations for registration, assessment opportunities/results, learner profile, and VLE activity
- `audit.transform_register`
- `audit.rule_impact`
- `audit.build_manifest`
- `derived.dim_presentation`
- `derived.dim_learner_presentation`
- `derived.fact_vle_student_site_day`
- `derived.fact_learner_engagement`
- `derived.fact_assessment_opportunity`
- `derived.fact_learner_assessment_summary`
- `derived.mart_educational_indicators`

No object above is claimed to exist. The actual schema inventory determines whether these names or existing objects should be reused, revised, or avoided.

## 8. Proposed repository artifacts

Initial AN9 repository package:
- `docs/AN9_controlled_semantic_cleaning_plan.md` — phase scope, evidence baseline, semantic rules, gates, execution order, and glossary.
- `docs/AN9_renumbering_impact_map.md` — classification of legacy AN9/AN10 references; it does not rewrite historical records.
- `sql/07_an9_cleaning/00_an9_continuity_inventory.sql` — canonical read-only catalog inventory.
- `sql/07_an9_cleaning/01_c9_04_presentation_time_anchor.sql` — C9.04 v1.0.0 transaction; rollback-only dry-run executed and validated PASS on 2026-12-23; no persistent write committed.
- `scripts/run_an9_transform.py` — separate write-capable executor for one versioned C9 rule per transaction. It fixes the target database to `oulad_an8_work`, requires explicit INSERT statements into both audit tables in rule SQL, supports rollback-only `dry-run`, and blocks persistent writes unless an approval reference and `--confirm-write` are supplied.
- `notebooks/12_an9_controlled_cleaning.ipynb` — canonical AN9.00 execution, evidence-retention, review, and reconciliation notebook. It reads the canonical SQL file, executes it in a read-only transaction after explicit notebook authorization, saves all six result sets and a hashed manifest, then reviews the retained files without reconnecting to PostgreSQL.

After C9.04 rollback-only dry-run validation, evidence publication review, and separate explicit write approval:
- C9.04–C9.07 canonical SQL under `sql/07_an9_cleaning/` (with C9.01–C9.03 sequenced as specified in Section 10);
- extensions to the guarded runner for individually authorized query IDs;
- `notebooks/13_an9_educational_findings.ipynb` for subgroup analysis using validated curated outputs;
- reviewed evidence under `reports/evidence/AN9_*/`;
- `reports/AN9_educational_findings_and_recommendations.md`;
- updates to the existing analysis log, progress ledger, architecture, data dictionary, and roadmap documents.

Notebook 12 is the working evidence and reconciliation record for this phase, not a substitute for canonical SQL or an authorization to create database objects. Notebook 13 remains downstream and is not part of the initial inventory gate.

## 9. Roadmap and numbering

The proposed future sequence is:
- AN9 — Controlled Semantic Cleaning and Educational Analysis.
- AN10 — Metric Contracts and Curated Reporting Outputs.
- AN11 — Power BI.
- AN12 — Final Analytical Report.
- AN13 — Separate Data Science / Machine Learning phase.

The current repository still contains historical references that identify AN9 as Power BI and AN10 as predictive readiness. Do not globally replace these references. The impact map classifies each occurrence as historical evidence, a current roadmap statement, or a future reference requiring a controlled update. The new sequence becomes authoritative only after the impact map is reviewed and approved.

## 10. Execution order and change control

1. AN9.00 read-only continuity inventory — EXECUTED and REVIEWED on 2026-12-18.
2. Review actual schemas/objects and the renumbering impact map — COMPLETED for AN9.00 catalog evidence.
3. C9.04 v1.0.0 — rollback-only dry-run EXECUTED and VALIDATED (PASS) on 2026-12-23; transaction rolled back; no persistent write approved. Verify publication of the single referenced result CSV against the public manifest before closing the evidence package.
4. C9.01 read-only registration/withdrawal semantic profiling — NEXT. Use relative-day offsets and presentation lengths directly; do not assume a persisted C9.04 anchor. Keep any persistent transformation separately gated.
5. Approve C9.02 assessment semantics.
6. Approve C9.03 VLE representation.
7. Approve C9.05 learner profile.
8. Approve C9.06 integrated learner–presentation representation.
9. Approve and execute C9.07 reconciliation/subgroup analysis.
10. Review Notebook 13 and the educational report.
11. Close AN9 before beginning AN10 metric contracts.

No transformation SQL, persistent DDL/DML, indexes, or derived database objects may be executed until the specific implementation package has been reviewed and explicitly approved. Creating the planning branch and these initial text artifacts does not authorize database changes.

## Appendix A — Working glossary (English / Arabic / French)

| English term | العربية | Français | Operational meaning |
|---|---|---|---|
| Learner–presentation | تسجيل متعلم في عرض دراسي | Inscription d’un apprenant à une présentation de cours | One learner's registration in one module presentation; not a unique person |
| Recorded VLE activity | نشاط مسجل على المنصة | Activité enregistrée sur la plateforme | Platform records only; not proof of learning or attendance |
| Activity coverage | تغطية النشاط المسجل | Couverture de l’activité enregistrée | Share of registrations with recorded activity under a stated window |
| Active days | أيام ظهر فيها نشاط مسجل | Jours avec activité enregistrée | Distinct days with platform records; not attendance days |
| Resource breadth | اتساع الموارد التي ظهر الوصول إليها | Diversité des ressources consultées | Distinct resources with recorded activity; not learning quality |
| Assessment opportunity | فرصة تقييم | Occasion d’évaluation | Candidate learner-assessment record under an explicit eligibility rule |
| Current result | نتيجة حالية مسجلة | Résultat courant enregistré | Result represented as current under the documented transfer rules |
| Banked / transferred result | نتيجة منقولة | Résultat transféré | Source result identified as transferred; final wording must match source documentation |
| Missing score | درجة مفقودة | Note manquante | NULL score; distinct from numeric zero |
| Observed zero score | درجة صفرية مسجلة | Note nulle observée | Explicit numeric zero |
| Recorded final withdrawal outcome | نتيجة نهائية مسجلة بالانسحاب | Résultat final enregistré « Withdrawn » | Final outcome category, not an administrative date |
| Unregistration date | تاريخ إلغاء التسجيل | Date de désinscription | Administrative date field, kept separate from final outcome |
| Pre-course activity | نشاط مسجل قبل العرض الدراسي | Activité enregistrée avant la présentation | Activity with relative day below zero |
| In-course activity | نشاط مسجل داخل العرض الدراسي | Activité enregistrée pendant la présentation | Activity from day 0 through presentation length inclusive |
| Post-course activity | نشاط مسجل بعد العرض الدراسي | Activité enregistrée après la présentation | Activity after the defined presentation window |
| First registration | أول تسجيل مرصود | Première inscription observée | First learner–presentation registration under the approved deterministic ordering |
| Small-cell suppression | حجب الخلايا الصغيرة | Masquage des petites cellules | Internal disclosure-control rule with complementary suppression |
| Descriptive association | ارتباط وصفي | Association descriptive | Observed relationship; not a causal effect |
| Prior education | التعليم السابق | Niveau d’études antérieur | Source highest-education category; not current course level |
| Study volume (credits) | حجم الدراسة المسجل (بالاعتمادات) | Volume d’études enregistré (crédits) | Recorded credit load; not a direct difficulty measure |

## Appendix B — Evidence references

Canonical evidence and source definitions are retained in:
- `reports/evidence/AN8_P3_08/`
- `reports/evidence/AN8_P3_09/`
- `reports/evidence/AN8_P3_10_11/`
- `reports/evidence/AN8_P3_12/`
- `reports/evidence/AN8_P3_13/`
- `sql/04_analytics/AN8.36_student_profile_outcome_segments.sql`
- `notebooks/05_wo2_analytical_investigation.ipynb` (AN3.02 historical interpretation)
- `notebooks/11_an8_part3_semantic_analysis.ipynb`

The presence of a file is not evidence that its query was executed. Execution status is determined only by retained manifests and reviewed outputs.
