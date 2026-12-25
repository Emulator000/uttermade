# Tracker: Linear

## When to use

The Product Owner or the team already plans work in Linear.

## Prerequisites

- The Linear MCP server connected to the agent, with the Product Owner
  logged in through Linear's own authorisation flow. Check by asking the
  agent to list the Linear teams it can see.
- When the code host is GitHub or GitLab, Linear's integration with it,
  enabled by the Product Owner in Linear's settings, lets pull requests move
  issues automatically.

## Configuration

Record under `Tracker configuration` in `AGENTS.md`:

- the team key (for example `ABC`);
- optionally the project name;
- the names of the workflow states used for each contract state, since
  teams can rename them.

## State mapping

| State | Linear workflow state (default names) |
|-------|---------------------------------------|
| Planned | `Todo` (or `Backlog` for items not yet prioritised) |
| In progress | `In Progress` |
| In review | `In Review` |
| Done | `Done` |
| Blocked | A `Blocked` label, with the reason in a comment |

## Operations

| Operation | How |
|-----------|-----|
| Read | List the team's open issues, highest priority first. |
| Create | Create an issue in the team, with a plain description, a `Feature` or `Bug` label and the size as an estimate or label. Check first that it does not exist already. |
| Move | Set the issue's state as the work advances. With the code-host integration on, include the issue identifier in the branch name (`feat/abc-123-export-list`) and the states move by themselves. |
| Link | Attach the spec and the pull request to the issue as links. |
| Close | Set the state to `Done` after the merge, unless the integration did it. |
| Record a bug | Create an issue with the `Bug` label, the steps to reproduce, what was expected and what happened. |

## When the tool is unavailable

Keep working. Write the pending updates under the open questions of
`docs/status.md`, as "Tracker updates pending", and apply them at the next
session where Linear is reachable.
