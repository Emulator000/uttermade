# Phase 3: Look and sound

## Goal

Give the game a look, a sound and a voice of its own, and prove them on one
finished minute of play. Everything made later is measured against it.

## Inputs

- The first playable, and what was learned from playing it.
- The concept, especially how it should feel and what it must never feel like.
- `docs/design/README.md` for the principles, and the method of this preset in
  `docs/design/method.md` and the documents next to it.

## Steps

1. **A short conversation about feeling**, one question at a time: places,
   films, drawings, toys, music, weather, a time of day. Ask for pictures and
   songs when they have some. They are references for a mood, and are never
   copied into the game.
2. **Show two or three directions, playable.** Each one dresses the same
   moment of the first playable in a truly different way: shapes, light,
   colour, movement and sound together. Show them moving, side by side or one
   after the other. The game owner chooses or mixes; repeat once or twice.
3. **Write the direction down** in `docs/design/identity.md`: a few sentences,
   the pictures, what belongs in this world and what does not.
4. **Set the foundations** as `docs/design/look-and-sound.md` describes:
   colours, light, shapes, the size of things, the camera, lettering, how
   things move, the sounds of the world and the music. They live in one place
   in the code, and everything uses them.
5. **In a 3D game, choose what makes the models**, as "Which program" in
   `docs/engineering/3d-models.md` describes: ask the game owner once, then use
   a 3D program that is already here, Blender after a yes, or shapes made in
   code. When the guide is not in
   the project yet, copy it from `uttermade/presets/game/guides/`.
6. **Make the pieces** the first game needs: the characters, the objects, the
   places, their movements, their sounds. Each passes
   `docs/design/definition-of-done.md`. Keep a **showroom**: one page of the
   project where every piece can be seen, moved and heard on its own.
7. **Design everything around the play**: the start, the pause, the settings,
   winning, losing, the words on the screen, with
   `docs/design/interface-and-controls.md`. The engine draws them, as
   `docs/engineering/interface.md` describes.
8. **Finish one minute.** Take one minute of the real game to final quality:
   look, sound, feel, start and finish. It shows what "done" means and how
   long the rest will take.
9. **Check it honestly** with `docs/design/anti-generic.md`, on both backends,
   on a small and a large screen, with the sound off, and on the slowest
   device you can reach. Measure the speed with the engine's tools.
10. Let the game owner play the finished minute, and ask for approval.

## Outputs

- `docs/design/identity.md`, `docs/design/writing-style.md` and
  `docs/design/assets.md` (every file not made here, with origin and licence).
- The foundations and the pieces, visible in the showroom.
- One finished minute of the game.
- Decision records for the identity choices.

## Exit criteria

- The game owner has played the finished minute and approved it.
- A picture of the game could not be mistaken for another game.
- The anti-generic checklist passes.
- The speed holds on the devices named in the concept, or the plan to reach it
  is written down.
- The quality gate passes, and `sh scripts/check-docs.sh` ends with
  `All good.`

## What the Product Owner does

Brings moods and memories, chooses between directions by playing them, and
says when the finished minute feels like the game they imagined.

## Common mistakes

- Directions that differ only in colour, or shown as words or still pictures.
- Making every piece of the game before one minute is finished.
- Leaving the characters of a 3D game as boxes and capsules because nobody
  looked for a 3D program, or asked.
- Forgetting sound until the end. It is half of the feeling.
- Losing the feel of the first playable under the decoration. Play them one
  after the other.
- A beautiful place in which the player cannot see what matters.
- Copying the look of a known game or artist.
