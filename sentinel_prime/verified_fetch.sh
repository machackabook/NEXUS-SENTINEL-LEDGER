#!/usr/bin/env bash
set -u
ROOT="${NEXUS_REMEDY_ROOT:-$(cd -- "$(dirname -- "$0")/.." && pwd)}"; MANIFEST="$ROOT/config/artifacts.manifest"; OUT="$ROOT/.nexus/downloads"; mkdir -p "$OUT"
fail=0
while IFS='|' read -r name url expected; do
  case "$name" in ''|'#'*) continue;; esac
  if [[ ! "$expected" =~ ^[0-9a-fA-F]{64}$ || -z "$url" ]]; then echo "BLOCKED manifest: $name"; fail=1; continue; fi
  dest="$OUT/$name"; tmp="$dest.part"
  echo "ALERT: fetching approved artifact $name"
  curl --fail --location --proto '=https' --tlsv1.2 --retry 2 --connect-timeout 10 --max-time 300 -o "$tmp" "$url" || { rm -f "$tmp"; fail=1; continue; }
  actual="$(sha256sum "$tmp" | awk '{print $1}')"
  if [ "$actual" != "${expected,,}" ]; then echo "BLOCKED hash mismatch: $name"; rm -f "$tmp"; fail=1; continue; fi
  mv -f "$tmp" "$dest"; printf '%s\tVERIFIED_ARTIFACT\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$name" "$actual" >> "$ROOT/ledger.appendonly"
done < "$MANIFEST"
exit "$fail"
