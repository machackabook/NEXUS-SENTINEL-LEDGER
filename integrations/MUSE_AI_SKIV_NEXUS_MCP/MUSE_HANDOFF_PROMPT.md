# Muse Integration Handoff — Copy/Paste
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

You are being asked to integrate the Muse.ai platform (now branded **Skiv**) with the NEXUS Guardian Option 4 environment. Treat the following repository documents as the authoritative project handoff and read them before making changes:

Repository: https://github.com/machackabook/NEXUS-SENTINEL-LEDGER
Directory: `integrations/MUSE_AI_SKIV_NEXUS_MCP/`

Read in this order:
1. `README.md`
2. `ARCHITECTURE.md`
3. `API_CONTRACT.md`
4. `SECURITY_MODEL.md`
5. `TERMUX_FIRETV_DEPLOYMENT.md`
6. `WEBMCP_TV_ADAPTER.md`

Mission:
Build and verify the complete Muse/Skiv ↔ NEXUS MCP integration for the Fire TV Termux node and Guardian WebTV instance. Preserve the existing NEXUS/Æ absorb engine and its canonical immutable ledger. Do not create a competing ledger. Inspect the current source and identify the actual ledger append interface before implementing the adapter.

Provider facts:
- Muse.ai was renamed Skiv in March 2026. Use current Skiv domains and API docs.
- API base URL: `https://api.skiv.com`.
- API key header: `Key: <secret>`.
- Confirmed documented operations include list videos, get video, get transcript, upload, update, delete. See the official API reference at https://skiv.com/api.
- Existing video embeds should use `https://skiv.com` and the current Skiv embed player script. Do not ship legacy muse.ai URLs.

Build requirements:
1. Implement a standards-compliant MCP server with stable, narrow tool names and JSON schemas.
2. Implement a Skiv provider adapter using server-side secret injection only.
3. Implement the NEXUS local gateway adapter with the proposed routes in `API_CONTRACT.md`; reconcile those routes with the existing code rather than blindly duplicating them.
4. Route every mutation through AZ policy and the canonical Æ ledger. Reads should also produce bounded audit events where policy requires.
5. Implement a WebMCP adapter for the Guardian TV page as an optional, feature-detected frontend layer. Keep browser tools page-scoped and non-privileged.
6. Provide a Termux install/start/stop/status/logs workflow for the Fire TV node.
7. Provide a Cloudflare remote-access path only if the account/project is configured. Use an outbound Tunnel, protected hostname, Worker/DO as appropriate, WSS, and scoped authentication. Never expose a permissive public LAN port.
8. Keep the HTML TV shell presentation-only. It calls the gateway; it does not hold provider keys or implement backend authority.
9. Provide tests for schema validation, auth failure, replay rejection, ledger append/hash verification, Skiv API error handling, WebSocket disconnect/reconnect, and approval gates.
10. Produce a deployment receipt containing commit SHA, build/test outputs, deployed URLs if any, gateway health output, MCP tool discovery result, and Æ ledger receipt IDs.

Execution discipline:
- Work in a feature branch and open a PR; do not force-push or rewrite the immutable ledger.
- Never commit API keys, access tokens, node credentials, cookies, private video URLs, or raw sensitive media.
- Do not claim full integration until all acceptance checks pass on the actual Fire TV/Termux and WebTV runtime.
- If access to Skiv credentials, Cloudflare, the Fire TV device, the WebTV browser, or the canonical ledger source is missing, state exactly what is missing and complete all independent work without inventing a successful deployment.
- Do not perform destructive media operations without explicit human approval.
- Do not scan arbitrary LAN ranges. Use explicit configured node addresses and pairing.

Deliverables:
- Working MCP server and provider adapter.
- Termux gateway adapter and service scripts.
- Guardian TV WebMCP adapter.
- Cloudflare Worker/DO/tunnel configuration and docs if actually provisioned.
- Automated tests and reproducible deployment instructions.
- Updated docs and an integration receipt in the repository.

The goal is a functioning, auditable integration—not a diagram, mock, or claim of completion without runtime evidence.
