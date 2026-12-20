# Muse / Skiv ↔ NEXUS Guardian MCP Integration
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

**Status:** implementation blueprint and integration handoff. This directory is not a claim that a Cloudflare Worker, LAN tunnel, Termux daemon, or live WebMCP surface has already been deployed.

## Purpose
Integrate the Muse.ai video platform (renamed **Skiv** in March 2026) with the NEXUS Guardian Option 4 environment. Provide one governed MCP interface for Skiv video-library operations and an authenticated bridge to the Termux-hosted NEXUS service on the Fire TV / WebTV node.

## Read in order
1. [ARCHITECTURE.md](ARCHITECTURE.md) — system boundaries and data flow.
2. [API_CONTRACT.md](API_CONTRACT.md) — tools, routes, schemas, and event envelope.
3. [SECURITY_MODEL.md](SECURITY_MODEL.md) — AZ authority, secrets, network restrictions, and approval gates.
4. [TERMUX_FIRETV_DEPLOYMENT.md](TERMUX_FIRETV_DEPLOYMENT.md) — Fire TV / Termux installation and LAN pairing.
5. [WEBMCP_TV_ADAPTER.md](WEBMCP_TV_ADAPTER.md) — browser-side TV tools.
6. [MUSE_HANDOFF_PROMPT.md](MUSE_HANDOFF_PROMPT.md) — copy/paste instruction for Muse.

## Canonical design
- **TV HTML:** presentation-only. It is not a backend and must never contain API keys.
- **MCP service:** stable tool contract for agents and automation.
- **NEXUS local gateway:** Termux process bound to loopback by default; authenticated, narrow, explicit operations only.
- **AZ:** authorization/policy gate. Every mutation is scoped, authenticated, and recorded.
- **Æ:** append-only event ledger on local durable storage; GitHub receives versioned source, schemas, docs, and optionally signed redacted checkpoints—not a raw realtime write target.
- **Skiv API:** external media provider. API key remains server-side.
- **Cloudflare:** optional remote ingress using Workers + Durable Objects/WebSockets and Access hostname policy; never expose an unrestricted LAN port.
- **WebMCP:** optional browser-page tools, available only when the compatible browser implementation is present and the TV page is open.

## Provider naming
As of March 2026, muse.ai rebranded to Skiv. Existing accounts, media, and API keys remain; use `https://api.skiv.com` for API requests, `https://skiv.com` for embeds and web UI, and the `Key: <API_KEY>` request header. Replace legacy embed domains with Skiv domains.

## Non-goals
- No blanket LAN scanning or arbitrary host/port proxy.
- No browser-side storage of Skiv primary API credentials.
- No unauthenticated or wildcard-CORS “most permissive” socket.
- No claim that GitHub Pages or Git itself is a live WebSocket server.
- No claim of live deployment until health checks, tool discovery, and end-to-end ledger receipts pass.
