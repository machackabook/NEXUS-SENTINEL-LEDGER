# NEXUS Sentinel Ledger — Evolution Schema

## Event envelope
Each event should carry:
- `event_id`
- `timestamp_utc`
- `actor`
- `repository`
- `operation`
- `input_hash`
- `output_hash`
- `parent_event`
- `status`

## Integrity model
Use append-only records and hash chaining. A correction creates a new event referencing the prior event; historical entries are not silently rewritten.

## Sentinel boundary
The sentinel observes repository/runtime health and reports anomalies. It must not harvest, store, or exfiltrate credentials. Secrets are represented only by non-reversible metadata where required for auditing.

## Promotion gate
OBSERVE → VERIFY → RECORD → REVIEW → PROMOTE.
