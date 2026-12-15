---
name: ticket-split
description: Split oversized epics/stories vertically into sprint-sized deliverable stories, or split multi-owner implementation work into paired [API] and [Front] tasks with dependency links. Checks every child ticket against R1-R8 before creation. Use for /ticket-split.
---

# Ticket Split

Break large or multi-team tickets into clean, independent units that pass [quality-criteria.md](../../core/quality-criteria.md) (R1-R8 and INVEST). Respond in the user's language.

## Choose the Right Split Pattern

### Pattern A: Vertical Scope Split (Oversized `epic` or `story`)
Use when a ticket:
- Cannot fit in one sprint, exceeds ~8-10 AC items, or requires > 5-6 tasks.
- Bundles unrelated features or multiple owning teams (R8).

Rules:
- Split into independent `story` items under one `epic` so each `story` delivers observable standalone value (for example: list view, filters/export, create/edit).
- Each resulting `story` owns its own measurable AC (R3).

### Pattern B: Horizontal Implementation Split (`[API]` / `[Front]` or `subtask`)
Use **only** when work spans multiple owners/layers (for example, separate Backend and Frontend developers) or when the user explicitly requests splitting. Never split single-owner, single-side work by default.

Rules:
- Keep the existing ticket as the parent `task` (or keep AC on the parent `story`), and create child `subtask` items (or `task` items if parent is `epic` — follow hierarchy rules in [canonical-ticket.md](../../core/canonical-ticket.md) and `.agents/ticket-profile.md` / `.claude/ticket-profile.md`).
- Wire `blocks` (`is required for`) from `[API]` -> `[Front]` so Frontend waits for the API contract.
- Keep AC on the `story` only; child tasks cite parent AC numbers (`Story #X AC #1-3`) and include R1 Goal/Problem/Done.
- Preserve existing parent links on the original ticket.

## Workflow

1. **Read input and context:** Read [../../rules/AGENTS.md](../../rules/AGENTS.md) if it is not already in context, then load [canonical-ticket.md](../../core/canonical-ticket.md) and [quality-criteria.md](../../core/quality-criteria.md), the active user config file (`../../rules/ticket-config.md` in Antigravity, or the Claude Code `User config path` announced at session start: `${CLAUDE_PLUGIN_DATA}/ticket-config.md` / `~/.claude/ticket-kit/ticket-config.md`), resolve the active adapter (checking user-custom adapters dir before bundled `../../adapters/<name>.md`; user-custom wins on name match — if marked `disabled` in `## Adapter Registry`, **stop**, do not invoke it, and offer to re-enable via `/ticket-adapter` / `/ticket-kit:ticket-adapter` or continue with `markdown-only`), the target ticket (from text or via active adapter's `get_ticket`), plus `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`) if present. Inspect relevant code when available to estimate scope accurately.
2. **Propose split plan:** Present a summary table (`Child # | Kind | Title | Owner/Scope | Relations | AC Mapping`) plus Markdown previews for each child checked against R1-R8.
3. **Approve:** If publishing to a live tracker (`youtrack` or `custom-mcp`), obtain explicit `ask_question` / `AskUserQuestion` approval (or explicit plain-text confirmation if neither tool is available) before creating any child tickets.
4. **Execute and read back:** Create parent/new stories first -> tag -> create child tasks -> link `blocks` / `relates_to` -> read back all created IDs and verify mapping via the active adapter.
