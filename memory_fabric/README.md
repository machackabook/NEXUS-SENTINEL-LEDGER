# GAIA Memory Fabric — Shared Event Contract

Version: 2.0.0  
Status: integration foundation; local journal implementation included  
Authority: NEXUS-SENTINEL-LEDGER  
Promotion model: Observe → Propose → Validate → Promote

## Purpose

Provide a common, provenance-bearing memory event format for connected GAIA/NEXUS repositories. This package is the shared contract and local append-only event journal. It is not a hosted multi-tenant service and does not imply that remote repositories can read one another without an authenticated transport.

## Invariants

- Every event has a unique event_id, project, event_type, source, author, UTC timestamp, schema version and payload.
- Events are chained with SHA-256 over canonical JSON; each event commits to the previous event hash.
- Duplicate event IDs are rejected.
- The journal is append-only at the application layer; filesystem administrators can still alter or delete it.
- Invalid or truncated journals fail closed. Do not silently truncate, repair, rewrite, or promote them.
- Secrets, access tokens, cookies, private keys, credentials, raw chat transcripts and unnecessary personal data must never be placed in payloads.
- Cross-project reads are deny-by-default. Project-specific policy determines which event classes can be shared.
- Ingestion is not canonical promotion. Human/ADAM proof gates remain authoritative.

## Package

- `client.py`: standard-library local journal writer, verifier and filtered query interface.
- `event.schema.json`: event envelope schema.
- `../integrations/REPOSITORY-MESH.json`: repository roles and trust boundaries.

## Quick start

```bash
python memory_fabric/client.py verify --root ./var/memory
python memory_fabric/client.py query --root ./var/memory --project NEXUS --limit 25
python memory_fabric/client.py ingest --root ./var/memory --project NEXUS --event-type build.receipt --source github-actions --author ci --payload '{"status":"passed","commit":"<sha>"}'
```

The sample commands are local operations. Queries verify the journal before returning matching events, newest first. No network request or cross-repository write is performed.

## Federation contract

A future authenticated bridge may transport validated event envelopes between repositories. It must use TLS, scoped credentials stored outside Git, idempotency keys, explicit allowlists, audit receipts, bounded retries and a quarantine queue. A remote endpoint is not assumed or hard-coded here.

## Recovery

A failed verification blocks further writes. Preserve the original journal, copy it to an isolated evidence location, investigate the first invalid line, and recover only through a separately reviewed recovery procedure that records the original digest and operator approval.

## Evidence levels

E0 idea; E1 design; E2 implementation present; E3 deterministic tests pass; E4 integration tests pass; E5 security/recovery review complete; E6 production behavior observed. Repository presence alone is not production verification.
