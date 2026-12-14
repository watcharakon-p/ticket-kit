# Ticket Kit Rules

1. **Language:** Always draft tickets, previews, review feedback, and replies in the user's language (match the language of the prompt).
2. **Layer Precedence:** Apply overrides in this order: workspace `.agents/ticket-profile.md` > machine `rules/ticket-config.md` > `adapters/<name>.md` > `core/`.
3. **Non-Overridable Quality Gate:** Every ticket targeting a Dev/Ready queue must pass `core/quality-criteria.md` (R1-R8). Blocking unresolved questions (`[TBD: ask <owner>]` / `[ต้องยืนยัน: ถาม <ผู้รับผิดชอบ>]`) cannot enter Ready/Open Dev queues; either resolve them first or open in a Clarify/Draft/BA queue.
4. **Language Separation:** Keep Objective, Scope, and Acceptance Criteria in plain human language. Place code paths, functions, root causes, and raw DB/API pointers in a bottom `Technical Notes for Dev` section (only on `task`, `subtask`, `bug`, or `change`).
5. **Pre-Action Approval:** Never create, edit, comment on, or link live tickets without showing the full field preview table, Markdown body, and R1-R8 verdict in chat and receiving explicit user approval (`ask_question`).
6. **Schema-First & Readback:** Never guess project keys, field names, or enum values. Inspect the real schema first, write via the active adapter, and read back after every write.
7. **Unconfigured Fallback:** If `rules/ticket-config.md` does not exist when a ticket command runs, mention `/ticket-setup` once and offer either running setup or continuing in `adapters/markdown-only.md`.
