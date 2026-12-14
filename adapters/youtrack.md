# YouTrack Adapter

Adapter for YouTrack MCP servers (`find_projects`, `get_issue_fields_schema`, `search_issues`, `get_issue`, `create_issue`, `update_issue`, `link_issues`, `manage_issue_tags`, `add_issue_comment`).

## 1. Detect

Match any connected MCP server exposing `get_issue_fields_schema` and `create_issue` (including host-prefixed names such as `mcp__<server>__get_issue_fields_schema` and `mcp__<server>__create_issue` in Claude Code). If multiple YouTrack instances exist, ask which instance is default during `/ticket-setup` (or `/ticket-kit:ticket-setup`) and record it in the active user config file.

## 2. Discover

Before drafting or mapping fields for an unfamiliar project:
1. Call `find_projects` with parameter `query` (not `substring`) to confirm the exact `projectKey`.
2. Call `get_issue_fields_schema` with parameter `projectKey` (not `project`) to inspect exact field names and allowed enum values.
3. Never copy field names or enum spellings from another project without checking `get_issue_fields_schema` first.

## 3. Map

| Canonical Field / Kind | Default YouTrack Mapping (override in `.agents/ticket-profile.md`) |
| --- | --- |
| `milestone` | `Type: Milestone` |
| `epic` | `Type: Epic` |
| `story` | `Type: Backlog` (parent: `Epic` or `Milestone`) |
| `change` | `Type: Task` + `Category: Change` (if `Category` exists in schema) |
| `task` | `Type: Task` (parent: `Backlog`, `Epic`, or `Milestone`) |
| `subtask` | `Type: Subtask` (parent MUST be `Task` only) |
| `bug` | `Type: Issue` if present in `Type` enum; otherwise `Type: Task` + `Category: Defect` (confirm via schema) |
| `parent` | `parentIssue` argument on `create_issue` |
| `blocks` | `link_issues`: `linkType: "is required for"` |
| `blocked_by` | `link_issues`: `linkType: "depends on"` |
| `relates_to` | `link_issues`: `linkType: "Relates to"` |
| `duplicates` | `link_issues`: `linkType: "Duplicates"` |

## 4. Write Guardrails

- **MCP tools only:** Never write ad-hoc REST scripts to replace existing MCP tools. If an operation is unsupported by MCP, report the limitation directly.
- **No delete tool:** YouTrack MCP has no issue deletion tool. Offer setting `State: Canceled` (check exact enum spelling first) or provide an exact `search_issues` query so the user can delete via UI.
- **Tags:** `create_issue` does not accept tags. Call `manage_issue_tags` (`issueId`, `tag`, `operation: "add"`) one tag at a time after creation. `manage_issue_tags` cannot create new tags; if a tag does not exist yet, skip it and inform the user once.
- **Link preservation:** When calling `link_issues`, pass the newly created ticket as `targetIssueId` and the existing ticket as `issueToLinkId`. Never alter existing parent-side links without explicit instruction.
- **Parallel calls:** Invoke one `tool_call` per ticket (do not pack multiple items into a single array payload). For parallel `create_issue` batches, verify `summary <-> issueId` mapping via `search_issues` before tagging or linking.
- **Date offset check:** Some YouTrack MCP setups shift date fields by `-1` day on write. On the first date write in a project, read back via `get_issue` immediately; if shifted, apply `+1` day offset and record that setting in the active user config file or project profile (`.agents/ticket-profile.md` / `.claude/ticket-profile.md`).
- **Single-enum null restriction:** Some single-enum fields reject `null` or empty strings on `update_issue` (use `change_issue_assignee` without `assigneeLogin` to unassign, or update via UI).

## 5. Readback

After every write (`create_issue`, `update_issue`, `manage_issue_tags`, `link_issues`):
1. Call `get_issue` (or `search_issues "issue id: A, B, ..."` with <= 20 IDs per call).
2. Verify actual `Type`, `State`, `Team`, `Assignee`, `tags`, `links`, and dates against what was sent.
3. Check `recentComments` and `State`: if an automated review bot moved the ticket to `Clarify` or tagged it as failed, report the exact bot comments and **do not revert `State` or `Team`** without explicit user instruction.
