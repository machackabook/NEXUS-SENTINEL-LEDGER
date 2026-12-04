# Nexus Bridge Evidence Receipt Contract v1

**Protocol:** `NEXUS-BRIDGE/1`  
**Ledger role:** append-only evidence, not runtime authorization  
**Status:** schema/operating contract; no new bridge runtime is claimed deployed.

## 1. Purpose

The Sentinel ledger records what the bridge requested, what policy allowed, what a worker actually did, what verification observed, and whether ADAM promoted or rejected the result. It does not grant capabilities, trust network devices, or authorize remote sessions.

## 2. Receipt event

Each event is canonicalized using RFC 8785 JSON Canonicalization Scheme (JCS) before hashing. The event digest is SHA-256 over the canonical event body excluding `event_sha256` and `signature`. The signer signs a domain-separated message:

`NEXUS-BRIDGE-RECEIPT/1\n{event_sha256}`

The next event includes the previous event digest. Periodically anchor a signed ledger head to an independently administered checkpoint. A hash chain without an external checkpoint cannot, by itself, prove that its tail was not truncated or that a fork was not created.

## 3. Required fields

- `schema`, `event_id`, `sequence`, `timestamp`;
- `task_id`, optional `session_id`, `request_id`;
- actor, worker, enrolled device, target, origin;
- requested and granted capabilities;
- approval reference and policy version;
- event type and result state;
- input/output SHA-256 digests where applicable;
- previous event digest, event digest, signer key reference, signature;
- redaction manifest and evidence references.

Never write bearer tokens, passwords, TURN credentials, private keys, browser cookies, raw screen/audio/video payloads, or private customer data to the ledger. Store approved media separately under a distinct retention policy; the receipt records only its digest and controlled reference.

## 4. Event taxonomy

`TASK_REQUESTED`, `AUTHENTICATED`, `AUTHORIZED`, `DENIED`, `WORKSPACE_CREATED`, `BROWSER_SESSION_STARTED`, `DESKTOP_SESSION_STARTED`, `RTC_NEGOTIATED`, `TURN_RELAY_ALLOCATED`, `ACTION_EXECUTED`, `VERIFICATION_COMPLETED`, `SESSION_REVOKED`, `TASK_FAILED`, `ADAM_PROMOTED`, `ADAM_REJECTED`.

An event name records an observed transition only. Do not append `RTC_NEGOTIATED` or `TURN_RELAY_ALLOCATED` until actual telemetry proves it occurred.

## 5. Result states

`REQUESTED`, `AUTHORIZED`, `DENIED`, `RUNNING`, `SUCCEEDED`, `FAILED`, `REVOKED`, `EXPIRED`, `NEEDS_REVIEW`.

A worker timeout is not success. A created branch is not a merged change. A green unit test is not production verification.

## 6. Append and verification procedure

1. Validate schema and event-type/result compatibility.
2. Verify actor and worker identity, grant digest, policy version, and approval reference.
3. Verify input/output digests against the referenced artifacts.
4. Verify previous digest equals the current verified ledger head.
5. Canonicalize and compute event SHA-256.
6. Obtain the approved signer signature; do not store private signing keys in this repository.
7. Append atomically; reject sequence gaps and duplicate event IDs.
8. Independently verify the new head and periodically anchor it.
9. Preserve all failed, denied, and revoked events; do not rewrite history.

## 7. Reconciliation

A repository PR is evidence of proposed source change, not proof of deployment. A GitHub Actions success is evidence only for the exact commit and tests executed. Browser screenshots are evidence of visible page state, not proof of hidden backend state. WebRTC connection telemetry proves transport establishment only; it does not prove authorization unless the associated signed grant and peer binding also verify.

## 8. Cross-repository references

- Public architecture: [Gaia Nexus Bridge Federation v1](https://github.com/machackabook/Gaia-The-Nexus-Generation/blob/main/docs/NEXUS-BRIDGE-FEDERATION-V1.md).
- Runtime adapter contract: [CRYPTIC Nexus Bridge Adapter Contract v1](https://github.com/Azazeleous/CRYPTIC/blob/main/docs/NEXUS-BRIDGE-ADAPTER-CONTRACT-V1.md).
- Private operator contract and worker registry are maintained in the private Nexus control workspace; do not mirror private endpoints or operator secrets into public repositories.
