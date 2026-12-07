# P3.13 Assessment Opportunity and Score-State Evidence

Six read-only result sets from oulad_an8_work.

This export cell does not connect to PostgreSQL or execute SQL.

## Result sets

- Result set 1: Known-due assessment opportunities, result states,
  score states, and threshold-40 scenarios.
- Result set 2: Module-presentation/assessment-type roll-up.
  Totals represent assessment opportunities, not unique learners.
- Result set 3: Grouped profile of non-banked -1 records,
  including score and registration/deadline context.
- Result set 4: Source-wide banked, score, and submission-day
  state distribution.
- Result set 5: Source totals, score/banked partitions,
  opportunity count, key check, and sentinel reconciliation.
- Result set 6: Registration and student_info multiplicity,
  joined opportunity rows, distinct opportunity keys,
  and candidate-opportunity fan-out diagnostic.

## Validation

The published validation report contains 30 checks, all PASS. It checks
source totals, score-state partitions, assessment grain, sentinel
reconciliation, opportunity roll-ups, join cardinality, cross-query
reconciliation with P3.09, and aggregate-only publication safety.

The earlier REVIEW compared unlike measures. The P3.09 total of 171,047
is all_recorded_result_rows, while the P3.09 candidate_opportunity_denominator
and P3.13 candidate_opportunities both total 229,057. The P3.13 cardinality
diagnostic reports 229,057 joined rows, 229,057 distinct opportunity keys,
and zero fan-out. The legacy difference of 58,010 is not a missing-result
count or a join-fan-out measure.

PASS indicates a successful validation check. REVIEW requires interpretation;
FAIL blocks evidence export.

## Interpretation limits

A score of zero is observed and valid; it belongs below 40.

Missing scores, no result rows, banked transfers, and unresolved
submission-day states are distinct.

The all-valid-score rate includes unresolved negative-day results
and differs from the non-negative-date-confirmed rate.

The threshold is an analytical scenario, not a universal grading rule.

The 229,057 candidate opportunities reconcile across P3.09 and P3.13,
and no join fan-out was observed. The count remains a candidate analytical
denominator rather than an approved production KPI until its eligibility
semantics are captured in a metric contract.

A positive fan-out difference indicates excess joined rows relative
to distinct assessment-student opportunity keys.

Registration and student_info multiplicity must be interpreted
separately. No automatic deduplication is applied.

No learner identifiers are exported.
