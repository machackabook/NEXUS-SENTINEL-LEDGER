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
