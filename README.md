# Ticket Kit

Universal ticket-crafting plugin for Antigravity. Draft dev-ready tickets checked against strict Agile quality gates (R1-R8 and INVEST) and publish them to any tracker through pluggable adapters.

`ticket-kit` drafts tickets, previews, and replies in the language you write in (for example, English or Thai).

## Architecture

1. **Core ([core/](core/canonical-ticket.md)):** Tool-agnostic Canonical Ticket templates and the R1-R8 quality gate ([quality-criteria.md](core/quality-criteria.md)).
2. **Tool Adapters ([adapters/](adapters/README.md)):** Thin translators that discover schemas, map fields, write via MCP/API/CLI, and read back results. Bundled adapters:
   - `youtrack` ([adapters/youtrack.md](adapters/youtrack.md))
   - `custom-mcp` ([adapters/custom-mcp.md](adapters/custom-mcp.md)) for any custom MCP server, REST wrapper, or CLI
   - `markdown-only` ([adapters/markdown-only.md](adapters/markdown-only.md)) for copy-ready Markdown with no tracker connection
3. **Project Profile (`<workspace>/.agents/ticket-profile.md`):** Optional 1-page per-project file generated from [ticket-profile.template.md](core/ticket-profile.template.md) for team hierarchy, naming prefixes, custom fields, and domain links.

Precedence: `Project Profile > User Config (rules/ticket-config.md) > Tool Adapter > Core` (R1-R8 quality gates and pre-action approval are never overridden).

## Quick Start

1. Install this plugin and enable it.
2. Run `/ticket-setup` to detect connected MCP tools in your environment, select an adapter, and map your project schema.
3. Start creating or reviewing tickets.

## Commands

| Command | Purpose |
| --- | --- |
| `/ticket-setup` | Detect connected MCP tools, pick a default adapter, discover schema, and optionally initialize `.agents/ticket-profile.md`. |
| `/ticket-create` | Investigate context/code, clarify gaps, draft a Canonical Ticket checked against R1-R8, preview, approve, and publish. |
| `/ticket-review` | Audit a pasted draft, live ticket ID, or ticket queue against R1-R8 and INVEST with concrete fixes. |
| `/ticket-split` | Break oversized epics/stories vertically or split multi-owner work into `[API]` / `[Front]` tasks with dependency links. |
| `/ticket-help` | Explain commands, layering, and adapter options with copyable prompt examples. |

## Adding a New Adapter

See [adapters/README.md](adapters/README.md) to add an adapter file (for example, Jira or Linear) without editing `core/` or `skills/`.
