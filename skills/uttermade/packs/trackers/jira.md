# Tracker: Jira

## When to use

The organisation already runs its work in Jira.

## Prerequisites

One of:

- the Atlassian MCP server connected to the agent, with the Product Owner
  logged in through Atlassian's own authorisation flow; or
- the Atlassian command-line tool `acli`, installed and logged in.

Check by asking the agent to list the Jira projects it can see.

## Configuration

Record under `Tracker configuration` in `AGENTS.md`:

- the site address (for example `example.atlassian.net`);
- the project key (for example `ABC`);
- the issue types used for features and bugs (often `Story` and `Bug`);
- the names of the workflow statuses and transitions used for each contract
  state, since every Jira workflow can differ.

## State mapping

| State | Jira status (common names) |
|-------|----------------------------|
| Planned | `To Do` |
| In progress | `In Progress` |
| In review | `In Review` (or the workflow's equivalent) |
| Done | `Done` |
| Blocked | The workflow's blocked status if it has one, otherwise a `blocked` label, with the reason in a comment |

## Operations

| Operation | How |
|-----------|-----|
| Read | Search with JQL: `project = ABC AND statusCategory != Done ORDER BY rank`. |
| Create | Create an issue of the feature type with a plain description and the size as story points or a label. Check first that it does not exist already. |
| Move | Apply the transition that leads to the target status. Including the issue key in the branch name (`feat/abc-123-export-list`) links the development work when the code host is connected to Jira. |
| Link | Add the spec and the pull request as remote links on the issue. |
| Close | Transition to `Done` after the merge. |
| Record a bug | Create an issue of the bug type with the steps to reproduce, what was expected and what happened. |

## When the tool is unavailable

Keep working. Write the pending updates under the open questions of
`docs/status.md`, as "Tracker updates pending", and apply them at the next
session where Jira is reachable.
