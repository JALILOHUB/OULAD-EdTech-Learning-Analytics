"""Unit tests for the guarded AN9 transformation runner."""
from __future__ import annotations

import importlib.util
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]
RUNNER_PATH = ROOT / "scripts" / "run_an9_transform.py"
SPEC = importlib.util.spec_from_file_location("run_an9_transform", RUNNER_PATH)
runner = importlib.util.module_from_spec(SPEC)
assert SPEC is not None and SPEC.loader is not None
SPEC.loader.exec_module(runner)


class FakeConnection:
    def __init__(self) -> None:
        self.commits = 0
        self.rollbacks = 0

    def commit(self) -> None:
        self.commits += 1

    def rollback(self) -> None:
        self.rollbacks += 1


class TestRunnerSqlSafety(unittest.TestCase):
    def test_allows_begin_inside_do_plpgsql_block(self) -> None:
        sql = """DO $$
DECLARE
    v_count BIGINT;
BEGIN
    SELECT COUNT(*) INTO v_count FROM source_ref.courses;
END
$$;
"""
        runner.validate_sql_safety(sql)

    def test_allows_language_clause_and_tagged_do_block(self) -> None:
        sql = """DO LANGUAGE plpgsql $body$
DECLARE
    v_count BIGINT;
BEGIN
    v_count := 1;
END
$body$;
"""
        runner.validate_sql_safety(sql)

    def test_blocks_independent_transaction_control(self) -> None:
        for statement in (
            "BEGIN;",
            "COMMIT;",
            "ROLLBACK;",
            "SAVEPOINT runner_test;",
            "RELEASE SAVEPOINT runner_test;",
        ):
            with self.subTest(statement=statement):
                with self.assertRaisesRegex(ValueError, "Transaction control belongs to the runner"):
                    runner.validate_sql_safety("SELECT 1;\n" + statement)

    def test_blocks_transaction_control_after_a_statement_on_same_line(self) -> None:
        with self.assertRaisesRegex(ValueError, "Transaction control belongs to the runner"):
            runner.validate_sql_safety("SELECT 1; COMMIT;")

    def test_does_not_allow_transaction_commands_inside_do_body(self) -> None:
        for statement in ("COMMIT;", "ROLLBACK;", "SAVEPOINT s1;", "RELEASE s1;"):
            with self.subTest(statement=statement):
                sql = f"DO $body$\nBEGIN\n    {statement}\nEND\n$body$;"
                with self.assertRaisesRegex(ValueError, "Transaction control belongs to the runner"):
                    runner.validate_sql_safety(sql)

    def test_still_blocks_prohibited_ddl_and_operations(self) -> None:
        for statement in (
            "CREATE DATABASE another_db;",
            "DROP DATABASE another_db;",
            "ALTER DATABASE another_db RENAME TO renamed_db;",
            "ALTER SYSTEM SET work_mem = '64MB';",
            "VACUUM;",
            "CREATE INDEX CONCURRENTLY idx_test ON t (id);",
            "REINDEX INDEX CONCURRENTLY idx_test;",
        ):
            with self.subTest(statement=statement):
                with self.assertRaises(ValueError):
                    runner.validate_sql_safety(statement)


class TestRunnerAuthorizationAndTransactions(unittest.TestCase):
    def test_write_requires_non_sentinel_reference_and_confirmation(self) -> None:
        for reference, confirmed in (
            (None, True),
            ("   ", True),
            ("DRY_RUN_NOT_APPROVED", True),
            ("APPROVAL-123", False),
        ):
            with self.subTest(reference=reference, confirmed=confirmed):
                with self.assertRaises(SystemExit):
                    runner.validate_mode_authorization("write", reference, confirmed)

    def test_write_accepts_explicit_approval(self) -> None:
        runner.validate_mode_authorization("write", "APPROVAL-123", True)

    def test_dry_run_rejects_write_approval_arguments(self) -> None:
        with self.assertRaises(SystemExit):
            runner.validate_mode_authorization("dry-run", "APPROVAL-123", True)

    def test_dry_run_rolls_back_without_commit(self) -> None:
        connection = FakeConnection()
        outcome = runner.complete_transaction(connection, "dry-run")
        self.assertEqual(outcome, "DRY_RUN_ROLLED_BACK")
        self.assertEqual(connection.rollbacks, 1)
        self.assertEqual(connection.commits, 0)

    def test_write_commits_only_after_authorization_gate(self) -> None:
        runner.validate_mode_authorization("write", "APPROVAL-123", True)
        connection = FakeConnection()
        outcome = runner.complete_transaction(connection, "write")
        self.assertEqual(outcome, "COMMITTED")
        self.assertEqual(connection.commits, 1)
        self.assertEqual(connection.rollbacks, 0)


if __name__ == "__main__":
    unittest.main()
