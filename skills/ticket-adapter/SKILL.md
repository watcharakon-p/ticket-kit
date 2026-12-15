---
name: ticket-adapter
description: Manage ticket-kit adapters: list or inspect adapters, add new adapter definitions or tracker configs, edit mappings/settings, disable or re-enable adapters, set the default adapter, and delete custom adapters. Use for /ticket-adapter or when managing tracker adapters.
---

# Ticket Adapter

Manage `ticket-kit` adapters end-to-end — view (`list` / `show`), add (`add`), edit (`edit`), disable/enable (`disable` / `enable`), switch default (`default`), and delete (`delete`) — across both adapter definition files (`<name>.md`) and user configuration (`ticket-config.md`). Respond in the user's language.

## 1. Context & Storage Paths

1. Read [../../rules/AGENTS.md](../../rules/AGENTS.md) (if not already in context) and [../../adapters/README.md](../../adapters/README.md).
2. Resolve the active storage paths for the current host:
   - **Active user config file:**
     - **Antigravity:** `../../rules/ticket-config.md`
     - **Claude Code:** the `User config path` announced at session start (`${CLAUDE_PLUGIN_DATA}/ticket-config.md` if set, otherwise `~/.claude/ticket-kit/ticket-config.md`)
   - **User-custom adapters directory (persistent across plugin updates):**
     - **Antigravity:** `~/.gemini/config/ticket-kit/adapters/` (default user scope; use plugin repo `../../adapters/` only when explicitly authoring inside the plugin source repo)
     - **Claude Code:** the `User adapters dir` announced at session start (`${CLAUDE_PLUGIN_DATA}/adapters/` if set, otherwise `~/.claude/ticket-kit/adapters/`) — **never** write user adapters into the ephemeral Claude Code plugin cache directory
   - **Workspace profile (read-only awareness):** `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`) if present.
3. Use the host's interactive question tool (`ask_question` in Antigravity, `AskUserQuestion` in Claude Code, or explicit plain-text confirmation if neither tool is available) for choices and pre-write approvals.

## 2. Adapter Registry Format (in `ticket-config.md`)

Maintain `## Adapter Registry` and per-adapter `## Adapter Settings` sections in the active user config file:

```markdown
# Ticket Kit User Config

- **Default Adapter:** youtrack

## Adapter Registry

| Adapter | Source | Status | Default | Instance / Notes |
| --- | --- | --- | --- | --- |
| youtrack | bundled | enabled | yes | server: youtrack-codex, project: CODEX |
| custom-mcp | bundled | disabled | no | disabled by user |
| markdown-only | bundled | enabled | no | protected offline fallback |

## Adapter Settings

### youtrack
- **MCP Server:** ...
- **Default Project Key:** ...
- **Kind Mapping:** ...
- **Queue States:** ...
- **Quirks:** ...
```

- **Backward compatibility:** If an existing `ticket-config.md` does not have a `## Adapter Registry` table yet, treat all discovered adapters as `enabled` and initialize `## Adapter Registry` cleanly on the next write without discarding any existing settings.

## 3. Interactive Menu (No Subcommand Given)

When the user invokes `/ticket-adapter` (or `/ticket-kit:ticket-adapter`) without specifying an action, first summarize the discovered adapter table (`list`), then ask via `ask_question` / `AskUserQuestion` (or plain-text options if unavailable) which operation to run:
- `list` / `show` — View adapter list or inspect an adapter in detail
- `add` — Add a new adapter definition or configure an existing adapter instance
- `edit` — Edit an adapter's settings (`ticket-config.md`) or definition (`<name>.md`)
- `disable` / `enable` — Disable or re-enable an adapter without deleting it
- `default` — Switch the default adapter
- `delete` — Remove a custom adapter definition or clear saved adapter config

## 4. Operations

### View (`list` / `show <name>`) — Read-Only (No Approval Required)

1. **`list`:**
   - Scan bundled adapters (`../../adapters/*.md`, excluding `README.md` and `adapter.template.md`).
   - Scan user-custom adapters (`<user-adapters-dir>/*.md`, excluding `README.md` and `adapter.template.md`). If a user-custom adapter has the same name as a bundled one, mark Source as `user-custom (overrides bundled)`.
   - Read the active user config file (`ticket-config.md`) and workspace `.agents/ticket-profile.md` / `.claude/ticket-profile.md` (if present).
   - Display a unified table: `Adapter | Source | Status | Default | Instance / Notes`, plus note any workspace profile override.
2. **`show <name>`:**
   - Display the resolved `.md` file path, source (`bundled` / `user-custom`), status (`enabled` / `disabled`), whether it is default, its configured settings from `ticket-config.md`, and a concise summary of its 5-step contract (`Detect`, `Discover`, `Map`, `Write Guardrails`, `Readback`).

### Add (`add [name]`)

Support two modes (ask via `ask_question` / `AskUserQuestion` if the intent is ambiguous):

1. **Mode A — New adapter definition (e.g. `jira`, `linear`, `github-issues`):**
   - Validate `<name>` is lowercase kebab-case (`^[a-z0-9][a-z0-9-]*$`) and not a reserved filename (`README`, `adapter.template`, `markdown-only`).
   - Check for name collisions across bundled and user-custom adapters; if `<name>` already exists, offer `edit` instead or confirm creating a user-custom override.
   - Inspect connected MCP tools (including host-prefixed `mcp__<server>__*` names) or ask the user for CLI/API documentation (never fabricate endpoints, tool names, or parameters).
   - Draft `<name>.md` from [../../adapters/adapter.template.md](../../adapters/adapter.template.md) covering all 5 contract steps.
   - Choose target location: default to `<user-adapters-dir>/<name>.md` (persistent across plugin updates); write to `../../adapters/<name>.md` only if the user explicitly asks to add it to the plugin source repo.
   - Show full preview (target file path, full Markdown content, and proposed `## Adapter Registry` row), and ask whether to also set it as default.
   - Obtain explicit `ask_question` / `AskUserQuestion` approval (or plain-text confirmation if unavailable) before writing.
   - Create parent directories if needed, write `<name>.md`, update `ticket-config.md`, and read back both files to verify.

2. **Mode B — Configure an existing adapter (e.g. `youtrack`, `custom-mcp`):**
   - Run the adapter's `Discover` step against the live tool to inspect available projects, schemas, and tool names (never guess keys or enums).
   - Preview the exact `## Adapter Registry` and `## Adapter Settings` additions/updates in `ticket-config.md`.
   - Obtain explicit `ask_question` / `AskUserQuestion` approval before writing, then write and read back `ticket-config.md`.

### Edit (`edit <name>`)

1. Load `<name>`'s resolved `.md` file and any existing settings in `ticket-config.md`.
2. Ask what to update (if not specified):
   - **Config / Settings** in `ticket-config.md` (MCP server, default project key, kind mapping, queue states, quirks) — supported for both bundled and user-custom adapters.
   - **Definition File** (`<name>.md` contract, tool names, guardrails):
     - If `<name>` is `user-custom`, edit `<user-adapters-dir>/<name>.md` in place.
     - If `<name>` is `bundled` (`youtrack`, `custom-mcp`, `markdown-only`), default to saving overrides in `ticket-config.md` or creating a persistent user-custom override at `<user-adapters-dir>/<name>.md` rather than mutating the plugin cache; only edit `../../adapters/<name>.md` directly if the user explicitly states they are developing the plugin source repository.
3. Show the exact proposed diff/changes and updated block, obtain explicit `ask_question` / `AskUserQuestion` approval, write the changes, and read back the updated file(s).

### Disable / Enable (`disable <name>` / `enable <name>`)

1. **Protected fallback rule:** Never allow disabling `markdown-only`. Explain clearly that `markdown-only` is the mandatory offline fallback and refuse the disable action.
2. **`disable <name>`:**
   - Non-destructively mark `Status: disabled` in `## Adapter Registry` inside `ticket-config.md` (preserve the `<name>.md` file and `## Adapter Settings` so re-enabling restores everything).
   - If `<name>` is currently `Default Adapter` (or referenced by `.agents/ticket-profile.md` / `.claude/ticket-profile.md`), warn the user and pick a replacement default from remaining `enabled` adapters (defaulting to `markdown-only` if no other enabled adapter exists; note that the workspace profile may also need updating).
   - Show the exact `ticket-config.md` preview, obtain explicit `ask_question` / `AskUserQuestion` approval, write, and read back.
3. **`enable <name>`:**
   - Verify `<name>.md` exists (bundled or user-custom).
   - Mark `Status: enabled` in `## Adapter Registry` and optionally offer to make `<name>` the `Default Adapter`.
   - Preview -> obtain explicit `ask_question` / `AskUserQuestion` approval -> write -> read back.

### Delete (`delete <name>` / `remove <name>`)

1. **Protected fallback rule:** Never allow deleting `markdown-only`. Refuse clearly and explain why.
2. **Bundled adapters (`youtrack`, `custom-mcp`):**
   - Do **not** delete bundled `../../adapters/<name>.md` files by default. Offer to remove their saved settings/instance from `ticket-config.md` and/or set `Status: disabled` instead.
   - Only delete a bundled `.md` file if the user is explicitly modifying the plugin source repo and confirms a separate explicit warning.
3. **User-custom adapters:**
   - Show the exact file path (`<user-adapters-dir>/<name>.md`) to be deleted, the `ticket-config.md` entries to be removed, and the replacement `Default Adapter` if `<name>` was the active default (switching to another enabled adapter or `markdown-only`).
   - Obtain explicit `ask_question` / `AskUserQuestion` approval before deleting.
   - Remove the file, update `ticket-config.md`, verify the file no longer exists, and read back `ticket-config.md`.

### Set Default (`default <name>`)

1. Verify `<name>` exists and check its status in `## Adapter Registry`.
2. If `<name>` is `disabled`, do not set it as default silently — offer to **enable `<name>` and set it as default** in one approved update.
3. Preview the updated `Default Adapter` and `## Adapter Registry` table in `ticket-config.md`, obtain explicit `ask_question` / `AskUserQuestion` approval, write, and read back.
