---
name: ticket-review
description: Audit a ticket draft, a live ticket ID, or a ticket queue against R1-R8 and INVEST Definition of Ready. Reports clear pass/fail verdicts, concrete fixes, and ready-to-send feedback comments. Use for /ticket-review or when checking if tickets are dev-ready.
---

# Ticket Review

Review tickets against [quality-criteria.md](../../core/quality-criteria.md) (3-line litmus test, R1-R8, and INVEST) so developers never receive ambiguous or unactionable work. Respond in the user's language.

## Supported Inputs

1. **Draft text pasted in chat** — review directly without calling an adapter.
2. **Single live ticket ID** — fetch the ticket and recent comments through the active adapter (per the active user config file + `../../adapters/`).
3. **Queue / search query** — search tickets through the active adapter (paginating completely when counting or auditing a queue).

## Workflow

### 1. Load criteria and context
- Read [../../rules/AGENTS.md](../../rules/AGENTS.md) if it is not already in context.
- Read [quality-criteria.md](../../core/quality-criteria.md) and [canonical-ticket.md](../../core/canonical-ticket.md).
- If `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`) exists in the workspace, apply its hierarchy, naming, and queue definitions.
- If inspecting live tickets, load the active user config file (`../../rules/ticket-config.md` in Antigravity, or the Claude Code `User config path` announced at session start: `${CLAUDE_PLUGIN_DATA}/ticket-config.md` / `~/.claude/ticket-kit/ticket-config.md`), resolve the active adapter (checking user-custom adapters dir before bundled `../../adapters/<name>.md`; user-custom wins on name match), and read its readback/search rules.
- If the target adapter is marked `disabled` in `ticket-config.md`'s `## Adapter Registry`, **stop and do not invoke it**; inform the user and offer to re-enable it via `/ticket-adapter` (or `/ticket-kit:ticket-adapter`) or fall back to reviewing pasted draft text offline.

### 2. Inspect ticket data
- Fetch full description, fields, links, tags, and comments (`recentComments`).
- If attached images cannot be read or live code was not inspected, state that limitation explicitly instead of guessing content.

### 3. Evaluate R1-R8 and INVEST
- Check the **3-line litmus test**: Goal, Problem, Done Condition without guessing.
- Check applicable rules (`R1`, `R4-R8` for all; `R2` for `bug`; `R3` and `INVEST` for `story` and standalone `change`).
- **Never fail** a ticket for missing Estimation, Dev Scope, Assignee, Sprint, or for length when structure is clear.
- Mark missing external Ref ID, text-only references instead of links, or Estimation > 8h as **warnings only**.

### 4. Report verdict and concrete fixes
- **Single ticket or draft:**
  - Overall verdict (`Ready` / `Needs Clarification` / `Fail`) + 3-line summary test result.
  - Per-rule findings (only failed/warned rules + short pass summary), exact reason, and a **concrete rewritten snippet** (or ready-to-paste feedback comment for the author).
- **Queue / batch review:**
  - Compact table (`Ticket ID | Kind | Verdict | Primary Gaps`) + exact count of tickets reviewed and any remaining unread items.

### 5. Optional live update (approval required)
- Never post review comments, edit descriptions, or transition ticket state (`Clarify` / `Open`) without showing the exact comment/changes in chat and receiving explicit `ask_question` / `AskUserQuestion` approval (or explicit plain-text confirmation if neither tool is available) first.
