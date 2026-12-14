# Markdown-Only Adapter

Tool-less adapter for drafting, reviewing, and splitting tickets without any MCP server or external API.

## Behavior

1. **Discover:** Skip external schema lookup. If `.agents/ticket-profile.md` (or `.claude/ticket-profile.md`) exists in the workspace, apply its naming prefixes, hierarchy rules, and field labels.
2. **Map:** Use the canonical fields from `../core/canonical-ticket.md` (or the profile's field table).
3. **Output:** Render the full 2-part preview in chat:
   - Part 1: 3-column Field Table (`Field | Value | Notes`)
   - Part 2: Copy-ready Markdown Description block
   - Part 3: R1-R8 verdict + any `[TBD: ask <owner>]` items
4. **Save to File (optional):** Only write a `.md` file to disk if the user explicitly asks to save it, after confirming the target path.
