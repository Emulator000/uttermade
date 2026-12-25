# Phase 4: Feature delivery

> When the `Preset` setting in `AGENTS.md` names a preset that has its own
> version of this playbook (`uttermade/presets/<preset>/phases/4-feature-delivery.md`),
> follow that one instead.

## Goal

Deliver the features of the feature map one at a time, each specified,
built test-first, verified by the agent and by the Product Owner, and
merged. This phase continues for the life of the product.

## Inputs

- The feature map, the domain glossary and the vision.
- The stack and its rules in `docs/engineering/`, and the design system in
  `docs/design/`.

## Steps for each feature

1. **Pick.** Propose the next feature from the feature map, in its order,
   and confirm it with the Product Owner. They may choose another.
2. **Size** it Small, Medium or Large with the
   [Definition of Ready](../process/definition-of-ready.md#sizing-the-work).
3. **Track.** For Medium and Large work, create the work item (in the
   tracker, or as a row of the work board in the status file) and move it to
   "In progress".
4. **Specify** (Medium and Large). Run the challenge described in
   [Writing a spec](../process/writing-a-spec.md), write
   `docs/product/features/NNN-slug.md` from
   [the template](../templates/feature-spec.md), check it against the
   Definition of Ready, play it back and get the Product Owner's approval.
   Commit and push the approved spec to `main` (with a tracker, it travels
   in the item's pull request instead).
5. **Plan** (Medium and Large). Write `docs/engineering/plans/NNN-slug.md`
   from [the template](../templates/plan.md): the approach, the parts of the
   code it touches, data changes, the test for each acceptance criterion,
   the risks and the way back.
6. **Branch** from an up-to-date `main`: `feat/<slug>`, pushed right away
   (see [Working with git](../process/working-with-git.md#branches-and-worktrees)).
7. **Build test-first**, one acceptance criterion at a time: write the test
   that shows the behaviour, watch it fail, write the code, watch it pass.
8. **Stay inside the design system.** When the feature needs something the
   design system lacks, add it to the design system first, through the
   component gates, then use it.
9. **Run the quality gate** and the end-to-end tests of the acceptance
   criteria.
10. **Independent review.** Give a fresh reviewer the spec, the plan, the
    change and the rules; resolve what it finds. For
    [delicate work](../process/agent-modes.md#delicate-work), have a second
    one try to break it.
11. **Open the pull request** after updating the branch with `main`,
    following [the template](../templates/pull-request.md), with screenshots
    of anything visible, and post the independent review as a comment. Wait
    for continuous integration and fix what fails.
12. **Product Owner verification.** Start the product on their computer and
    walk them through the spec's "How the Product Owner verifies" section.
    Small corrections are fixed in the same pull request; new wishes become
    new work items.
13. **Merge** with a squash, after updating the branch again if `main`
    moved; delete the branch, update the local `main` and clean up, as
    [Working with git](../process/working-with-git.md#pull-requests)
    describes. Mark the spec as done, update the feature map, the status file
    and the tracker.
14. **Report and propose** the next feature.

## Small work

Small work (wording, obvious fixes, small visual adjustments) skips the
spec and the plan. It still goes through a branch, the quality gate, a pull
request and the Product Owner's check.

## Bugs

1. The Product Owner describes the problem in their own words. Ask for the
   steps that led to it and what they expected instead.
2. Reproduce it. Write an automated test that fails because of the bug.
3. Fix it until the test passes, then follow steps 9 to 14 above. When it
   resists, follow [When you are stuck](../process/agent-modes.md#when-you-are-stuck).
4. When a bug can lose data or show wrong information, stop other work and
   fix it first, and tell the Product Owner plainly what was affected.

## Outputs

For each feature: the approved spec, the plan, the merged code with its
tests, the updated feature map, status file and tracker.

## Exit criteria

For each feature, the [Definition of Done](../process/definition-of-done.md).
When every feature marked "First release" is done, propose
[Phase 5](./5-first-release.md).

## What the Product Owner does

Chooses the order, answers the spec questions, approves each spec, and
verifies each result with the steps in the spec.

## Common mistakes

- Starting to build before the spec is approved.
- Several features in one branch: one feature, one pull request.
- Changing the design system silently inside a feature.
- Treating the Product Owner's verification as a formality: it is the only
  check that the right problem was solved.
- Letting the feature map and the status file fall behind the real state.
