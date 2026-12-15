---
name: ticket-setup
description: Configure ticket-kit by detecting connected MCP servers or custom ticket tools, selecting a default adapter (YouTrack, custom-mcp, or markdown-only), discovering project schemas, and optionally creating a workspace .agents/ticket-profile.md. Use for /ticket-setup or when configuring ticket tools.
---

# Ticket Setup

Configure `ticket-kit` for this machine and optionally initialize a workspace `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`). Writes the active user config file idempotently so re-running `/ticket-setup` (or `/ticket-kit:ticket-setup` in Claude Code) updates configuration cleanly:

- **Antigravity:** `../../rules/ticket-config.md`
- **Claude Code:** the `User config path` announced at session start (`${CLAUDE_PLUGIN_DATA}/ticket-config.md` if set, otherwise `~/.claude/ticket-kit/ticket-config.md`) — create parent directories if needed and **never** write user config into the ephemeral Claude Code plugin cache directory.

Use the host's interactive question tool (`ask_question` in Antigravity, `AskUserQuestion` in Claude Code, or explicit plain-text confirmation if neither tool is available) for every interactive step below.

## Steps

### 1. Detect connected tools and existing config

1. Read [../../rules/AGENTS.md](../../rules/AGENTS.md) if it is not already in context.
2. Discover available adapters from both bundled `../../adapters/*.md` (excluding `README.md` and `adapter.template.md`) and user-custom adapters (`~/.gemini/config/ticket-kit/adapters/*.md` in Antigravity, or the Claude Code `User adapters dir` announced at session start; user-custom overrides bundled on name match).
3. Inspect the MCP servers and ticket-related tools currently loaded in this session (in Claude Code, MCP tool names appear as `mcp__<server>__<tool>`):
   - Servers exposing `get_issue_fields_schema` + `create_issue` (or `mcp__<server>__get_issue_fields_schema` + `mcp__<server>__create_issue`) match the `youtrack` adapter.
   - Other ticket/issue MCP servers, CLI wrappers, or documented API tools match `custom-mcp` (or a matching user-custom adapter).
   - If none are connected, `markdown-only` is still available.
4. Check whether the active user config file (`../../rules/ticket-config.md` in Antigravity, or the Claude Code `User config path`) or workspace `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`) already exists, read any existing `## Adapter Registry` statuses (`enabled` / `disabled`), and summarize current settings if found.

### 2. Select default adapter and server (`ask_question` / `AskUserQuestion`)

Present what was detected first, then ask via `ask_question` / `AskUserQuestion` (or plain-text options if unavailable):
- **Detected enabled adapter(s) / MCP server(s)** as recommended choices (for example, `youtrack (<server-name>)` or a matching user-custom adapter)
- **Custom MCP / API / CLI** (`custom-mcp`)
- **Markdown only (no external tracker)** (`markdown-only`)

Do **not** recommend adapters marked `disabled` in `## Adapter Registry` as defaults; list any disabled adapters separately and note that `/ticket-adapter` (or `/ticket-kit:ticket-adapter`) can re-enable them. If multiple matching servers exist, let the user pick one default and optionally list secondary servers.

### 3. Discover schema and confirm mapping

Read the chosen adapter doc ([../../adapters/youtrack.md](../../adapters/youtrack.md), [../../adapters/custom-mcp.md](../../adapters/custom-mcp.md), or [../../adapters/markdown-only.md](../../adapters/markdown-only.md)) and run its `Discover` step:
- **`youtrack`:** Call `find_projects` and `get_issue_fields_schema(projectKey)` for the chosen project. Propose the `kind` mapping (`epic`, `story`, `change`, `task`, `subtask`, `bug` — especially whether defects use `Type: Issue` or `Type: Task` + `Category: Defect`) and queue states (`Dev Ready` vs `Clarify / Draft`).
- **`custom-mcp`:** Inspect the tool schemas (or ask the user for tool/endpoint docs) and map the capability slots (`list_projects`, `get_schema`, `search_tickets`, `get_ticket`, `create_ticket`, `update_ticket`, `link_tickets`, `add_comment`), `kind` values, and queue states.
- **`markdown-only`:** Skip external discovery.

Confirm the proposed mapping and default project key via `ask_question` / `AskUserQuestion` (or plain-text confirmation if unavailable).

### 4. Write the active user config file

Overwrite the active user config file (`../../rules/ticket-config.md` in Antigravity, or the Claude Code `User config path` — `${CLAUDE_PLUGIN_DATA}/ticket-config.md` / `~/.claude/ticket-kit/ticket-config.md`) as plain Markdown (NO YAML frontmatter), including `## Adapter Registry` (preserving any existing `disabled` statuses and user-custom adapter entries) and `## Adapter Settings`:
- Selected default adapter and MCP server name(s)
- `## Adapter Registry` table (`Adapter | Source | Status | Default | Instance / Notes`)
- Default project key and discovered `kind` mapping table
- `Dev Ready` vs `Clarify / Draft` queue states
- For `custom-mcp` / custom adapters: exact capability-to-tool mapping and parameter names
- Any confirmed tool quirks (for example, date offset `+1` day)

### 5. Offer workspace project profile (optional)

Ask once via `ask_question` / `AskUserQuestion` (or plain text if unavailable) whether the user wants to create `.agents/ticket-profile.md` in the current workspace from [../../core/ticket-profile.template.md](../../core/ticket-profile.template.md) (shared across Antigravity and Claude Code; also respect `.claude/ticket-profile.md` if the workspace already uses one). If yes, pre-fill Section 1 (`Tool & Target`) and Section 4 (`Queue States`) from Step 3 and write the profile file (read first if it already exists).

### 6. Confirm

Report the exact file path(s) written, which adapter is active, and note that re-running `/ticket-setup` (or `/ticket-kit:ticket-setup`) updates the config in place.
