# Termux / Fire TV / WebTV Deployment Runbook
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

## Goal
Run the NEXUS node on the Fire TV's Termux environment and connect the WebTV Guardian display to it without exposing an unrestricted LAN socket.

## Prerequisites
- Termux installed from a supported source.
- Node.js 20+ or current supported LTS; Python 3 may be used for the existing aiohttp gateway.
- Git, OpenSSL, and a persistent Termux storage location.
- A Skiv API key created in Skiv account settings.
- Existing canonical Æ absorb engine checked out and its actual append interface identified.
- Optional: cloudflared or Tailscale for private remote access.

## Environment
Use the canonical Termux root discovery, not a guessed Linux path:
```sh
AE="${AE:-$HOME/Æ}"
NEXUS_ROOT="${NEXUS_ROOT:-$AE/nexus}"
GAIA_ROOT="${GAIA_ROOT:-$AE/gaia}"
mkdir -p "$AE"/{bin,autonomous,logs,downloads,system,docs,tmp,cloud/NexusDrive}
```

Never paste API keys into shell history or source files. Set them in a private environment file with mode 600 or the platform's secret store:
```sh
umask 077
mkdir -p "$AE/system/secrets"
touch "$AE/system/secrets/skiv.env"
chmod 600 "$AE/system/secrets/skiv.env"
# Edit locally; do not commit this file.
```

The file should contain `SKIV_API_KEY=...` and a separate random `NEXUS_NODE_TOKEN=...`. The integration process loads them at startup. Do not use a default token or a sample password.

## Installation sequence
1. Clone the source repository.
2. Inspect the existing Æ absorb engine and identify its actual append function and canonical metadata envelope.
3. Implement the adapter without replacing the existing ledger.
4. Install dependencies from the lockfile.
5. Configure the gateway to bind loopback only.
6. Start the service under a Termux:Boot/service supervisor if available.
7. Test `GET /health`, then `GET /v1/capabilities`.
8. Pair the TV display using a short-lived pairing code; never embed the long-lived node token in static HTML.
9. Test one read-only Skiv operation.
10. Test a synthetic non-sensitive event and verify its Æ receipt/hash chain.
11. Test an approval-gated action only after review.
12. Enable optional remote tunnel after local tests pass.

## LAN and remote connection
A local TV and local gateway can communicate through loopback only if they run in the same network namespace/device. If TV runs on a separate Fire TV device, use a private LAN address with firewall allowlisting or a private overlay network and require node authentication. Do not use `0.0.0.0` plus permissive CORS as a substitute for pairing.

For remote access, the Fire TV node should establish an outbound Cloudflare Tunnel/private overlay connection. The gateway remains private. Cloudflare hostname Access policies protect remote users; the Worker/DO routes only the approved MCP/TV operations.

## Acceptance checks
- [ ] Gateway process survives terminal detach and device sleep/restart according to the selected supervisor.
- [ ] No Skiv key appears in TV source, Git, logs, or tool output.
- [ ] Unauthenticated HTTP and WebSocket requests are rejected.
- [ ] Read-only Skiv list/get/transcript calls work.
- [ ] Æ append returns a verifiable receipt and the canonical ledger advances.
- [ ] Invalid schema, oversized frames, replayed request IDs, and unapproved actions are rejected.
- [ ] TV renders connected/disconnected state and continues visual animation offline.
- [ ] Optional remote WSS works through the protected hostname, not a public raw LAN port.
