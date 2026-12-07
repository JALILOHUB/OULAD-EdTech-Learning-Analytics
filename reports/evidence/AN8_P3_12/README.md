# P3.12 Withdrawal-Conflict and Post-Withdrawal Activity Evidence

Five read-only result sets from oulad_an8_work. This export cell does not connect to PostgreSQL or execute SQL.

- Result set 1: exact P3.11 cohort reconciliation at result-row, learner-presentation, and distinct-student grains.
- Result set 2: retrospective final-result distribution at learner-presentation grain.
- Result set 3: post-withdrawal VLE activity summary by learner-presentation status and by module-presentation/status (single student_vle scan).
- Result set 4: conflict, non-conflict and mixed composition by module-presentation at learner-presentation grain.
- Result set 5: pre-day-zero withdrawal counts at result-row and learner-presentation grains.
- Validation: strict cohort, grain, and privacy checks.

A submission after recorded withdrawal is a temporal conflict, not proof that either date is wrong. VLE activity after the stored withdrawal day is recorded interaction, not proof of continued study or a corrected withdrawal date. VLE rows/clicks retain source-faithful repeated-row multiplicity. No learner identifiers are exported.
