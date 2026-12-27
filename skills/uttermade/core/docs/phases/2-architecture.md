# Phase 2: Architecture

> When the `Preset` setting in `AGENTS.md` names a preset that has its own
> version of this playbook (`uttermade/presets/<preset>/phases/2-architecture.md`),
> follow that one instead.

## Goal

Choose the technology that fits what discovery found, write it down with
its reasons, and build a **walking skeleton**: an empty product that
already runs, on the Product Owner's computer and in continuous
integration, with every automatic check in place. From then on, every
feature is built on a foundation that is already tested.

## Inputs

- The discovery outputs: vision, domain glossary, feature map.
- The decision records from discovery, especially about where data lives.
- The presets in [`uttermade/presets/`](../../uttermade/presets/README.md) and
  the criteria in [stack selection](../engineering/stack-selection.md).

## Steps

1. **Extract the requirements that shape the architecture** from the
   discovery outputs: where the product runs, who uses it and from which
   devices, how sensitive the data is, whether it must work offline, which
   outside sources or systems it talks to, which documents it produces, how
   much data it holds, which platforms it supports.
2. **Choose the preset** following [stack selection](../engineering/stack-selection.md).
   When a preset was pre-selected at bootstrap, confirm it against the
   requirements, or explain why it no longer fits. When no preset fits,
   write the stack from scratch with the same structure as a preset (see
   the contract in `uttermade/presets/README.md`), and suggest contributing it
   back to Uttermade.
3. **Settle where it will live**: which information it holds, where it will
   run, what that costs, in this order and one question at a time. The options
   are in the preset's `operations.md`. The Product Owner decides with your
   recommendation, and each answer goes in a decision record; how it is set up
   is [delicate work](../process/agent-modes.md#delicate-work), and yours.
   Among the possible designs, prefer the one that puts the least at risk
   (see [The one check from outside](../process/agent-modes.md#the-one-check-from-outside)).
   The skeleton still runs only on this computer: sign-in, when the product
   needs it, is a feature of Phase 4, and the product is opened to other
   devices in Phase 5.
4. **Adopt the preset** in the project:
   - copy `engineering.md` to `docs/engineering/stack.md`;
   - copy the `README.md` of its `design/` folder to `docs/design/method.md`,
     and the other files of that folder into `docs/design/` with their own
     names. The project keeps its own `docs/design/README.md`;
   - copy its `doctor.sh`, when present, to `scripts/doctor.d/<preset>.sh`;
   - copy the rules in its `rules.md`, when present, under "Project-specific
     rules" in `AGENTS.md`, unless the bootstrap already did;
   - copy each guide in its `guides/` folder that discovery showed a need
     for to `docs/engineering/`, under the same name;
   - copy the content of its `files/` folder, when present, into the
     project root;
   - set the `Preset` row in the `AGENTS.md` settings to the preset's name,
     with the note "adopted in Phase 2".
5. **Record the decision** in a decision record: the preset adopted, why it
   fits, the alternatives considered, and every deviation from the preset.
6. **Build the walking skeleton** on a branch, following the preset's
   `scaffold.md` to the letter, then check every acceptance check it lists.
7. **Have the skeleton reviewed twice**, as delicate work is. It is the
   foundation that every later change relies on, so a mistake here costs more
   than anywhere else. The second reviewer starts from a fresh copy, follows
   only what is written, and then tries to break it.
8. **Show it to the Product Owner**: run it on their computer and explain,
   in two sentences, that this is the empty shell every feature will be
   built in, and that it already checks itself automatically.
9. Merge, update the status file, and propose Phase 3.

## Outputs

- `docs/engineering/stack.md`, the preset's design method in
  `docs/design/`, preset hooks in `scripts/doctor.d/`.
- Decision records: the preset, hosting and data location when decided.
- The walking skeleton, merged, with the quality gate and continuous
  integration passing.

## Exit criteria

- Every acceptance check in the preset's `scaffold.md` passes.
- `sh scripts/doctor.sh` reports no failure on the Product Owner's computer.
- The skeleton's pull request is merged after two fresh reviews, with their
  findings resolved.
- The Product Owner has seen the skeleton run on their computer.

## What the Product Owner does

Decides the business questions (running costs, where data lives), agrees to
installations on their computer, and watches the skeleton run. No technical
choice is put to them.

## Common mistakes

- Choosing the technology before discovery is complete.
- Adding libraries "for later": every dependency must serve a requirement
  that exists now.
- Starting features before the skeleton's checks are green.
- Copying a preset and then silently changing it: every deviation goes in
  the decision record.
- A skeleton that runs only on the agent's machine: the doctor and the
  continuous integration prove it runs elsewhere.
