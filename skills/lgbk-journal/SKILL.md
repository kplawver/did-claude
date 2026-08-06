---
name: lgbk Journal
description: This skill should be used when the user asks to "log this", "log that I did something", "add a journal entry", "log a thought", "log an idea", "log a win", "log how I'm feeling", "write a journal entry", "search my journal", "find entries about X", "delete a journal entry", or any request to read or write journal entries in lgbk. Provides guidance for interacting with lgbk's journal entry MCP tools.
version: 0.1.0
---

# lgbk Journal

lgbk's journal is a stream-of-thought log for capturing completed work, ideas, thoughts, wins, and emotions. This skill covers managing journal entries via the lgbk MCP server at `https://lgbk.app/mcp`.

## Entry Concepts

**Body:** The full content of the entry. Supports Markdown — use formatting, bullet points, and code blocks freely.

**Tag (entry type):** Every entry has one of five tags. The tag shapes how lgbk categorizes and displays the entry.

| Tag | Meaning | When to use |
|-----|---------|-------------|
| `did` | Completed work | Default — for logging finished tasks, shipped code, decisions made |
| `thought` | Observations and reflections | Process thoughts, lessons learned, questions |
| `idea` | New ideas | Feature ideas, improvements, things to explore |
| `win` | Achievements | Milestones, praise, positive outcomes |
| `emotion` | Feelings | Mood, frustration, excitement, stress |

**posted_on:** Entries are always posted for the current date. There is no way to backdate via the MCP tools.

**Hashtags:** Body text can include `#hashtag` tokens — lgbk extracts these automatically for filtering.

## Available Tools

| Tool | What it does |
|------|--------------|
| `add_entry(body, tag?)` | Create a journal entry; tag defaults to `did` |
| `get_entries(date?, from?, to?, tag?)` | List entries with optional filters |
| `search_entries(query)` | Full-text search across all entry bodies |
| `delete_entry(id)` | Delete a specific entry |

## Common Workflows

### Logging completed work

When the user says "log this" or "log that I did X":

1. Capture the work as a concise, past-tense statement.
2. Use tag `did` (the default).
3. Include relevant context from the conversation naturally — what was built, fixed, or shipped.
4. Call `add_entry(body: "...", tag: "did")`.

Example: "Log that I finished the auth refactor"
→ `add_entry(body: "Finished the auth refactor — moved session handling into a dedicated middleware and removed the legacy token store.", tag: "did")`

### Logging thoughts, ideas, wins, or emotions

Infer the tag from the user's phrasing:

- "Log a thought about..." → `thought`
- "Log an idea for..." → `idea`
- "Log a win..." / "that was a great..." → `win`
- "Log that I'm frustrated..." / "feeling good about..." → `emotion`

When uncertain, ask: "Should I log this as a thought, idea, or win?"

### Searching journal entries

When the user asks "find entries about X" or "search my journal for Y":

1. Call `search_entries(query: "X")`.
2. Present results with body previews and dates.
3. Offer to filter further by tag or date range if many results are returned.

### Browsing past entries

When the user asks "what did I log last week" or "show ideas from this month":

1. Use `get_entries` with appropriate date/tag filters:
   - By tag: `get_entries(tag: "idea")`
   - By date: `get_entries(date: "YYYY-MM-DD")`
   - By range: `get_entries(from: "YYYY-MM-DD", to: "YYYY-MM-DD")`
   - Combined: `get_entries(from: "...", to: "...", tag: "win")`

### Deleting an entry

When the user says "delete that entry" or "remove that log":

1. If the entry ID isn't known, use `get_entries` or `search_entries` to find it.
2. Show the entry body to confirm before deleting.
3. Call `delete_entry(id)` after confirmation.

## Writing Good Entries

When composing the body for `add_entry`, write as if logging for a future self:

- **Be specific:** "Fixed the N+1 query on the dashboard index" beats "fixed a bug"
- **Include context:** What problem was solved, what approach was taken
- **Use past tense:** "Shipped X", "Refactored Y", "Decided to Z"
- **Markdown is fine:** Use lists, code blocks, or emphasis where helpful
- **Hashtags are optional:** Add `#project-name` or `#area` if the user uses them

## Proactive Logging Suggestions

After completing meaningful work in a session, offer to log it:

> "Want me to log what we just did in lgbk? I can write something like: 'Extracted the payment logic into a service object and added unit tests.'"

Give a concrete draft — don't just ask "should I log this?". Make it easy to accept, edit, or dismiss. Only suggest logging once per natural work unit, not after every message.

## Error Handling

- **Entry not found for delete:** Search for it before surfacing an error.
- **Tag mismatch:** If the user specifies an unrecognized tag, map it to the closest valid option and confirm.
