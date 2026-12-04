# P3.08 Source-Faithful Educational Indicator Baseline

Generated from the current-hash, read-only P3.08 execution against oulad_an8_work.

## Files
- p308_baseline_by_presentation_outcome.csv — aggregate source-faithful activity, assessment-result, and score-state measures by module-presentation and retrospective final_result.
- p308_baseline_validation.csv — strict reconciliation against the registered cohort, source activity-row and click totals, temporal partitions, assessment-result totals, score states, and unresolved -1 submission-day count.

## Reconciliation contract
The aggregate must reconcile to 32,593 registered student-presentations, 10,655,280 activity rows, 39,605,099 recorded clicks, 688,988 pre-course rows, 9,966,292 in-course activity rows, zero after-course and unclassified rows, 173,912 assessment-result records, 173 missing scores, 329 observed zero scores, 173,410 nonzero scores, 1,927 unresolved -1 submission-day records, and zero other banked-state records. The banked-state and score-state partitions must each sum to all 173,912 result rows. Any failed check blocks export.

## Interpretation limits
final_result is retrospective, not an early-warning predictor. VLE rows and clicks describe recorded platform interaction, not learning itself. Pre-course rows are explicitly counted at relative_day < 0; after-course and unclassified rows remain separate. These are relative-day states, not calendar-date estimates. These outputs do not approve a KPI or cleaning rule. No learner identifiers are exported.
