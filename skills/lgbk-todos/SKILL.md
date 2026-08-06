---
name: lgbk Todos
description: This skill should be used when the user asks to "add a todo", "remember to do something", "create a task", "complete a todo", "mark a todo done", "check off a task", "update a due date", "move a todo to [date]", "list my todos", "what todos do I have", "what's on my list", or any request to manage tasks in lgbk. Provides guidance for interacting with lgbk's todo MCP tools.
version: 0.1.0
---

# lgbk Todos

lgbk is a personal productivity app that tracks todos and journal entries. This skill covers managing todos via the lgbk MCP server at `https://lgbk.app/mcp`.

The lgbk MCP server connects via OAuth2. If not yet authenticated, Claude Code will prompt for authorization the first time a lgbk tool is called.

## Todo Concepts

**Due date:** Every todo has a due date (defaults to today). Todos without an explicit date get today's date.

**Rollover:** Incomplete todos automatically roll over to the next day in the lgbk UI. The `original_due_date` tracks where a todo started; `rolled_over?` is true when `due_date != original_due_date`.

**Hashtags:** Titles can include `#hashtag` tokens — lgbk extracts these automatically as tags for filtering.

**Completion:** Completing a todo sets `completed: true` and `completed_at` to the current timestamp. Completed todos do not roll over.

## Available Tools

| Tool | What it does |
|------|--------------|
| `add_todo(title, due_date?)` | Create a new todo; due_date defaults to today |
| `get_todos(date?, status?)` | List todos; status: `all` / `incomplete` / `completed` |
| `complete_todo(id)` | Mark a todo as done |
| `update_todo(id, due_date)` | Change a todo's due date |

**Note:** There is no delete_todo tool. Todos are completed, not deleted.

## Common Workflows

### Capturing a task

When the user says "remember to X" or "add a todo for Y":

1. Call `add_todo` with the task as the title.
2. Include a `due_date` if the user specifies one ("by Thursday", "next week").
3. Preserve any `#hashtag` tokens from the user's phrasing.
4. Confirm with the title and due date returned by the tool.

Example: "Remember to write the release notes by Friday"
→ `add_todo(title: "Write the release notes", due_date: "YYYY-MM-DD")`

### Listing todos

When the user asks what's on their list:

1. Call `get_todos` with appropriate filters:
   - No filters → all todos across all dates
   - `status: "incomplete"` → outstanding tasks only
   - `date: "2026-06-09"` → todos for a specific day
2. Present the result as a markdown checklist; surface rolled-over items prominently.

### Completing a todo

When the user says "done with X" or "mark X as complete":

1. If no ID is known, call `get_todos(status: "incomplete")` to find the right todo.
2. Match the user's description to the closest todo title.
3. Confirm with the user if ambiguous ("Did you mean 'Write the release notes'?").
4. Call `complete_todo(id)`.

### Rescheduling a todo

When the user says "move X to tomorrow" or "push that to next week":

1. Find the todo via `get_todos` if the ID isn't known.
2. Parse the target date from the user's language.
3. Call `update_todo(id, due_date: "YYYY-MM-DD")` with the computed target date.

## ID Lookups

Most users speak in titles, not IDs. The standard lookup pattern:

1. Call `get_todos(status: "incomplete")` to retrieve the current list.
2. Match the user's phrasing to the closest title (fuzzy, not exact).
3. Confirm before acting if more than one todo could match.

Never ask the user to provide an ID — look it up from the list.

## Proactive Suggestions

When a coding session produces clearly defined next steps (e.g., "I'll fix that tomorrow", "we should also address X"), offer to capture them as todos:

> "Want me to add 'Fix the auth redirect bug' to your lgbk todos?"

Keep suggestions brief and easy to dismiss. Do not suggest todos for vague or speculative items.

## Error Handling

- **Todo not found:** Re-fetch the list and try again before surfacing an error to the user.
- **Invalid date format:** Parse dates naturally ("next Monday" → compute the date) before calling tools; lgbk expects `YYYY-MM-DD`.
- **Already completed:** Acknowledge the status rather than treating it as an error.
