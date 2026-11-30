-- [P3.11] Current assessment result timing versus withdrawal (case level)
-- Question: Among non-banked results linked to learners withdrawn before a known assessment deadline, was the recorded submission day on/before or after withdrawal?
-- Expectation: Reconcile the 1,521 P3.09 non-banked result rows classified as withdrawn before deadline; row count may differ if join/cardinality or source-state assumptions fail.
-- Grain: One row per assessment-student result; expected source-grain key (id_assessment, id_student).
-- Source: source_ref.student_assessment, source_ref.assessments, source_ref.student_registration.
-- Safety: READ-ONLY SELECT. No recoding or exclusion of unresolved states. The -1 sentinel is reported separately and is not compared as a literal day.
-- Runtime: LOW to MEDIUM; bounded by known-due assessments and registrations withdrawn before the due day.
-- Read as: SUBMITTED_ON_OR_BEFORE_UNREGISTRATION supports submission before withdrawal; SUBMITTED_AFTER_UNREGISTRATION is a temporal conflict requiring review. Neither category alone establishes the exact administrative event time.

-- 1. Parse the assessment and registration timelines without replacing unknown values.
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
withdrawn_before_due AS (
    SELECT
        sa.id_assessment,
        sa.id_student,
        BTRIM(sa.is_banked) AS is_banked,
        sa.date_submitted,
        sa.score,
        CASE
            WHEN BTRIM(sa.date_submitted) ~ '^-?[0-9]+$'
                THEN BTRIM(sa.date_submitted)::INTEGER
        END AS submitted_day
    FROM source_ref.student_assessment AS sa
    WHERE BTRIM(sa.is_banked) = '0'
)
-- 2. Retain the complete candidate cohort and classify submission/withdrawal order.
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
        WHEN sa.submitted_day IS NULL
            THEN 'SUBMISSION_DAY_UNPARSEABLE'
        WHEN sa.submitted_day = -1
            THEN 'SENTINEL_MINUS_ONE_NOT_COMPARABLE'
        WHEN sa.submitted_day <= r.unregistration_day
            THEN 'SUBMITTED_ON_OR_BEFORE_UNREGISTRATION'
        ELSE 'SUBMITTED_AFTER_UNREGISTRATION'
    END AS submission_vs_unregistration,
    CASE
        WHEN sa.submitted_day IS NULL OR sa.submitted_day = -1
            THEN NULL
        ELSE r.unregistration_day - sa.submitted_day
    END AS days_submission_before_unregistration
FROM withdrawn_before_due AS sa
JOIN a
  ON a.id_assessment = sa.id_assessment
JOIN r
  ON r.id_student = sa.id_student
 AND r.code_module = a.code_module
 AND r.code_presentation = a.code_presentation
WHERE a.due_day IS NOT NULL
  AND r.unregistration_day IS NOT NULL
  AND r.unregistration_day < a.due_day
ORDER BY
    submission_vs_unregistration,
    a.code_module,
    a.code_presentation,
    sa.id_assessment,
    sa.id_student;
