# P3.09 — Assessment Opportunity and Temporal Evidence

This directory contains aggregate evidence generated from complete,
hash-verified P3.09 result exports.

The export process does not connect to PostgreSQL and does not execute SQL.

## Generated products

- p309_validation_checks.csv
- p309_assessment_catalogue.csv
- p309_score_state_summary.csv
- p309_timing_state_summary.csv
- p309_negative_day_summary.csv
- p309_minus_one_case_summary.csv
- p309_assessment_opportunity_reconciliation.csv
- p309_minus_one_registration_vs_due_summary.csv

## Interpretation limits

The candidate opportunity denominator remains provisional until the
complete eligible registration population is independently reconciled.

The -1 submission value is a sentinel state, not an actual submission day.

Banked results are historical context and must remain distinct from
current non-banked submissions.

The grouped negative-day output does not establish learner-level
registration-versus-submission ordering for the 130 cases below -1.

Missing scores and observed zero scores are distinct states.

A score threshold of 40 must not be reported as a validated pass count
without an explicit aggregation and denominator.

Detailed case-level exports and execution manifests remain local under
outputs/an8/part3/. Learner identifiers are not published.
