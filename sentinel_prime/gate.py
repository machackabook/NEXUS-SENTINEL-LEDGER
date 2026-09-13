#!/usr/bin/env python3
# SENTINEL-META-BEGIN
# id: 137451921129154222|SENTINEL-PRIME|GATE
# version: 1.0.0
# component: sentinel-prime-gate
# classification: production-integrity-gate
# copyright: Copyright (c) 2026 Cryptic Nexus LLC / The Architect. All rights reserved.
# hash-policy: sha256
# resonance: synapse=bidirectional; ingestion=quarantine; osmosis=promotion; provenance=hash-chain
# tunability: loss=weighted-integrity; optimizer=deterministic-validation; regularization=policy-enforcement
# SENTINEL-META-END

from __future__ import annotations

import hashlib
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
META_BEGIN = "SENTINEL-META-BEGIN"
META_END = "SENTINEL-META-END"
CODE_EXTENSIONS = {
    ".py", ".pyw", ".sh", ".bash", ".zsh", ".fish", ".js", ".jsx", ".ts", ".tsx",
    ".mjs", ".cjs", ".go", ".rs", ".java", ".kt", ".kts", ".c", ".h", ".cc", ".cpp",
    ".cxx", ".hpp", ".cs", ".swift", ".php", ".rb", ".lua", ".dart", ".scala", ".sql",
    ".html", ".htm", ".css", ".scss", ".vue", ".svelte"
}
EXCLUDED_PREFIXES = (".git/", ".github/dependabot", "vendor/", "node_modules/", "dist/", "build/")
SECRET_PATTERNS = [
    re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----"),
    re.compile(r"\bsk-[A-Za-z0-9_-]{20,}\b"),
    re.compile(r"AIza[0-9A-Za-z_-]{20,}"),
]


def git_changed_files() -> list[pathlib.Path]:
    cmd = ["git", "-C", str(ROOT), "diff", "--cached", "--name-only", "--diff-filter=ACMR"]
    staged = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout.splitlines()
    if staged:
        return [ROOT / p for p in staged]
    cmd = ["git", "-C", str(ROOT), "diff", "--name-only", "--diff-filter=ACMR", "HEAD"]
    working = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout.splitlines()
    return [ROOT / p for p in working]


def has_metadata(text: str) -> bool:
    return META_BEGIN in text and META_END in text and "id:" in text and "version:" in text and "copyright:" in text


def contains_secret(text: str) -> bool:
    return any(p.search(text) for p in SECRET_PATTERNS)


def main() -> int:
    try:
        files = git_changed_files()
    except subprocess.CalledProcessError as exc:
        print(f"SENTINEL ERROR: git inspection failed: {exc}", file=sys.stderr)
        return 2

    failures: list[str] = []
    checked = 0
    for path in files:
        rel = path.relative_to(ROOT).as_posix()
        if any(rel.startswith(prefix) for prefix in EXCLUDED_PREFIXES):
            continue
        if path.suffix.lower() not in CODE_EXTENSIONS or not path.is_file():
            continue
        checked += 1
        text = path.read_text(encoding="utf-8", errors="replace")
        if not has_metadata(text):
            failures.append(f"metadata missing: {rel}")
        if contains_secret(text):
            failures.append(f"possible secret detected: {rel}")

    print(f"SENTINEL PRIME: checked={checked} failures={len(failures)}")
    for failure in failures:
        print(f"BLOCK: {failure}")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
