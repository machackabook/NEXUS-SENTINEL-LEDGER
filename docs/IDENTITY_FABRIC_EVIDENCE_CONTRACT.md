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

 
## PHASE X — GOD / APEX / ADAM evidence contract

Phase X is enhancement-only. The ledger must not authorize or record execution of password rotation, credential/session/token/passkey/authenticator revocation, recovery-factor changes, account lockout, production enrollment or device de-registration. No such operation is in Phase X scope.

Required governance evidence:
- GOD policy reference, version, digest, signature/key reference and activation boundary (metadata only; never private policy contents).
- Proposal digest and exact source commit/provenance.
- APEX VALIDATOR verdict and evidence references.
- ADAM lifecycle state: OBSERVE, PROPOSE, VALIDATE or PROMOTE.
- GCF finality result, HCCGN proof reference and justice verdict.
- EVE independent verification result and dissent record.
- Ledger sequence, previous digest, event digest, signer reference and checkpoint result.

Verdict vocabulary: NOT_CHECKED, PASS, FAIL, UNKNOWN, NOT_APPLICABLE. UNKNOWN is never PASS. A missing mandatory predicate blocks promotion. ADAM commitment requires GOD authority AND APEX approval AND GCF finality AND HCCGN proof AND justice. EVE dissent or failed verification forces HOLD for review.

GOD policy remains private and authoritative. Amendments must be authenticated, future-activated, monotonically sequenced and predecessor-linked; finalized commitments are immutable. The ledger records references and receipts, not protected policy contents or secrets.

Permitted events include identity.enhancement_observed, identity.proposal_created, identity.apex_validation, identity.adam_gate_transition, identity.gcf_finality_checked, identity.hccgn_proof_checked, identity.justice_checked, identity.eve_verification, identity.promotion_blocked and identity.enhancement_promoted.

Never emit a credential mutation event from Phase X. Preserve failed/unknown evidence append-only. This contract describes required evidence; it does not claim any gate passed.
