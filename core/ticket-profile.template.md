# Project Ticket Profile

Copy this file to `<workspace>/.agents/ticket-profile.md` (or `<workspace>/.claude/ticket-profile.md`, or let `/ticket-setup` / `/ticket-kit:ticket-setup` generate it) to customize `ticket-kit` for this project without modifying the shared plugin.

## 1. Tool & Target
- **Adapter:** `youtrack` | `custom-mcp` | `markdown-only`
- **MCP Server / Instance:** `<server-name or URL>`
- **Project Key:** `<PROJECT_KEY>`
- **Default Assignee Rules:** `<e.g. leave unassigned unless specified>`

## 2. Hierarchy & Naming
- **Hierarchy Override:** `<default 5-layer | custom 3-layer: Module -> Menu -> Task>`
- **Title Prefix Pattern:** `<e.g. [Feature] / [API] / [Front]>`
- **Tag Conventions:** `<e.g. module tag + domain tag>`

## 3. Field Mapping & Team Overrides
- **Defect Mapping:** `<e.g. Type: Task + Category: Defect, or Type: Bug>`
- **Team-Specific Fields:** `<e.g. BA team uses Start Date Test / Due Date Test>`
- **Date Offset Quirks:** `<e.g. +1 day on write for Start/Due Date>`
- **Owner / Assignee Rules:** `<e.g. internal team uses Assignee only>`

## 4. Queue States (Readiness Gate)
- **Dev Ready Queue:** `<e.g. Team = Dev, State = Open>`
- **Clarify / Blocked Queue:** `<e.g. Team = BA, State = Clarify (or Draft)>`

## 5. Domain & Codebase Hints (optional)
- **Repo / Key Paths:** `<paths to forms, APIs, i18n, or docs>`
- **Project Wiki / Runbooks:** `<links to architecture or case notes>`
