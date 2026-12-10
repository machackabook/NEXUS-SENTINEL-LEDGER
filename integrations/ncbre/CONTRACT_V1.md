# NEXUS NCBRE Receipt Mesh Contract v1

**Status:** contract-only; no live Sentinel service is assumed.

NCBRE produces typed evidence events for Bitcoin node observations, template snapshots, nonce lane allocation/progress, header verification, candidate submission, and later chain observation.

## Receipt mapping

Each NCBRE event should retain:
- schema and event type;
- stable event/job/session/correlation IDs;
- source repository, commit, and software version;
- UTC timestamp;
- network/template/header identity;
- exact nonce interval and measured work count;
- verification state and prior receipt hash;
- redacted evidence reference.

The local NCBRE JSONL ledger is hash-linked. Sentinel may validate and append a compatible receipt envelope through its own receipt contract; it must not treat a local hash chain as externally immutable without anchoring evidence.

## Non-escalation invariant

A mining alert is an observation, not authorization to execute a remedy. NCBRE receipts must never directly invoke Sentinel remediation, hotswap, shell, package-manager, device, or network mutation functions. Remedy proposals remain subject to the Sentinel CURRENT/FALLBACK verification and approval contract.

## Promotion

Pin the Sentinel receipt schema revision, implement a narrow receipt adapter, validate signatures/digests and replay controls, and test rejection of malformed or duplicate events. Preserve append-only history.
