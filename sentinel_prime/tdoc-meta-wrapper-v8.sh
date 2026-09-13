#!/usr/bin/env bash
# ===================================================================
# [SS][TDOC-META-WRAPPER-V8-§-ENCRYPTED-SENTINEL]
#
# Copyright:
# The Architect / Nexus / Cryptic News LLC /
# Project: The Nexus Generation: GaiaSSoul /
# SERIES: The Nexus of Gaia /
# ID: 137451921129154222|040592|433855274
# ===================================================================
AE="${AE:-$HOME/Æ}"
TDOC_NAME="${TDOC_NAME:-tdoc-unnamed}"
TDOC_DIR="$AE/autonomous"
TDOC_PATH="$TDOC_DIR/$TDOC_NAME.sh"
TDOC_LINK="$AE/bin/${TDOC_NAME%%.sh}"
LOG_DIR="$AE/logs"
LEDGER="$AE/ledger.appendonly"
ENC_LEDGER="$AE/ledger.appendonly.gpg"
GOOD_HASH_DB="$AE/ledger.goodhash"
BEHAVIOR_DB="$AE/behavior.db"
REMEDY_DIR="$AE/remedy"
SYNC_DIR="$AE/cloud/NexusDrive"
mkdir -p "$AE/bin" "$TDOC_DIR" "$LOG_DIR" "$REMEDY_DIR" "$SYNC_DIR" 2>/dev/null || true
_log() { printf "[%s] %s\n" "$(date '+%F %T')" "$1" | tee -a "$LOG_DIR/ss_activity_$(date +%Y%m%d).log"; }
VERSION=$(grep -c "^TDOC:" "$LEDGER" 2>/dev/null || echo 0)
VERSION=$((VERSION + 1))
TIMESTAMP=$(date +%s)
cat > "$TDOC_PATH" <<§TDOC_PAYLOAD
#!/usr/bin/env bash
# Version: $VERSION
echo "[§] Running TDOC v$VERSION"
return 0 2>/dev/null || true
§TDOC_PAYLOAD
chmod +x "$TDOC_PATH"
ln -sf "$TDOC_PATH" "$TDOC_LINK"
HASH=$(sha256sum "$TDOC_PATH" | awk '{print $1}')
echo "# SHA256: $HASH" >> "$TDOC_PATH"
ANOMALY_SCORE=0
LAST_TIME=$(tail -n1 "$BEHAVIOR_DB" 2>/dev/null | awk '{print $2}')
LAST_VERSION=$(tail -n1 "$BEHAVIOR_DB" 2>/dev/null | awk '{print $1}')
if [ -n "$LAST_TIME" ]; then
  DELTA=$((TIMESTAMP - LAST_TIME))
  if [ "$DELTA" -lt 5 ]; then ANOMALY_SCORE=$((ANOMALY_SCORE + 2)); fi
fi
if [ -n "$LAST_VERSION" ]; then
  DIFF=$((VERSION - LAST_VERSION))
  if [ "$DIFF" -gt 3 ]; then ANOMALY_SCORE=$((ANOMALY_SCORE + 3)); fi
fi
PREV_HASH=$(grep "^$TDOC_NAME:" "$GOOD_HASH_DB" 2>/dev/null | tail -n1 | cut -d':' -f2)
if [ -n "$PREV_HASH" ] && [ "$PREV_HASH" != "$HASH" ]; then ANOMALY_SCORE=$((ANOMALY_SCORE + 5)); fi
echo "$VERSION $TIMESTAMP $ANOMALY_SCORE" >> "$BEHAVIOR_DB"
if [ "$ANOMALY_SCORE" -ge 5 ]; then RISK="HIGH"; elif [ "$ANOMALY_SCORE" -ge 3 ]; then RISK="MEDIUM"; else RISK="LOW"; fi
_log "Behavioral score: $ANOMALY_SCORE Risk: $RISK"
ENTRY="TDOC:$TDOC_NAME:VERSION:$VERSION:HASH:$HASH:TIME:$TIMESTAMP:RISK:$RISK"
echo "$ENTRY" >> "$LEDGER"
chattr +a "$LEDGER" 2>/dev/null || true
if command -v gpg >/dev/null 2>&1; then
  echo "$ENTRY" | gpg --batch --yes --armor --encrypt --recipient default >> "$ENC_LEDGER" 2>/dev/null || _log "GPG encryption failed."
fi
cp "$TDOC_PATH" "$TDOC_PATH.good.$VERSION"
echo "$TDOC_NAME:$HASH:$TDOC_PATH.good.$VERSION" >> "$GOOD_HASH_DB"
REMEDY_CARD="$REMEDY_DIR/remedy-${TDOC_NAME}-v${VERSION}.card"
cat > "$REMEDY_CARD" <<EOF
=========================================
REMEDY CARD
TDOC: $TDOC_NAME
Version: $VERSION
Hash: $HASH
Risk Level: $RISK
Anomaly Score: $ANOMALY_SCORE
Timestamp: $(date)
If HIGH risk: Verify GPG signature
Compare with ledger.appendonly
Restore from .good snapshot
Inspect behavior.db for spike pattern
Immutable Ledger: $LEDGER
Encrypted Ledger: $ENC_LEDGER
Behavior DB: $BEHAVIOR_DB
=========================================
EOF
if [ -d "$SYNC_DIR" ]; then
  cp "$LEDGER" "$SYNC_DIR/" 2>/dev/null || true
  cp "$ENC_LEDGER" "$SYNC_DIR/" 2>/dev/null || true
  cp "$REMEDY_CARD" "$SYNC_DIR/" 2>/dev/null || true
fi
_log "TDOC v$VERSION complete. Risk: $RISK"
echo "[§] ENCRYPTED SENTINEL TDOC COMPLETE — session alive."
return 0 2>/dev/null || true
