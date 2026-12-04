# Identity Fabric — Sentinel Evidence Contract

This repository records redacted evidence only. It must never store passwords, private keys, recovery codes, TOTP seeds, cookies, bearer tokens or authenticator secrets.

## Event classes
- identity.discovered
- identity.approval_granted
- identity.recovery_verified
- identity.credential_staged
- identity.provider_update_verified
- identity.session_revocation_verified
- identity.authenticator_revocation_verified
- identity.device_enrollment_verified
- identity.rotation_committed
- identity.operation_failed
- identity.operation_unsupported
- identity.human_review_required

## Evidence requirements
Record opaque subject/device references, provider, operation, result, policy version, timestamp and digest. Redact provider response bodies. Append evidence; never rewrite ledger.appendonly.

## Safety invariants
- Proposal is not execution; staged is not verified.
- Provider API failure is not success.
- Do not revoke an old factor until replacement authentication and recovery are verified, except explicitly authorized emergency containment.
- BLE absence alone is not grounds for destructive revocation.
- Keep at least two independently stored recovery options.
- Human review is mandatory for unknown providers, ambiguous device identity, failed attestation or irreversible operations.

## Commit gate
DISCOVERED -> AUTHORIZED -> RECOVERY_VERIFIED -> STAGED -> PROVIDER_UPDATED -> NEW_FACTORS_VERIFIED -> OLD_FACTORS_REVOKED -> COMMITTED.
Any failure enters HOLD and emits a redacted receipt. Rollback is provider-specific and must be verified.

Canonical contract: Azazeleous/CRYPTIC/docs/NEXUS_IDENTITY_FABRIC_V1.md.
