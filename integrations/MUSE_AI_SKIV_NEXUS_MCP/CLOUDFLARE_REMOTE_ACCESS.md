# Cloudflare Remote Access Blueprint
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

## Purpose
Allow Muse/MCP clients to reach the paired NEXUS node from outside the home LAN while keeping the Termux gateway private.

## Recommended topology
- Termux node runs local gateway bound to loopback.
- `cloudflared` or a supported private connector initiates an outbound tunnel.
- A Cloudflare hostname terminates HTTPS/WSS.
- Cloudflare Access authenticates human/agent access at the hostname.
- A Worker performs strict route validation and authorization; Durable Objects coordinate persistent WebSocket sessions if needed.
- The Worker forwards only to the paired node's authenticated tunnel service.

## Important WebSocket note
Cloudflare supports WebSockets through Workers. If Access is used with WebSockets, protect the hostname with a hostname-based Access application. Worker-level Access policies have a documented WebSocket limitation and can reject upgrades with 403.

## Required Worker controls
- Fixed route table; no arbitrary proxy URL.
- Explicit node ID mapping; no client-supplied host/port.
- Short-lived scoped bearer credentials.
- Strict origin allowlist, request size limits, per-principal rate limits.
- Reject unauthenticated upgrade requests before accepting a socket.
- JSON schema validation and request replay protection.
- Durable Object per paired node/session where coordinated socket state is required.
- Redacted telemetry and ledger receipt forwarding.

## Secrets
Store credentials as Cloudflare secrets or on the Termux node. Never store secrets in GitHub, static HTML, worker source, issue comments, or logs.

## Provisioning state
This is a design blueprint only. No Cloudflare account resources, Worker, Durable Object namespace, Tunnel, Access application, DNS record, or secret has been provisioned by this document.
