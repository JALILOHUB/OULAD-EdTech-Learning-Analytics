"""Execute one audited C9 rule in a single transaction against oulad_an8_work."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
import re
import time
from datetime import datetime, timezone
from pathlib import Path

import psycopg
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parents[1]
SQL_ROOT = (ROOT / "sql" / "07_an9_cleaning").resolve()
OUTPUT_ROOT = ROOT / "outputs" / "an9" / "transformations"
TARGET_DATABASE = "oulad_an8_work"
HEADERS = ("Rule ID", "Rule Version", "Question", "Expectation", "Grain",
           "Source", "Safety", "Runtime", "Read as")
AUDIT_TABLES = ("audit.cleaning_rule_register", "audit.cleaning_step_log")
FORBIDDEN = (
    (re.compile(r"(?im)^\s*(BEGIN|COMMIT|ROLLBACK|SAVEPOINT|RELEASE)\b"), "Transaction control belongs to the runner."),
    (re.compile(r"(?is)\b(CREATE|DROP|ALTER)\s+DATABASE\b"), "Database DDL is outside the AN9 runner scope."),
    (re.compile(r"(?is)\bALTER\s+SYSTEM\b"), "ALTER SYSTEM is not permitted."),
    (re.compile(r"(?is)\bVACUUM\b"), "VACUUM cannot run inside the rule transaction."),
    (re.compile(r"(?is)\b(CREATE|REINDEX)\s+INDEX\s+CONCURRENTLY\b"), "Concurrent index operations are not transaction-safe."),
)


def sha256_text(value: str) -> str:
    return hashlib.sha256(value.encode("utf-8")).hexdigest().upper()


def read_headers(sql: str) -> dict[str, str]:
    values = {}
    for name in HEADERS:
        match = re.search(rf"(?im)^\s*--\s*{re.escape(name)}\s*:\s*(.+?)\s*$", sql)
        if match:
            values[name] = match.group(1).strip()
    missing = [name for name in HEADERS if not values.get(name)]
    if missing:
        raise ValueError("Missing required SQL headers: " + ", ".join(missing))
    return values


def resolve_sql_file(value: str) -> Path:
    path = (ROOT / value).resolve()
    if SQL_ROOT not in path.parents or path.suffix.lower() != ".sql" or not path.is_file():
        raise ValueError("Provide an existing .sql file inside sql/07_an9_cleaning/.")
    if path.name == "00_an9_continuity_inventory.sql":
        raise ValueError("AN9.00 is executed from Notebook 12; this runner accepts only later C9 transformation SQL.")
    return path


def export_result(cursor: psycopg.Cursor, folder: Path, number: int) -> dict:
    columns = [column.name for column in cursor.description]
    path = folder / f"result_set_{number:02d}.csv"
    count = 0
    with path.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(columns)
        while rows := cursor.fetchmany(10000):
            writer.writerows(rows)
            count += len(rows)
    digest = hashlib.sha256(path.read_bytes()).hexdigest().upper()
    return {"result_set": number, "file": path.name, "rows": count,
            "columns": columns, "sha256": digest}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sql_file", help="Repository-relative C9 rule SQL path.")
    parser.add_argument("--rule-id", required=True, help="Rule identifier, e.g. C9.04.")
    parser.add_argument("--mode", choices=("dry-run", "write"), default="dry-run")
    parser.add_argument("--approval-reference")
    parser.add_argument("--confirm-write", action="store_true")
    parser.add_argument("--statement-timeout-ms", type=int, default=0)
    args = parser.parse_args()

    if not re.fullmatch(r"C9\.\d{2}", args.rule_id):
        raise ValueError("Rule ID must use C9.NN format.")
    if args.statement_timeout_ms < 0:
        raise ValueError("Statement timeout must be zero or positive.")
    if args.mode == "write" and (
        not args.approval_reference
        or not args.approval_reference.strip()
        or args.approval_reference.strip() == "DRY_RUN_NOT_APPROVED"
        or not args.confirm_write
    ):
        raise SystemExit(
            "WRITE BLOCKED: provide a non-empty, non-sentinel --approval-reference "
            "and --confirm-write."
        )
    if args.mode == "dry-run" and (args.approval_reference or args.confirm_write):
        raise SystemExit("Do not supply write-approval arguments in dry-run mode.")

    sql_path = resolve_sql_file(args.sql_file)
    sql = sql_path.read_text(encoding="utf-8")
    headers = read_headers(sql)
    if headers["Rule ID"] != args.rule_id:
        raise ValueError(f"SQL declares {headers['Rule ID']}, not {args.rule_id}.")
    for pattern, message in FORBIDDEN:
        if pattern.search(sql):
            raise ValueError(message)
    missing = [
        name for name in AUDIT_TABLES
        if not re.search(rf"(?is)\bINSERT\s+INTO\s+{re.escape(name)}\b", sql)
    ]
    if missing:
        raise ValueError(
            "Rule SQL must contain an INSERT INTO statement for both audit tables: "
            + ", ".join(missing)
        )

    load_dotenv(ROOT / ".env", override=False)
    password = os.getenv("DB_PASSWORD")
    if not password or password == "CHANGE_ME":
        raise RuntimeError("DB_PASSWORD is missing or still CHANGE_ME.")
    options = ("-c default_transaction_read_only=off "
               f"-c statement_timeout={args.statement_timeout_ms} -c lock_timeout=5000")
    connection = psycopg.connect(
        host=os.getenv("DB_HOST", "localhost"), port=os.getenv("DB_PORT", "5432"),
        dbname=TARGET_DATABASE, user=os.getenv("DB_USER", "postgres"),
        password=password, options=options,
        application_name=f"oulad-an9-{args.rule_id.lower()}", autocommit=False,
    )
    folder = OUTPUT_ROOT / f"{args.rule_id}_{datetime.now(timezone.utc):%Y%m%dT%H%M%S%fZ}"
    folder.mkdir(parents=True, exist_ok=False)
    result_sets = []
    started = time.perf_counter()
    outcome = "ROLLED_BACK"
    sql_hash = sha256_text(sql)

    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT current_database(), current_user, current_setting('transaction_read_only')")
            database, user, read_only = cursor.fetchone()
            if database != TARGET_DATABASE or str(read_only).lower() != "off":
                raise RuntimeError("Safety stop: wrong database or transaction is not write-capable.")
            cursor.execute(
                "SELECT set_config('oulad.rule_id', %s, true), "
                "set_config('oulad.rule_version', %s, true), "
                "set_config('oulad.approval_reference', %s, true), "
                "set_config('oulad.sql_sha256', %s, true)",
                (args.rule_id, headers["Rule Version"],
                 args.approval_reference or "DRY_RUN_NOT_APPROVED", sql_hash),
            )
            cursor.execute(sql, prepare=False)
            index = 0
            while True:
                if cursor.description is not None:
                    index += 1
                    result_sets.append(export_result(cursor, folder, index))
                if not cursor.nextset():
                    break
        if args.mode == "write":
            connection.commit()
            outcome = "COMMITTED"
        else:
            connection.rollback()
            outcome = "DRY_RUN_ROLLED_BACK"
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()

    manifest = {
        "rule_id": args.rule_id, "rule_version": headers["Rule Version"],
        "sql_file": sql_path.relative_to(ROOT).as_posix(), "sql_sha256": sql_hash,
        "executed_at_utc": datetime.now(timezone.utc).isoformat(),
        "mode": args.mode, "transaction_outcome": outcome,
        "approval_reference": args.approval_reference,
        "database": {"database": database, "user": user, "transaction_read_only": read_only},
        "elapsed_seconds": round(time.perf_counter() - started, 3),
        "result_set_count": len(result_sets), "result_sets": result_sets,
        "audit_tables_required": list(AUDIT_TABLES),
    }
    manifest_path = folder / "execution_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Rule: {args.rule_id} v{headers['Rule Version']}")
    print(f"Database: {database}; mode: {args.mode}; transaction: {outcome}")
    print(f"Result sets: {len(result_sets)}; manifest: {manifest_path.relative_to(ROOT)}")
    print("Dry-run changes were rolled back." if args.mode == "dry-run"
          else "Transaction committed; verify the PostgreSQL audit records.")


if __name__ == "__main__":
    main()
