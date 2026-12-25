# Phase 4: Making the game

## Goal

Build the first game piece by piece until it is whole. After every piece the
game is playable from start to finish and a little better than before. This
phase continues for the life of the game.

## Inputs

- The feature map, the concept and the words of the game.
- `docs/engineering/stack.md` and `docs/design/`, with the finished minute as
  the measure of quality.

## Steps for each piece

A piece is something a player would notice: a place, an enemy, a power, a
puzzle, a character's story, a way to play together, the ending.

1. **Pick** the next piece from the feature map and confirm it. Build first
   what could still change the game, and last what only adds more of the same.
2. **Size** it with the
   Definition of Ready (`docs/process/definition-of-ready.md`). A piece that
   repeats something already proven is Small, however large it looks.
3. **Track** Medium and Large pieces in the tracker or on the work board.
4. **Describe** Medium and Large pieces in `docs/product/features/`, with the
   preset's `templates/feature-spec.md`: what the player does and feels, what
   must be true, and what is left to find by playing. Play it back as a scene,
   not as a document, and get approval.
5. **Plan** the code in `docs/engineering/plans/`. Choose the level of the
   ladder this piece needs. It does not have to be the same as the others.
6. **Try it rough** on a branch. When the piece is new to the game, put a
   plain version into the hands of the game owner first. Throw it away without
   regret if it is not good.
7. **Build it properly.** Rules that are either right or wrong (damage, score,
   winning, saving) are built test-first. Feelings are tuned by playing.
8. **Keep the proof.** Extend the playthroughs: the game can still be
   finished, the new piece can be passed and failed, and a run repeated with
   the same moves ends the same way.
9. **Bring it to the standard** of the finished minute: look, sound, words,
   feel, on every way of playing the game supports.
10. **Run the quality gate**, then look at the pictures yourself. Measure the
    speed when the piece adds many things to the screen.
11. **Independent review** by a fresh reviewer, and a first try by the
    newcomer (`.claude/agents/`), as in the core playbook. Resolve what they
    find.
12. **The game owner plays** the whole game again, not only the new piece.
    Small corrections go into the same pull request, and new ideas go on the
    feature map.
13. **Merge** as the core playbook describes (steps 11 and 13 of
    `docs/phases/4-feature-delivery.md`), and update the documents.
14. **Report and propose** the next piece.

## Every few pieces

- **Let somebody else play**, with `docs/design/playtesting.md`. Somebody who
  has never seen the game sees what you and the game owner no longer can.
- **Play from the beginning.** Is the start still good? Does the difficulty
  rise the way it should? Is something now too much?
- **Cut.** Offer to remove what nobody missed. A shorter game is often a
  better one.

## Bugs

Ask what happened and what they expected, and repeat it. The game is
deterministic, so a recorded run can often be played again exactly. Write the
test or playthrough that fails, then fix it. A bug that loses a player's
progress comes before everything else.

## Outputs

For each piece: the description when it has one, the merged work with its
tests and playthroughs, the updated feature map, showroom and status file.

## Exit criteria

For each piece, the Definition of Done
(`docs/process/definition-of-done.md`), and the game can be played from start
to finish. When everything marked "First release" is done, propose Phase 5.

## What the Product Owner does

Chooses what comes next, plays after every piece, says what they felt, and has
the last word on what stays in the game.

## Common mistakes

- Ten pieces started and none finished.
- A game that cannot be played for days, because everything is being changed.
- Approving a feeling from a description.
- Adding more of everything when the game is not yet good. More is not better.
- Changing the difficulty for the person who has played it a hundred times.
- Letting pieces drift away from the finished minute.
