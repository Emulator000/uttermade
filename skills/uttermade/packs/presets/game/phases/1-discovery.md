# Phase 1: Discovery of a game

## Goal

Find the game the person has in mind, including what they cannot yet put into
words, and agree on the smallest version that is already a complete and
enjoyable game. It takes one or two short conversations. The details are
found by playing, in the phases that follow.

## Inputs

- The settings and the summary from the bootstrap.
- Whatever the person brings: a drawing, a photo, a story, a song, a game
  they love, a joke among friends.

## How to conduct it

- **Assume no knowledge.** Do not ask about genre, mechanics, level design,
  engine, resolution or art style. Ask about moments and feelings, then
  translate the answers yourself.
- **Ask for moments.** "Tell me about a moment in the game: what do you see,
  what do you do, what happens?" says more than any list of features.
- **People who never play have the same right to a good question.** Ask about
  a board game, a sport, a childhood game, a film, a place, something they
  enjoy doing with their hands.
- **Follow the energy.** When an answer becomes longer and livelier, stay
  there: that is the heart of the game.
- **One question at a time.** Offer a picture in words when they are stuck:
  two or three short scenes to react to, never a list of categories.
- **Accept every kind of idea.** When it sounds too big, do not refuse and do
  not frighten. Find the part of it that would already be fun on its own.
- **Propose.** You are also the designer. When they say "I don't know, you
  decide", decide, say it in one sentence, and go on.

## Ground to cover

This is a map, not a script. Many answers arrive without asking.

1. **The spark.** Where the idea comes from, and the moment they imagine
   first when they think about it.
2. **What the player does.** The thing they do again and again, and why it
   feels good. Everything else hangs from this.
3. **How it should feel.** Tense, cosy, funny, sad, powerful, clever,
   relaxing. Also what it must never feel like.
4. **What they loved elsewhere**, in games or not, and what annoyed them or
   made them stop.
5. **Who will play it.** Themselves, their children, friends, colleagues,
   anybody. Their age matters, and so does whether they usually play.
6. **Where and for how long.** On the sofa with a phone, at a computer, in a
   class, at a party. Two minutes or two hours. Alone or together.
7. **The world.** Who the player is, where they are, what it looks like. A
   few strong images are enough, because Phase 3 goes deep.
8. **Winning, losing and coming back.** Whether there is an end, what happens
   when it goes badly, what makes somebody play again. A game may have no
   winning at all.
9. **What they have already.** Drawings, recordings, a story, a name.
10. **What happens when it is finished.** A link for friends, a present, a
    portfolio, a shop. Money, other people's data and playing online are
    boundary decisions: note them and settle them before Phase 2 ends.

## Steps

1. Open with one question about the spark: "What is the moment you imagine
   first, when you think about this game?"
2. Follow the conversation over the ground above. Stop when you could
   describe one minute of play to a stranger. It is rarely more than ten
   questions.
3. **Tell them one minute of the game**, in the second person, as if they
   were playing it: "You are standing on a roof, it is raining, and the
   lights below go out one at a time." Ask what is wrong and what is missing.
   Repeat until they say "yes, that one".
4. **Say plainly how it will reach their players.** Compare the devices they
   named with what is already settled. A game that stays on one computer
   cannot be played on a tablet or by a friend far away: say what would be
   needed (a link that anybody can open, an app), and that the choice can wait
   until there is something to send.
5. **Agree the first game.** Propose the smallest complete game that keeps
   the heart of the idea: usually one place, one thing to do, one way to win
   or finish, and a few minutes long. List what waits for later, so nothing
   feels lost.
6. **Write the outputs**, and commit them as drafts as you go.
7. **Settle the real-world questions**: names or images that belong to
   somebody else, players who are children, anything online. Record each in a
   decision record, and add any rule that follows to `AGENTS.md`.
8. Play the whole concept back in a short text in their language, with the
   first game in it, and ask for one approval of everything.
9. Now that there is something worth protecting, ask what was left open at
   bootstrap: the safe copy of the work. The table in step 1 of
   `docs/phases/0-bootstrap.md` says how.

## Outputs

- `docs/product/vision.md`, from the preset's `templates/vision.md`: the game
  concept, written so that anybody can picture it.
- `docs/product/domain.md`, from the core template: the words of this game
  (the people, places, objects and actions in it), in the person's language,
  with the English names the code will use, and the rules of its world.
- `docs/product/feature-map.md`, from the preset's `templates/feature-map.md`:
  what the first game contains, what comes later, and in which order.
- Decision records for the boundary decisions taken.

## Exit criteria

- The game owner recognised the minute of play as their game.
- The first game is agreed, is complete in itself, and fits in one sentence.
- You can name the one question the first playable must answer, for example
  "is it exciting to land on a moving roof?".
- Nothing in the concept belongs to somebody else.
- `sh scripts/check-docs.sh` ends with `All good.`

## What the Product Owner does

Tells their idea in their own words, reacts to the scenes you describe,
changes their mind freely, and agrees on what the first small game contains.

## Common mistakes

- Asking for a genre, a camera or a list of features.
- A long interview. A playable answers most questions better than talk.
- Turning the idea into the nearest game you know.
- Saying that something cannot be done, or quietly leaving it out.
- A first game that is a slice of a big one, with no beginning and no end.
- Writing a design document nobody will read. Three short documents are
  enough.
