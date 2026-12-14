# Tool Adapters

Adapters isolate tracker-specific APIs, schemas, and quirks from `core/`. Every adapter implements the same 5-step contract.

## The 5-Step Adapter Contract

1. **Discover:** Inspect available projects, field schemas, and valid enum values from the live tool (never guess field names or enums).
2. **Map:** Translate Canonical Ticket (`kind`, `relations`, fields) into target tool fields using:
   - `Project Profile (.agents/ticket-profile.md or .claude/ticket-profile.md)` > `User Config (rules/ticket-config.md in Antigravity; ${CLAUDE_PLUGIN_DATA}/ticket-config.md or ~/.claude/ticket-kit/ticket-config.md in Claude Code)` > Adapter defaults.
3. **Preview & Approve:** Present the 2-part preview (Field Table + Markdown Body + R1-R8 verdict) in chat and obtain explicit `ask_question` / `AskUserQuestion` confirmation (or explicit plain-text confirmation if neither tool is available) before any write.
4. **Write:** Execute create, update, tag, and link operations using only sanctioned MCP/API/CLI tools.
5. **Readback:** Fetch the written ticket(s) immediately to verify fields, tags, links, dates, and automated bot comments.

## Bundled Adapters

| Adapter | File | Use When |
| --- | --- | --- |
| `youtrack` | [youtrack.md](youtrack.md) | Connected to one or more YouTrack MCP servers. |
| `custom-mcp` | [custom-mcp.md](custom-mcp.md) | Connected to an in-house MCP server, REST wrapper, or CLI tracker. |
| `markdown-only` | [markdown-only.md](markdown-only.md) | No tracker connected, or drafting offline Markdown only. |

## Adding a New Adapter (for example, Jira or Linear)

1. Create `adapters/<tool>.md` documenting the 5 contract steps (`Discover`, `Map`, `Preview & Approve`, `Write`, `Readback`) and tool-specific constraints.
2. Document its MCP tool names (or CLI commands) so `/ticket-setup` can detect and configure it.
3. Do not modify `core/canonical-ticket.md` or `core/quality-criteria.md`.
