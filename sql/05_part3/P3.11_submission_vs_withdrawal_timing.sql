-- [P3.11] Current assessment result timing versus withdrawal (case level)
-- Question: Among the 1,521 non-banked, non-negative dated result rows reconciled by P3.09 to learners registered by the due day and withdrawn before it, was submission on/before or after withdrawal?
-- Expectation: Return the exact P3.09 cohort of 1,521 non-banked, non-negative dated result rows with registration_day <= due_day and unregistration_day < due_day; stop and investigate if the count differs.
-- Grain: One row per assessment-student result; expected source-grain key (id_assessment, id_student).
-- Source: source_ref.student_assessment, source_ref.assessments, source_ref.student_registration.
-- Safety: READ-ONLY SELECT. No recoding, deletion, or imputation. The cohort deliberately matches P3.09's non-banked numeric date_submitted and known registration/withdrawal conditions.
-- Runtime: LOW to MEDIUM; bounded by known-due assessments and registrations withdrawn before the due day.
-- Read as: SUBMITTED_ON_OR_BEFORE_UNREGISTRATION is temporally consistent with submission no later than recorded withdrawal; SUBMITTED_AFTER_UNREGISTRATION is a conflict requiring review. This is not proof of exact administrative event timing.

-- 1. Parse assessment and registration offsets defensively.
WITH a AS (
    SELECT
        id_assessment,
        code_module,
        code_presentation,
        assessment_type,
        CASE
            WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER
        END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT
        id_student,
        code_module,
        code_presentation,
        CASE
            WHEN BTRIM(date_registration) ~ '^-?[0-9]+$'
                THEN BTRIM(date_registration)::INTEGER
        END AS registration_day,
        CASE
            WHEN BTRIM(date_unregistration) ~ '^-?[0-9]+$'
                THEN BTRIM(date_unregistration)::INTEGER
        END AS unregistration_day
    FROM source_ref.student_registration
),
candidate_results AS (
    SELECT
        sa.id_assessment,
        sa.id_student,
        sa.date_submitted,
        sa.score,
        BTRIM(sa.date_submitted)::INTEGER AS submitted_day
    FROM source_ref.student_assessment AS sa
    WHERE BTRIM(sa.is_banked) = '0'
      AND BTRIM(sa.date_submitted) ~ '^[0-9]+$'
)
-- 2. Match the exact P3.09 withdrawal-before-deadline result cohort.
SELECT
    sa.id_assessment,
    sa.id_student,
    a.code_module,
    a.code_presentation,
    a.assessment_type,
    a.due_day,
    r.registration_day,
    r.unregistration_day,
    sa.date_submitted AS raw_date_submitted,
    sa.submitted_day,
    sa.score,
    CASE
        WHEN sa.submitted_day <= r.unregistration_day
            THEN 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION'
        ELSE 'SUBMITTED_AFTER_UNREGISTRATION'
    END AS submission_vs_unregistration,
    r.unregistration_day - sa.submitted_day
        AS days_submission_before_unregistration
FROM candidate_results AS sa
JOIN a
  ON a.id_assessment = sa.id_assessment
JOIN r
  ON r.id_student = sa.id_student
 AND r.code_module = a.code_module
 AND r.code_presentation = a.code_presentation
WHERE a.due_day IS NOT NULL
  AND r.registration_day IS NOT NULL
  AND r.registration_day <= a.due_day
  AND r.unregistration_day IS NOT NULL
  AND r.unregistration_day < a.due_day
ORDER BY
    submission_vs_unregistration,
    a.code_module,
    a.code_presentation,
    sa.id_assessment,
    sa.id_student;
