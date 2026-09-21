#!/usr/bin/env bash
set -u
umask 077
ROOT="${NEXUS_REMEDY_ROOT:-$(cd -- "$(dirname -- "$0")/.." && pwd)}"
STATE="$ROOT/.nexus/remedy"; CARDS="$ROOT/remedy-cards"; LEDGER="$ROOT/ledger.appendonly"
CURRENT="$STATE/current.ref"; FALLBACK="$STATE/fallback.ref"
mkdir -p "$STATE" "$CARDS"
stamp(){ date -u +%Y-%m-%dT%H:%M:%SZ; }
classify(){ case "$1" in *syntax*|*parse*|*"unexpected token"*|*"invalid syntax"*) echo syntax;; *"command not found"*|*"No such file"*|*"not found"*) echo dependency;; *"permission denied"*|*"Access is denied"*) echo permission;; *connection*|*timeout*|*network*|*refused*) echo network;; *checksum*|*signature*|*integrity*) echo integrity;; *) echo runtime;; esac; }
alert(){
  lang="$1"; rc="$2"; target="$3"; cmd="$4"; err="$5"; now="$(stamp)"; kind="$(classify "$err")"
  id="$(printf '%s\0%s\0%s\0%s' "$lang" "$kind" "$cmd" "$now" | sha256sum | awk '{print substr($1,1,20)}')"
  dir="$CARDS/$lang/$kind"; mkdir -p "$dir"; file="$dir/$id.card"
  { echo NEXUS_REMEDY_CARD_V1; printf 'ID: %s\nTIMESTAMP: %s\nLANGUAGE: %s\nCLASS: %s\nEXIT: %s\nTARGET: %s\n' "$id" "$now" "$lang" "$kind" "$rc" "$target"; printf 'COMMAND: %s\nERROR_DIGEST: %s\n\nERROR:\n%s\nSTATUS: ALERT_ONLY\n' "$cmd" "$(printf '%s' "$err" | sha256sum | awk '{print $1}')" "$err"; } > "$file"
  printf '%s\tALERT\t%s\t%s\n' "$now" "$id" "$file" >> "$LEDGER"
  echo "$file"
}
promote(){ candidate="$1"; test -e "$candidate" || return 2; if [ -s "$CURRENT" ]; then cp "$CURRENT" "$FALLBACK"; fi; printf '%s\n' "$candidate" > "$CURRENT"; printf '%s\tPROMOTE\tCURRENT=%s\tFALLBACK=%s\n' "$(stamp)" "$candidate" "$(cat "$FALLBACK" 2>/dev/null || true)" >> "$LEDGER"; }
case "$1" in alert) shift; alert "${1:-unknown}" "${2:-1}" "${3:-unknown}" "${4:-unknown}" "${5:-unknown}";; promote) promote "${2:-}";; status) printf 'CURRENT=%s\nFALLBACK=%s\nCARDS=%s\n' "$(cat "$CURRENT" 2>/dev/null || echo UNSET)" "$(cat "$FALLBACK" 2>/dev/null || echo UNSET)" "$CARDS";; *) echo 'usage: remedy_engine.sh alert|promote|status';; esac
