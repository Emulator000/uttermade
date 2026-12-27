# Interface and controls

## Ways to play

- Support every way the concept promises: keys, mouse, touch, gamepad. Design
  touch as its own way to play, never as buttons drawn over a keyboard game.
- The game notices what is being used, and shows the matching hints.
- Use few controls. Two actions used in ten ways are better than ten actions.
- Keys can be changed, and the choice is remembered. Think of keyboards with
  other layouts: name keys by their position.
- Nothing requires pressing very fast, holding for long or two hands without
  an alternative.
- The game pauses by itself when the player leaves the window or puts the
  phone down.

## Learning

- The first minute teaches by doing. Show one thing, when it is needed, in at
  most one short line.
- Nobody reads a page of instructions, and nobody should have to.
- Somebody who already understands can skip everything.

## On the screen

- Show only what the player needs to decide now. Prefer to show it in the
  world itself: a cracked shield says more than a bar.
- Words are readable at arm's length on a phone, and on a television from a
  sofa.
- Keep the edges free from notches and rounded corners, and nothing important
  under the thumbs.
- Numbers, names and sentences may be longer in another language: leave room.

## Around the play

| Screen | What it must do |
|--------|-----------------|
| Start | Say the name, set the mood, start with one press. The first touch also allows sound. |
| Pause | Continue, start again, settings, leave. Always reachable. |
| Settings | Sound, music, controls, movement of the camera, size of the words, language. |
| Winning | Give the moment its time, then offer what comes next. |
| Losing | Say why without scolding, and start again quickly. |
| Loading | Say that something is happening. Start with what is ready. |
| Problem | If the game cannot start, say it in plain words, with what to try. |
| Credits | People, licences, the engine. |

These screens belong to the world of the game. The engine draws them, as
`docs/engineering/interface.md` describes. They are not a web form over it, and
no page element lies over the game.

## For everybody

Decide these for every game, and write in the concept what is not done and
why:

- **Seeing**: contrast on words of at least 4.5 to 1, sizes that can grow,
  nothing told by colour alone.
- **Hearing**: words for everything spoken, a visible sign for every sound
  that matters.
- **Moving**: controls that can be changed, one-handed play where the game
  allows it, more time or less difficulty as a choice and never as a shame.
- **Understanding**: short words, one goal at a time, a way to see the goal
  again.
- **Comfort**: shaking, flashing, blur and fast camera movement can be turned
  off, and are reduced when the device asks for less movement.
- **Menus** work with the keyboard and with a gamepad, with a clear mark on
  what is selected. What is selected is also said to screen readers.

## Words

- The game speaks the players' language, in the voice of its world.
- Short lines. Cut every sentence that the picture already says.
- Never blame the player, and never fake enthusiasm.
