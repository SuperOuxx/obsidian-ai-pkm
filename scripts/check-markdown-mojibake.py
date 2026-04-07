#!/usr/bin/env python3
"""Fail if repository markdown files contain common mojibake markers."""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path


SUSPICIOUS_PATTERNS = [
    ("\uFFFD", "replacement character"),
    ("鈥", "common mojibake dash/quote marker"),
    ("鈫", "common mojibake arrow marker"),
    ("鈹", "common mojibake line-drawing marker"),
    ("馃", "common mojibake emoji prefix"),
    ("锟", "common mojibake placeholder marker"),
]

EXCLUDE_PARTS = {".git", "node_modules"}


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Check repository markdown files for likely mojibake."
    )
    parser.add_argument(
        "--root",
        default=".",
        help="Repository root to scan. Defaults to current directory.",
    )
    return parser.parse_args()


def list_markdown_files(root: Path) -> list[Path]:
    try:
        result = subprocess.run(
            ["git", "-C", str(root), "ls-files", "*.md"],
            check=True,
            capture_output=True,
            text=True,
            encoding="utf-8",
        )
        files = [root / line for line in result.stdout.splitlines() if line.strip()]
        if files:
            return files
    except (subprocess.CalledProcessError, FileNotFoundError):
        pass

    files = []
    for path in root.rglob("*.md"):
        if any(part in EXCLUDE_PARTS for part in path.parts):
            continue
        files.append(path)
    return sorted(files)


def scan_file(path: Path, root: Path) -> list[str]:
    text = path.read_text(encoding="utf-8", errors="replace")
    findings: list[str] = []
    for lineno, line in enumerate(text.splitlines(), 1):
        matched = [label for marker, label in SUSPICIOUS_PATTERNS if marker in line]
        if matched:
            preview = re.sub(r"\s+", " ", line).strip()
            findings.append(
                f"{path.relative_to(root)}:{lineno}: {', '.join(matched)} :: {preview}"
            )
    return findings


def main() -> int:
    args = parse_args()
    root = Path(args.root).resolve()

    findings: list[str] = []
    for path in list_markdown_files(root):
        findings.extend(scan_file(path, root))

    if findings:
        print("Markdown mojibake check failed.\n")
        for item in findings:
            print(item)
        print(f"\nFound {len(findings)} suspicious markdown line(s).")
        return 1

    print("Markdown mojibake check passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
