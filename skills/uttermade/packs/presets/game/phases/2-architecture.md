# Phase 2: The first playable

## Goal

Prove that the heart of the game is enjoyable, with plain shapes and no
decoration, on a foundation that checks itself. By the end the game owner has
played it, changed it by talking, and wants to go on.

This replaces the empty skeleton of other products. A game is a guess about
what is fun, and playing is the only way to check it.

## Inputs

- The concept, the words of the game and the feature map from Phase 1.
- The question the first playable must answer.
- `uttermade/presets/game/`: `preset.md`, `engineering.md`, `scaffold.md`.

## Steps

1. **Confirm the preset.** Check the concept against "Fits when" and "Does not
   fit when" in `preset.md`. If the preset does not fit after all, follow the
   core playbook instead.
2. **Settle what must be settled now**: players online, accounts, money,
   children's data. Most first games have none of these: say so in the
   decision record.
3. **Choose how to build it**, with the ladder in `engineering.md`. Start from
   what the idea needs, and write in the decision record which level the game
   starts at and why. Moving to another level later is normal and needs only
   a new line in that record.
4. **Adopt the preset**, as step 4 of the core playbook
   (`docs/phases/2-architecture.md`) describes: `engineering.md` becomes
   `docs/engineering/stack.md`, the `design/` folder goes to `docs/design/`,
   `doctor.sh` goes to `scripts/doctor.d/game.sh`, `guides/interface.md` goes
   to `docs/engineering/`, with `guides/3d-models.md` when the game is in 3D,
   the rules go into
   `AGENTS.md`, and the `Preset` row says "adopted in Phase 2".
5. **Build the foundation** on a branch, following `scaffold.md`. It ends with
   a tiny game that runs, is tested by a program that plays it, and is
   photographed on both graphics backends.
6. **Build the first playable** on top of it: the one thing the player does,
   in one place, with plain shapes, simple sounds, a way to finish and a way
   to try again. Leave out the menus, the story and the decoration. Spend the
   effort on how it answers the player's hands (see
   `docs/design/game-feel.md`).
7. **Prove it plays**: a playthrough that finishes the game, one that does
   nothing and does not, and one that plays badly. Then the picture check, and
   **look at the pictures yourself**.
8. **Let them play.** Open it on their computer, tell them only which keys or
   gestures to use, and stay quiet. Then ask what they felt, not whether they
   like it: "When did you want to stop? When did you want one more go?"
9. **Change and play again**, several times in the same session. Prepare the
   numbers that shape the feeling so that they change in seconds, and offer
   two versions to compare whenever words are not enough.
10. **Decide together.** Go on; change the heart of the game and repeat; or go
    back to Phase 1. A first idea that turns out not to be fun is a success
    of this phase, because it cost days and not months.
11. Have the foundation reviewed by two fresh contexts, as delicate work is:
    everything else will stand on it. Merge, update the status file, and
    propose Phase 3.

## Outputs

- `docs/engineering/stack.md`, `docs/design/`, `scripts/doctor.d/game.sh`.
- Decision records: the preset, how the game is built, what is online or not.
- The first playable, merged, with every check passing.
- What was learned by playing, in the vision and in the feature map.

## Exit criteria

- Every acceptance check in `scaffold.md` passes.
- A playthrough finishes the game, and one that does nothing does not.
- The game owner has played it more than once and wants to continue.
- What makes it enjoyable is written in the vision, in one sentence.

## What the Product Owner does

Plays, says what they felt, plays again. They do not need to explain why
something is not fun: finding the reason is your job.

## Common mistakes

- Making it pretty before it is fun. Decoration hides the problem and makes it
  harder to throw away.
- Showing it only once, at the end.
- Defending it. When somebody is confused, the game is confusing.
- Asking "do you like it?". People are kind, and the answer teaches nothing.
- Bending the idea to fit what the engine offers ready-made.
- Declaring it fun yourself.
