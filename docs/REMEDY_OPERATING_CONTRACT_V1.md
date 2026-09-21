# NEXUS Remedy / Evolution Contract v1

1. Observe before acting.
2. Alert before trigger.
3. Preserve verified CURRENT before repair.
4. Repair only in quarantine.
5. Verify syntax, integrity, tests, provenance, and required runtime checks.
6. Promote only a verified candidate.
7. Rotate CURRENT -> FALLBACK only at promotion.
8. Record the failed state and the repair lineage in append-only evidence.
9. Never force-reset or rewrite history to conceal a failure.
10. Never execute an unverified downloaded artifact.
11. Unknown model/provider/device/port state is NEEDS_REVIEW, not permission.
12. A remedy card is evidence and a reusable procedure; it is not an unconditional command.

## Error-advancement containment cycle

FAILURE -> ALERT -> FINGERPRINT -> MATCH TROVE -> APPLY VERIFIED REMEDY CANDIDATE -> VERIFY -> HOTSWAP -> CURRENT/FALLBACK ROTATION -> RECEIPT -> FUTURE ALERT USES THE NEWEST VERIFIED REMEDY.

The previous fallback becomes the current safety fallback only after the new repair is verified. This prevents an unverified fix from becoming the next failure source.
