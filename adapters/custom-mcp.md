# Custom MCP / API / CLI Adapter

Generic adapter for in-house ticket trackers, Jira-like MCP servers, REST wrappers, or CLI tools.

## 1. Detect & Discover Capabilities

During `/ticket-setup` / `/ticket-kit:ticket-setup` (or first run in a workspace), inspect available MCP tool schemas (including host-prefixed names like `mcp__<server>__<tool>` in Claude Code, or user-provided CLI `--help` / OpenAPI docs) and map them into the active user config file (`rules/ticket-config.md` in Antigravity, or `${CLAUDE_PLUGIN_DATA}/ticket-config.md` / `~/.claude/ticket-kit/ticket-config.md` in Claude Code) under these capability slots:

| Capability Slot | Required? | Purpose |
| --- | --- | --- |
| `list_projects` | Optional | List available projects/workspaces to confirm `projectKey`. |
| `get_schema` | Optional | Inspect required fields, issue types, statuses, and custom fields. |
| `search_tickets` | Optional | Check duplicates, find parent candidates, and run batch `/ticket-review`. |
| `get_ticket` | Optional | Readback verification and single-ticket `/ticket-review`. |
| `create_ticket` | **Required to publish** | Create a new ticket from a Canonical Ticket. |
| `update_ticket` | Optional | Edit description/fields or transition status. |
| `link_tickets` | Optional | Wire `parent`, `blocks`, or `relates_to` links. |
| `add_comment` | Optional | Post review feedback or closeout notes. |

Never fabricate HTTP endpoints, bypass authentication, or invent parameter names. Only call documented tools or commands confirmed by schema inspection or user config.

## 2. Config Mapping Format (stored by `/ticket-setup` or `/ticket-kit:ticket-setup`)

Record the discovered mapping in the active user config file (`rules/ticket-config.md` in Antigravity; `${CLAUDE_PLUGIN_DATA}/ticket-config.md` or `~/.claude/ticket-kit/ticket-config.md` in Claude Code) or workspace `.agents/ticket-profile.md` / `.claude/ticket-profile.md`:
- **Tool / Server Name:** exact MCP server or CLI binary name.
- **Tool Mapping:** exact tool name and parameter keys for each available capability slot (for example, `create_ticket: my_mcp.create_item(project, title, body, kind, status)`).
- **Kind Mapping:** `epic`, `story`, `change`, `task`, `subtask`, `bug` -> target enum/labels.
- **Queue States:** exact status values for `Dev Ready` vs `Needs Clarification / Draft`.
- **Unsupported Features:** note any missing capabilities (for example, no `link_tickets` or attachment upload).

## 3. Write & Graceful Degradation

1. Show the complete 2-part preview (Field Table + Markdown Body + R1-R8 verdict) and get explicit `ask_question` / `AskUserQuestion` approval (or explicit plain-text confirmation if neither tool is available) first.
2. Call the mapped `create_ticket` tool with exact required parameters.
3. If `link_tickets`, tagging, or file attachments are unsupported by the custom tool:
   - Still publish the core ticket if approved.
   - Include parent/relation IDs cleanly in the Description or output a short manual follow-up list.

## 4. Readback

- If `get_ticket` is mapped, fetch the created/updated ticket immediately and verify title, status, type, and links.
- If `get_ticket` is not available, verify and report the exact ticket ID/URL returned by `create_ticket` without assuming unconfirmed fields.
