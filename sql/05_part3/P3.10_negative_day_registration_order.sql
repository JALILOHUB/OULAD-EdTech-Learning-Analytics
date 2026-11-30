-- [P3.10] Non-banked negative submission-day registration order (case level)
-- Question: Which non-banked negative submission-day records are temporally comparable with registration?
-- Expectation: Return 148 cases (130 below -1 plus 18 equal to -1); treat -1 as a non-comparable sentinel state.
-- Grain: One row per assessment-student result; expected source-grain key (id_assessment, id_student).
-- Source: source_ref.student_assessment, source_ref.assessments, source_ref.student_registration.
-- Safety: READ-ONLY SELECT. No recoding, deletion, imputation, or inferred submission date. Registration joins use the tested student/module/presentation key.
-- Runtime: LOW to MEDIUM; bounded to negative non-banked assessment records.
-- Read as: -1 is not compared as a literal day. Other negative offsets are compared with registration day; unknown registration dates remain explicit. Temporal consistency does not by itself prove that the source timestamp is correct.

-- 1. Parse due, registration, withdrawal, and submission offsets defensively.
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
negative_results AS (
    SELECT
        id_assessment,
        id_student,
        date_submitted,
        score,
        CASE
            WHEN BTRIM(date_submitted) ~ '^-?[0-9]+$'
                THEN BTRIM(date_submitted)::INTEGER
        END AS submitted_day
    FROM source_ref.student_assessment
    WHERE BTRIM(is_banked) = '0'
      AND BTRIM(date_submitted) ~ '^-[0-9]+$'
)
-- 2. Keep the sentinel separate and expose comparable temporal differences.
SELECT
    sa.id_assessment,
    sa.id_student,
    a.code_module,
    a.code_presentation,
    a.assessment_type,
    a.due_day,
    sa.submitted_day,
    sa.score,
    r.registration_day,
    r.unregistration_day,
    CASE
        WHEN sa.submitted_day = -1
            THEN 'SENTINEL_MINUS_ONE_NOT_COMPARABLE'
        WHEN r.registration_day IS NULL
            THEN 'REGISTRATION_DAY_UNKNOWN'
        WHEN r.registration_day <= sa.submitted_day
            THEN 'REGISTERED_BEFORE_OR_ON_SUBMISSION'
        ELSE 'SUBMITTED_BEFORE_REGISTRATION'
    END AS registration_vs_submission,
    CASE
        WHEN sa.submitted_day = -1 OR r.unregistration_day IS NULL
            THEN NULL
        ELSE r.unregistration_day < sa.submitted_day
    END AS unregistered_before_submission,
    CASE
        WHEN sa.submitted_day = -1 OR r.registration_day IS NULL
            THEN NULL
        ELSE sa.submitted_day - r.registration_day
    END AS days_after_registration,
    CASE
        WHEN sa.submitted_day = -1 OR a.due_day IS NULL
            THEN NULL
        ELSE a.due_day - sa.submitted_day
    END AS days_before_due
FROM negative_results AS sa
JOIN a
  ON a.id_assessment = sa.id_assessment
LEFT JOIN r
  ON r.id_student = sa.id_student
 AND r.code_module = a.code_module
 AND r.code_presentation = a.code_presentation
ORDER BY
    registration_vs_submission,
    a.code_module,
    a.code_presentation,
    sa.id_assessment,
    sa.id_student;
