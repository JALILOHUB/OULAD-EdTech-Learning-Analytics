-- [P3.12] Withdrawal-date conflict profile and post-withdrawal activity
-- Question: Do the 552 assessment results recorded after withdrawal represent a wider learner-presentation pattern, and is VLE activity also recorded after the withdrawal day?
-- Expectation: Reconcile the exact P3.11 cohort of 1,521 result rows; distinguish result-row, learner-presentation, and distinct-student counts; compare conflict-only, non-conflict-only, and mixed learner-presentations; aggregate VLE activity before joining it to avoid assessment-result fan-out.
-- Grain: Result 1 = cohort status; result 2 = final_result by learner-presentation status; result 3 = post-withdrawal VLE summary by status; result 4 = post-withdrawal VLE summary by presentation/status; result 5 = pre-day-zero withdrawal counts by result and learner-presentation grain.
-- Source: source_ref.student_assessment, assessments, student_registration, student_info, student_vle.
-- Safety: READ-ONLY SELECT. No source changes, deduplication, imputation, or learner-level exports. P3.11 filters are reproduced exactly. VLE source rows and clicks retain source-faithful R0 multiplicity; repeated student_vle keys are not deduplicated.
-- Runtime: HIGH; includes a bounded join from the 1,521-row P3.11 cohort to source_ref.student_vle. Run alone; do not run concurrently with another full student_vle scan.
-- Read as: A result submitted after recorded withdrawal is a date conflict, not proof that either date is wrong. VLE activity after withdrawal is recorded interaction after the stored withdrawal day, not proof of continued study or a corrected withdrawal date. Distinct people and learner-presentations are separate grains.

-- 1. Reproduce the exact P3.11 cohort and classify each learner-presentation.
WITH a AS (
    SELECT id_assessment, code_module, code_presentation, assessment_type,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT id_student, code_module, code_presentation,
           CASE WHEN BTRIM(date_registration) ~ '^-?[0-9]+$' THEN BTRIM(date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(date_unregistration)::INTEGER END AS unregistration_day
    FROM source_ref.student_registration
),
base AS (
    SELECT sa.id_assessment, sa.id_student, a.code_module, a.code_presentation,
           a.assessment_type, a.due_day, r.registration_day, r.unregistration_day,
           BTRIM(sa.date_submitted)::INTEGER AS submitted_day,
           CASE WHEN BTRIM(sa.date_submitted)::INTEGER <= r.unregistration_day
                THEN 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION'
                ELSE 'SUBMITTED_AFTER_UNREGISTRATION' END AS timing_state
    FROM source_ref.student_assessment sa
    JOIN a ON a.id_assessment = sa.id_assessment
    JOIN r ON r.id_student = sa.id_student
          AND r.code_module = a.code_module
          AND r.code_presentation = a.code_presentation
    WHERE BTRIM(sa.is_banked) = '0'
      AND BTRIM(sa.date_submitted) ~ '^[0-9]+$'
      AND a.due_day IS NOT NULL
      AND r.registration_day IS NOT NULL
      AND r.registration_day <= a.due_day
      AND r.unregistration_day IS NOT NULL
      AND r.unregistration_day < a.due_day
),
lp AS (
    SELECT code_module, code_presentation, id_student,
           COUNT(*)::BIGINT AS p311_result_rows,
           COUNT(*) FILTER (WHERE timing_state = 'SUBMITTED_AFTER_UNREGISTRATION')::BIGINT AS conflict_result_rows,
           COUNT(*) FILTER (WHERE timing_state = 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION')::BIGINT AS nonconflict_result_rows,
           MIN(unregistration_day)::INTEGER AS unregistration_day,
           CASE
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION')
              AND BOOL_OR(timing_state = 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION') THEN 'MIXED'
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION') THEN 'CONFLICT_ONLY'
             ELSE 'NONCONFLICT_ONLY'
           END AS learner_presentation_status
    FROM base
    GROUP BY code_module, code_presentation, id_student
)
SELECT
    CASE WHEN GROUPING(learner_presentation_status) = 1 THEN 'ALL' ELSE learner_presentation_status END AS learner_presentation_status,
    SUM(p311_result_rows)::BIGINT AS p311_result_rows,
    SUM(conflict_result_rows)::BIGINT AS conflict_result_rows,
    SUM(nonconflict_result_rows)::BIGINT AS nonconflict_result_rows,
    COUNT(*)::BIGINT AS learner_presentations,
    COUNT(DISTINCT id_student)::BIGINT AS distinct_students
FROM lp
GROUP BY GROUPING SETS ((learner_presentation_status), ())
ORDER BY learner_presentation_status;

-- 2. Retrospective final outcomes at learner-presentation grain, not result-row grain.
WITH a AS (
    SELECT id_assessment, code_module, code_presentation,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT id_student, code_module, code_presentation,
           CASE WHEN BTRIM(date_registration) ~ '^-?[0-9]+$' THEN BTRIM(date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(date_unregistration)::INTEGER END AS unregistration_day
    FROM source_ref.student_registration
),
base AS (
    SELECT sa.id_assessment, sa.id_student, a.code_module, a.code_presentation,
           CASE WHEN BTRIM(sa.date_submitted)::INTEGER <= r.unregistration_day
                THEN 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION'
                ELSE 'SUBMITTED_AFTER_UNREGISTRATION' END AS timing_state
    FROM source_ref.student_assessment sa
    JOIN a ON a.id_assessment = sa.id_assessment
    JOIN r ON r.id_student = sa.id_student AND r.code_module = a.code_module AND r.code_presentation = a.code_presentation
    WHERE BTRIM(sa.is_banked) = '0' AND BTRIM(sa.date_submitted) ~ '^[0-9]+$'
      AND a.due_day IS NOT NULL AND r.registration_day IS NOT NULL AND r.registration_day <= a.due_day
      AND r.unregistration_day IS NOT NULL AND r.unregistration_day < a.due_day
),
lp AS (
    SELECT code_module, code_presentation, id_student,
           CASE
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION')
              AND BOOL_OR(timing_state = 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION') THEN 'MIXED'
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION') THEN 'CONFLICT_ONLY'
             ELSE 'NONCONFLICT_ONLY'
           END AS learner_presentation_status
    FROM base GROUP BY code_module, code_presentation, id_student
),
outcomes AS (
    SELECT lp.learner_presentation_status, lp.id_student, si.final_result
    FROM lp
    LEFT JOIN source_ref.student_info si
      ON si.id_student = lp.id_student
     AND si.code_module = lp.code_module
     AND si.code_presentation = lp.code_presentation
)
SELECT learner_presentation_status,
       COALESCE(final_result, 'MISSING_OR_UNMATCHED_OUTCOME') AS final_result_state,
       COUNT(*)::BIGINT AS learner_presentations,
       COUNT(DISTINCT id_student)::BIGINT AS distinct_students
FROM outcomes
GROUP BY learner_presentation_status, COALESCE(final_result, 'MISSING_OR_UNMATCHED_OUTCOME')
ORDER BY learner_presentation_status, final_result_state;

-- 3. Aggregate post-withdrawal VLE activity once per learner-presentation before status-level summarization.
WITH a AS (
    SELECT id_assessment, code_module, code_presentation,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT id_student, code_module, code_presentation,
           CASE WHEN BTRIM(date_registration) ~ '^-?[0-9]+$' THEN BTRIM(date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(date_unregistration)::INTEGER END AS unregistration_day
    FROM source_ref.student_registration
),
base AS (
    SELECT sa.id_assessment, sa.id_student, a.code_module, a.code_presentation,
           CASE WHEN BTRIM(sa.date_submitted)::INTEGER <= r.unregistration_day
                THEN 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION'
                ELSE 'SUBMITTED_AFTER_UNREGISTRATION' END AS timing_state
    FROM source_ref.student_assessment sa
    JOIN a ON a.id_assessment = sa.id_assessment
    JOIN r ON r.id_student = sa.id_student AND r.code_module = a.code_module AND r.code_presentation = a.code_presentation
    WHERE BTRIM(sa.is_banked) = '0' AND BTRIM(sa.date_submitted) ~ '^[0-9]+$'
      AND a.due_day IS NOT NULL AND r.registration_day IS NOT NULL AND r.registration_day <= a.due_day
      AND r.unregistration_day IS NOT NULL AND r.unregistration_day < a.due_day
),
lp AS (
    SELECT code_module, code_presentation, id_student,
           MIN(r.unregistration_day)::INTEGER AS unregistration_day,
           CASE
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION')
              AND BOOL_OR(timing_state = 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION') THEN 'MIXED'
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION') THEN 'CONFLICT_ONLY'
             ELSE 'NONCONFLICT_ONLY'
           END AS learner_presentation_status
    FROM base
    JOIN r USING (id_student, code_module, code_presentation)
    GROUP BY code_module, code_presentation, id_student
),
activity_after AS (
    SELECT lp.code_module, lp.code_presentation, lp.id_student,
           COUNT(*)::BIGINT AS activity_rows_after_withdrawal,
           COUNT(*) FILTER (WHERE BTRIM(sv.sum_click) ~ '^[0-9]+$')::BIGINT AS parseable_click_rows_after_withdrawal,
           SUM(CASE WHEN BTRIM(sv.sum_click) ~ '^[0-9]+$' THEN BTRIM(sv.sum_click)::BIGINT END)::BIGINT AS recorded_clicks_after_withdrawal,
           COUNT(DISTINCT CASE WHEN BTRIM(sv.date) ~ '^-?[0-9]+$' THEN BTRIM(sv.date)::INTEGER END)::BIGINT AS active_days_after_withdrawal
    FROM lp
    JOIN source_ref.student_vle sv
      ON sv.id_student = lp.id_student
     AND sv.code_module = lp.code_module
     AND sv.code_presentation = lp.code_presentation
    WHERE BTRIM(sv.date) ~ '^-?[0-9]+$'
      AND BTRIM(sv.date)::INTEGER > lp.unregistration_day
    GROUP BY lp.code_module, lp.code_presentation, lp.id_student
),
joined AS (
    SELECT lp.learner_presentation_status, lp.id_student,
           COALESCE(aa.activity_rows_after_withdrawal, 0)::BIGINT AS activity_rows_after_withdrawal,
           COALESCE(aa.parseable_click_rows_after_withdrawal, 0)::BIGINT AS parseable_click_rows_after_withdrawal,
           COALESCE(aa.recorded_clicks_after_withdrawal, 0)::BIGINT AS recorded_clicks_after_withdrawal,
           COALESCE(aa.active_days_after_withdrawal, 0)::BIGINT AS active_days_after_withdrawal
    FROM lp LEFT JOIN activity_after aa
      ON aa.id_student = lp.id_student AND aa.code_module = lp.code_module AND aa.code_presentation = lp.code_presentation
)
SELECT learner_presentation_status,
       COUNT(*)::BIGINT AS learner_presentations,
       COUNT(DISTINCT id_student)::BIGINT AS distinct_students,
       COUNT(*) FILTER (WHERE activity_rows_after_withdrawal > 0)::BIGINT AS presentations_with_post_withdrawal_activity,
       SUM(activity_rows_after_withdrawal)::BIGINT AS activity_rows_after_withdrawal,
       SUM(parseable_click_rows_after_withdrawal)::BIGINT AS parseable_click_rows_after_withdrawal,
       SUM(recorded_clicks_after_withdrawal)::BIGINT AS recorded_clicks_after_withdrawal,
       SUM(active_days_after_withdrawal)::BIGINT AS learner_presentation_active_days_after_withdrawal
FROM joined
GROUP BY learner_presentation_status
ORDER BY learner_presentation_status;

-- 4. Presentation-level concentration; all values remain aggregate and retain source R0 activity multiplicity.
WITH a AS (
    SELECT id_assessment, code_module, code_presentation,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT id_student, code_module, code_presentation,
           CASE WHEN BTRIM(date_registration) ~ '^-?[0-9]+$' THEN BTRIM(date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(date_unregistration)::INTEGER END AS unregistration_day
    FROM source_ref.student_registration
),
base AS (
    SELECT sa.id_assessment, sa.id_student, a.code_module, a.code_presentation,
           CASE WHEN BTRIM(sa.date_submitted)::INTEGER <= r.unregistration_day
                THEN 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION'
                ELSE 'SUBMITTED_AFTER_UNREGISTRATION' END AS timing_state
    FROM source_ref.student_assessment sa
    JOIN a ON a.id_assessment = sa.id_assessment
    JOIN r ON r.id_student = sa.id_student AND r.code_module = a.code_module AND r.code_presentation = a.code_presentation
    WHERE BTRIM(sa.is_banked) = '0' AND BTRIM(sa.date_submitted) ~ '^[0-9]+$'
      AND a.due_day IS NOT NULL AND r.registration_day IS NOT NULL AND r.registration_day <= a.due_day
      AND r.unregistration_day IS NOT NULL AND r.unregistration_day < a.due_day
),
lp AS (
    SELECT code_module, code_presentation, id_student, MIN(r.unregistration_day)::INTEGER AS unregistration_day,
           CASE
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION')
              AND BOOL_OR(timing_state = 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION') THEN 'MIXED'
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION') THEN 'CONFLICT_ONLY'
             ELSE 'NONCONFLICT_ONLY'
           END AS learner_presentation_status
    FROM base JOIN r USING (id_student, code_module, code_presentation)
    GROUP BY code_module, code_presentation, id_student
),
activity_after AS (
    SELECT lp.code_module, lp.code_presentation, lp.id_student,
           COUNT(*)::BIGINT AS activity_rows_after_withdrawal,
           SUM(CASE WHEN BTRIM(sv.sum_click) ~ '^[0-9]+$' THEN BTRIM(sv.sum_click)::BIGINT END)::BIGINT AS clicks_after_withdrawal,
           COUNT(DISTINCT BTRIM(sv.date)::INTEGER)::BIGINT AS active_days_after_withdrawal
    FROM lp JOIN source_ref.student_vle sv
      ON sv.id_student = lp.id_student AND sv.code_module = lp.code_module AND sv.code_presentation = lp.code_presentation
    WHERE BTRIM(sv.date) ~ '^-?[0-9]+$' AND BTRIM(sv.date)::INTEGER > lp.unregistration_day
    GROUP BY lp.code_module, lp.code_presentation, lp.id_student
)
SELECT lp.code_module, lp.code_presentation, lp.learner_presentation_status,
       COUNT(*)::BIGINT AS learner_presentations,
       COUNT(*) FILTER (WHERE aa.id_student IS NOT NULL)::BIGINT AS presentations_with_post_withdrawal_activity,
       COALESCE(SUM(aa.activity_rows_after_withdrawal), 0)::BIGINT AS activity_rows_after_withdrawal,
       COALESCE(SUM(aa.clicks_after_withdrawal), 0)::BIGINT AS recorded_clicks_after_withdrawal,
       COALESCE(SUM(aa.active_days_after_withdrawal), 0)::BIGINT AS learner_presentation_active_days_after_withdrawal
FROM lp LEFT JOIN activity_after aa
  ON aa.id_student = lp.id_student AND aa.code_module = lp.code_module AND aa.code_presentation = lp.code_presentation
GROUP BY lp.code_module, lp.code_presentation, lp.learner_presentation_status
ORDER BY lp.code_module, lp.code_presentation, lp.learner_presentation_status;

-- 5. Withdrawals recorded before presentation day zero, with both result-row and learner-presentation denominators.
WITH a AS (
    SELECT id_assessment, code_module, code_presentation,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT id_student, code_module, code_presentation,
           CASE WHEN BTRIM(date_registration) ~ '^-?[0-9]+$' THEN BTRIM(date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(date_unregistration)::INTEGER END AS unregistration_day
    FROM source_ref.student_registration
),
base AS (
    SELECT sa.id_assessment, sa.id_student, a.code_module, a.code_presentation,
           r.unregistration_day,
           CASE WHEN BTRIM(sa.date_submitted)::INTEGER <= r.unregistration_day
                THEN 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION'
                ELSE 'SUBMITTED_AFTER_UNREGISTRATION' END AS timing_state
    FROM source_ref.student_assessment sa
    JOIN a ON a.id_assessment = sa.id_assessment
    JOIN r ON r.id_student = sa.id_student AND r.code_module = a.code_module AND r.code_presentation = a.code_presentation
    WHERE BTRIM(sa.is_banked) = '0' AND BTRIM(sa.date_submitted) ~ '^[0-9]+$'
      AND a.due_day IS NOT NULL AND r.registration_day IS NOT NULL AND r.registration_day <= a.due_day
      AND r.unregistration_day IS NOT NULL AND r.unregistration_day < a.due_day
),
lp AS (
    SELECT code_module, code_presentation, id_student,
           MIN(unregistration_day)::INTEGER AS unregistration_day,
           CASE
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION')
              AND BOOL_OR(timing_state = 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION') THEN 'MIXED'
             WHEN BOOL_OR(timing_state = 'SUBMITTED_AFTER_UNREGISTRATION') THEN 'CONFLICT_ONLY'
             ELSE 'NONCONFLICT_ONLY'
           END AS learner_presentation_status
    FROM base GROUP BY code_module, code_presentation, id_student
)
SELECT 'RESULT_ROWS' AS grain, learner_presentation_status,
       COUNT(*) FILTER (WHERE unregistration_day < 0)::BIGINT AS withdrawals_before_day_zero,
       COUNT(*)::BIGINT AS denominator
FROM base
GROUP BY learner_presentation_status
UNION ALL
SELECT 'LEARNER_PRESENTATIONS' AS grain, learner_presentation_status,
       COUNT(*) FILTER (WHERE unregistration_day < 0)::BIGINT AS withdrawals_before_day_zero,
       COUNT(*)::BIGINT AS denominator
FROM lp
GROUP BY learner_presentation_status
ORDER BY grain, learner_presentation_status;
