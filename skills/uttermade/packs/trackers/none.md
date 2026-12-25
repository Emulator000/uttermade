# Tracker: none

## When to use

The default, and the recommendation for most projects starting out: a
single Product Owner working with the agent, with no team tool already in
place. The work board lives inside `docs/status.md`, where the agent reads
it at every session anyway.

## Prerequisites

None.

## Configuration

In the settings table of `AGENTS.md`: `Tracker` is `none`, and `Tracker
configuration` is `none`.

## State mapping

The `State` column of the work board holds the state as text: `Planned`,
`In progress`, `In review` or `Done`. A blocked item is written as
`Blocked: <reason>` in the same column.

## Operations

| Operation | How |
|-----------|-----|
| Read | Read the work board at the end of `docs/status.md` at the start of every session. |
| Create | Add a row for each Medium or Large piece of work, in priority order, with the next free number. |
| Move | Change the `State` column as the work advances, in the same commit as the work. |
| Link | Fill the `Spec` and `Pull request` columns as soon as they exist. |
| Close | Set the state to `Done` when merged and confirmed. Remove done rows after a few weeks; git keeps them. |
| Record a bug | Add a row whose `Work` starts with `Bug:`, and write the reproduction steps in the status file's open questions or in the pull request. |

## When the tool is unavailable

Not applicable: the board is a file in the repository.
