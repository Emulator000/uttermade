# Phase 5: Letting people play

## Goal

Put the game into the hands of its players, on the devices they have, in a way
that can be repeated for every new version, and without losing anybody's
progress.

## Inputs

- Everything marked "First release" in the feature map, done.
- `uttermade/presets/game/operations.md`, with the ways a game can reach people.
- The decision records about what is online, what it costs and who plays.

## Steps

1. **Play it whole**, from the first screen to the last, together. List what
   would embarrass you, and fix that first.
2. **Watch strangers play**: three to five people who resemble the players,
   with `docs/design/playtesting.md`. Fix what stopped more than one of them.
3. **Decide where it goes**, from `operations.md`, with a recommendation. A
   link to a web page is almost always the right first step. Publishing is
   public, so it needs a clear yes, and so does anything that costs money.
   Store accounts and signing keys are delicate work: yours to do, with the
   game owner guided through the steps that need them in person.
4. **Prepare the page around the game**: name, icon, one honest picture taken
   from the game, one sentence, how to play, credits. The credits carry every
   licence notice, including the engine's, and everything in
   `docs/design/assets.md`.
5. **Try it on real devices**: at least one phone if phones are promised, one
   ordinary computer that is not yours, and each browser named in the concept.
   Measure what a player waits for before the game starts.
6. **Protect the players' progress.** Write how saves change between versions,
   and prove that a save made with this version opens in the next.
7. **Check what the game knows about people.** The simplest answer is
   "nothing", and then say so. If children play, or anything about players is
   collected or shown to others, recommend professional advice: it is legal
   responsibility, on the boundary. When the game has accounts, scores online
   or several players online, let a fresh context try to break that part, as
   `.claude/agents/independent-reviewer.md` describes. Then tell the game
   owner whether somebody from outside should check its security, following
   "The one check from outside" in `docs/process/agent-modes.md`.
8. **Publish**, following the procedure you write in
   `docs/engineering/operations.md`, and practise going back to the previous
   version once.
9. **Mark the version** with a tag, and write what is new in the players'
   words.
10. **Listen.** For the first days collect what players say, fix what blocks
    them, and bring the rest to the feature map. Then Phase 4 goes on.

## Outputs

- The game, in players' hands.
- `docs/engineering/operations.md`: where it lives, how to publish a new
  version, how to go back, where the keys and their copies are.
- Decision records: where it is published, what it costs, what it collects.

## Exit criteria

- Somebody who is not the game owner has played it on their own device.
- A new version has been published once with the written procedure, and going
  back has been tried once.
- A save survives an update.
- The credits are complete, and nothing borrowed is without a licence.
- When there are signing keys, a copy exists outside this computer.

## What the Product Owner does

Decides who can play and where, says yes before anything becomes public,
invites the first players, and enjoys the moment.

## Common mistakes

- Waiting for perfection. A small finished game that people play is worth more
  than a large one nobody sees.
- Discovering on release day that phones are too slow, or that sound does not
  start until the first touch.
- Promising a date, a shop or a console before trying it.
- Losing the Android signing key.
- Reading the first criticism as a verdict. It is the start of the next
  version.
