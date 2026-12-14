---
name: ticket-setup
description: Configure ticket-kit by detecting connected MCP servers or custom ticket tools, selecting a default adapter (YouTrack, custom-mcp, or markdown-only), discovering project schemas, and optionally creating a workspace .agents/ticket-profile.md. Use for /ticket-setup or when configuring ticket tools.
---

# Ticket Setup

Configure `ticket-kit` for this machine and optionally initialize a workspace `.agents/ticket-profile.md`. Writes `../../rules/ticket-config.md` idempotently so re-running `/ticket-setup` updates configuration cleanly.

## Steps

### 1. Detect connected tools and existing config

1. Inspect the MCP servers and ticket-related tools currently loaded in this session:
   - Servers exposing `get_issue_fields_schema` + `create_issue` match the `youtrack` adapter.
   - Other ticket/issue MCP servers, CLI wrappers, or documented API tools match `custom-mcp`.
   - If none are connected, `markdown-only` is still available.
2. Check whether `../../rules/ticket-config.md` or workspace `.agents/ticket-profile.md` already exists and summarize current settings if found.

### 2. Select default adapter and server (`ask_question`)

Present what was detected first, then ask via `ask_question`:
- **Detected MCP server(s)** as recommended choices (for example, `youtrack (<server-name>)`)
- **Custom MCP / API / CLI** (`custom-mcp`)
- **Markdown only (no external tracker)** (`markdown-only`)

If multiple matching servers exist, let the user pick one default and optionally list secondary servers.

### 3. Discover schema and confirm mapping

Read the chosen adapter doc ([../../adapters/youtrack.md](../../adapters/youtrack.md), [../../adapters/custom-mcp.md](../../adapters/custom-mcp.md), or [../../adapters/markdown-only.md](../../adapters/markdown-only.md)) and run its `Discover` step:
- **`youtrack`:** Call `find_projects` and `get_issue_fields_schema(projectKey)` for the chosen project. Propose the `kind` mapping (`epic`, `story`, `change`, `task`, `subtask`, `bug` — especially whether defects use `Type: Issue` or `Type: Task` + `Category: Defect`) and queue states (`Dev Ready` vs `Clarify / Draft`).
- **`custom-mcp`:** Inspect the tool schemas (or ask the user for tool/endpoint docs) and map the capability slots (`list_projects`, `get_schema`, `search_tickets`, `get_ticket`, `create_ticket`, `update_ticket`, `link_tickets`, `add_comment`), `kind` values, and queue states.
- **`markdown-only`:** Skip external discovery.

Confirm the proposed mapping and default project key via `ask_question`.

### 4. Write `../../rules/ticket-config.md`

Overwrite `../../rules/ticket-config.md` as plain Markdown (NO YAML frontmatter) with:
- Selected default adapter and MCP server name(s)
- Default project key and discovered `kind` mapping table
- `Dev Ready` vs `Clarify / Draft` queue states
- For `custom-mcp`: exact capability-to-tool mapping and parameter names
- Any confirmed tool quirks (for example, date offset `+1` day)

### 5. Offer workspace project profile (optional)

Ask once via `ask_question` whether the user wants to create `.agents/ticket-profile.md` in the current workspace from [../../core/ticket-profile.template.md](../../core/ticket-profile.template.md). If yes, pre-fill Section 1 (`Tool & Target`) and Section 4 (`Queue States`) from Step 3 and write `.agents/ticket-profile.md` (read first if it already exists).

### 6. Confirm

Report what was written, which adapter is active, and note that re-running `/ticket-setup` updates the config in place.
