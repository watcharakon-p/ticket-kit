# Ticket Kit

Universal ticket-crafting plugin for **Antigravity** and **Claude Code**. Draft dev-ready tickets checked against strict Agile quality gates (R1-R8 and INVEST) and publish them to any tracker through pluggable adapters.

`ticket-kit` drafts tickets, previews, and replies in the language you write in (for example, English or Thai).

## Architecture

1. **Core ([core/](core/canonical-ticket.md)):** Tool-agnostic Canonical Ticket templates and the R1-R8 quality gate ([quality-criteria.md](core/quality-criteria.md)).
2. **Tool Adapters ([adapters/](adapters/README.md)):** Thin translators that discover schemas, map fields, write via MCP/API/CLI, and read back results. Bundled adapters:
   - `youtrack` ([adapters/youtrack.md](adapters/youtrack.md))
   - `custom-mcp` ([adapters/custom-mcp.md](adapters/custom-mcp.md)) for any custom MCP server, REST wrapper, or CLI
   - `markdown-only` ([adapters/markdown-only.md](adapters/markdown-only.md)) for copy-ready Markdown with no tracker connection
3. **Project Profile (`<workspace>/.agents/ticket-profile.md` or `<workspace>/.claude/ticket-profile.md`):** Optional 1-page per-project file generated from [ticket-profile.template.md](core/ticket-profile.template.md) for team hierarchy, naming prefixes, custom fields, and domain links.

Precedence: `Project Profile > User Config > Tool Adapter > Core` (R1-R8 quality gates and pre-action approval are never overridden):

- **User Config in Antigravity:** `rules/ticket-config.md` (inside the plugin directory)
- **User Config in Claude Code:** `${CLAUDE_PLUGIN_DATA}/ticket-config.md` (or `~/.claude/ticket-kit/ticket-config.md` fallback), loaded automatically on `SessionStart` via [hooks/session-start.sh](hooks/session-start.sh)

## Quick Start

### Antigravity

1. Install this plugin and enable it.
2. Run `/ticket-setup` to detect connected MCP tools in your environment, select an adapter, and map your project schema.
3. Start creating or reviewing tickets.

### Claude Code

1. Install via marketplace (from GitHub or a local clone):
   ```text
   /plugin marketplace add watcharakon-p/ticket-kit
   /plugin install ticket-kit@ticket-kit
   ```
   Or test directly from a local checkout without installing:
   ```bash
   claude --plugin-dir /path/to/ticket-kit
   ```
2. Run `/ticket-kit:ticket-setup` to detect connected MCP tools, select an adapter, and save your persistent config.
3. Start creating or reviewing tickets.

## Commands

| Antigravity       | Claude Code                  | Purpose                                                                                                                                                      |
| ----------------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `/ticket-setup`   | `/ticket-kit:ticket-setup`   | Detect connected MCP tools, pick a default adapter, discover schema, and optionally initialize `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`). |
| `/ticket-adapter` | `/ticket-kit:ticket-adapter` | View, add, edit, disable/enable, or delete adapters (both definitions and user config).                                                                      |
| `/ticket-create`  | `/ticket-kit:ticket-create`  | Investigate context/code, clarify gaps, draft a Canonical Ticket checked against R1-R8, preview, approve, and publish.                                       |
| `/ticket-review`  | `/ticket-kit:ticket-review`  | Audit a pasted draft, live ticket ID, or ticket queue against R1-R8 and INVEST with concrete fixes.                                                          |
| `/ticket-split`   | `/ticket-kit:ticket-split`   | Break oversized epics/stories vertically or split multi-owner work into `[API]` / `[Front]` tasks with dependency links.                                     |
| `/ticket-help`    | `/ticket-kit:ticket-help`    | Explain commands, layering, and adapter options with copyable prompt examples.                                                                               |

## Creating Tickets Without a Codebase

Reading a codebase is optional — **No-Codebase Mode** activates automatically when no code repository is open in the workspace (or when requested with `--no-codebase`). BA, PM, and QA can draft dev-ready tickets directly from:

- **Spec & requirement documents:** `.md`, `.pdf`, `.docx`, `.xlsx`, or Notion/Wiki pages via MCP
- **Screenshots & UI mockups:** `.png`, `.jpg`, `.webp`, or pasted images
- **Figma designs:** inspected via Figma MCP when connected, or from exported frame screenshots + frame links

Missing rules are clarified once (or marked `[TBD: ask <owner>]` under the R4 Queue Gate), and `Technical Notes for Dev` is omitted unless verified technical evidence is supplied — file paths, functions, and root causes are never guessed.

Prompts work in any language (such as English or Thai; use `/ticket-kit:ticket-create` in Claude Code):

- **Story / Requirement:**
  ```text
  /ticket-create Add an Export Excel button on the Order List filtered by date range, supporting up to 10,000 rows; when no orders match, disable the button and show "No orders to export".
  ```
- **From Spec / Mockup / Figma:**

  ```text
  /ticket-create --no-codebase Draft a dev-ready story from ./specs/order-export.md and this Figma link (https://figma.com/file/...). Clarify any missing error/empty states before publishing.

  /ticket-create อยากเพิ่มปุ่ม Export Excel ที่หน้ารายการคำสั่งซื้อ กรองตามช่วงวันที่ได้ รองรับสูงสุด 10,000 แถว ถ้าไม่มีข้อมูลให้ปิดปุ่มและขึ้นข้อความ "ไม่มีรายการให้ส่งออก"
  ```

- **Bug Report (UI / UAT):**

  ```text
  /ticket-create Bug on UAT (Chrome): open Leave Approval -> click Approve on a request with a PDF attachment -> page stays stuck on loading instead of approving and showing a confirmation toast.

  /ticket-create เจอบั๊กบน UAT (Chrome): เข้าหน้าอนุมัติใบลา -> กดอนุมัติรายการที่แนบไฟล์ PDF -> หน้าค้าง loading ไม่เปลี่ยนสถานะ คาดหวังว่าต้องอนุมัติสำเร็จและขึ้น toast ยืนยัน
  ```

## Managing & Adding Adapters

Run `/ticket-adapter` (or `/ticket-kit:ticket-adapter` in Claude Code) to view, add, edit, disable/enable, switch default, or delete adapters interactively.

- Custom adapter definitions are saved persistently outside the plugin cache (`~/.gemini/config/ticket-kit/adapters/<name>.md` in Antigravity, or `${CLAUDE_PLUGIN_DATA}/adapters/<name>.md` / `~/.claude/ticket-kit/adapters/<name>.md` in Claude Code) using [adapters/adapter.template.md](adapters/adapter.template.md).
- Adapters can be disabled/re-enabled non-destructively via `## Adapter Registry` in `ticket-config.md` without deleting their config (`markdown-only` is protected and always stays available).
- See [adapters/README.md](adapters/README.md) to author a bundled adapter (for example, Jira or Linear) without editing `core/` or `skills/`.
