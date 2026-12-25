# Tracker: Notion

## When to use

The Product Owner already organises their work in Notion and wants the
product's work items in a Notion database.

## Prerequisites

- The Notion MCP server connected to the agent, with the Product Owner
  logged in through Notion's own authorisation flow and the database shared
  with the integration. Check by asking the agent to find the database by
  name.

## Configuration

Record under `Tracker configuration` in `AGENTS.md`:

- the database's address or ID;
- the names of its properties for the title, the state, the size, the spec
  link and the pull request link;
- the options of the state property used for each contract state.

If no database exists yet, the agent proposes one with these properties:
`Name` (title), `State` (status: Planned, In progress, In review, Done),
`Size` (select: Small, Medium, Large), `Type` (select: Feature, Bug),
`Blocked` (text), `Spec` (URL), `Pull request` (URL). Creating it is done
only after the Product Owner agrees.

## State mapping

| State | `State` property |
|-------|------------------|
| Planned | `Planned` |
| In progress | `In progress` |
| In review | `In review` |
| Done | `Done` |
| Blocked | The reason written in `Blocked`; the state stays where it was |

## Operations

| Operation | How |
|-----------|-----|
| Read | Query the database for items whose state is not `Done`, in the board's order. |
| Create | Add a page to the database with the name, a plain description in the page body, the size and the type. Check first that it does not exist already. |
| Move | Update the `State` property. |
| Link | Fill the `Spec` and `Pull request` properties. |
| Close | Set the state to `Done` after the merge and the Product Owner's confirmation. |
| Record a bug | Add a page with type `Bug`, and the steps to reproduce, what was expected and what happened in the body. |

## When the tool is unavailable

Keep working. Write the pending updates under the open questions of
`docs/status.md`, as "Tracker updates pending", and apply them at the next
session where Notion is reachable.
