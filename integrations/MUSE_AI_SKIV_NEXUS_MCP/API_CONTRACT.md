# API and MCP Contract
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

## 1. MCP tool surface

Implement stable, narrow tools. Do not expose arbitrary URL fetch, arbitrary shell execution, arbitrary TCP forwarding, unrestricted filesystem access, or LAN scanning.

### Read-only Skiv tools
- `skiv_list_videos`: GET `https://api.skiv.com/api/files/videos`.
- `skiv_get_video`: GET `https://api.skiv.com/api/files/videos/{svid}`.
- `skiv_get_transcript`: GET `https://api.skiv.com/api/files/i/speech/{svid}`.
- `skiv_search`: implement only after confirming the exact current Search API endpoint and parameters from the provider API reference. Do not guess route shapes.

### Mutating Skiv tools (approval required)
- `skiv_upload_video`: POST multipart `/api/files/upload`; support an explicit visibility and optional collection ID.
- `skiv_update_video`: POST `/api/files/set/{fid}`; require an explicit field allowlist and approval.
- `skiv_delete_video`: DELETE `/api/files/delete/{fid}`; require confirmation, record pre-action metadata, and append result receipt.

### NEXUS tools
- `nexus_health`: return node identity, service status, ledger writable status, and version. Read-only.
- `nexus_ledger_append`: append a bounded, schema-valid event through Æ's canonical append interface. Never accept caller-supplied chain hashes as authoritative.
- `nexus_publish_visual_event`: send an allowlisted visual event to the currently paired Guardian TV session.
- `nexus_list_capabilities`: return explicit capabilities and scopes; no network enumeration.
- `nexus_request_device_action`: stage a device action; require AZ approval before execution.

## 2. Skiv authentication
Base URL: `https://api.skiv.com`.
Authenticated requests send the provider API key in the `Key` HTTP header. Store the key in server-side environment/secret storage only. Never embed it in HTML, Git, browser local storage, logs, tool arguments, or ledger payloads.

Provider docs show:
- list videos: `GET /api/files/videos`
- get video: `GET /api/files/videos/{svid}`
- transcript: `GET /api/files/i/speech/{svid}`
- upload: `POST /api/files/upload` multipart form field `file`, optional `collection` and `visibility`
- update: `POST /api/files/set/{fid}`
- delete: `DELETE /api/files/delete/{fid}`

Use provider response fields as untrusted external data. Bound response size and timeouts. Respect 401, 402, 404, 429, and 5xx statuses; honor Retry-After and do not retry non-idempotent jobs blindly.

## 3. NEXUS local gateway route contract
The following are proposed NEXUS-owned routes to implement and test; they are not existing provider endpoints:
- `GET /health`
- `GET /v1/capabilities`
- `POST /v1/events`
- `POST /v1/visual/events`
- `POST /v1/actions/{action_id}/propose`
- `POST /v1/actions/{action_id}/approve`

Bind to `127.0.0.1` by default. For LAN pairing, use a private overlay network or authenticated reverse tunnel, not an open wildcard listener. Require per-node credentials, timestamp/nonce replay protection, bounded JSON, and origin checks for browser clients.

## 4. Event contract
```json
{
  "schema": "nexus.event.v1",
  "event_id": "uuid",
  "ts": "RFC3339 UTC",
  "identity": {"principal": "muse-agent", "authority": "AZ", "scopes": ["media:read"]},
  "origin": {"node": "firetv-termux", "component": "skiv-adapter"},
  "action": {"name": "skiv_list_videos", "mode": "read"},
  "payload": {"provider": "skiv", "resource_id": null},
  "integrity": {"payload_sha256": "computed-by-server"},
  "chain": {"prev_hash": "server-derived", "event_hash": "server-derived"},
  "evidence": {"decision": "allow", "result_ref": "receipt-id"},
  "risk": {"level": "low", "approval_required": false},
  "provenance": {"provider": "skiv", "api_operation": "GET /api/files/videos"},
  "privacy": {"redactions": ["api_key", "authorization_headers"]}
}
```

Server-generated identity, timestamps, hashes, and decision fields override any untrusted client values.

## 5. Transport and errors
- MCP: use a supported MCP transport; local node process uses stdio; remote deployment uses authenticated HTTPS Streamable HTTP.
- TV real-time: WSS when remote, loopback WS only for local testing with a paired session token.
- Every response includes `ok`, `request_id`, `ts`, `result` or structured `error`, and `ledger_receipt` where a state-changing event occurred.
- Use bounded request bodies, timeouts, rate limits, and explicit scopes.
