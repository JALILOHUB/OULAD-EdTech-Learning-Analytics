-- [P3.10] Non-banked negative submission days: registration order (case level)
-- Question: Were non-banked negative submission-day records dated before or on the learner's registration day?
-- Expectation: Return the 148 non-banked negative-day cases (130 below -1 plus 18 equal to -1), classified by registration-versus-submission order.
-- Grain: One row per assessment-student result; expected source-grain key (id_assessment, id_student).
-- Source: source_ref.student_assessment, source_ref.assessments, source_ref.student_registration.
-- Safety: READ-ONLY SELECT. No recoding, deletion, imputation, or inferred submission date. Registration joins use the tested student/module/presentation key.
-- Runtime: LOW to MEDIUM; bounded to negative non-banked assessment records.
-- Read as: REGISTERED_BEFORE_OR_ON_SUBMISSION is temporally consistent with registration preceding the recorded negative offset; SUBMITTED_BEFORE_REGISTRATION is a review case, not an automatic deletion. A negative relative day is not itself proof of an invalid submission.

-- 1. Parse assessment due days and registration/unregistration offsets defensively.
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
        WHEN r.registration_day IS NULL THEN 'REGISTRATION_DAY_UNKNOWN'
        WHEN r.registration_day <= sa.submitted_day
            THEN 'REGISTERED_BEFORE_OR_ON_SUBMISSION'
        ELSE 'SUBMITTED_BEFORE_REGISTRATION'
    END AS registration_vs_submission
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
