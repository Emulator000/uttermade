# How we work

This is the entry point to the process: who does what, in which order, and
where each step is described in detail. Read it first, whether you program
or not.

## The roles

The **Product Owner** owns the problem. They decide which needs are worth
solving, answer the questions about the domain, the data and the people who
will use the product, and are the only one who can say that a result is
right. Nothing is finished until the Product Owner has tried it and
confirmed it.

The **Developer** owns the technical solution. They turn a specification
into precise behaviour, choose the tools, and have the right, and the duty,
to refuse a specification that is not clear enough to build. The Developer
can be one person, several people or an AI agent: the rules are the same.
In this project it is the agent.

**Nobody else is needed.** Work that would make another team call an expert is
done by the agent [with more care](./agent-modes.md#delicate-work), and the
agent guides the Product Owner through the few things only they can do. A
person who programs may choose to work on the project, in developer mode.

## The lifecycle

A product goes through six phases, in order, each with its own playbook in
[`docs/phases/`](../phases/README.md):

0. **Bootstrap**: the project is set up.
1. **Discovery**: the agent interviews the Product Owner and writes down
   what the product is, for whom, and what its first release contains.
2. **Architecture**: the technology is chosen and an empty skeleton runs,
   with every automatic check in place.
3. **Design system**: the product's look, components and writing style are
   designed and built.
4. **Feature delivery**: features are delivered one at a time, through the
   loop below. This phase continues for the life of the product.
5. **First release**: the product goes into real use, with backups and a
   safe way to update it.

The Product Owner approves the end of each phase. Going back to an earlier
phase is normal when something new is learned.

## The feature loop

Every feature, from Phase 4 on, follows the same path:

1. **Pick.** The Product Owner decides what comes next; the agent proposes,
   based on the feature map.
2. **Size.** The work is sized Small, Medium or Large (see the
   [Definition of Ready](./definition-of-ready.md#sizing-the-work)).
3. **Specify.** For Medium and Large work, the agent challenges the idea
   with questions, one at a time, and writes the spec (see
   [Writing a spec](./writing-a-spec.md)). The spec passes the
   [Definition of Ready](./definition-of-ready.md) and the Product Owner
   approves it.
4. **Plan.** For Medium and Large work, the agent writes a short technical
   plan in `docs/engineering/plans/`.
5. **Build.** On a branch, test first, following the engineering rules and
   the design system.
6. **Verify.** The quality gate passes, an independent review is done, and
   the agent checks every acceptance criterion itself.
7. **Product Owner check.** The agent runs the product for the Product
   Owner and walks them through the steps in the spec's "How the Product
   Owner verifies" section. The Product Owner confirms or asks for changes.
8. **Merge and record.** The pull request is merged, the status file and
   the tracker are updated, and the agent says what is next.

The [Definition of Done](./definition-of-done.md) lists exactly what must be
true before step 8.

## The two gates

Two gates stop work that is not ready to move on. The
[Definition of Ready](./definition-of-ready.md) stands between the spec and
the build: development does not start on an ambiguous spec. The
[Definition of Done](./definition-of-done.md) stands between the build and
the merge: nothing is called finished until it is verified, including by
the Product Owner's own eyes.

Both scale with the size of the work, so that a typo fix does not go
through the ceremony of a new product area.

## Git workflow

Git is entirely the agent's job: the Product Owner never runs a git command
and is never asked a git question. The agent's full playbook, from keeping
`main` up to date to resolving conflicts and merging pull requests, is
[Working with git](./working-with-git.md). This section gives the rules it
applies.

### What goes where

- **Documents** about the product, the design, decisions and status are
  committed directly to `main` and pushed: as drafts while they are being
  written, so that nothing is lost between sessions, and again when the
  Product Owner approves them in conversation. A review step would add
  ceremony without adding control: the Product Owner is the one who
  approves this content.
- **Drafts are complete files.** When a document is created from a
  template, every `[[fill: …]]` marker is replaced at once: with the answer
  when it is known, with "Not discussed yet." otherwise. The documentation
  check rejects leftover markers.
- **Code**, together with the documents that describe it, always goes
  through a short-lived branch and a pull request, so that every change is
  checked automatically before it reaches `main`.
- **With a tracker**, every work item goes through a pull request linked to
  its item, including its spec and plan. Only the status file and the
  documents of Phases 1 to 3 go directly to `main`.

### Branches and commits

- Branch names: `<type>/<short-slug>`, for example `feat/export-list` or
  `fix/empty-search`.
- Commit messages follow Conventional Commits: `feat:`, `fix:`, `docs:`,
  `refactor:`, `test:`, `chore:`, with a short description in English.
- Every commit is pushed right away when a code host is configured.
- The agent makes the commits, under the human committer's own git
  identity. No agent is ever listed as a co-author, and no AI attribution
  (`Co-Authored-By` lines for an agent, session links, "generated with"
  footers) is added to a commit or a pull request, even when a tool adds it
  by default. The commit-msg hook rejects it.
- Never skip git hooks. Rebasing a work branch and pushing it with
  `--force-with-lease` is normal; `main` is never rewritten, except in the
  one case described in [Working with git](./working-with-git.md#principles).

### Pull requests

The agent opens, reviews, merges and cleans up every pull request itself.
The description follows [the pull request template](../templates/pull-request.md):
what changed and why, how it was verified, screenshots when something
visible changed, and the Definition of Done checklist.

A pull request is merged when:

1. the branch is up to date with `main`, and the quality gate passes
   locally and in continuous integration;
2. the independent review is done, posted as a comment, and its findings
   are resolved ([delicate work](./agent-modes.md#delicate-work) has a second
   review, which tries to break it);
3. the Product Owner has tried the result and confirmed it.

The agent merges with a squash, so that `main` keeps one commit per change;
any "DoD skipped" lines go in the squash commit's message. Then it deletes
the branch, updates the local `main` and cleans up.

### Variants by code host

The `Code host` setting in `AGENTS.md` says how pull requests are made:

| Code host | Pull requests | Continuous integration |
|-----------|---------------|------------------------|
| `github` | `gh pr create`, `gh pr merge --squash --delete-branch` | GitHub Actions |
| `gitlab` | `glab mr create`, `glab mr merge --squash --remove-source-branch` | GitLab CI |
| `none` | A local branch, merged with `git merge --squash` after the same checks | The quality gate run locally takes its place |

## Changing the process

When a rule turns out to be wrong in practice (too rigid, too vague or
unfit for a real case), the answer is not to ignore it in silence. The
agent proposes the change, the Product Owner agrees (an engineering rule is
the agent's to decide), and the document is updated and committed, so that
the written rules always match how the project really works.
