# Phase 5: First release

> When the `Preset` setting in `AGENTS.md` names a preset that has its own
> version of this playbook (`uttermade/presets/<preset>/phases/5-first-release.md`),
> follow that one instead.

## Goal

Put the product into real use, safely: running in its real place, with real
data, with backups that have been restored at least once, and with a safe
way to install new versions. After the first release, Phase 4 continues,
and every new version follows the update procedure set up here.

## Inputs

- Every feature marked "First release" in the feature map, done.
- The adopted preset's `operations.md` (in `uttermade/presets/<preset>/`),
  which lists the ways this kind of product can run, with their trade-offs.
- The decision records about data location and running costs.

## Steps

1. **Readiness review.** Walk through the first-release features with the
   Product Owner and confirm that nothing essential is missing.
2. **Confirm where it runs.** Phase 2 decided it. Check that the decision
   still fits what was built, and that prices and terms have not changed;
   when something has, present the options from the preset's operations guide
   again, with a recommendation. Where the product runs, what it costs and
   where the data lives are boundary decisions for the Product Owner.
3. **Set up the real environment** yourself, following the operations guide,
   as [delicate work](../process/agent-modes.md#delicate-work): practise it
   with invented data first, then do it for real from the steps you wrote.
   Where an account, a payment or a password is needed, guide the Product
   Owner [one step at a time](../process/agent-modes.md#what-only-the-person-can-do).
4. **Backups.** Set up automatic backups to a place other than the
   computer or server the product runs on. Then **restore one** into a
   separate copy, check that the data is complete, and show the result to
   the Product Owner. A backup that was never restored does not count.
5. **Updates.** Write down, in `docs/engineering/operations.md`, the
   procedure to install a new version: backup first, apply data changes,
   check, and how to go back if something fails. Try it once.
6. **Plan the real data.** Agree how it enters the product (typed in,
   imported) and how you will check it after the import, at step 9. Real data
   never passes through the repository.
7. **Privacy check.** Review with the Product Owner which personal data the
   product holds, where, who can access it, how long it is kept, and how a
   person's data is deleted on request. Do yourself what the law asks for in
   ordinary cases, such as a clear privacy notice, from official sources.
   When a question about the law is left that those sources do not answer,
   say exactly which one, and that a lawyer can answer it: legal
   responsibility is on the boundary, and the Product Owner decides.
8. **Try to break it, for the last time.** Give the real environment, before
   any real data enters it, to a fresh context that attacks it as
   `.claude/agents/independent-reviewer.md` describes, and fix what it finds.
   Only then look at the three conditions in
   [The one check from outside](../process/agent-modes.md#the-one-check-from-outside).
   When none is true, which is the usual case, say so in one sentence with
   the reason, and go on. When one is true, recommend the check as described
   there: nobody uses the product for real before the Product Owner decides.
9. **Go live.** The Product Owner starts using the product for real. In the
   first days, check with them often and fix problems first.

## Outputs

- The product running in its real place, with real data.
- `docs/engineering/operations.md`: where it runs, how backups work, how to
  restore, how to update.
- Decision records for where it runs and how data is protected.

## Exit criteria

- A backup has been restored successfully and the Product Owner has seen
  the result.
- The update procedure has been tried once.
- The privacy check is done and recorded.
- The Product Owner confirms they are using the product for real.

## What the Product Owner does

Decides where the product runs and what it may cost, takes part in the
privacy check, enters or provides the real data, and starts using it.

## Common mistakes

- Backups that were never restored.
- Real data copied into the repository for convenience.
- Going live without a way to go back to the previous version.
- Treating the first release as the end: it is the beginning of real
  feedback, and Phase 4 continues with it.
