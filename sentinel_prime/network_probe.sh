#!/usr/bin/env bash
set -u
ROOT="${NEXUS_REMEDY_ROOT:-$(cd -- "$(dirname -- "$0")/.." && pwd)}"; LEDGER="$ROOT/ledger.appendonly"
TARGETS="${NEXUS_NETWORK_TARGETS:-127.0.0.1:22,127.0.0.1:80}"
for item in ${TARGETS//,/ }; do host="${item%:*}"; port="${item##*:}"; start="$(date +%s%3N)"; status=FAIL
  if timeout 3 bash -c "</dev/tcp/$host/$port" 2>/dev/null; then status=OK; fi
  end="$(date +%s%3N)"; latency=$((end-start))
  printf '%s\tNETWORK_HEALTH\ttarget=%s:%s\tstatus=%s\tlatency_ms=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$host" "$port" "$status" "$latency" >> "$LEDGER"
  printf '%s:%s %s %sms\n' "$host" "$port" "$status" "$latency"
done
