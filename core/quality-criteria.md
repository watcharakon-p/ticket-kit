# Quality Criteria (R1-R8 & INVEST)

Tool-agnostic, project-agnostic quality gate for drafting and reviewing tickets.

## The 3-Line Litmus Test

Can a developer read the ticket once and restate **Goal**, **Problem**, and **Done Condition** in 3 lines without guessing? If any line requires guessing, the ticket is not ready.

## R1-R8 Gate

| Rule | Fails When | Applies To | How to Fix |
| --- | --- | --- | --- |
| **R1** | Goal, problem, or observable done condition cannot be stated from text (screenshots or vague bullets alone). | All kinds | Write explicit Goal/Problem, Scope, and Done Condition in text. |
| **R2** | Missing any of the 4 required bug items: steps to reproduce, actual result, expected result (citing AC if applicable), or evidence (screenshot/log). | `bug` | Include all 4 items. Environment details are recommended. |
| **R3** | Missing measurable `Given / When / Then` acceptance criteria, or AC is circular (e.g. "matches ref X"). | `story`, standalone `change` | Describe concrete actions and observable outputs covering normal, loading, error, empty, and unauthorized states. `task` and `subtask` cite parent AC numbers instead of copying AC. |
| **R4** | Contains unresolved `[TBD: ask <owner>]` / `[ต้องยืนยัน: ถาม <ผู้รับผิดชอบ>]` without naming who answers it, or has blocking open questions while targeting a Dev Ready queue. | All kinds | Name the exact owner for every open question. **Queue Gate:** if blocking questions remain, do not place in Ready/Open Dev queue; resolve first or open in Clarify/Draft/BA queue. |
| **R5** | Contradicts a related completed ticket without explaining the intentional change. | All kinds | Name the superseded ticket, explain why direction changed, and link it. |
| **R6** | Uses vague, untestable wording ("fast", "easy to use", "fix wording"). | All kinds | Replace with concrete numbers, exact copy, or observable states (e.g. "loads within 3s for 10,000 rows"). |
| **R7** | Title or scope is cut off mid-sentence (`...`) or cannot be understood standalone. | All kinds | Write complete, self-contained titles and scope items. |
| **R8** | Mixes unrelated features or multiple owning teams in one ticket without clear ownership boundaries. | All kinds | Split into separate tickets or state each team's boundary explicitly. |

## INVEST Checklist (for `story`)

- **Independent:** Deliverable without hidden coupling where possible.
- **Negotiable:** Focuses on user/business outcome, not premature implementation lock-in.
- **Valuable:** Clear user or business benefit (`As a ... I want ... So that ...`).
- **Estimable:** Enough rules, data sources, and UI/API references for a developer to estimate.
- **Small:** Fits comfortably within a single sprint (if AC exceeds ~8-10 items or tasks exceed 5-6, consider splitting).
- **Testable:** Every AC item can pass or fail objectively.

## Definition of Ready (Before Sprint Intake)

- [ ] User Story has all 3 parts (role, capability, business value).
- [ ] Measurable AC covers happy path and error/loading/empty/permission states.
- [ ] Design/mockup attached or linked (when UI is involved).
- [ ] Business rules, formulas, and data sources are explicit (no unresolved blockers).
- [ ] Dependencies identified and linked.
- [ ] Technical lead/SA and developers have reviewed and aligned on scope.
- [ ] Sized to finish within one sprint.

## Non-Blocking Checks (Do Not Fail Review On These)

- **Warnings only (pass with note):** Missing external Ref ID, related tickets cited as plain text instead of links, estimation exceeding 8h (manual planning note).
- **Never fail a ticket for:** Missing Estimation, Dev Scope, Assignee, Sprint (those belong to planning/triage), or overall length when structure is clear.
- **Evidence limit:** Review checks completeness and clarity, not live system truth. If an attached image cannot be read or code was not inspected, state that limitation explicitly rather than guessing.
