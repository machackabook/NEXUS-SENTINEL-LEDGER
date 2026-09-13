#!/usr/bin/env bash
# SENTINEL-META-BEGIN
# id: 137451921129154222|040592|433855274
# version: 9.0.0
# component: TDOC-META-WRAPPER / SENTINEL-PRIME
# classification: production-integrity-gate
# copyright: Copyright (c) 2026 Cryptic Nexus LLC / The Architect. All rights reserved.
# hash-policy: sha256
# resonance: synapse=bidirectional-event-channel; ingestion=quarantine-first; osmosis=validated-promotion; provenance=hash-chain
# tunability: loss=integrity-weighted; optimizer=deterministic-validation; regularization=policy-enforcement
# SENTINEL-META-END
set -euo pipefail

AE="${AE:-$HOME/Æ}"
TDOC_NAME="${TDOC_NAME:-tdoc-unnamed}"
ROOT="$AE/sentinel"
TDOC_DIR="$AE/autonomous"
TDOC_PATH="$TDOC_DIR/$TDOC_NAME.sh"
LEDGER="$ROOT/ledger.appendonly"
LOCK="$ROOT/.sentinel.lock"
MANIFEST_DIR="$ROOT/manifests"
QUARANTINE_DIR="$ROOT/quarantine"
PROMOTION_DIR="$ROOT/promoted"
REMEDY_DIR="$ROOT/remedy"
BEHAVIOR_DB="$ROOT/behavior.db"
mkdir -p "$TDOC_DIR" "$MANIFEST_DIR" "$QUARANTINE_DIR" "$PROMOTION_DIR" "$REMEDY_DIR"

log(){ printf '[%s] %s\n' "$(date -u '+%FT%TZ')" "$*"; }
sha(){ sha256sum "$1" | awk '{print $1}'; }

exec 9>"$LOCK"
if ! flock -n 9 2>/dev/null; then log 'SENTINEL BUSY: concurrent transaction denied'; exit 73; fi

TIMESTAMP="$(date -u '+%FT%TZ')"
SEQ="$(awk -F: '/^EVENT:/{n=$3+0} END{print n+1}' "$LEDGER" 2>/dev/null || echo 1)"
PARENT="$(tail -n1 "$LEDGER" 2>/dev/null | awk -F: '{print $NF}')"
PARENT="${PARENT:-GENESIS}"

cat > "$QUARANTINE_DIR/$TDOC_NAME.v$SEQ.sh" <<'PAYLOAD'
#!/usr/bin/env bash
# SENTINEL-META-BEGIN
# id: 137451921129154222|TDOC-RUNTIME
# version: 9.0.0
# component: generated-tdoc
# classification: quarantined-runtime
# copyright: Copyright (c) 2026 Cryptic Nexus LLC / The Architect. All rights reserved.
# hash-policy: sha256
# resonance: synapse=runtime; ingestion=quarantine; osmosis=promotion; provenance=manifest
# tunability: loss=runtime-integrity; optimizer=deterministic; regularization=policy
# SENTINEL-META-END
printf '%s\n' '[§] SENTINEL TDOC runtime active'
PAYLOAD
chmod 0755 "$QUARANTINE_DIR/$TDOC_NAME.v$SEQ.sh"

HASH="$(sha "$QUARANTINE_DIR/$TDOC_NAME.v$SEQ.sh")"
MANIFEST="$MANIFEST_DIR/$TDOC_NAME.v$SEQ.json"
cat > "$MANIFEST" <<EOF
{
  "id": "137451921129154222|040592|433855274",
  "version": "9.0.0",
  "sequence": $SEQ,
  "component": "$TDOC_NAME",
  "timestamp": "$TIMESTAMP",
  "parent_hash": "$PARENT",
  "sha256": "$HASH",
  "state": "quarantine",
  "resonance": {
    "synapse": "bidirectional-event-channel",
    "ingestion": "quarantine-first",
    "osmosis": "validated-promotion"
  }
}
EOF

if ! python3 -m json.tool "$MANIFEST" >/dev/null; then
  log 'SENTINEL BLOCK: manifest validation failed'; exit 65
fi

if grep -Eq 'sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{20,}|-----BEGIN .*PRIVATE KEY-----' "$QUARANTINE_DIR/$TDOC_NAME.v$SEQ.sh"; then
  log 'SENTINEL BLOCK: credential material detected'; exit 66
fi

cp "$QUARANTINE_DIR/$TDOC_NAME.v$SEQ.sh" "$PROMOTION_DIR/$TDOC_NAME.v$SEQ.sh"
PROMOTED_HASH="$(sha "$PROMOTION_DIR/$TDOC_NAME.v$SEQ.sh")"
if [[ "$PROMOTED_HASH" != "$HASH" ]]; then log 'SENTINEL BLOCK: promotion hash mismatch'; exit 67; fi
cp "$PROMOTION_DIR/$TDOC_NAME.v$SEQ.sh" "$TDOC_PATH"

EVENT="EVENT:$TDOC_NAME:$SEQ:$TIMESTAMP:HASH:$HASH:PARENT:$PARENT"
EVENT_HASH="$(printf '%s' "$EVENT" | sha256sum | awk '{print $1}')"
printf '%s:%s\n' "$EVENT" "$EVENT_HASH" >> "$LEDGER"

cat > "$REMEDY_DIR/$TDOC_NAME.v$SEQ.card" <<EOF
SENTINEL PRIME REMEDY CARD
id=137451921129154222|040592|433855274
version=9.0.0
sequence=$SEQ
component=$TDOC_NAME
state=promoted
sha256=$HASH
parent_hash=$PARENT
event_hash=$EVENT_HASH
timestamp=$TIMESTAMP
ledger=$LEDGER
EOF

printf '%s\n' "$SEQ $TIMESTAMP 0 $HASH" >> "$BEHAVIOR_DB"
log "SENTINEL PRIME: TDOC v$SEQ promoted; hash=$HASH"
