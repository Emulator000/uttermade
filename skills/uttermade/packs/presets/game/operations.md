# game: how it reaches players

Phase 5 chooses one or more of these ways with the game owner. The first is
where nearly every game should start, because the others are made from the same
build. The option chosen, and its exact steps, are written into
`docs/engineering/operations.md`.

Everything that becomes public, and everything that costs money, needs the
game owner's yes. The agent does the rest, and guides them one step at a time
through accounts and payments.

## Option A: a link

The finished build is a folder of static files. Any host for static files can
serve it, and many have a free plan. Players open a link: nothing to install,
on a computer or a phone.

- Build with `npm run build`, and publish the content of `dist/`.
- The address must be `https`: without it browsers do not offer WebGPU, and
  some features do not start.
- The host should compress files and let browsers keep the ones whose names
  carry a fingerprint, so that only what changed is downloaded again.
- To show it only to friends first, use a host that can protect the page, or
  an address that is not announced. Say clearly that an address nobody knows
  is not a lock.
- Check prices, limits and terms on the day: they change.

**Recommended for** the first release of nearly every game.

## Option B: a page on a games site

Sites for independent games accept the same `dist/` folder as an archive, and
bring a page, comments and players. Each has its own rules about size, content
and age ratings. The account belongs to the game owner.

**Recommended for** a game that looks for players it does not know yet.

## Option C: the engine's own site

DriftEngine Studio can publish a game made of files to its public site. It
needs an account and a key, has a size limit, and a person reviews the game
before it appears. Read the current conditions in the manual of the installed
version.

**Recommended for** games made of files, as an extra place to be found.

## Option D: a program for the computer

`@driftengine/package` turns the finished build into a program for Windows,
macOS and Linux, described by a `drift.package.json` file.

1. `npx drift-package init` writes the description, `doctor` says what is
   missing, `build --target=<name>` makes the program, `verify` checks it.
2. Windows programs are built on Windows. macOS programs are built on a Mac or
   on Linux. Linux programs are built on Linux.
3. A program without a signature works, with a warning the first time it is
   opened. Signatures cost money and need an identity check: only when the game owner
   wants one.
4. Saves of the web version do not move to the program by themselves.

**Recommended for** games played for a long time, without a connection, or
meant for a shop.

## Option E: Android and iPhone

- **Android**: the same tool builds an app. **Keep the signing key and its
  password in two safe places outside this computer.** An app signed with
  another key cannot update the first one, so players would have to remove the
  game and lose their progress. Publishing in the shop needs a
  publisher's account, which is paid.
- **iPhone and iPad**: the web version works in the browser and can be added
  to the home screen. An app needs a Mac and a paid account. Check in the
  manual whether the engine's iOS packaging has been proven by now, and try it
  before promising it.

**Recommended for** a game that already has players on their phones.

## Playing together online

Two or more devices need a place to meet. The engine offers rooms through a
relay, either the one its makers run or one on a server of your own. Before
choosing, settle who pays for it, what it does when it is not available, what
players can say to each other, and what is known about them. It is always
delicate work. Offer first a game for several people on one screen: it needs none
of this.

## A new version

1. `npm run check` passes, the playthroughs finish the game, and saves of the
   previous version open.
2. Raise the version, write what is new in the players' words, and tag it.
3. Publish. Keep the previous build, ready to be put back.
4. Open the public address on a computer and on a phone, and play the first
   minute.
5. If something is wrong, put the previous build back first, then look for the
   reason. A save made with the newer version must not break the older one: if
   it could, say so before publishing.

## What to keep safe

| What | Why | Where |
|------|-----|-------|
| The repository | It is the game | The code host |
| Signing keys and their passwords | Without them nobody can update the game | Two places outside this computer, never in the repository |
| Account access and recovery codes | They own the page and the shop entries | The game owner's password manager |
| The builds given to players | To go back, or to repeat a problem | The releases of the code host |

## The page around the game

- Name, icon, one honest picture taken from the game, one sentence that says
  what you do in it, how to play, and which devices it works on.
- What the game knows about the player. When it is nothing, write it.
- Credits: the people, every entry of `docs/design/assets.md` that asks for
  one, and the engine's licence notice (the `NOTICE` file of
  `@driftengine/core`).
- What the player waits for: the engine's badge appears at the start unless it
  is switched off with `splash: false`. Its licence allows both.
