-- Rule ID: C9.04
-- Rule Version: 1.0.0
-- Question: How can a consistent, explicitly estimated calendar anchor be assigned to each OULAD presentation code without changing source-relative day values?
-- Expectation: Create four versioned month-start anchors for 2013B, 2013J, 2014B, and 2014J; validate coverage of all 22 module-presentations; preserve source_ref unchanged; record the rule and execution in PostgreSQL audit tables.
-- Grain: One row per code_presentation in working.presentation_time_anchor; one rule/version in audit.cleaning_rule_register; one execution in audit.cleaning_step_log.
-- Source: source_ref.courses; historical P3.02/P3.08 temporal evidence; AN9.00 catalog inventory Run ID 20261218T222043328910Z.
-- Safety: WRITE-CAPABLE TRANSACTION REQUIRED. Execute only through scripts/run_an9_transform.py against oulad_an8_work. The runner controls commit/rollback. This rule creates audit and working tables and primary-key indexes; dry-run must roll back. It does not update source_ref or oulad_analytics.
-- Runtime: LOW. Reads the 22-row source_ref.courses relation and writes four anchor rows plus audit records.
-- Read as: Anchor dates are approximate month-start references inferred from presentation codes, not official course start dates. Preserve original relative-day values. Never convert -1 into a calendar date or ordinary relative day.

-- 1. Guard the database, runner context, schemas, and expected first-use state.
DO $$
DECLARE
    v_source_rows BIGINT;
    v_distinct_pairs BIGINT;
    v_presentation_codes TEXT[];
BEGIN
    IF current_database() <> 'oulad_an8_work' THEN
        RAISE EXCEPTION 'C9.04 blocked: unexpected database %.', current_database();
    END IF;

    IF current_setting('transaction_read_only') <> 'off' THEN
        RAISE EXCEPTION 'C9.04 requires the runner-controlled write-capable transaction.';
    END IF;

    IF current_setting('oulad.rule_id', TRUE) IS DISTINCT FROM 'C9.04'
       OR current_setting('oulad.rule_version', TRUE) IS DISTINCT FROM '1.0.0'
       OR current_setting('oulad.sql_sha256', TRUE) IS NULL
       OR current_setting('oulad.approval_reference', TRUE) IS NULL THEN
        RAISE EXCEPTION 'C9.04 blocked: required runner context is missing.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'working')
       OR NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'audit') THEN
        RAISE EXCEPTION 'C9.04 blocked: expected working/audit schemas are absent.';
    END IF;

    IF to_regclass('audit.cleaning_rule_register') IS NOT NULL
       OR to_regclass('audit.cleaning_step_log') IS NOT NULL
       OR to_regclass('working.presentation_time_anchor') IS NOT NULL THEN
        RAISE EXCEPTION 'C9.04 blocked: one or more target objects already exist; inspect before proceeding.';
    END IF;

    SELECT
        COUNT(*),
        COUNT(DISTINCT (code_module, code_presentation)),
        ARRAY_AGG(DISTINCT code_presentation ORDER BY code_presentation)
    INTO
        v_source_rows,
        v_distinct_pairs,
        v_presentation_codes
    FROM source_ref.courses;

    IF v_source_rows <> 22 OR v_distinct_pairs <> 22 THEN
        RAISE EXCEPTION
            'C9.04 blocked: expected 22 source course rows and 22 distinct module-presentations; found % rows and % distinct pairs.',
            v_source_rows, v_distinct_pairs;
    END IF;

    IF v_presentation_codes IS DISTINCT FROM ARRAY['2013B', '2013J', '2014B', '2014J']::TEXT[] THEN
        RAISE EXCEPTION
            'C9.04 blocked: unexpected presentation-code domain: %.',
            v_presentation_codes;
    END IF;
END
$$;

-- 2. Bootstrap the audit register and step log inside this same transaction.
CREATE TABLE audit.cleaning_rule_register (
    rule_id TEXT NOT NULL,
    rule_version TEXT NOT NULL,
    rule_name TEXT NOT NULL,
    purpose TEXT NOT NULL,
    source_relations TEXT[] NOT NULL,
    target_relations TEXT[] NOT NULL,
    operation_class TEXT NOT NULL,
    evidence_reference TEXT NOT NULL,
    approval_status TEXT NOT NULL
        CHECK (approval_status IN ('DRY_RUN_ONLY', 'APPROVED')),
    created_at_utc TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (rule_id, rule_version)
);

CREATE TABLE audit.cleaning_step_log (
    execution_id UUID NOT NULL DEFAULT gen_random_uuid(),
    rule_id TEXT NOT NULL,
    rule_version TEXT NOT NULL,
    execution_mode TEXT NOT NULL
        CHECK (execution_mode IN ('DRY_RUN', 'WRITE')),
    approval_reference TEXT NOT NULL,
    sql_sha256 CHAR(64) NOT NULL,
    target_database TEXT NOT NULL,
    started_at_utc TIMESTAMPTZ NOT NULL,
    completed_at_utc TIMESTAMPTZ NOT NULL,
    target_relation TEXT NOT NULL,
    affected_rows BIGINT NOT NULL,
    before_row_count BIGINT NOT NULL,
    after_row_count BIGINT NOT NULL,
    validation_status TEXT NOT NULL
        CHECK (validation_status IN ('PASS', 'REVIEW', 'FAIL')),
    recovery_source TEXT NOT NULL,
    notes TEXT NOT NULL,
    PRIMARY KEY (execution_id),
    FOREIGN KEY (rule_id, rule_version)
        REFERENCES audit.cleaning_rule_register (rule_id, rule_version)
);

-- 3. Create the one-row-per-presentation anchor reference.
CREATE TABLE working.presentation_time_anchor (
    code_presentation TEXT NOT NULL,
    anchor_date DATE NOT NULL,
    anchor_rule TEXT NOT NULL,
    rule_version TEXT NOT NULL,
    anchor_precision TEXT NOT NULL
        CHECK (anchor_precision = 'MONTH'),
    is_estimated BOOLEAN NOT NULL
        CHECK (is_estimated IS TRUE),
    source_basis TEXT NOT NULL,
    created_at_utc TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (code_presentation)
);

-- 4. Insert the documented approximate month-start anchors.
INSERT INTO working.presentation_time_anchor (
    code_presentation,
    anchor_date,
    anchor_rule,
    rule_version,
    anchor_precision,
    is_estimated,
    source_basis
)
VALUES
    ('2013B', DATE '2013-02-01', 'presentation_code_to_approximate_month_start', '1.0.0', 'MONTH', TRUE,
     'Approximate February 2013 anchor inferred from the presentation code; not an official course start date.'),
    ('2013J', DATE '2013-10-01', 'presentation_code_to_approximate_month_start', '1.0.0', 'MONTH', TRUE,
     'Approximate October 2013 anchor inferred from the presentation code; not an official course start date.'),
    ('2014B', DATE '2014-02-01', 'presentation_code_to_approximate_month_start', '1.0.0', 'MONTH', TRUE,
     'Approximate February 2014 anchor inferred from the presentation code; not an official course start date.'),
    ('2014J', DATE '2014-10-01', 'presentation_code_to_approximate_month_start', '1.0.0', 'MONTH', TRUE,
     'Approximate October 2014 anchor inferred from the presentation code; not an official course start date.');

-- 5. Validate anchor cardinality, exact values, and coverage of all source presentations.
DO $$
DECLARE
    v_anchor_rows BIGINT;
    v_missing_course_rows BIGINT;
    v_distinct_mapped_pairs BIGINT;
    v_wrong_anchor_rows BIGINT;
BEGIN
    SELECT COUNT(*) INTO v_anchor_rows
    FROM working.presentation_time_anchor;

    SELECT COUNT(*) INTO v_missing_course_rows
    FROM source_ref.courses AS c
    LEFT JOIN working.presentation_time_anchor AS a
      ON a.code_presentation = c.code_presentation
    WHERE a.code_presentation IS NULL;

    SELECT COUNT(*) INTO v_distinct_mapped_pairs
    FROM (
        SELECT DISTINCT c.code_module, c.code_presentation
        FROM source_ref.courses AS c
        INNER JOIN working.presentation_time_anchor AS a
          ON a.code_presentation = c.code_presentation
    ) AS mapped;

    SELECT COUNT(*) INTO v_wrong_anchor_rows
    FROM (
        VALUES
            ('2013B', DATE '2013-02-01'),
            ('2013J', DATE '2013-10-01'),
            ('2014B', DATE '2014-02-01'),
            ('2014J', DATE '2014-10-01')
    ) AS expected(code_presentation, anchor_date)
    LEFT JOIN working.presentation_time_anchor AS actual
      ON actual.code_presentation = expected.code_presentation
     AND actual.anchor_date = expected.anchor_date
     AND actual.anchor_rule = 'presentation_code_to_approximate_month_start'
     AND actual.rule_version = '1.0.0'
     AND actual.anchor_precision = 'MONTH'
     AND actual.is_estimated IS TRUE
    WHERE actual.code_presentation IS NULL;

    IF v_anchor_rows <> 4
       OR v_missing_course_rows <> 0
       OR v_distinct_mapped_pairs <> 22
       OR v_wrong_anchor_rows <> 0 THEN
        RAISE EXCEPTION
            'C9.04 validation failed: anchors %, missing course rows %, mapped module-presentations %, incorrect anchor rows %.',
            v_anchor_rows, v_missing_course_rows, v_distinct_mapped_pairs, v_wrong_anchor_rows;
    END IF;
END
$$;

-- 6. Register the rule and the successful transactional step.
INSERT INTO audit.cleaning_rule_register (
    rule_id,
    rule_version,
    rule_name,
    purpose,
    source_relations,
    target_relations,
    operation_class,
    evidence_reference,
    approval_status
)
VALUES (
    'C9.04',
    '1.0.0',
    'Presentation temporal foundation',
    'Establish versioned approximate month-start anchors shared by registration, assessment, and VLE temporal representations.',
    ARRAY['source_ref.courses'],
    ARRAY['working.presentation_time_anchor'],
    'CREATE_AND_SEED_REFERENCE',
    'AN9.00 Run 20261218T222043328910Z; historical P3.02/P3.08 temporal evidence; docs/AN9_controlled_semantic_cleaning_plan.md',
    CASE
        WHEN current_setting('oulad.approval_reference', TRUE) = 'DRY_RUN_NOT_APPROVED'
            THEN 'DRY_RUN_ONLY'
        ELSE 'APPROVED'
    END
);

INSERT INTO audit.cleaning_step_log (
    rule_id,
    rule_version,
    execution_mode,
    approval_reference,
    sql_sha256,
    target_database,
    started_at_utc,
    completed_at_utc,
    target_relation,
    affected_rows,
    before_row_count,
    after_row_count,
    validation_status,
    recovery_source,
    notes
)
SELECT
    'C9.04',
    '1.0.0',
    CASE
        WHEN current_setting('oulad.approval_reference', TRUE) = 'DRY_RUN_NOT_APPROVED'
            THEN 'DRY_RUN'
        ELSE 'WRITE'
    END,
    current_setting('oulad.approval_reference', TRUE),
    current_setting('oulad.sql_sha256', TRUE),
    current_database(),
    transaction_timestamp(),
    clock_timestamp(),
    'working.presentation_time_anchor',
    4,
    0,
    COUNT(*),
    'PASS',
    'Protected oulad_analytics source layers or verified source backup; source_ref is not modified by this rule.',
    'Created four explicitly estimated presentation anchors. Source relative-day values remain unchanged; all 22 source module-presentations map to one of the four anchor codes.'
FROM working.presentation_time_anchor;

-- 7. Return a compact validation result for the runner's retained manifest.
SELECT
    'C9.04' AS rule_id,
    '1.0.0' AS rule_version,
    current_database() AS database_name,
    (SELECT COUNT(*) FROM working.presentation_time_anchor) AS anchor_rows,
    (SELECT COUNT(*) FROM source_ref.courses) AS source_course_rows,
    (
        SELECT COUNT(*)
        FROM source_ref.courses AS c
        LEFT JOIN working.presentation_time_anchor AS a
          ON a.code_presentation = c.code_presentation
        WHERE a.code_presentation IS NULL
    ) AS source_rows_without_anchor,
    (
        SELECT COUNT(*)
        FROM (
            SELECT DISTINCT c.code_module, c.code_presentation
            FROM source_ref.courses AS c
            INNER JOIN working.presentation_time_anchor AS a
              ON a.code_presentation = c.code_presentation
        ) AS mapped
    ) AS mapped_module_presentations,
    'PASS' AS validation_status,
    FALSE AS source_ref_modified;
