# Architecture — Muse / Skiv + NEXUS Guardian
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

## 1. Components

| Component | Responsibility | Trust boundary |
|---|---|---|
| Guardian TV HTML | Canvas/WebGL visualizer, transparent console overlay, user controls | Untrusted presentation client |
| WebMCP adapter | Exposes selected current-page actions to compatible browser agents | Page-scoped, ephemeral |
| MCP server | Exposes named tools to MCP clients | Authenticated agent interface |
| AZ policy gate | Identity, scope, consent, rate limits, command policy | Authority boundary |
| NEXUS Gateway (Termux) | Local device bridge, WebSocket/HTTP ingress, command dispatch | Device boundary |
| Æ ledger | Append-only event evidence, hash chain, manifests | Durable local record |
| Skiv API adapter | Video list/get/upload/transcript/search and supported analysis | External provider boundary |
| Cloudflare edge (optional) | Remote authenticated relay to the paired node | Public network boundary |

## 2. Data flow

### Local path
`Muse/agent → MCP tool → AZ policy → NEXUS Gateway (loopback) → action adapter → Æ append → response`

### TV path
`Guardian TV → authenticated WebSocket → NEXUS Gateway → AZ → Æ → approved service adapter → response → TV visualizer`

### Skiv path
`MCP tool → Skiv adapter → https://api.skiv.com (Key header) → normalized result → Æ receipt → caller`

### Remote access path
`Agent → Cloudflare hostname (HTTPS/WSS + Access) → Worker/DO relay → authenticated outbound node tunnel → Termux gateway`

The Fire TV/Termux node initiates the outbound tunnel. Do not expose Termux's listening port directly to the public internet.

## 3. Authority and event lifecycle
Use the ADAM sequence: **Observe → Propose → Validate → Promote**. An incoming event is parsed and bounded; AZ authenticates the caller and checks route scope; ADAM validates schema/risk; the action is executed only if permitted; Æ records request, decision, result, and integrity metadata. Destructive or externally visible operations require explicit user approval.

## 4. Æ ledger integration
The existing canonical Æ absorb engine is the system of record. The integration must call its public append interface/adapter rather than creating a second competing ledger. If its exact API is not present in the checked-out code, implement a compatibility adapter that writes the canonical event envelope and document the mapping. Do not silently replace or fork the existing ledger semantics.

Minimum envelope fields:
- `event_id`, `ts`, `identity`, `origin`, `action`, `payload_hash`
- `chain.prev_hash`, `chain.event_hash`
- `runtime.node_id`, `runtime.component`
- `evidence.request_id`, `evidence.decision`, `evidence.result`
- `risk.level`, `risk.approval_required`
- `provenance.provider`, `provenance.api_operation`
- `privacy.redactions`

Store full media bytes in media/object storage, not in the append-only ledger. Ledger entries should store IDs, hashes, metadata, and authorized references.

## 5. Storage and lifecycle
- Keep the canonical ledger append-only and durable on the Termux device.
- Use temporary spool storage for in-flight uploads and media transforms.
- Garbage-collect only derived temporary files after confirmed completion and after ledger receipt.
- GitHub is source control and audit publication, not a real-time socket endpoint.
- Replicate signed, redacted checkpoints/snapshots to Git only through an explicit export job.

## 6. Availability
- Local operation should continue if Cloudflare is unavailable.
- Skiv operations require internet and a valid Skiv API key.
- WebMCP is optional and must feature-detect `document.modelContext`; it does not replace the backend MCP server.
- TV rendering must continue without the MCP service, showing disconnected/degraded state rather than crashing.
