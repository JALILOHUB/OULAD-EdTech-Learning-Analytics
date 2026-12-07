# P3.10 and P3.11 Aggregated Evidence

This directory is populated by Notebook 11 from retained, hash-verified P3.10 and P3.11 result frames.

The export step does not connect to PostgreSQL and does not execute SQL.

## Generated files

- p310_registration_order_summary.csv — registration-order states by assessment type.
- p310_sentinel_by_presentation.csv — non-comparable minus-one sentinel counts by module, presentation, and assessment type.
- p311_timing_state_summary.csv — submission timing relative to recorded withdrawal by assessment type.
- p311_conflict_by_presentation.csv — temporal-conflict counts and shares by module and presentation.
- p311_gap_band_summary.csv — positive gaps grouped into 1–7, 8–30, 31–90, and more than 90 days.
- p311_score_state_summary.csv — missing, observed-zero, unparseable, and non-zero numeric score states.
- p311_validation_checks.csv — row-count, key, classification, and reconciliation checks.

## Interpretation limits

A submission recorded after withdrawal is a temporal-conflict flag, not proof of misconduct, system error, or cause.

The minus-one sentinel is not an actual submission day and is not converted to zero.

The single Exam conflict must not be generalized.

Missing scores and observed zero scores remain separate. Non-zero numeric scores are not independently validated against a permitted score range by this export step.

Case-level exports and execution manifests remain local under outputs/an8/. No learner identifiers are exported.

Run the evidence-export section in Notebook 11 to generate the CSV files from the local retained frames.
