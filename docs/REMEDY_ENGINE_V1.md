# NEXUS Remedy Engine v1

Status: CANONICAL-DESIGN
Mode: ALERT-FIRST / QUARANTINE-REPAIR / VERIFIED-HOTSWAP

## Cycle
EXECUTE -> ALERT -> CAPTURE -> CLASSIFY -> ISOLATE -> REPAIR -> VERIFY -> PROMOTE -> FALLBACK-ROTATE -> RECEIPT

Two verified slots are maintained: CURRENT is the latest verified state; FALLBACK is the immediately preceding verified state. A repair is staged outside CURRENT. Only a passing verification bundle may be promoted. Failed repairs never replace CURRENT.

## Alert vs trigger
Execution emits an ALERT first. The alert is observational and never grants permission by itself. A classified trigger may request a repair workflow, but dangerous operations remain gated.

## Language coverage
The detector is extensible across shell, PowerShell, Python, JavaScript/TypeScript, JSON, YAML, TOML, XML, Markdown, Go, Rust, Java, C/C++, Kotlin, Swift, Ruby, PHP, Perl, Lua, SQL, Dockerfile, Make, and package manifests.

## Dpkg/package-tree tracing
Package-manager failures are captured as command-tree evidence. A local failure does not authorize mutation of an upstream package repository. Source changes require an explicit target, provenance, and verification.

## Remedy-card trove
The trove is logically unbounded: each unique incident fingerprint can produce an append-only card. Cards are sharded by language and error class.

## Safety invariant
Code is treated as trusted only after deterministic verification. Unknown or high-risk cases become NEEDS_REVIEW.
