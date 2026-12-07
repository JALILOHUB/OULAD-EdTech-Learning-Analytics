-- [P3.13] Assessment opportunity, score-state, and threshold-40 scenarios
-- Question: At each known-due assessment, how do eligible opportunities reconcile to recorded results, and how do score states and a 40-point threshold differ when unresolved -1 dates are kept separate?
-- Expectation: Reconcile eligible opportunities and result states per assessment; distinguish no result row, banked transfer, non-banked result, missing score, observed zero, valid numeric score, and unresolved submission-day states; report pass counts/rates with explicit denominators.
-- Grain: Result 1 = one row per known-due assessment; result 2 = module-presentation/assessment-type aggregate of assessment opportunities (not unique learners); result 3 = grouped non-banked -1 cases; result 4 = source result-row state distribution; result 5 = strict source and opportunity reconciliation totals.
-- Source: source_ref.assessments, student_registration, student_info, student_assessment.
-- Safety: READ-ONLY SELECT. No score imputation, threshold rewriting, sentinel recoding, or learner-level exports. Banked rows are transfer history and excluded from current score scenarios. The 18 non-banked -1 records remain separately identified.
-- Runtime: MEDIUM; assessment and registration relations only. No student_vle scan.
-- Read as: A score of zero is an observed score and belongs below the 40-point threshold; it is not missing. Pass rate among valid non-banked scores is a score-attainment description, not a participation rate. The date-confirmed scenario excludes negative submission days, including -1. Assessment-opportunity totals are summed across assessment items and are not unique learners.

-- 1. Assessment-level opportunity and score-state reconciliation.
WITH a AS (
    SELECT id_assessment, code_module, code_presentation, assessment_type,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT sr.id_student, sr.code_module, sr.code_presentation,
           CASE WHEN BTRIM(sr.date_registration) ~ '^-?[0-9]+$' THEN BTRIM(sr.date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(sr.date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(sr.date_unregistration)::INTEGER END AS unregistration_day,
           (sr.date_unregistration IS NULL OR BTRIM(sr.date_unregistration) IN ('', '?'))
             AND si.final_result IS DISTINCT FROM 'Withdrawn' AS no_recorded_unregistration
    FROM source_ref.student_registration sr
    LEFT JOIN source_ref.student_info si
      ON si.id_student = sr.id_student AND si.code_module = sr.code_module AND si.code_presentation = sr.code_presentation
),
eligible AS (
    SELECT a.id_assessment, a.code_module, a.code_presentation, a.assessment_type, a.due_day, r.id_student
    FROM a JOIN r USING (code_module, code_presentation)
    WHERE a.due_day IS NOT NULL AND r.registration_day IS NOT NULL AND r.registration_day <= a.due_day
      AND (r.no_recorded_unregistration OR r.unregistration_day > a.due_day)
),
sa AS (
    SELECT id_assessment, id_student, BTRIM(is_banked) AS banked_flag, score, date_submitted,
           CASE WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN BTRIM(score)::NUMERIC END AS score_value,
           CASE
             WHEN score IS NULL OR BTRIM(score) IN ('', '?') THEN 'MISSING_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC = 0 THEN 'OBSERVED_ZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC BETWEEN 0 AND 100 THEN 'VALID_NONZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN 'NUMERIC_OUTSIDE_0_100'
             ELSE 'UNPARSEABLE_SCORE'
           END AS score_state,
           CASE
             WHEN date_submitted IS NULL OR BTRIM(date_submitted) IN ('', '?') THEN 'MISSING_SUBMISSION_DAY'
             WHEN BTRIM(date_submitted) = '-1' THEN 'SENTINEL_MINUS_ONE'
             WHEN BTRIM(date_submitted) ~ '^-?[0-9]+$' AND BTRIM(date_submitted)::INTEGER < -1 THEN 'OTHER_NEGATIVE_DAY'
             WHEN BTRIM(date_submitted) ~ '^[0-9]+$' THEN 'NONNEGATIVE_DAY'
             ELSE 'UNPARSEABLE_SUBMISSION_DAY'
           END AS submission_day_state
    FROM source_ref.student_assessment
),
joined AS (
    SELECT e.id_assessment, e.code_module, e.code_presentation, e.assessment_type, e.due_day, e.id_student,
           sa.id_student AS result_student_id, sa.banked_flag, sa.score_value, sa.score_state, sa.submission_day_state,
           (sa.id_student IS NOT NULL) AS has_result_row
    FROM eligible e
    LEFT JOIN sa ON sa.id_assessment = e.id_assessment AND sa.id_student = e.id_student
),
assessment_summary AS (
    SELECT id_assessment, code_module, code_presentation, assessment_type, due_day,
           COUNT(*)::BIGINT AS eligible_opportunities,
           COUNT(*) FILTER (WHERE has_result_row)::BIGINT AS any_result_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '1')::BIGINT AS banked_transfer_rows,
           COUNT(*) FILTER (WHERE NOT has_result_row)::BIGINT AS opportunities_with_no_result_row,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0')::BIGINT AS nonbanked_result_rows,
           COUNT(*) FILTER (WHERE NOT has_result_row OR banked_flag IS DISTINCT FROM '0')::BIGINT AS no_nonbanked_result_opportunities,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND score_state = 'MISSING_SCORE')::BIGINT AS nonbanked_missing_score_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND score_state = 'OBSERVED_ZERO_SCORE')::BIGINT AS nonbanked_observed_zero_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE'))::BIGINT AS nonbanked_valid_numeric_score_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE') AND score_value >= 40)::BIGINT AS nonbanked_score_ge_40_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE') AND score_value < 40)::BIGINT AS nonbanked_score_lt_40_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND submission_day_state = 'SENTINEL_MINUS_ONE')::BIGINT AS nonbanked_minus_one_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND submission_day_state = 'OTHER_NEGATIVE_DAY')::BIGINT AS nonbanked_other_negative_day_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND submission_day_state = 'NONNEGATIVE_DAY')::BIGINT AS nonbanked_nonnegative_dated_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND submission_day_state = 'NONNEGATIVE_DAY' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE'))::BIGINT AS dated_valid_score_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND submission_day_state = 'NONNEGATIVE_DAY' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE') AND score_value >= 40)::BIGINT AS dated_score_ge_40_rows,
           COUNT(*) FILTER (WHERE has_result_row AND banked_flag = '0' AND submission_day_state = 'NONNEGATIVE_DAY' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE') AND score_value < 40)::BIGINT AS dated_score_lt_40_rows
    FROM joined
    GROUP BY id_assessment, code_module, code_presentation, assessment_type, due_day
)
SELECT a.id_assessment, a.code_module, a.code_presentation, a.assessment_type, a.due_day,
       COALESCE(s.eligible_opportunities, 0)::BIGINT AS eligible_opportunities,
       COALESCE(s.any_result_rows, 0)::BIGINT AS any_result_rows,
       COALESCE(s.banked_transfer_rows, 0)::BIGINT AS banked_transfer_rows,
       COALESCE(s.opportunities_with_no_result_row, 0)::BIGINT AS opportunities_with_no_result_row,
       COALESCE(s.nonbanked_result_rows, 0)::BIGINT AS nonbanked_result_rows,
       COALESCE(s.no_nonbanked_result_opportunities, 0)::BIGINT AS no_nonbanked_result_opportunities,
       COALESCE(s.nonbanked_missing_score_rows, 0)::BIGINT AS nonbanked_missing_score_rows,
       COALESCE(s.nonbanked_observed_zero_rows, 0)::BIGINT AS nonbanked_observed_zero_rows,
       COALESCE(s.nonbanked_valid_numeric_score_rows, 0)::BIGINT AS nonbanked_valid_numeric_score_rows,
       COALESCE(s.nonbanked_score_ge_40_rows, 0)::BIGINT AS nonbanked_score_ge_40_rows,
       COALESCE(s.nonbanked_score_lt_40_rows, 0)::BIGINT AS nonbanked_score_lt_40_rows,
       COALESCE(s.nonbanked_minus_one_rows, 0)::BIGINT AS nonbanked_minus_one_rows,
       COALESCE(s.nonbanked_other_negative_day_rows, 0)::BIGINT AS nonbanked_other_negative_day_rows,
       COALESCE(s.nonbanked_nonnegative_dated_rows, 0)::BIGINT AS nonbanked_nonnegative_dated_rows,
       COALESCE(s.dated_valid_score_rows, 0)::BIGINT AS dated_valid_score_rows,
       COALESCE(s.dated_score_ge_40_rows, 0)::BIGINT AS dated_score_ge_40_rows,
       COALESCE(s.dated_score_lt_40_rows, 0)::BIGINT AS dated_score_lt_40_rows,
       ROUND(100.0 * s.nonbanked_score_ge_40_rows / NULLIF(s.nonbanked_valid_numeric_score_rows, 0), 2) AS score_ge_40_pct_all_valid_nonbanked_scores,
       ROUND(100.0 * s.dated_score_ge_40_rows / NULLIF(s.dated_valid_score_rows, 0), 2) AS score_ge_40_pct_nonnegative_dated_valid_scores
FROM a
LEFT JOIN assessment_summary s USING (id_assessment)
WHERE a.due_day IS NOT NULL
ORDER BY a.code_module, a.code_presentation, a.assessment_type, a.id_assessment;

-- 2. Presentation/type roll-up; sums are assessment opportunities, not unique people.
WITH assessment_rows AS (
    SELECT id_assessment, code_module, code_presentation, assessment_type,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT sr.id_student, sr.code_module, sr.code_presentation,
           CASE WHEN BTRIM(sr.date_registration) ~ '^-?[0-9]+$' THEN BTRIM(sr.date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(sr.date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(sr.date_unregistration)::INTEGER END AS unregistration_day,
           (sr.date_unregistration IS NULL OR BTRIM(sr.date_unregistration) IN ('', '?'))
             AND si.final_result IS DISTINCT FROM 'Withdrawn' AS no_recorded_unregistration
    FROM source_ref.student_registration sr
    LEFT JOIN source_ref.student_info si
      ON si.id_student = sr.id_student AND si.code_module = sr.code_module AND si.code_presentation = sr.code_presentation
),
eligible AS (
    SELECT a.id_assessment, a.code_module, a.code_presentation, a.assessment_type, r.id_student
    FROM assessment_rows a JOIN r USING (code_module, code_presentation)
    WHERE a.due_day IS NOT NULL AND r.registration_day IS NOT NULL AND r.registration_day <= a.due_day
      AND (r.no_recorded_unregistration OR r.unregistration_day > a.due_day)
),
sa AS (
    SELECT id_assessment, id_student, BTRIM(is_banked) AS banked_flag, score, date_submitted,
           CASE WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN BTRIM(score)::NUMERIC END AS score_value,
           CASE
             WHEN score IS NULL OR BTRIM(score) IN ('', '?') THEN 'MISSING_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC = 0 THEN 'OBSERVED_ZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC BETWEEN 0 AND 100 THEN 'VALID_NONZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN 'NUMERIC_OUTSIDE_0_100'
             ELSE 'UNPARSEABLE_SCORE'
           END AS score_state,
           CASE WHEN BTRIM(date_submitted) = '-1' THEN 'SENTINEL_MINUS_ONE'
                WHEN BTRIM(date_submitted) ~ '^[0-9]+$' THEN 'NONNEGATIVE_DAY'
                WHEN BTRIM(date_submitted) ~ '^-[0-9]+$' THEN 'OTHER_NEGATIVE_DAY'
                ELSE 'UNKNOWN_DAY' END AS submission_day_state
    FROM source_ref.student_assessment
),
j AS (
    SELECT e.id_assessment, e.code_module, e.code_presentation, e.assessment_type, e.id_student,
           sa.id_student AS result_student_id, sa.banked_flag, sa.score_value, sa.score_state, sa.submission_day_state
    FROM eligible e LEFT JOIN sa ON sa.id_assessment = e.id_assessment AND sa.id_student = e.id_student
),
per_assessment AS (
    SELECT id_assessment, code_module, code_presentation, assessment_type,
           COUNT(*)::BIGINT AS eligible_opportunities,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL)::BIGINT AS any_result_rows,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL AND banked_flag = '1')::BIGINT AS banked_transfer_rows,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL AND banked_flag = '0')::BIGINT AS nonbanked_result_rows,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL AND banked_flag = '0' AND score_state = 'MISSING_SCORE')::BIGINT AS missing_score_rows,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL AND banked_flag = '0' AND score_state = 'OBSERVED_ZERO_SCORE')::BIGINT AS observed_zero_rows,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL AND banked_flag = '0' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE'))::BIGINT AS valid_score_rows,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL AND banked_flag = '0' AND score_state IN ('OBSERVED_ZERO_SCORE','VALID_NONZERO_SCORE') AND score_value >= 40)::BIGINT AS score_ge_40_rows,
           COUNT(*) FILTER (WHERE result_student_id IS NOT NULL AND banked_flag = '0' AND submission_day_state = 'SENTINEL_MINUS_ONE')::BIGINT AS minus_one_rows
    FROM j GROUP BY id_assessment, code_module, code_presentation, assessment_type
)
SELECT a.code_module, a.code_presentation, a.assessment_type,
       COUNT(*)::BIGINT AS known_due_assessments,
       SUM(COALESCE(p.eligible_opportunities, 0))::BIGINT AS assessment_opportunities,
       SUM(COALESCE(p.any_result_rows, 0))::BIGINT AS result_rows_within_eligible_population,
       SUM(COALESCE(p.banked_transfer_rows, 0))::BIGINT AS banked_transfer_rows,
       SUM(COALESCE(p.nonbanked_result_rows, 0))::BIGINT AS nonbanked_result_rows,
       SUM(COALESCE(p.eligible_opportunities - p.nonbanked_result_rows, 0))::BIGINT AS opportunities_without_nonbanked_result,
       SUM(COALESCE(p.missing_score_rows, 0))::BIGINT AS missing_score_rows,
       SUM(COALESCE(p.observed_zero_rows, 0))::BIGINT AS observed_zero_rows,
       SUM(COALESCE(p.valid_score_rows, 0))::BIGINT AS valid_nonbanked_score_rows,
       SUM(COALESCE(p.score_ge_40_rows, 0))::BIGINT AS score_ge_40_rows,
       SUM(COALESCE(p.minus_one_rows, 0))::BIGINT AS nonbanked_minus_one_rows,
       ROUND(100.0 * SUM(COALESCE(p.score_ge_40_rows, 0)) / NULLIF(SUM(COALESCE(p.valid_score_rows, 0)),0),2) AS score_ge_40_pct_valid_nonbanked_scores
FROM assessment_rows a
LEFT JOIN per_assessment p USING (id_assessment)
WHERE a.due_day IS NOT NULL
GROUP BY a.code_module, a.code_presentation, a.assessment_type
ORDER BY a.code_module, a.code_presentation, a.assessment_type;

-- 3. Profile the 18 non-banked -1 sentinel records without exposing learner identifiers.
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
sentinel AS (
    SELECT id_assessment, id_student, score,
           CASE WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN BTRIM(score)::NUMERIC END AS score_value,
           CASE
             WHEN score IS NULL OR BTRIM(score) IN ('', '?') THEN 'MISSING_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC = 0 THEN 'OBSERVED_ZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC BETWEEN 0 AND 100 THEN 'VALID_NONZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN 'NUMERIC_OUTSIDE_0_100'
             ELSE 'UNPARSEABLE_SCORE'
           END AS score_state
    FROM source_ref.student_assessment
    WHERE BTRIM(is_banked) = '0' AND BTRIM(date_submitted) = '-1'
)
SELECT a.code_module, a.code_presentation, a.assessment_type, s.score_state, s.score_value,
       CASE
         WHEN r.registration_day IS NULL THEN 'REGISTRATION_DAY_UNKNOWN'
         WHEN a.due_day IS NULL THEN 'DUE_DAY_UNKNOWN'
         WHEN r.registration_day <= a.due_day THEN 'REGISTERED_BY_DUE_DAY'
         ELSE 'REGISTERED_AFTER_DUE_DAY'
       END AS registration_due_state,
       COUNT(*)::BIGINT AS sentinel_result_rows
FROM sentinel s
JOIN a USING (id_assessment)
LEFT JOIN r ON r.id_student = s.id_student AND r.code_module = a.code_module AND r.code_presentation = a.code_presentation
GROUP BY a.code_module, a.code_presentation, a.assessment_type, s.score_state, s.score_value, registration_due_state
ORDER BY a.code_module, a.code_presentation, a.assessment_type, s.score_state, s.score_value, registration_due_state;

-- 4. Source-wide assessment result states: preserve all 173,912 rows and separate transfer, score, and date states.
WITH parsed AS (
    SELECT BTRIM(is_banked) AS banked_flag,
           CASE
             WHEN score IS NULL OR BTRIM(score) IN ('', '?') THEN 'MISSING_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC = 0 THEN 'OBSERVED_ZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' AND BTRIM(score)::NUMERIC BETWEEN 0 AND 100 THEN 'VALID_NONZERO_SCORE'
             WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN 'NUMERIC_OUTSIDE_0_100'
             ELSE 'UNPARSEABLE_SCORE'
           END AS score_state,
           CASE
             WHEN date_submitted IS NULL OR BTRIM(date_submitted) IN ('', '?') THEN 'MISSING_SUBMISSION_DAY'
             WHEN BTRIM(date_submitted) = '-1' THEN 'SENTINEL_MINUS_ONE'
             WHEN BTRIM(date_submitted) ~ '^-?[0-9]+$' AND BTRIM(date_submitted)::INTEGER < -1 THEN 'OTHER_NEGATIVE_DAY'
             WHEN BTRIM(date_submitted) ~ '^[0-9]+$' THEN 'NONNEGATIVE_DAY'
             ELSE 'UNPARSEABLE_SUBMISSION_DAY'
           END AS submission_day_state
    FROM source_ref.student_assessment
)
SELECT CASE WHEN banked_flag = '1' THEN 'BANKED_TRANSFER'
            WHEN banked_flag = '0' THEN 'NONBANKED'
            ELSE 'UNKNOWN_BANKED_FLAG' END AS banked_state,
       score_state, submission_day_state,
       COUNT(*)::BIGINT AS result_rows
FROM parsed
GROUP BY banked_state, score_state, submission_day_state
ORDER BY banked_state, score_state, submission_day_state;

-- 5. Strict source, sentinel, and opportunity reconciliation totals.
WITH a AS (
    SELECT id_assessment, code_module, code_presentation,
           CASE WHEN BTRIM(date) ~ '^-?[0-9]+$' THEN BTRIM(date)::INTEGER END AS due_day
    FROM source_ref.assessments
),
r AS (
    SELECT sr.id_student, sr.code_module, sr.code_presentation,
           CASE WHEN BTRIM(sr.date_registration) ~ '^-?[0-9]+$' THEN BTRIM(sr.date_registration)::INTEGER END AS registration_day,
           CASE WHEN BTRIM(sr.date_unregistration) ~ '^-?[0-9]+$' THEN BTRIM(sr.date_unregistration)::INTEGER END AS unregistration_day,
           (sr.date_unregistration IS NULL OR BTRIM(sr.date_unregistration) IN ('', '?'))
             AND si.final_result IS DISTINCT FROM 'Withdrawn' AS no_recorded_unregistration
    FROM source_ref.student_registration sr
    LEFT JOIN source_ref.student_info si
      ON si.id_student = sr.id_student AND si.code_module = sr.code_module AND si.code_presentation = sr.code_presentation
),
eligible AS (
    SELECT a.id_assessment, r.id_student
    FROM a JOIN r USING (code_module, code_presentation)
    WHERE a.due_day IS NOT NULL AND r.registration_day IS NOT NULL AND r.registration_day <= a.due_day
      AND (r.no_recorded_unregistration OR r.unregistration_day > a.due_day)
),
all_results AS (
    SELECT BTRIM(is_banked) AS banked_flag, score, date_submitted,
           CASE WHEN BTRIM(score) ~ '^-?[0-9]+(\.[0-9]+)?$' THEN BTRIM(score)::NUMERIC END AS score_value
    FROM source_ref.student_assessment
),
source_summary AS (
    SELECT COUNT(*)::BIGINT AS all_result_rows,
           COUNT(*) FILTER (WHERE banked_flag = '1')::BIGINT AS banked_result_rows,
           COUNT(*) FILTER (WHERE banked_flag = '0')::BIGINT AS nonbanked_result_rows,
           COUNT(*) FILTER (WHERE banked_flag NOT IN ('0','1') OR banked_flag IS NULL)::BIGINT AS unknown_banked_flag_rows,
           COUNT(*) FILTER (WHERE score IS NULL OR BTRIM(score) IN ('','?'))::BIGINT AS missing_score_rows,
           COUNT(*) FILTER (WHERE score_value = 0)::BIGINT AS observed_zero_rows,
           COUNT(*) FILTER (WHERE score_value BETWEEN 0 AND 100 AND score_value <> 0)::BIGINT AS valid_nonzero_score_rows,
           COUNT(*) FILTER (WHERE score_value IS NOT NULL AND (score_value < 0 OR score_value > 100))::BIGINT AS numeric_outside_range_score_rows,
           COUNT(*) FILTER (WHERE score IS NOT NULL AND BTRIM(score) NOT IN ('','?') AND score_value IS NULL)::BIGINT AS unparseable_score_rows,
           COUNT(*) FILTER (WHERE BTRIM(date_submitted) = '-1')::BIGINT AS all_minus_one_rows,
           COUNT(*) FILTER (WHERE banked_flag = '1' AND BTRIM(date_submitted) = '-1')::BIGINT AS banked_minus_one_rows,
           COUNT(*) FILTER (WHERE banked_flag = '0' AND BTRIM(date_submitted) = '-1')::BIGINT AS nonbanked_minus_one_rows
    FROM all_results
),
opportunity_summary AS (
    SELECT COUNT(*)::BIGINT AS candidate_opportunities,
           COUNT(DISTINCT id_assessment)::BIGINT AS known_due_assessments
    FROM eligible
),
key_check AS (
    SELECT COUNT(*)::BIGINT AS duplicate_assessment_student_keys
    FROM (
        SELECT id_assessment, id_student
        FROM source_ref.student_assessment
        GROUP BY id_assessment, id_student
        HAVING COUNT(*) > 1
    ) d
),
sentinel_check AS (
    SELECT COUNT(*)::BIGINT AS nonbanked_minus_one_rows
    FROM source_ref.student_assessment
    WHERE BTRIM(is_banked) = '0' AND BTRIM(date_submitted) = '-1'
)
SELECT s.all_result_rows, s.banked_result_rows, s.nonbanked_result_rows, s.unknown_banked_flag_rows,
       s.missing_score_rows, s.observed_zero_rows, s.valid_nonzero_score_rows,
       s.numeric_outside_range_score_rows, s.unparseable_score_rows,
       (s.missing_score_rows + s.observed_zero_rows + s.valid_nonzero_score_rows + s.numeric_outside_range_score_rows + s.unparseable_score_rows)::BIGINT AS score_state_partition_rows,
       s.all_minus_one_rows, s.banked_minus_one_rows, s.nonbanked_minus_one_rows,
       o.known_due_assessments, o.candidate_opportunities,
       k.duplicate_assessment_student_keys,
       sc.nonbanked_minus_one_rows AS sentinel_reconciliation_rows
FROM source_summary s CROSS JOIN opportunity_summary o CROSS JOIN key_check k CROSS JOIN sentinel_check sc;

-- 6. Diagnose candidate-opportunity fan-out and reconcile join cardinality.
--
-- Question:
-- Identify whether the observed candidate-opportunity count is inflated
-- by duplicate registration keys or student_info join multiplicity.
--
-- Expectation:
-- Separate registration multiplicity, student_info multiplicity,
-- joined opportunity rows, and distinct assessment-student keys.
--
-- Grain:
-- One diagnostic summary row.
--
-- Source:
-- source_ref.assessments,
-- source_ref.student_registration,
-- source_ref.student_info.
--
-- Safety:
-- READ-ONLY SELECT. No persistent objects or data modifications.
--
-- Runtime:
-- LOW to MEDIUM. No student_vle scan.
--
-- Read as:
-- Compare joined opportunity rows with distinct opportunity keys.
-- A nonzero difference indicates join fan-out, not additional learners.

WITH assessments AS (
    SELECT
        id_assessment,
        code_module,
        code_presentation,
        CASE
            WHEN BTRIM(date) ~ '^-?[0-9]+$'
            THEN BTRIM(date)::INTEGER
        END AS due_day
    FROM source_ref.assessments
),

registration_keys AS (
    SELECT
        code_module,
        code_presentation,
        id_student,
        COUNT(*) AS key_rows
    FROM source_ref.student_registration
    GROUP BY
        code_module,
        code_presentation,
        id_student
),

info_keys AS (
    SELECT
        code_module,
        code_presentation,
        id_student,
        COUNT(*) AS key_rows
    FROM source_ref.student_info
    GROUP BY
        code_module,
        code_presentation,
        id_student
),

registration_profile AS (
    SELECT
        COUNT(*) AS source_rows,
        COUNT(DISTINCT (
            code_module,
            code_presentation,
            id_student
        )) AS distinct_keys
    FROM source_ref.student_registration
),

registration_duplicates AS (
    SELECT
        COUNT(*) AS duplicate_keys,
        COALESCE(SUM(key_rows - 1), 0) AS excess_rows
    FROM registration_keys
    WHERE key_rows > 1
),

info_profile AS (
    SELECT
        COUNT(*) AS source_rows,
        COUNT(DISTINCT (
            code_module,
            code_presentation,
            id_student
        )) AS distinct_keys
    FROM source_ref.student_info
),

info_duplicates AS (
    SELECT
        COUNT(*) AS duplicate_keys,
        COALESCE(SUM(key_rows - 1), 0) AS excess_rows
    FROM info_keys
    WHERE key_rows > 1
),

registration_with_outcome AS (
    SELECT
        sr.id_student,
        sr.code_module,
        sr.code_presentation,

        CASE
            WHEN BTRIM(sr.date_registration) ~ '^-?[0-9]+$'
            THEN BTRIM(sr.date_registration)::INTEGER
        END AS registration_day,

        CASE
            WHEN BTRIM(sr.date_unregistration) ~ '^-?[0-9]+$'
            THEN BTRIM(sr.date_unregistration)::INTEGER
        END AS unregistration_day,

        (
            (
                sr.date_unregistration IS NULL
                OR BTRIM(sr.date_unregistration) IN ('', '?')
            )
            AND si.final_result IS DISTINCT FROM 'Withdrawn'
        ) AS no_recorded_unregistration

    FROM source_ref.student_registration sr

    LEFT JOIN source_ref.student_info si
        ON si.id_student = sr.id_student
       AND si.code_module = sr.code_module
       AND si.code_presentation = sr.code_presentation
),

eligible AS (
    SELECT
        a.id_assessment,
        r.id_student

    FROM assessments a

    JOIN registration_with_outcome r
        USING (code_module, code_presentation)

    WHERE a.due_day IS NOT NULL
      AND r.registration_day IS NOT NULL
      AND r.registration_day <= a.due_day
      AND (
          r.no_recorded_unregistration
          OR r.unregistration_day > a.due_day
      )
),

eligible_profile AS (
    SELECT
        COUNT(*)::BIGINT AS joined_opportunity_rows,

        COUNT(DISTINCT (
            id_assessment,
            id_student
        ))::BIGINT AS distinct_opportunity_keys

    FROM eligible
)

SELECT
    rp.source_rows AS registration_source_rows,
    rp.distinct_keys AS registration_distinct_keys,
    rd.duplicate_keys AS registration_duplicate_keys,
    rd.excess_rows AS registration_excess_rows,

    ip.source_rows AS student_info_source_rows,
    ip.distinct_keys AS student_info_distinct_keys,
    idu.duplicate_keys AS student_info_duplicate_keys,
    idu.excess_rows AS student_info_excess_rows,

    ep.joined_opportunity_rows,
    ep.distinct_opportunity_keys,

    (
        ep.joined_opportunity_rows
        - ep.distinct_opportunity_keys
    ) AS opportunity_fanout_excess_rows,

    (
        ep.joined_opportunity_rows - 171047
    ) AS difference_from_reference

FROM registration_profile rp
CROSS JOIN registration_duplicates rd
CROSS JOIN info_profile ip
CROSS JOIN info_duplicates idu
CROSS JOIN eligible_profile ep;
