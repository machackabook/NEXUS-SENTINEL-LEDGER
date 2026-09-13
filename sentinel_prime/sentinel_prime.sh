#!/usr/bin/env bash
# SENTINEL-META-BEGIN
# id: 137451921129154222|SENTINEL-PRIME|CORE
# version: 1.0.0
# component: sentinel-prime-core
# classification: production-integrity-gate
# copyright: Copyright (c) 2026 Cryptic Nexus LLC / The Architect. All rights reserved.
# hash-policy: sha256
# resonance: synapse=bidirectional; ingestion=quarantine; osmosis=promotion; provenance=hash-chain
# tunability: loss=weighted-integrity; optimizer=deterministic-validation; regularization=policy-enforcement
# SENTINEL-META-END
set -euo pipefail
printf '%s\n' '[SENTINEL PRIME] gate core loaded'
exec python3 "$(dirname "$0")/gate.py" "$@"
