---
name: ticket-help
description: Guide users through ticket-kit setup, adapters, project profiles, and picking the right command (/ticket-setup, /ticket-create, /ticket-review, /ticket-split). Type /ticket-help with a question.
disable-model-invocation: true
---

# Ticket Help

Answer questions about `ticket-kit`, hand the user one ready-to-send example prompt, and link the relevant doc file. Do not start creating, editing, or reviewing live tickets on a help question. Respond in the user's language.

## Check Current State

Read [../../rules/AGENTS.md](../../rules/AGENTS.md) if it is not already in context, and check whether the active user config file (`../../rules/ticket-config.md` in Antigravity, or the Claude Code `User config path` announced at session start: `${CLAUDE_PLUGIN_DATA}/ticket-config.md` / `~/.claude/ticket-kit/ticket-config.md`) exists:
- If missing, mention once that `/ticket-setup` (or `/ticket-kit:ticket-setup` in Claude Code) has not run yet (so `markdown-only` is the fallback until configured) and include setup as an option.

## Command & Concept Map

| User Wants To | Antigravity | Claude Code | Doc |
| --- | --- | --- | --- |
| Connect YouTrack, a custom MCP/API tool, or switch adapters | `/ticket-setup` | `/ticket-kit:ticket-setup` | [adapters/README.md](../../adapters/README.md) |
| View, add, edit, disable/enable, or delete adapters | `/ticket-adapter` | `/ticket-kit:ticket-adapter` | [adapters/README.md](../../adapters/README.md) |
| Create a new dev-ready ticket (works with or without a codebase — from specs, screenshots, Figma, or code) | `/ticket-create` | `/ticket-kit:ticket-create` | [core/canonical-ticket.md](../../core/canonical-ticket.md) |
| Check whether a draft, ticket ID, or queue is dev-ready (R1-R8) | `/ticket-review` | `/ticket-kit:ticket-review` | [core/quality-criteria.md](../../core/quality-criteria.md) |
| Split a large story or break work into `[API]` and `[Front]` tasks | `/ticket-split` | `/ticket-kit:ticket-split` | — |
| View command help and examples | `/ticket-help` | `/ticket-kit:ticket-help` | [README.md](../../README.md) |
| Customize rules for one project without changing the plugin | Copy [core/ticket-profile.template.md](../../core/ticket-profile.template.md) to `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`) | Same | — |
| Add support for another tracker (e.g., Jira, Linear) | Add one file under `adapters/` | Same | [adapters/README.md](../../adapters/README.md) |

## How the 3 Layers Work Together

1. **Core (`core/`):** Owns ticket quality (R1-R8, INVEST, language separation, templates) regardless of tool.
2. **Tool Adapters (`adapters/`):** Translate canonical tickets to YouTrack, a custom MCP/API, or Markdown.
3. **Project Profile (`.agents/ticket-profile.md` or `.claude/ticket-profile.md`):** Optional 1-page workspace file for project keys, naming prefixes, team fields, and queue states.

## Reply Format

Lead with a direct answer, give at most one example prompt in a fenced code block adapted to their question, and link the relevant doc ([README.md](../../README.md), [quality-criteria.md](../../core/quality-criteria.md), or [adapters/README.md](../../adapters/README.md)).
