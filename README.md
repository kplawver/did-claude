# did — Claude Code Plugin

A Claude Code plugin that integrates with [Did](https://did.lawver.net) — a personal productivity app for logging journal entries and managing todos.

## What it does

- **Log journal entries** — capture completed work, thoughts, ideas, wins, and emotions directly from a coding session
- **Manage todos** — add tasks, complete them, reschedule due dates
- **View snapshots** — review what was done on any past date; get standup summaries
- **Proactive suggestions** — after meaningful work, Claude offers to log it (easy to dismiss)

## Requirements

- A Did account at [did.lawver.net](https://did.lawver.net)
- Claude Code with MCP support

## Installation

Install via the Claude Code plugin system, or clone and point Claude Code at the directory:

```bash
git clone https://github.com/kevinlawver/did-claude
cc --plugin-dir /path/to/did-claude
```

## Authentication

Did uses OAuth2. On first use, Claude Code will prompt you to authorize the connection. Follow the browser prompt to grant access. No API key configuration is required.

## Usage

Just talk naturally. The plugin activates on phrases like:

- **Todos:** "add a todo", "remember to X", "mark X as done", "what's on my list"
- **Journal:** "log this", "log that I...", "log a win", "search my journal for X"
- **Snapshots:** "what did I do yesterday", "standup summary", "show June 5th"

After completing meaningful work, Claude will offer to log it — you can accept, edit the draft, or dismiss.

## Entry Types

Journal entries have five types:

| Tag | Use for |
|-----|---------|
| `did` | Completed work (default) |
| `thought` | Observations, reflections |
| `idea` | New ideas to explore |
| `win` | Achievements, milestones |
| `emotion` | Mood, feelings |

## MCP Tools

This plugin connects to the Did MCP server at `https://did.lawver.net/mcp` and exposes these tools:

| Tool | Description |
|------|-------------|
| `add_todo` | Create a todo |
| `get_todos` | List todos with date/status filters |
| `complete_todo` | Mark a todo complete |
| `update_todo` | Change a todo's due date |
| `add_entry` | Create a journal entry |
| `get_entries` | List entries with date/tag filters |
| `search_entries` | Full-text search entries |
| `delete_entry` | Delete a journal entry |
| `get_journal_day` | Full daily snapshot (todos + entries) |

## License

MIT
