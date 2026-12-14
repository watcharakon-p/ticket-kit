# Canonical Ticket Model & Templates

Tool-agnostic ticket structure shared across all adapters. Always draft content in the user's language (match the prompt language).

## Canonical Kinds & Default Hierarchy

```text
milestone
 └── epic
      └── story (owns Acceptance Criteria)
           ├── task
           │    └── subtask
bug (links back to related story or epic)
```

| Kind | Owner / Author | Primary Content | Owns AC? |
| --- | --- | --- | --- |
| `milestone` | PM / Lead | Release goal, target date, scope/out of scope, success criteria | No |
| `epic` | BA / PM | Problem statement, business goal, target users, scope, overview design | No |
| `story` | BA / PM | User Story + measurable AC + supporting rules/design + out of scope | **Yes (single source)** |
| `change` | BA / Lead | Standalone behavior change when no parent `story` exists | **Yes (self-contained)** |
| `task` | Tech Lead / Dev / QA | Technical work item citing parent `story` AC numbers | No (cites `story` AC) |
| `subtask` | Dev | Small slice of a `task` (<= 1 day; parent must be `task`) | No |
| `bug` | QA / Dev / User | Repro steps, actual vs expected (cite AC), evidence | No |

Project Profiles (`.agents/ticket-profile.md` or `.claude/ticket-profile.md`) may override hierarchy depth (for example, 3-layer `module -> menu -> task`) while keeping R1-R8 intact.

## Semantic Relations

| Canonical Relation | Meaning |
| --- | --- |
| `parent` | Hierarchical parent (`milestone -> epic -> story -> task -> subtask`) |
| `blocks` | This ticket must finish before the target ticket (e.g. `[API]` blocks `[Front]`) |
| `blocked_by` | This ticket waits for the target ticket |
| `relates_to` | Contextual link without blocking order (e.g. `bug` -> `story`) |
| `duplicates` | Duplicate of an existing canonical ticket |

## Language Separation Rule

1. **Plain language in business/core sections:** Write Title, Objective, Scope, and Acceptance Criteria in plain language that BA, QA, and Dev understand immediately. Avoid raw internal table/column names, variable names, or invented shorthand in AC.
2. **Isolate technical details:** For `task`, `subtask`, `bug`, or `change`, place file paths, function names, root cause analysis, and endpoint/DDL pointers in a dedicated bottom section: `Technical Notes for Dev`. Omit this section on business-facing `epic` and `story` tickets.
3. **Never copy AC into tasks:** `story` is the single source of truth for AC. `task` and `subtask` reference AC numbers (`Story #123 AC #1-3`).

## Standard 2-Part Preview Layout

Before writing to any external tracker, always show:

1. **Part 1 — Field Table (3 columns):** `Field | Value | Notes` covering all adapter-mapped fields (use `"Not set"` / `"ไม่ระบุ"` for unset fields; never silently drop rows).
2. **Part 2 — Description Markdown Block:** Copy-ready Markdown body matching the templates below.
3. **Part 3 — Quality Check Line:** 1-line R1-R8 verdict + list of any `[TBD: ask <owner>]` / `[ต้องยืนยัน: ถาม <ผู้รับผิดชอบ>]` blockers (if any exist, state that the ticket must not enter a Ready/Open Dev queue yet).

---

## Templates

### `epic`

```markdown
### Objective / Problem
- Current pain and measurable impact: ...
- Business goal: ...
- Target users: ...

### Scope
- In scope: ...
- Out of scope: ...

### References
- Design / Spec: <link>
- Business owner: <name>
```

### `story`

```markdown
### User Story
- As a <role>
- I want <capability>
- So that <business value>

### Acceptance Criteria
1. Given <context> When <action> Then <observable outcome>
2. ...
(Cover normal, loading, error, empty, and unauthorized states where applicable)

### Supporting Context
- Design: <link/frame>
- Business rules / formulas: ...
- Data source & permissions: ...

### Out of Scope
- ...

### Open Questions (if any)
- [TBD: ask <owner>] ...
```

### `change` (standalone, no parent `story`)

```markdown
### Objective / Problem
- Why this change is needed and what breaks or improves: ...
- (If changing direction from a completed ticket, name it and explain why)

### Scope of Work
1. ...

### Acceptance Criteria
1. Given <context> When <action> Then <observable outcome>
2. ...
(Cover normal, loading, error, empty, and unauthorized states)

### Out of Scope
- ...

### Open Questions (if any)
- [TBD: ask <owner>] ...

### Technical Notes for Dev (optional)
- Related files / endpoints / constraints: ...
```

### `task` / `subtask`

```markdown
### Objective / Problem
- Why this task exists and what problem it solves: ...

### Scope of Work
1. ...
2. ...

### Done Condition
- Satisfies `<Parent Story>` AC #<numbers> (or observable check if standalone)

### References & Dependencies
- Spec / Design: <link>
- Depends on: <ticket ID or "none / use mock">

### Technical Notes for Dev (optional)
- Files / functions / constraints: ...
```

### `bug`

```markdown
### Environment
- Env / Browser / Version: ...

### Steps to Reproduce
1. ...
2. ...

### Actual Result
- ...

### Expected Result
- ... (cite `<Story>` AC #<number> if applicable)

### Evidence
- Screenshot / Log: `![](evidence.png)` or `<log/trace>`

### Technical Notes for Dev (optional)
- Root cause / failing file & function (evidence level: code read / live repro): ...
```

---

## Bad vs Good Example

- **Bad (Dev cannot start):**
  > Build customer report export and make it easy to use.
- **Good (Dev-ready):**
  > **Title:** `[Order] Export order list as Excel`
  > **User Story:** As a sales representative, I want to export filtered orders as an Excel file so that I can prepare weekly reports without manual copy-paste.
  > **AC:** (1) Clicking **Export Excel** on the Order List downloads `.xlsx` matching active date filters. (2) Columns: Order ID, Date, Customer, Total Amount. (3) Empty state shows `"No orders to export"` and disables download. (4) Supports up to 10,000 rows within 5s.
  > **Out of Scope:** PDF export (tracked separately).
