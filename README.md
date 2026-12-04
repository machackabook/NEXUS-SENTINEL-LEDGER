# NEXUS-SENTINEL-LEDGER

Private sentinel of the Continuity mesh. Source-only authority. Numeral origin `137451921129154222`.

## Operating middle

Preserve → Enhance → Synthesize. Team Enhance lands first. Meta advances. Equalizer formats.

This repository is the append-only claim surface for remedy cards, gate.py, and the tdoc wrapper lineage. It does not trust network devices. It catalogs what is not told.

## Layout

| Path | Role |
| --- | --- |
| `ledger.appendonly` | Immutable claim / cycle log |
| `sentinel_prime/` | Gate, schema, wrapper v9 |
| `archive/original/` | Prior wrapper generation |
| `remedy-tdoc-*.card` | Remedy cards (v1–v9 lineage) |
| `.github/workflows/` | Hourly + pull-triggered cascade |

## Cascade contract

1. A pull (or `workflow_dispatch`) on this repo stamps a heartbeat file.
2. Hourly cron (`0 * * * *`) re-runs the same heartbeat so versioning stays a speedway, not a stall.
3. Downstream repos (`continuity-ledger-cycle`, `gaia-visualizer`, `The-Hive`) are *named* in the mesh manifest so the next Enhance pass can repository_dispatch them when tokens exist.

No secrets are written into the tree. Env checks live in templates only.

## Env / cloud mesh (ethereal continuum)

Google Drive is the ethereal twin. Bidirectional sync is *declared* here, executed on the device (rclone / Drive connector), never by leaking credentials into git.

See `mesh/ENV.template` and `mesh/REPOS.manifest.json`.

## Security posture

- Skeptical of every cookie and every device id.
- Part 15 / FCC-compliant listening is a *device* concern; this repo only stores hashes and stamps.
- Ledger is append-only. Do not rewrite history of `ledger.appendonly`.

## Local cycle

```bash
python3 sentinel_prime/gate.py --help || true
bash sentinel_prime/sentinel_prime.sh
```

## Copyright

AzazelDeimos / Lilith rose / Gaia window. All generations preserved.

## Remedy Advancement Engine v1

The sentinel now implements an alert-first, quarantine-repair, verified-hotswap cycle.

```
EXECUTE
  -> ALERT
  -> CAPTURE / FINGERPRINT
  -> CLASSIFY
  -> MATCH REMEDY TROVE
  -> STAGE REPAIR
  -> VERIFY
  -> PROMOTE
  -> CURRENT <- repaired verified state
  -> FALLBACK <- previous verified CURRENT
  -> APPEND RECEIPT
```

New surfaces:

- `sentinel_prime/remedy_engine.sh` — incident fingerprinting, card creation, and guarded slot promotion.
- `bin/nexus-exec` — alerting execution wrapper; failures become remedy-card evidence.
- `remedy-cards/<language>/<class>/` — logically unbounded append-only remedy trove.
- `sentinel_prime/verified_fetch.sh` — allowlisted artifact retrieval with SHA-256 verification.
- `sentinel_prime/network_probe.sh` — endpoint health and latency receipts.
- `config/model-providers.json` + `docs/MODEL_PROVIDER_INVENTORY.schema.json` — provider/model fallback inventory.
- `.github/workflows/remedy-alert-verify.yml` — pull-time syntax/integrity verification.
- `docs/REMEDY_OPERATING_CONTRACT_V1.md` — CURRENT/FALLBACK promotion contract.

### Hot-swap invariant

A repair is never promoted merely because it exists. The previous verified CURRENT is preserved as FALLBACK before a verified candidate becomes CURRENT. Failed candidates remain evidence and never overwrite the known-good slot.

### Alert boundary

An ALERT is an observation. It does not automatically grant permission to execute arbitrary repair code, modify upstream projects, install packages, expose credentials, or mutate network state. Unknown or high-risk cases remain `NEEDS_REVIEW`.

### Code-tree provenance

For package-manager and `dpkg` failures, the engine records command-tree evidence and parser/source locations when available. It does not silently patch upstream repositories. Source changes require an explicit repository target, provenance, deterministic verification, and a receipt.

## Nexus Bridge evidence contract (design-only)

See [Nexus Bridge Evidence Receipt Contract v1](docs/NEXUS-BRIDGE-RECEIPT-CONTRACT-V1.md) and [the receipt event schema](schemas/nexus-bridge-receipt-v1.schema.json). The ledger records evidence; it does not grant runtime capabilities or authorize sessions.
