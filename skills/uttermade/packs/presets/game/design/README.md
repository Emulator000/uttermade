# Design method: game

How the look, the sound and the feel of this game are made in Phase 3 and kept
together afterwards. The principles in `docs/design/README.md` apply. This
document says what the design system of a game consists of.

## What it consists of

| Part | What it holds | Where it is described |
|------|---------------|-----------------------|
| Feel | How the game answers the player's hands | `docs/design/game-feel.md` |
| Look and sound | Colours, light, shapes, movement, camera, sounds, music, and the list of files from outside | `docs/design/look-and-sound.md` |
| Interface and controls | Ways to play, words on the screen, menus, access for everybody | `docs/design/interface-and-controls.md` |
| Kinds of game | What usually matters in each, and how to go beyond them | `docs/design/genres.md` |
| Playing with people | How to let others try the game and learn from it | `docs/design/playtesting.md` |
| Identity | The direction chosen by the game owner | `docs/design/identity.md`, written in Phase 3 |
| Voice | How the game speaks | `docs/design/writing-style.md`, written in Phase 3 |
| Origins | Every file not made here, with its licence | `docs/design/assets.md` |

## The order

1. **Feel** is found first, in Phase 2, with plain shapes. Everything after it
   must keep it.
2. **Direction**: two or three playable versions of the same moment, and one
   choice.
3. **Foundations**: the few decisions everything else uses.
4. **Pieces**, in the showroom.
5. **Around the play**: start, pause, settings, winning, losing.
6. **One finished minute**, which becomes the measure of quality.

## The showroom

The showroom is the live catalog of a game: a page of the project that is not
part of the finished game. Each character, object, effect, sound, screen and
piece of lettering can be seen, moved and heard there on its own, in every
state it has: still, moving, hit, broken, far away, in the dark. It shows the
real piece used by the game, never a copy.

It answers three questions quickly: does this piece belong to the same world
as the others? Is it readable at the size it has in the game? Has a change
broken something?

## Two gates

Every piece passes `docs/design/definition-of-ready.md` before it is made and
`docs/design/definition-of-done.md` before it is used.
