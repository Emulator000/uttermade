# Tracker: GitHub

## When to use

The code is already on GitHub and the Product Owner, or the team, wants work
items visible there: GitHub Issues for the items, and optionally a GitHub
Project board for an overview by state.

## Prerequisites

- The GitHub command-line tool `gh`, installed and logged in. Check with
  `gh auth status`. Install it with `brew install gh` (macOS),
  `winget install --id GitHub.cli` (Windows) or the distribution's package
  manager (Linux), then run `gh auth login`.
- To use a Project board, the login needs the `project` scope:
  `gh auth refresh -s project`.

## Configuration

Record under `Tracker configuration` in `AGENTS.md`:

- the repository, as `owner/name`;
- optionally the Project, as `owner` and project number (`gh project list
  --owner <owner>` shows it), with the ID of its `Status` field and of each
  status option (`gh project field-list <number> --owner <owner> --format
  json` shows them).

Labels used, created once with `gh label create`: `feature`, `bug`,
`size: small`, `size: medium`, `size: large`, `in progress`, `blocked`.

## State mapping

| State | Issues only | With a Project |
|-------|-------------|----------------|
| Planned | Open issue that the Product Owner agreed to, no `in progress` label | Status `Todo` |
| In progress | Label `in progress` | Status `In Progress` |
| In review | A linked pull request is open | Status `In Review` (add the option if the board lacks it) |
| Done | Issue closed by the merged pull request | Status `Done` |
| Blocked | Label `blocked`, with the reason in a comment | Same, plus the label |

## Operations

| Operation | How |
|-----------|-----|
| Read | `gh issue list --state open --limit 50`, and the Project view when configured. |
| Create | `gh issue create --title "<title>" --body "<plain description>" --label feature --label "size: medium"`; with a Project, `gh project item-add <number> --owner <owner> --url <issue-url>`. |
| Move | `gh issue edit <n> --add-label "in progress"`; with a Project, `gh project item-edit` with the recorded field and option IDs. |
| Link | Put `Closes #<n>` in the pull request description, and link the spec in a comment. |
| Close | Merging the pull request closes the issue through `Closes #<n>`; check with `gh issue view <n>`. |
| Record a bug | `gh issue create --label bug` with the steps to reproduce, what was expected and what happened. |

## When the tool is unavailable

Keep working. Write the pending issue updates under the open questions of
`docs/status.md`, as "Tracker updates pending", and apply them at the next
session where `gh` works.
