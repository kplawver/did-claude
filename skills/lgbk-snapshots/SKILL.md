---
name: lgbk Snapshots
description: This skill should be used when the user asks "what did I do on [date]", "show me yesterday", "what did I accomplish last week", "give me a standup summary", "show my journal for [date]", "what was I working on [timeframe]", "daily summary", "weekly recap", or any request to review past activity in lgbk across todos and journal entries. Provides guidance for building date-based snapshots from lgbk's MCP tools.
version: 0.1.0
---

# lgbk Snapshots

Snapshots retrieve a picture of what was done at a point in time by combining completed todos and journal entries. This skill covers building date-based views from the lgbk MCP server at `https://lgbk.app/mcp`.

## Available Tools for Snapshots

| Tool | Best for |
|------|---------|
| `get_journal_day(date?)` | Full single-day view — todos + entries + summary counts |
| `get_todos(date, status: "completed")` | Completed todos for a specific date |
| `get_entries(date?, from?, to?, tag?)` | Journal entries for a date or range |
| `search_entries(query)` | Keyword-based retrieval across all dates |

## Single-Day Snapshot

When the user asks about a specific day ("what did I do yesterday", "show June 5th"):

1. Call `get_journal_day(date: "YYYY-MM-DD")` — it returns todos, entries, and summary counts in one call.
2. Present the result in a format appropriate to the context (see Format Selection below).

Parse relative dates before calling:
- "today" → current date
- "yesterday" → current date minus 1
- "last Monday" → compute the most recent Monday

## Multi-Day / Range Snapshots

When the user asks about a week, month, or range ("what did I accomplish last week", "show me this month's wins"):

1. Call `get_entries(from: "YYYY-MM-DD", to: "YYYY-MM-DD")` for journal entries across the range.
2. Call `get_todos(status: "completed")` — filter completed todos by date range from the returned list (filter client-side on `completed_at` date).
3. Combine and organize chronologically or by theme.

For tag-specific range queries ("show me all my wins this month"):
→ `get_entries(from: "...", to: "...", tag: "win")`

## Format Selection

Choose the output format based on how the user asks:

| User phrasing | Format to use |
|---------------|---------------|
| "standup summary" / "what should I say at standup" | Narrative paragraph — 3-4 sentences, past tense, what was done |
| "show me [date]" / "what did I do on..." | Structured list — todos checked off, journal entries grouped by tag |
| "how was last week" / "monthly recap" | Summary + highlights — counts, notable wins, key completed work |
| Just a date with no framing | Structured list by default |

**Narrative example:**
> Yesterday I refactored the auth middleware and added unit tests for the session store. I also fixed a N+1 query on the dashboard. I logged a win after the PR was approved and jotted a thought about simplifying the token refresh flow.

**Structured list example:**
```
## June 8, 2026

### Completed Todos
- [x] Refactor auth middleware
- [x] Fix dashboard N+1 query

### Journal Entries
- **did** — Refactored the auth middleware and added unit tests.
- **win** — PR approved on the first review pass.
- **thought** — Could simplify token refresh by caching the JWK endpoint.
```

## Standup Mode

When the user explicitly asks for standup content:

1. Call `get_journal_day(date: "yesterday's date")`.
2. Compose a 3-4 sentence standup summary:
   - What was completed (from `did` entries + completed todos)
   - Any blockers or notable thoughts (from `thought` entries)
   - What's planned today (from today's incomplete todos)
3. Offer the result as a paste-ready paragraph.

If today's todos aren't set yet, omit the "planned today" section rather than guessing.

## Date Parsing

Always resolve relative dates before calling tools. Common patterns:

| User says | Resolve to |
|-----------|-----------|
| "today" | current date |
| "yesterday" | current date - 1 day |
| "last [weekday]" | most recent past occurrence of that weekday |
| "this week" | Monday through today |
| "last week" | previous Monday through Sunday |
| "this month" | 1st of current month through today |

lgbk expects dates as `YYYY-MM-DD`.

## Handling Sparse Days

If a day has no entries and no completed todos, say so plainly:
> "Nothing was logged in lgbk on June 7th."

Don't pad the response. Offer to check adjacent days if that seems helpful.
