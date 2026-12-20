# Security Model — AZ Authority and LAN Boundaries
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

## Core rule
**Do not make localhost or the LAN maximally permissive. Make the service maximally capable behind a narrowly authorized interface.** A permissive wildcard listener would let any process or compromised page on the reachable network invoke device and ledger operations.

## Required controls
1. Bind local gateway to `127.0.0.1` by default.
2. For remote reachability, use outbound Cloudflare Tunnel or an authenticated private overlay; do not port-forward the Termux port.
3. Require AZ-issued short-lived scoped tokens. Separate `media:read`, `media:write`, `ledger:append`, `visual:publish`, and `device:propose`.
4. Require explicit human approval for delete, overwrite, upload publication, shell/device control, pairing, credential changes, and network configuration.
5. Keep Skiv primary API key in Termux environment or Cloudflare secret store. Never send it to the browser or MCP tool result.
6. Use exact CORS origins for the TV origin. CORS is not authentication.
7. Validate WebSocket Origin, authenticate before upgrade, enforce message size, heartbeat, per-session rate limits, and close on invalid frames.
8. Use replay protection: request ID + timestamp + nonce; reject stale/reused nonces.
9. Restrict outbound destinations to Skiv API and explicitly configured services; defend against SSRF.
10. Redact keys, tokens, passwords, cookies, and raw sensitive payloads from logs and Æ records. Store hashes and references where possible.
11. Maintain immutable append-only ledger records; never use Git force-push or rewrite to represent ledger immutability.
12. Use per-node credentials and revoke lost Fire TV/Termux node identities.

## Cloudflare
Recommended remote path: Cloudflare Tunnel from the Fire TV node to a hostname; Cloudflare Worker/DO handles authenticated session routing and WebSockets. Protect the hostname with a Cloudflare Access application. Cloudflare's worker-level Access policy has WebSocket limitations; use hostname-based Access for WebSocket apps. Do not assume a Worker-only Access toggle protects WSS.

## AZ decision record
For each action record:
- principal and credential ID (never secret)
- requested scope and resolved scope
- resource identifier
- policy version
- approval identity/time when required
- allow/deny result and reason
- action result and integrity hash
