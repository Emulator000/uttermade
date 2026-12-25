# Definition of Done

The Definition of Done is the exit gate: what must be true before a piece of
work is called finished. Its counterpart, the
[Definition of Ready](./definition-of-ready.md), is the entry gate, checked
before development starts.

It has two levels, so that it stays sustainable for a small team: one level
that is never skipped, and one that applies by default but can be skipped
with a written reason.

## Always required

These items are never skipped, whatever the size of the work, because they
protect against real harm rather than imperfection:

- [ ] **The Product Owner has tried it and confirmed it.** It is their
      product: nothing is finished until they have seen it work. For a
      change with no behaviour the Product Owner could see (a refactoring,
      a dependency update, a change to the automatic checks), the quality
      gate and the independent review take the place of their check, and
      the pull request says so.
- [ ] **The quality gate passes**, locally and in continuous integration,
      for any change that touches code. A failing or skipped check is not a
      detail: it is a change nobody can vouch for.
- [ ] **The rules in `AGENTS.md` are respected**, including the
      project-specific ones.
- [ ] **Personal data is handled as decided**: no real personal data has
      entered the repository, and any change that touches personal data
      follows what the Product Owner decided.
- [ ] **The status file is up to date**, and so is the tracker when one is
      configured.

## Required by default, skippable with a reason

These items apply normally. They can be skipped, but never in silence:

- [ ] every acceptance criterion is covered by an automated test;
- [ ] the documents that describe the change are updated with it;
- [ ] an independent review was done and its findings resolved (for
      delicate work two reviews, never skipped);
- [ ] the pull request shows screenshots or a short recording of anything
      visible that changed;
- [ ] the automatic accessibility checks pass, and the change was tried
      with the keyboard alone;
- [ ] the change was tried at the narrowest and widest sizes the product
      supports.

The rule is: **you may skip, you may not ignore.** Writing "no automated
test: this changes only a label's wording" is a legitimate, recorded
decision. Skipping without a word is not, because nobody can tell later
whether it was a choice or an oversight.

## How to skip an item

Write one line per skipped item in the commit message (for a pull request,
in the squash commit that lands on `main`):

```
DoD skipped: <item> — <reason>
```

For example:

```
DoD skipped: automated test — only the wording of a label changed
```

The commit message is used because it is the one place that always exists,
whether or not the work went through a pull request, and it stays readable
for the life of the project.

## What "independent review" means

The agent that wrote the change is the worst reviewer of it: it shares its
own blind spots. An independent review is done by a fresh context that did
not write the change: a separate reviewing agent given the spec, the diff
and the rules. It looks for defects against the spec and the rules, not for
style preferences, which the automatic tools already enforce.

[Delicate work](./agent-modes.md#delicate-work) needs two: the second one,
by another fresh context, only tries to break the result.

The reviews normally come before the Product Owner tries the change. When one
of them leads to a fix afterwards, ask them to try again only if something
they saw or did has changed; otherwise their yes still holds.

Two briefs are ready in `.claude/agents/`. `independent-reviewer.md` is the
review itself. `newcomer.md` tries the running product as somebody who has
never seen it, and is worth using for anything people will see. Claude Code
offers them by name; with another tool, give the text of the file to a fresh
context.
