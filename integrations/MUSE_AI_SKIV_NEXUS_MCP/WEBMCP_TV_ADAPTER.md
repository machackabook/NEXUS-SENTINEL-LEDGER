# Guardian TV WebMCP Adapter
Copyright: The Architect / Nexus / Cryptic News LLC / The Nexus Generation: GaiaSSoul / Series: The Nexus

WebMCP is a browser-side API for exposing the currently open page's functionality as tools. It is not the backend MCP server, does not itself run an LLM, and does not provide a persistent network daemon. Tool availability is page-scoped and ends when the page is closed. Feature-detect support; never assume every WebTV browser implements it.

## Registration pattern
```js
const registry = document.modelContext;
if (registry?.registerTool) {
  const lifecycle = new AbortController();
  await registry.registerTool({
    name: "guardian_get_status",
    title: "Guardian status",
    description: "Read the visible Guardian TV connection and render status.",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
    annotations: { readOnlyHint: true },
    async execute() {
      return {
        connected: Boolean(window.NEXUS_SESSION?.connected),
        renderer: window.GUARDIAN_RENDERER?.status?.() ?? "unknown"
      };
    }
  }, { signal: lifecycle.signal });
  // Retain lifecycle and abort it when the TV app unmounts.
}
```

## Required browser tools
- `guardian_get_status` — read-only render and connection status.
- `guardian_focus_panel` — focus an existing panel; no privileged operation.
- `guardian_publish_visual_event` — submit a bounded visual event to the authenticated gateway.
- `guardian_request_action` — create an action proposal; never execute privileged action directly from WebMCP.

## Security
- WebMCP tools inherit the page's privileges. They are not a security boundary.
- Do not expose arbitrary fetch, filesystem, shell, network discovery, or secret retrieval tools.
- Validate every argument and forward to the gateway with the current short-lived session credential.
- Display state changes to the user.
- Keep backend authority in AZ, not in the page.
