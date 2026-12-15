# <Tool Name> Adapter

Adapter for `<Tool Name>` (`<MCP server, REST wrapper, or CLI binary>`).

## 1. Detect

Match any connected MCP server or CLI exposing `<required discovery/write tools>` (including host-prefixed MCP tool names such as `mcp__<server>__<tool>` in Claude Code). If multiple instances exist, ask which instance is default during `/ticket-setup` or `/ticket-adapter` (or `/ticket-kit:ticket-setup` / `/ticket-kit:ticket-adapter` in Claude Code) and record it in the active user config file.

## 2. Discover

Before drafting or mapping fields for an unfamiliar project:
1. List available projects/workspaces via `<list_projects tool/command>` to confirm the exact `<projectKey>`.
2. Inspect required fields, issue types, statuses, and custom enums via `<get_schema tool/command>`.
3. Never guess or hardcode project keys, field names, or enum spellings without checking live schema first.

## 3. Map

| Canonical Field / Kind | Target Mapping (override in `.agents/ticket-profile.md` or `.claude/ticket-profile.md`) |
| --- | --- |
| `milestone` | `<target type/label>` |
| `epic` | `<target type/label>` |
| `story` | `<target type/label>` |
| `change` | `<target type/label>` |
| `task` | `<target type/label>` |
| `subtask` | `<target type/label>` |
| `bug` | `<target type/label>` |
| `parent` | `<parent argument or link type>` |
| `blocks` | `<link type or fallback note>` |
| `blocked_by` | `<link type or fallback note>` |
| `relates_to` | `<link type or fallback note>` |
| `duplicates` | `<link type or fallback note>` |

## 4. Write Guardrails

- **Preview & Approve first:** Always show the complete 2-part preview (Field Table + Markdown Body + R1-R8 verdict) and receive explicit `ask_question` / `AskUserQuestion` approval (or explicit plain-text confirmation if neither tool is available) before any write.
- **Sanctioned tools only:** Only invoke documented MCP tools, REST wrappers, or CLI commands confirmed by schema inspection or user config; never fabricate endpoints or bypass auth.
- **Tool quirks & unsupported actions:** `<document rate limits, date offsets, missing delete/link/tag tools, and graceful degradation behavior>`

## 5. Readback

After every write (`create`, `update`, `link`, `tag`):
1. Fetch the written ticket immediately via `<get_ticket tool/command>` (or report the exact returned ID/URL if readback is unavailable).
2. Verify title, type, status, assignee, links, tags, and dates against what was sent.
3. Report any automated bot comments or state transitions without silently reverting them.
