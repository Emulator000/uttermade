# Tracker: other

## When to use

The Product Owner uses a tool without a dedicated adapter (for example
Trello, Asana, monday.com, ClickUp, GitLab Issues or a shared spreadsheet),
and the agent can reach it through an MCP server, a command-line tool or
an API.

## Prerequisites

A way for the agent to read and write the tool's items, with the Product
Owner logged in through the tool's own authorisation flow. Credentials are
never written into the repository. If the agent cannot reach the tool at
all, recommend the `none` adapter instead.

## Configuration

Agree with the Product Owner, and record under `Tracker configuration` in
`AGENTS.md`:

- the tool's name and how the agent reaches it;
- where the items live (board, list, project or sheet);
- how each contract state is represented (a column, a status, a label);
- how size and type are represented.

Then add a short "Adapter for <tool>" section at the end of the project's
`docs/process/tracking.md`, with the state mapping and the operations below
written for this tool, so that every future session follows the same steps.
When it works well, suggest contributing it back to Uttermade as a new
adapter.

## State mapping

Map each of Planned, In progress, In review and Done onto one column,
status or label of the tool, and Blocked onto a label or a field with the
reason. Write the mapping into the adapter section described above.

## Operations

| Operation | What the adapter section must say |
|-----------|-----------------------------------|
| Read | How to list the open items in priority order. |
| Create | How to create an item with a plain description, size and type, after checking it does not exist. |
| Move | How to change the state. |
| Link | Where to put the spec and pull request links. |
| Close | How an item is marked done. |
| Record a bug | How a bug is recorded, with the steps to reproduce. |

## When the tool is unavailable

Keep working. Write the pending updates under the open questions of
`docs/status.md`, as "Tracker updates pending", and apply them at the next
session where the tool is reachable.
