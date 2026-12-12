"""Execute the single read-only AN9.00 continuity inventory."""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import psycopg
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parents[1]
SQL_PATH = ROOT / "sql" / "07_an9_cleaning" / "00_an9_continuity_inventory.sql"
OUTPUT_ROOT = ROOT / "outputs" / "an9" / "continuity_inventory"
TARGET_DATABASE = "oulad_an8_work"
QUERY_ID = "AN9.00"
FETCH_SIZE = 10_000


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(4 * 1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest().upper()


def find_reusable_manifest(query_hash: str) -> Path | None:
    if not OUTPUT_ROOT.exists():
        return None

    for manifest_path in OUTPUT_ROOT.glob("*/execution_manifest.json"):
        try:
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue

        database = manifest.get("database", {})
        if (
            manifest.get("query_id") == QUERY_ID
            and manifest.get("query_sha256") == query_hash
            and manifest.get("read_only") is True
            and database.get("database") == TARGET_DATABASE
        ):
            return manifest_path

    return None


def connect_read_only(statement_timeout_ms: int) -> tuple[psycopg.Connection, dict[str, Any]]:
    load_dotenv(ROOT / ".env", override=False)
    password = os.getenv("DB_PASSWORD")
    if not password or password == "CHANGE_ME":
        raise RuntimeError("DB_PASSWORD is missing or still set to CHANGE_ME.")

    options = (
        "-c default_transaction_read_only=on "
        f"-c statement_timeout={statement_timeout_ms} "
        "-c lock_timeout=5000"
    )
    connection = psycopg.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=TARGET_DATABASE,
        user=os.getenv("DB_USER", "postgres"),
        password=password,
        options=options,
        autocommit=False,
    )

    try:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT current_database(), version(), current_user, "
                "current_setting('transaction_read_only')"
            )
            database, version, user, read_only = cursor.fetchone()

        if database != TARGET_DATABASE:
            raise RuntimeError(
                f"Safety stop: connected to {database}, not {TARGET_DATABASE}."
            )
        if str(read_only).lower() != "on":
            raise RuntimeError("Safety stop: PostgreSQL transaction is not read-only.")

        return connection, {
            "database": database,
            "postgresql_version": version,
            "user": user,
            "transaction_read_only": read_only,
        }
    except Exception:
        connection.close()
        raise


def export_result_set(
    cursor: psycopg.Cursor, output_path: Path, result_set_number: int
) -> dict[str, Any]:
    columns = [column.name for column in cursor.description]
    row_count = 0

    with output_path.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(columns)

        while True:
            rows = cursor.fetchmany(FETCH_SIZE)
            if not rows:
                break
            writer.writerows(rows)
            row_count += len(rows)

    return {
        "result_set": result_set_number,
        "file": output_path.name,
        "rows": row_count,
        "columns": columns,
        "sha256": sha256_file(output_path),
    }



def git_context() -> dict[str, Any]:
    def git_value(*args: str) -> str | None:
        try:
            completed = subprocess.run(
                ["git", "-C", str(ROOT), *args],
                check=True,
                capture_output=True,
                text=True,
                timeout=10,
            )
            return completed.stdout.strip()
        except (OSError, subprocess.SubprocessError):
            return None

    status = git_value("status", "--porcelain")
    return {
        "git_branch": git_value("branch", "--show-current"),
        "git_head": git_value("rev-parse", "HEAD"),
        "git_worktree_clean": status == "" if status is not None else None,
        "git_status_porcelain": status,
    }

def main() -> None:
    parser = argparse.ArgumentParser(
        description="Run only the read-only AN9.00 continuity inventory."
    )
    parser.add_argument(
        "--authorize",
        action="store_true",
        help="Explicitly authorize this one read-only AN9.00 execution.",
    )
    parser.add_argument(
        "--statement-timeout-ms",
        type=int,
        default=120_000,
        help="Per-statement timeout in milliseconds (default: 120000; use 0 for no timeout).",
    )
    args = parser.parse_args()

    if not args.authorize:
        raise SystemExit("NOT EXECUTED: rerun with --authorize after reviewing the SQL.")
    if args.statement_timeout_ms < 0:
        raise ValueError("statement-timeout-ms must be zero or a positive integer.")
    if not SQL_PATH.is_file():
        raise FileNotFoundError(f"Canonical SQL file not found: {SQL_PATH}")

    query_hash = sha256_file(SQL_PATH)
    reusable = find_reusable_manifest(query_hash)
    if reusable:
        raise SystemExit(
            "NOT EXECUTED: a matching read-only AN9.00 manifest already exists at "
            f"{reusable.relative_to(ROOT)}. Review and reuse its outputs; do not rerun "
            "without an explicit decision and a documented reason."
        )

    sql_text = SQL_PATH.read_text(encoding="utf-8")
    if not sql_text.strip():
        raise ValueError("AN9.00 SQL file is empty.")

    connection, identity = connect_read_only(args.statement_timeout_ms)
    run_stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    output_dir = OUTPUT_ROOT / run_stamp
    output_dir.mkdir(parents=True, exist_ok=False)

    started = time.perf_counter()
    result_sets: list[dict[str, Any]] = []

    try:
        with connection.cursor() as cursor:
            cursor.execute(sql_text, prepare=False)
            result_number = 0

            while True:
                if cursor.description is not None:
                    result_number += 1
                    output_path = output_dir / f"result_set_{result_number:02d}.csv"
                    result_sets.append(
                        export_result_set(cursor, output_path, result_number)
                    )
                if not cursor.nextset():
                    break

        if not result_sets:
            raise RuntimeError("AN9.00 returned no tabular result sets.")

        elapsed = round(time.perf_counter() - started, 3)
        connection.rollback()

        manifest = {
            "query_id": QUERY_ID,
            "query_file": str(SQL_PATH.relative_to(ROOT)).replace("\\", "/"),
            "query_sha256": query_hash,
            "executed_at_utc": datetime.now(timezone.utc).isoformat(),
            "elapsed_seconds": elapsed,
            "database": identity,
            "repository": git_context(),
            "statement_timeout_ms": args.statement_timeout_ms,
            "result_set_count": len(result_sets),
            "result_sets": result_sets,
            "read_only": True,
            "source_data_modified": False,
            "execution_scope": "AN9.00 only",
        }
        manifest_path = output_dir / "execution_manifest.json"
        manifest_path.write_text(
            json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )

        print(f"Query: {QUERY_ID}")
        print(f"Database: {identity['database']}")
        print(f"Read-only: {identity['transaction_read_only']}")
        print(f"Elapsed seconds: {elapsed}")
        for item in result_sets:
            print(
                f"Result set {item['result_set']}: {item['rows']:,} rows "
                f"-> {item['file']}"
            )
        print(f"Manifest: {manifest_path.relative_to(ROOT)}")
        print("READ-ONLY INVENTORY COMPLETED. No source or database data was modified.")
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


if __name__ == "__main__":
    main()
