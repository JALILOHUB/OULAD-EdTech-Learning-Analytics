"""Read-only repository reference scan for AN9–AN13 identifiers.

The script reads tracked Git blobs at a selected ref and writes a CSV report.
It does not modify repository files or Git history. Output is local and ignored.
"""

from __future__ import annotations

import argparse
import csv
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "outputs" / "an9" / "reference_scan" / "an9_reference_scan.csv"
IDENTIFIER = re.compile(r"(?<![A-Za-z0-9_])AN(?:9|10|11|12|13)(?![A-Za-z0-9_])")
TEXT_SUFFIXES = {".md", ".sql", ".py", ".txt", ".ipynb", ".yml", ".yaml", ".toml"}


def git(*args: str) -> str:
    result = subprocess.run(
        ["git", "-C", str(ROOT), *args],
        check=True,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    return result.stdout


def classify(path: str, line: str) -> tuple[str, str]:
    lower = line.lower()
    if "an9.00" in lower or re.search(r"\bAN(?:9|10|11|12|13)\.\d+", line):
        return "evidence/query identifier", "Numbered query or execution evidence"
    if "power bi" in lower and "an9" in lower:
        return "historical identifier", "Legacy AN9 Power BI reference"
    if "predictive" in lower and "an10" in lower:
        return "historical identifier", "Legacy AN10 predictive-readiness reference"
    if "an11" in lower and ("final" in lower or "consolidated report" in lower):
        return "historical identifier", "Legacy AN11 final-report reference"
    if any(token in lower for token in ("roadmap", "planned", "next phase", "downstream", "will follow")):
        return "current/future roadmap candidate", "Roadmap language requires contextual review"
    if path.startswith(("notebooks/", "sql/", "reports/evidence/")):
        return "historical/evidence candidate", "Technical or retained evidence path; preserve unless proven otherwise"
    return "ambiguous reference", "Manual context review required"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ref", default="HEAD", help="Git ref or commit to scan (default: HEAD).")
    args = parser.parse_args()

    paths = [
        item for item in git("ls-tree", "-r", "--name-only", args.ref).splitlines()
        if Path(item).suffix.lower() in TEXT_SUFFIXES
    ]
    rows: list[dict[str, str | int]] = []
    counts = {f"AN{number}": 0 for number in (9, 10, 11, 12, 13)}

    for path in paths:
        try:
            content = git("show", f"{args.ref}:{path}")
        except subprocess.CalledProcessError:
            continue
        for line_number, line in enumerate(content.splitlines(), start=1):
            for match in IDENTIFIER.finditer(line):
                identifier = match.group(0)
                counts[identifier] += 1
                classification, reason = classify(path, line)
                rows.append({
                    "ref": args.ref,
                    "path": path,
                    "line": line_number,
                    "identifier": identifier,
                    "context": line.strip()[:500],
                    "proposed_classification": classification,
                    "classification_reason": reason,
                })

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with OUTPUT.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(
            stream,
            fieldnames=[
                "ref", "path", "line", "identifier", "context",
                "proposed_classification", "classification_reason",
            ],
        )
        writer.writeheader()
        writer.writerows(rows)

    print(f"Scanned ref: {args.ref}")
    print(f"Tracked text files inspected: {len(paths):,}")
    print(f"Identifier occurrences: {len(rows):,}")
    for identifier, count in counts.items():
        print(f"{identifier}: {count:,}")
    print(f"CSV: {OUTPUT.relative_to(ROOT)}")
    print("Read-only: repository files and Git history were not modified.")


if __name__ == "__main__":
    main()
