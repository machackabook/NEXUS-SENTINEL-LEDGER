# USB SHA-256d Receipt Contract v1

Producer: CRYPTIC USB SHA256d LAN Gateway. Job authority: NCBRE Bitcoin template adapter. Fleet route: NEXUS. Verification: independent NCBRE verifier then ADAM. Durable index: NEXUS-SENTINEL-LEDGER.

The receipt carries the exact 80-byte serialized Bitcoin header, uint32 nonce, display-order block hash, little-endian PoW integer, separate share and network targets, driver telemetry provenance, source/driver revision, and append-only ledger lineage.

Recompute SHA256(SHA256(header)) independently; interpret digest as a little-endian integer; confirm nonce is inside its assigned half-open range; correlate pool response by exact job/share identity; validate full block and active-chain inclusion using an independently operated Bitcoin node.

WORK_VERIFIED is not POOL_ACCEPTED; POOL_ACCEPTED is not NETWORK_ACCEPTED; NETWORK_ACCEPTED is not CHAIN_CONFIRMED. Sparsebundle bands are filesystem storage units, not a mining accelerator or hash-work unit. Archive bytes separately from searchable metadata and require read-back digest equality before recording replication as verified.
