-- [AN9.00] Read-only continuity inventory
-- Question: What database, schemas, relations, columns, constraints, and indexes currently exist in the designated AN9 workspace?
-- Expectation: Return catalog evidence without assuming that working, audit, or derived schemas exist.
-- Grain: Separate catalog result sets; one row per database identity, schema/relation, column, constraint, or index.
-- Source: PostgreSQL system catalogs (pg_database, pg_namespace, pg_class, pg_attribute, pg_constraint, pg_index, pg_am).
-- Safety: READ-ONLY SELECT statements only. No DDL, DML, temporary objects, ANALYZE, VACUUM, or data modification. Execute only against oulad_an8_work.
-- Runtime: LOW; catalog metadata only. Relation row counts are estimated from pg_class.reltuples and are not exact counts.
-- Read as: This inventory verifies actual catalog structure only. It does not establish semantic correctness or authorize transformations.

-- 1. Database and session identity.
SELECT
    current_database() AS database_name,
    current_user AS database_user,
    current_setting('server_version') AS server_version,
    current_setting('transaction_read_only') AS transaction_read_only,
    current_setting('search_path') AS search_path,
    clock_timestamp() AT TIME ZONE 'UTC' AS inspected_at_utc;

-- 2. Schemas and ordinary/partitioned tables, views, materialized views, and foreign tables.
SELECT
    n.nspname AS schema_name,
    c.relname AS relation_name,
    CASE c.relkind
        WHEN 'r' THEN 'table'
        WHEN 'p' THEN 'partitioned_table'
        WHEN 'v' THEN 'view'
        WHEN 'm' THEN 'materialized_view'
        WHEN 'f' THEN 'foreign_table'
        WHEN 'S' THEN 'sequence'
        ELSE c.relkind::TEXT
    END AS relation_type,
    c.relpersistence AS persistence,
    c.reltuples::BIGINT AS estimated_rows,
    pg_size_pretty(pg_total_relation_size(c.oid)) AS total_size,
    obj_description(c.oid, 'pg_class') AS relation_comment
FROM pg_class AS c
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND n.nspname NOT LIKE 'pg_toast%'
  AND c.relkind IN ('r', 'p', 'v', 'm', 'f', 'S')
ORDER BY n.nspname, c.relname;

-- 3. Column definitions for user relations.
SELECT
    n.nspname AS schema_name,
    c.relname AS relation_name,
    a.attnum AS ordinal_position,
    a.attname AS column_name,
    format_type(a.atttypid, a.atttypmod) AS data_type,
    a.attnotnull AS not_null,
    pg_get_expr(ad.adbin, ad.adrelid) AS default_expression,
    col_description(c.oid, a.attnum) AS column_comment
FROM pg_attribute AS a
JOIN pg_class AS c ON c.oid = a.attrelid
JOIN pg_namespace AS n ON n.oid = c.relnamespace
LEFT JOIN pg_attrdef AS ad
       ON ad.adrelid = c.oid
      AND ad.adnum = a.attnum
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND n.nspname NOT LIKE 'pg_toast%'
  AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
  AND a.attnum > 0
  AND NOT a.attisdropped
ORDER BY n.nspname, c.relname, a.attnum;

-- 4. Constraints and their definitions.
SELECT
    n.nspname AS schema_name,
    c.relname AS relation_name,
    con.conname AS constraint_name,
    CASE con.contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'u' THEN 'UNIQUE'
        WHEN 'f' THEN 'FOREIGN KEY'
        WHEN 'c' THEN 'CHECK'
        WHEN 'x' THEN 'EXCLUSION'
        ELSE con.contype::TEXT
    END AS constraint_type,
    pg_get_constraintdef(con.oid, TRUE) AS constraint_definition,
    con.convalidated AS is_validated,
    con.condeferrable AS is_deferrable,
    con.condeferred AS initially_deferred
FROM pg_constraint AS con
JOIN pg_class AS c ON c.oid = con.conrelid
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND n.nspname NOT LIKE 'pg_toast%'
ORDER BY n.nspname, c.relname, con.conname;

-- 5. Index definitions and validity.
SELECT
    n.nspname AS schema_name,
    t.relname AS table_name,
    i.relname AS index_name,
    am.amname AS access_method,
    x.indisprimary AS is_primary,
    x.indisunique AS is_unique,
    x.indisvalid AS is_valid,
    x.indisready AS is_ready,
    pg_get_indexdef(i.oid) AS index_definition
FROM pg_index AS x
JOIN pg_class AS t ON t.oid = x.indrelid
JOIN pg_class AS i ON i.oid = x.indexrelid
JOIN pg_namespace AS n ON n.oid = t.relnamespace
JOIN pg_am AS am ON am.oid = i.relam
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND n.nspname NOT LIKE 'pg_toast%'
ORDER BY n.nspname, t.relname, i.relname;
