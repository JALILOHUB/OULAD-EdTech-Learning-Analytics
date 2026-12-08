# P3.13 Assessment Opportunity and Score-State Evidence

**Execution:** Read-only SQL execution against `oulad_an8_work` on 6 December 2026 at 18:54:34 UTC (12.572 seconds). Six result sets were returned and retained. The Python-only export cell was subsequently executed locally; it does not connect to PostgreSQL or execute SQL.

## Result sets

The original analytical design expected five result sets:

1. Assessment-level known-due opportunities, result states, score states, and threshold-40 scenarios (195 rows).
2. Module-presentation/assessment-type opportunity roll-up (48 rows). Totals represent assessment opportunities, not unique learners.
3. Grouped profile of non-banked `-1` records, including score and registration/deadline context (13 rows).
4. Source-wide banked, score, and submission-day state distribution (9 rows).
5. Source totals, score/banked partitions, opportunity count, key check, and sentinel reconciliation (1 row).

A sixth result set was added as a join-cardinality control (1 row). It reports registration and `student_info` multiplicity, joined opportunity rows, distinct opportunity keys, and candidate-opportunity fan-out. It is a structural validation output, not an educational KPI or a separate chart target.

## Validation and reconciliation

The published validation report contains 30 checks: **30 PASS, 0 REVIEW, 0 FAIL**. It covers source totals, score-state partitions, assessment grain, sentinel reconciliation, opportunity roll-ups, join cardinality, cross-query reconciliation with P3.09, and aggregate-only publication safety.

- P3.09 `candidate_opportunity_denominator`: 229,057.
- P3.13 candidate opportunities: 229,057.
- P3.09 `all_recorded_result_rows`: 171,047.
- Joined opportunity rows: 229,057.
- Distinct opportunity keys: 229,057.
- Fan-out excess: 0.

The 171,047 result-row total and 229,057 candidate-opportunity denominator describe different populations. Their arithmetic difference of 58,010 is neither a missing-result count nor join fan-out.

## Interpretation limits

A score of zero is observed and valid; it belongs below 40. Missing scores, no result rows, banked transfers, and unresolved submission-day states are distinct. The all-valid-score rate includes unresolved negative-day results and differs from the non-negative-date-confirmed rate. The threshold is an analytical scenario, not a universal grading rule.

The 229,057 candidate opportunities remain a candidate analytical denominator, not an approved production KPI; eligibility semantics still require a metric contract. Registration and `student_info` multiplicity are assessed separately. No automatic deduplication is applied.

The first five result sets are the analytical interpretation and visualization targets. The sixth result set is a join-cardinality control only. No learner identifiers are exported.
