# Inside a project

These procedures work in a project made with Uttermade. Read the project's
`AGENTS.md` and `docs/status.md` first: they are the rules and the memory of
the project, and they win over this file. Each procedure below only says
where to go in them.

When the phase named in the status file has a playbook in
`uttermade/presets/<preset>/phases/`, that version is the one to follow.

## Continue

Follow "Start of every session" in `AGENTS.md`, then propose the next step
written in `docs/status.md` and wait for a yes before anything big.

## Status

Change nothing. In a few plain sentences say what the product can already
do, what is being worked on, what comes next, and what is waiting for an
answer from the person. Mention any check that is failing, in plain words.

## Wish

1. Repeat the wish in one sentence, and ask what they hope it will change if
   that is not clear.
2. Say where it fits: part of what is being built now, a new line in
   `docs/product/feature-map.md`, or a change to something already decided.
   When it makes the first release bigger, say so and propose what could
   wait instead.
3. Write it down as agreed, commit, and go back to the current step. A wish
   never interrupts work in progress unless they ask for it.

## Problem

Follow "Bugs" in the feature delivery playbook: ask what they did and what
they expected, reproduce it, write a test that fails because of it, fix it,
and let them try again. If it can lose data or show wrong information, stop
everything else.

## Try

1. Check the computer with `sh scripts/doctor.sh`, and fix what is missing.
2. Start the product with the command in `docs/engineering/stack.md` and
   open it for them, or give them the exact address.
3. Say what is worth trying, in three steps at most, and what is not there
   yet. Then let them try without guiding their hand.
4. Ask one open question about what they noticed. Write the answers down as
   problems or wishes.

Before Phase 2 there is nothing to run: say so, and show what exists.

## Check

Run `sh scripts/doctor.sh`, `sh scripts/check-docs.sh` and, from Phase 2,
the quality gate named in `docs/engineering/stack.md`. Report the result in
plain words: what is fine, what is not, what it means for them, and what you
will do about it. Fix what is yours to fix.

## Review

Follow "What independent review means" in
`docs/process/definition-of-done.md`. Use the project's reviewer
(`.claude/agents/independent-reviewer.md`), or give its text to a fresh
context when your tool has no named helpers. Resolve the findings, then tell
the person in one or two sentences what was found and fixed.

For anything a person will see or play, also use the newcomer
(`.claude/agents/newcomer.md`).

## Release

Before the first release, follow the Phase 5 playbook. Afterwards, follow
the update procedure in `docs/engineering/operations.md`. Anything that
becomes public or costs money needs a clear yes first.
