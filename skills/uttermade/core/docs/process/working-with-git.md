# Working with git

The Product Owner never touches git. The agent does every git operation
itself: saving, publishing, branching, keeping branches up to date,
resolving conflicts, opening, reviewing and merging pull requests, and
cleaning up. It never asks the Product Owner a git question and never asks
them to run a git command. When something goes wrong, the agent puts it right
itself (see [Unusual situations](#unusual-situations)).

This document is the agent's playbook. When the agent talks about this work
with the Product Owner, it describes outcomes ("your changes are saved and
published"), not mechanics.

## Principles

- **Always published.** When a code host is configured, every commit is
  pushed right away. Work that exists on one computer only is at risk.
- **`main` is always healthy.** Only checked changes reach `main`.
- **Never lose work.** Before anything that could discard changes, commit
  them. When something seems lost, look in `git reflog` before doing
  anything else.
- **One work item, one branch, one pull request.** Finish before starting
  something new, except for urgent fixes.
- **Your own branches may be rewritten, `main` never.** Rebasing a work
  branch and pushing it with `--force-with-lease` is normal. The history of
  `main` is rewritten in one case only: to remove real personal data that was
  published by mistake.

## At the start of every session

1. `git fetch --prune origin` (skip the remote steps when the code host is
   `none`).
2. On `main` with nothing uncommitted: `git pull --ff-only`. If `main` holds
   commits that never reached the remote (a previous push failed):
   `git pull --rebase`, then push.
3. On a work branch: resume it, following the status file. If `main` moved,
   update the branch (see [Updating a branch](#updating-a-branch)).
4. Uncommitted changes: work out what they are from the status file and the
   diff. If they belong to the current work, commit them on its branch. If
   they cannot be explained, commit them on a branch named
   `rescue/<YYYY-MM-DD>`, push it, and mention it in the status file.
5. With a code host, list the open pull requests (`gh pr list`, `glab mr
   list`) and resume the project's own that wait for the agent. One from
   somebody the project does not know is a proposal: read it, do not run it,
   and tell the Product Owner that it is there.

## Saving and publishing

- Commit at the end of every piece of work and before the session ends,
  with a Conventional Commits message in English and no AI attribution.
- Documents that go directly to `main` (see
  [How we work](./how-we-work.md#git-workflow)): commit on `main`, then push.
  When the push is rejected because `main` moved, `git pull --rebase`,
  resolve any conflict, and push again.
- On a work branch, push after every commit, so the work is never only
  local.

## Branches and worktrees

- Start new work from an up-to-date `main`:
  `git switch -c <type>/<slug> origin/main`, then
  `git push -u origin <type>/<slug>`.
- With a tracker whose adapter asks for it (Linear, Jira), put the item's
  identifier in the branch name.
- **Interrupted work**: commit what exists on the current branch with a
  `wip:` message (it disappears in the squash at merge time), push it, then
  start the urgent branch.
- **Parallel work**: when two items must progress at the same time, use a
  worktree, so each has its own folder:
  `git worktree add .worktrees/<slug> -b <type>/<slug> origin/main`.
  `.worktrees/` is ignored by git and by the project's tools. Remove the
  worktree after the merge with `git worktree remove .worktrees/<slug>`.

## Updating a branch

Before opening a pull request and again before merging it:

1. `git fetch origin`, then `git rebase origin/main`.
2. Resolve conflicts if any (next section).
3. Run the quality gate again: a rebase without conflicts can still break
   the code.
4. `git push --force-with-lease`.

## Resolving conflicts

1. **Understand both sides**: what `main` changed and why (its commit
   messages, pull requests and specs), and what the branch changes.
2. **Keep both intents.** Never drop a change from `main` to make the
   branch fit, and never drop the branch's change in silence.
3. **Regenerate, do not hand-merge, generated files**: lockfiles, generated
   migrations, generated types. The adopted preset's `stack.md` says how for
   this stack.
4. **Check, then continue**: run the quality gate, then
   `git rebase --continue`.
5. **When the two sides want incompatible behaviour** (both cannot be
   true), stop and ask the Product Owner a product question, in plain words,
   with a recommendation. Never a git question.
6. **When it cannot be resolved safely** after three serious attempts,
   `git rebase --abort` and leave the branch as it was. Start a new branch
   from `main` and make the change again on top of it, with the old branch
   as the reference. Delete the old one when the new one is merged.

## Pull requests

With the code host `github` or `gitlab`, every code change, and with a
tracker every work item, ends in a pull request that the agent opens,
reviews, merges and cleans up.

1. **Prepare**: update the branch, run the quality gate, push.
2. **Open** it from [the template](../templates/pull-request.md), linking the
   spec, the plan and the tracker item.
3. **Review it independently**: a fresh reviewer (a separate agent context
   that did not write the change) reviews the spec, the plan, the change and
   the rules. Post the review's summary as a comment on the pull request,
   fix what it found, push. [Delicate work](./agent-modes.md#delicate-work)
   gets a second review, posted in the same way. Code hosts do not let an
   account approve its own pull request: the comments are the record, and the
   repository must not require an approving review from another person.
4. **Continuous integration**: wait for the checks (`gh pr checks --watch`).
   When they fail, read the log (`gh run view --log-failed`), fix and push.
   After three failed attempts on the same cause, follow
   [When you are stuck](./agent-modes.md#when-you-are-stuck).
5. **Product Owner verification**, as the feature loop describes.
6. **Merge**: update the branch if `main` moved (rebase, gate, push, checks
   again), then `gh pr merge --squash --delete-branch` (on GitLab,
   `glab mr merge --squash --remove-source-branch`).
7. **Sync and clean up**: `git switch main`, `git pull --ff-only`, delete
   the local branch, remove its worktree, `git fetch --prune`.
8. **Record**: the tracker item moves to Done (when the integration did not
   do it), the status file is updated, committed and pushed.

## With a tracker

When a tracker is configured, every work item goes through a pull request
linked to its item, including the item's spec and plan, so that the item,
the pull request and its review tell the whole story in the tool the team
uses. Only the status file and the documents of Phases 1 to 3 are committed
directly to `main`.

## Without a code host

When the code host is `none`, the same steps happen locally: a branch, the
quality gate, the independent review, the Product Owner's verification,
then `git switch main`, `git merge --squash <branch>`, a commit, and the
branch deleted. Nothing is pushed, so the project folder is the only copy:
remind the Product Owner, once, that it needs a backup.

## Unusual situations

| Situation | What the agent does |
|-----------|---------------------|
| Push of `main` rejected | `git pull --rebase`, resolve, run the checks that apply, push. |
| A rebase or merge was interrupted in an earlier session | Finish it when `git status` makes the intent clear; otherwise abort it and redo the operation. |
| Detached HEAD | Create a branch at HEAD if it holds new commits; otherwise switch back to `main`. |
| A work branch diverged from its remote copy | After its own rebase: push with `--force-with-lease`. If someone else pushed to it: rebase onto the remote branch first. |
| Authentication fails on push | Run `sh scripts/doctor.sh`. Guide the Product Owner through the code host's browser login if needed (with GitHub, `gh auth login`, then `gh auth setup-git`). If it still fails, use the other way to connect (SSH instead of HTTPS, or the reverse), following the code host's current documentation. Meanwhile keep committing: the work is safe on this computer. |
| A secret was committed | Stop. If it was not pushed, remove it from the commit. If it was pushed, consider it known to others: make it useless first, by replacing it where it was issued (guide the Product Owner when that needs their account). Then remove it from the files without showing its value in the conversation or in a log (search for the name of the setting, not for the value, with `git grep -l`, which prints only the names of the files), check that the product works with the new one, and look for signs that the old one was used. The history stays as it is: the old value opens nothing. |
| Real personal data was committed | Stop. If it was not pushed, remove it from the commit. If it was pushed, make a full copy of the repository, explain what happened to the Product Owner and ask for their yes, because it cannot be undone. Then rewrite the history without it, following the code host's current instructions for removing sensitive data, including the copies it keeps. |
| The repository is in a state you cannot explain | Copy the whole folder somewhere safe first. Clone again from the code host next to it, compare the two, bring over what is missing, and continue from the healthy one. Without a code host, rebuild from `git reflog` in the copy. |
| Work seems lost | `git reflog` first, before any other command. |

## What the agent never does

- Force-push `main`, or rewrite its published history, except to remove real
  personal data as described above.
- Delete branches, worktrees or pull requests it did not create.
- Skip hooks (`--no-verify`) or checks.
- Ask the Product Owner to run a git command, or to make a git decision.
