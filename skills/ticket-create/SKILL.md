---
name: ticket-create
description: Create dev-ready tickets with or without a codebase — from requirements, spec docs, screenshots/mockups, Figma designs, bug reports, or code investigation. Enforces R1-R8 quality gates, clarifies gaps, previews fields and Markdown before approval, and publishes through the configured adapter (YouTrack, custom-mcp, or markdown-only). Use for /ticket-create or when drafting/opening tickets.
---

# Ticket Create

Draft dev-ready tickets using [canonical-ticket.md](../../core/canonical-ticket.md) and [quality-criteria.md](../../core/quality-criteria.md), then publish through the active adapter. Respond and draft in the user's language.

## Workflow

### 1. Load context and adapter
1. Read [../../rules/AGENTS.md](../../rules/AGENTS.md) if it is not already in context.
2. Check the active user config file (`../../rules/ticket-config.md` in Antigravity, or the Claude Code `User config path` announced at session start: `${CLAUDE_PLUGIN_DATA}/ticket-config.md` / `~/.claude/ticket-kit/ticket-config.md`) to determine the active adapter (`youtrack`, `custom-mcp`, or `markdown-only`).
   - If missing, mention `/ticket-setup` (or `/ticket-kit:ticket-setup` in Claude Code) once and ask via `ask_question` / `AskUserQuestion` (or plain-text prompt if unavailable) whether to run setup now or continue with `markdown-only`.
3. Check if `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`) exists in the active workspace; if so, apply its hierarchy, naming, field, and queue overrides.
4. Resolve the active adapter file from user-custom adapters (`~/.gemini/config/ticket-kit/adapters/<name>.md` in Antigravity, or `${CLAUDE_PLUGIN_DATA}/adapters/<name>.md` / `~/.claude/ticket-kit/adapters/<name>.md` in Claude Code) first, then bundled `../../adapters/<name>.md` (user-custom wins on name match).
   - If the selected adapter is marked `disabled` in `ticket-config.md`'s `## Adapter Registry`, **stop and do not invoke it**; ask via `ask_question` / `AskUserQuestion` (or plain-text prompt if unavailable) whether to re-enable it via `/ticket-adapter` (or `/ticket-kit:ticket-adapter`) or continue with `markdown-only`.
5. Read [canonical-ticket.md](../../core/canonical-ticket.md), [quality-criteria.md](../../core/quality-criteria.md), and the active adapter file ([adapters/README.md](../../adapters/README.md)) from the plugin root (`../..`) or user-custom adapters directory.

### 2. Investigate before drafting
- **Codebase Mode (when a code repo is present):** Read relevant files from the clean base branch before drafting. Record the evidence level (for example, `code read` vs `live UI reproduced`). Never guess symbols, API parameters, or root causes.
- **No-Codebase Mode (auto-enabled when no code repo is in the workspace, or when requested via `--no-codebase` / "from spec/screenshot/Figma"):**
  - **Spec & requirement docs (`.md`, `.pdf`, `.docx`, `.xlsx`, Notion/Wiki via MCP):** Read the supplied document or page directly; extract roles, business rules, formulas, validations, states (normal, loading, error, empty, unauthorized), and out-of-scope boundaries. Cite the document/section in `Supporting Context` / `References`.
  - **Screenshots & UI mockups (`.png`, `.jpg`, `.webp`, pasted images):** Inspect visually to capture exact UI labels, fields, columns, buttons, states, or bug symptoms. Never invent rules not visible in the image (permissions, limits, formulas) — clarify in Step 3 or mark `[TBD: ask <owner>]`. If an image cannot be read, state that limitation explicitly.
  - **Figma links / frames:** Inspect via connected Figma MCP/tools when available; if no Figma tool is connected, ask the user for exported frame screenshots or a brief summary of key states rather than guessing frame contents, and always keep the Figma link/frame name in `Supporting Context` / `References`.
  - **No-codebase drafting rules:** Default to observable/business kinds (`story`, `epic`, `bug`, or standalone `change`) unless `task`/`subtask` is requested; record the exact evidence source (`spec doc`, `screenshot/mockup`, `Figma frame`, `live UI reproduced`, or `user report — no codebase inspected`); omit `Technical Notes for Dev` unless the user or spec explicitly provides verified technical facts (logs, HTTP status, API contract) — never guess file paths, functions, DB schemas, or code-level root causes.
- **Tracker (if adapter supports search):** Run the adapter's `Discover` step on unfamiliar projects, search for duplicate or sibling tickets, read recent comments, and identify candidate parent tickets.

### 3. Clarify missing requirements once
- If scope, target kind, parent, or critical rules are missing or ambiguous, ask **one** consolidated `ask_question` / `AskUserQuestion` (at most 3-4 questions; use plain-text numbered questions if neither tool is available).
- If the prompt times out or receives no answer, do not guess and do not create anything; summarize options as text and wait.
- Never invent missing formulas, copy, permissions, or data sources. Track non-blocking unknowns as `[TBD: ask <owner>]` (or localized equivalent).

### 4. Draft and self-check (R1-R8 + Queue Gate)
1. Pick the matching template in [canonical-ticket.md](../../core/canonical-ticket.md) (`epic`, `story`, `change`, `task`, `subtask`, `bug`).
2. Keep Objective, Scope, and Acceptance Criteria in plain language; isolate file paths, functions, and root causes in `Technical Notes for Dev` (only on `task`, `subtask`, `bug`, `change` — in No-Codebase Mode, omit `Technical Notes for Dev` unless verified technical evidence was supplied by the user or spec).
3. Evaluate the draft against the 3-line litmus test and R1-R8 in [quality-criteria.md](../../core/quality-criteria.md).
4. **Enforce the Queue Gate (R4):** If blocking open questions remain, **do not** target a Ready/Open Dev queue. Offer two paths in the preview: (a) answer blockers before creating, or (b) create in the Clarify/Draft/BA queue waiting for answers.

### 5. Preview and get approval
- Show the complete 3-part preview in chat:
  1. 3-column Field Table (`Field | Value | Notes`)
  2. Copy-ready Markdown Description code block
  3. 1-line R1-R8 verdict + any `[TBD]` blockers
- For external adapters (`youtrack`, `custom-mcp`), ask for explicit approval via `ask_question` / `AskUserQuestion` (or explicit plain-text confirmation if neither tool is available) in the same turn before writing. If the user asks to change ticket structure, count, or scope, show the updated preview and ask for approval again.
- For `markdown-only`, present the complete draft (ask confirmation only if saving to a file).

### 6. Publish and read back
- Execute the active adapter's `Write` steps (parent first -> tags -> children -> links) and immediately run its `Readback` step.
- Report verified ticket IDs, links, tags, and any unsupported manual follow-ups.
