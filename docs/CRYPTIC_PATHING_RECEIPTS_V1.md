# CRYPTIC Pathing & Feature Integration — Sentinel Receipts

**Schema:** `schemas/cryptic.universal-mining-receipt.v1.schema.json`  
**Documentation:** `docs/UNIVERSAL_MINING_RECEIPTS.md`

| Feature | Contract / symbol | Path | Integration |
|---|---|---|---|
| Receipt validation shape | JSON Schema `cryptic.universal-mining.v1` | `schemas/cryptic.universal-mining-receipt.v1.schema.json` | Defines required receipt fields and allowed domains |
| Receipt policy | admission semantics | `docs/UNIVERSAL_MINING_RECEIPTS.md` | Observed/correlated/verified/rejected states |
| Append-only writer requirements | ordered validation steps | same | Recompute digest, assign sequence/previous hash, preserve duplicates |
| Contract registration | mesh contract manifest | `mesh/UNIVERSAL_MINING_CONTRACTS.json` | Publishes the schema contract for consumers |

## Source links

- Canonical producer: https://github.com/Azazeleous/CRYPTIC/blob/enhancement/universal-mining-v1-20261203/src/mining/universal.py
- Schema: https://github.com/machackabook/NEXUS-SENTINEL-LEDGER/blob/enhancement/universal-mining-receipts-v1-20261203/schemas/cryptic.universal-mining-receipt.v1.schema.json
- Contract docs: https://github.com/machackabook/NEXUS-SENTINEL-LEDGER/blob/enhancement/universal-mining-receipts-v1-20261203/docs/UNIVERSAL_MINING_RECEIPTS.md

## Integration status

This PR adds a schema and contract only. It does not add or claim a live ledger writer, signature verifier, or production receipt admission endpoint.