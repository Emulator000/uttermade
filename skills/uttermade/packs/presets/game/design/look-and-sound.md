# Look and sound

## Foundations

Decide these once, keep them in one place in the code, and use them
everywhere. Each one has a reason that comes from the direction in
`docs/design/identity.md`.

| Foundation | What to decide |
|------------|----------------|
| Shapes | The family everything belongs to: round, sharp, tall, tired, hand-cut, carved. |
| Colour | A few colours with a job: what the player can use, what hurts, what is background, what is a reward. |
| Light | Where it comes from, how dark the dark is, how the time of day changes. |
| Size | How big the player is compared with doors, enemies and the screen. |
| Detail | How much there is on a thing close to the player, and how little on the background. |
| Camera | Where we look from, how it follows, what it never does. |
| Movement | How living things move, how objects do, how the interface does. |
| Lettering | One or two typefaces with a licence, and readable sizes. |
| Sounds | The material of this world: wood, glass, breath, wires. What the player's own actions sound like. |
| Music | When it plays, when there is silence, how it changes with what happens. |

## Reading the picture

- In half a second a player must find themselves, what is dangerous and where
  to go. Test it: look at a small, blurred, grey copy of the picture.
- Meaning never depends on colour alone. Add a shape, a movement or a sound.
- The background is quieter than what matters: less contrast, less detail,
  less movement.

## Making things

- Make everything here: it is original, and can be changed by talking. The
  engine and your own code make places, simple shapes, materials, particles,
  shaders, synthesised sounds and music.
- In a 3D game, characters, creatures and the objects people look at are
  modelled with scripts in a 3D program when there is one, or the game owner
  agrees to install one, as `docs/engineering/3d-models.md` describes.
- Limits help. Few shapes and few colours used with care look intended.
  Imitated realism that falls short looks unfinished.
- Make one of each kind first and put it in the game, before making many.
- A picture made by a generator is a file from outside, with terms of its own.
  Check them, list it, and pay for nothing without a yes.

## Sound

- Every action of the player has a sound, and sounds that repeat vary a
  little.
- Important sounds are never covered by the music.
- The game can be understood and finished without any sound.
- Browsers start sound only after the first touch, click or key.
- Loudness, music and effects can be changed separately, and the choice is
  remembered.

## Files from outside

`docs/design/assets.md` lists every picture, model, sound, piece of music and
typeface that was not made in this project, **before** it is committed:

| File | What it is | Author | Where it comes from | Licence | What the licence asks for | Changed by us |
|------|------------|--------|---------------------|---------|---------------------------|---------------|

- Use only licences that allow changing the work and sharing the game, also
  for money if that may ever happen. "Free to download" is not a licence.
- Avoid licences that forbid commercial use, unless the game owner has decided
  that the game will never earn anything.
- Characters, names, logos, music and levels of existing games, films or
  brands are never used, whatever the source says.
- What the licences ask for goes into the credits.
