# Tracker adapters

A tracker adapter explains how the tracking contract (described in the
project's `docs/process/tracking.md`) maps onto one specific tool. The
project chooses one at bootstrap and records it in the `Tracker` and
`Tracker configuration` rows of the settings table in `AGENTS.md`.

## Available adapters

| Adapter | Tool | Access |
|---------|------|--------|
| [`none`](./none.md) | The work board in `docs/status.md` | Nothing to install. The default. |
| [`github`](./github.md) | GitHub Issues, optionally a GitHub Project | `gh` command-line tool |
| [`linear`](./linear.md) | Linear | Linear MCP server |
| [`jira`](./jira.md) | Jira | Atlassian MCP server, or the `acli` command-line tool |
| [`notion`](./notion.md) | A Notion database | Notion MCP server |
| [`other`](./other.md) | Any other tool | Whatever the tool offers: MCP server, command-line tool or API |

## The tracker contract

An adapter is one file `trackers/<name>.md` with these sections, as
second-level headings, in this order:

1. `## When to use` — who this adapter is for.
2. `## Prerequisites` — what must be installed or connected, and how to
   check it.
3. `## Configuration` — the identifiers to record under `Tracker
   configuration` in `AGENTS.md`, and how to find them.
4. `## State mapping` — how the four states (Planned, In progress, In
   review, Done) and the Blocked flag map onto the tool.
5. `## Operations` — how to read, create, move, link, close and record a
   bug with this tool.
6. `## When the tool is unavailable` — what the agent does when the tool
   cannot be reached.

Every adapter respects the same limits: the agent never deletes items,
never edits items in bulk, and never changes priorities without asking.
Adapters contain no credentials: authentication happens in the tool's own
login flow.
