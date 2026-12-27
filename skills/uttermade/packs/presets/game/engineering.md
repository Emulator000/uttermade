# Stack: game

The conventions of this game's stack, adopted from the Uttermade `game` preset
in Phase 2. The reasons behind each choice are in the decision record that
adopted the preset. The general engineering rules in
`docs/engineering/README.md` apply on top of everything here.

## Where engine facts come from

DriftEngine moves fast, and what you remember of it may be wrong. Before using
any part of it:

- search the manual of the **installed** version with the engine's tools:
  `search_docs`, `read_docs`, `lookup_api`, `release_notes`. They come from
  `@driftengine/mcp`, a small server that agent tools start by themselves from
  the project's configuration. A name that `lookup_api` does not know does not
  exist;
- without those tools, read the same manual in
  `node_modules/@driftengine/mcp/content/manual/`, the working examples in
  `content/examples/` next to it, and the type declarations of each package;
- the engine's skills, in `.claude/skills/` and `.agents/skills/`, are its own
  guides for agents: `driftengine` is the short guide to the engine, and
  `make-a-game` knows the order that works and what separates a game from a
  demo. They teach; the process of this project stays in `AGENTS.md` and the
  playbooks.

Import only from the entry points of a package, never from the files inside
it.

## Moving to a newer engine

This project is not tied to a version of the engine. The lockfile records the
one in use, so that everybody has the same; it is not a reason to stay there.
Look for a newer one (`npm outdated`) before starting a large piece of work,
before a release, and whenever the engine lacks something or gets in the way.

1. On a branch of its own, run `npm run check` and keep a copy of the two
   pictures in `.driftengine/look/`, to compare later.
2. Install the latest release of **every** `@driftengine/` package in
   `package.json` with one `npm install` command. They do not all share one
   version number, and that is normal.
3. Run `npm create @driftengine@latest . -- --skill --mcp` again: the engine's
   skills and tools then describe the version installed. Agent tools load them
   at their next start.
4. Read what is new since the version you left: `release_notes` with `since` set
   to that version or, without the tools,
   `node_modules/@driftengine/core/CHANGELOG.json`, where `short` is each entry
   in one sentence. Correct what changed its name or its behaviour.
5. Run `npm run check`, and open the new pictures next to the old ones. A
   difference that nobody wanted is a problem to solve, even when every check
   passes.
6. When something new would make this game better, propose it to the game owner
   in terms of what the player would notice. Do not rebuild what works only
   because there is a newer way.

If the new release breaks something that you cannot put right, go back to the
branch you left and run `npm ci`: `package.json`, the lockfile and the skills
belong together. Write down what broke and in which version, and try again with
the next one. A major version is delicate work.

## The ladder: how each part of the game is made

Every part of the game can be made at any of these levels, and one game can
use several. Take the highest level that gives **exactly** what the idea
needs, and go down without hesitation when it does not. Going down is not a
failure, and needs nobody's permission.

| Level | What it is | Good for |
|------:|------------|----------|
| 1 | A value in the game's files: a scene, an object, a ready-made component | What the engine already does the way the idea wants it |
| 2 | Rules in the files: when this happens, do that | Winning, doors, counters, simple events |
| 3 | DriftScript (`.drs`) | Decisions and numbers that are tuned while the game runs |
| 4 | Your own components and scene code in TypeScript | Behaviour the engine has no component for |
| 5 | Your own drawing, shaders, screens and sounds | A look, an interface or an effect nobody else has |
| 6 | A program written directly on the engine's packages | Everything: a new kind of simulation, a drawing style, a genre with its own rules |

- **Starting in files** (levels 1 to 5) suits games made of places with
  characters and things in them. They are quick to change, can be tried
  without a screen, and can be opened in the engine's editor by a person who
  enjoys that.
- **Starting as a program** (level 6) suits games drawn with flat pictures
  (tiles, cards, sprites), games whose rules are their own small world
  (puzzles, strategy, simulations, music), and anything the files describe
  badly.
- When both would give the same game, start in files. When in doubt about the
  idea's needs, start as a program: nothing is out of reach from there.
- **Moving a game from files to a program** keeps its assets, its scripts and
  its own code. Record it in the decision record and carry on.
- Any npm library may be added when it does something the engine does not, and
  its licence allows it.

An editor is never a reason to stay on a level. The game must always run,
be tested and be built without one.

## Commands

| Command | What it does |
|---------|--------------|
| `npm run dev` | Starts the game with live reload at `http://localhost:5173`. |
| `npm run build` | Builds the finished game into `dist/`: static files, playable from any web address. |
| `npm run preview` | Serves the finished build at `http://localhost:4173`. |
| `npm run typecheck` | Runs the TypeScript checker. |
| `npm run lint` | Runs Oxlint with type-aware rules. |
| `npm run format` | Formats the code with Prettier. |
| `npm test` | Runs the tests and the playthroughs, without a screen. |
| `npm run look` | The picture check: opens the game on the real graphics card, with WebGPU and with WebGL 2, and saves a picture of each in `.driftengine/look/`. |
| `npm run check:static` | Formatting check, lint, type check, Knip, tests and build. |
| `npm run check` | **The quality gate**: `check:static`, then `look`. |

`npm run look` ends with code 1 when something is wrong in the game, and with
code 2 when it could not look: no browser found, or no real graphics card.
Code 2 is never a pass. Set `CHROME_PATH` to the full path of a Chrome,
Chromium or Edge program when it is not in a usual place, for example when it
was installed as a Flatpak.

A passing picture check means that something was drawn and nothing complained.
**Open the pictures and look at them**: only then do you know what was drawn.

## Folder layout

```
game/                     a game made of files (levels 1 to 5)
  game.json               its name, inputs, variables and first scene
  scenes/  prefabs/  timelines/  moves/  screens/  materials/  animations/
  scripts/                DriftScript
  code/main.ts            its own components, scene code, drawing and screens
  shaders/  assets/       pictures, models, sounds, lettering
src/
  main.ts                 the page: starts the game, and nothing else
  project.ts              reads game/ (only for a game made of files)
  sim/                    the rules of the game: pure, no page, no drawing
  view/                   draws what the rules say, and never decides anything
  sound/                  plays what happened
  app/                    start, pause, settings, saves, input, screens
models/                   what makes the 3D models: scripts, and files from people
showroom/                 every piece of the game on its own, from Phase 3
tests/
  playthroughs/           programs that play the game
scripts/                  look.mjs and other project scripts
public/                   files served as they are: icon, page picture, 3D models
.driftengine/             pictures and reports of the checks; ignored by git
dist/                     the finished build; ignored by git
.worktrees/               git worktrees for parallel work; ignored by every tool
```

The game lives in its own `game/` folder because the project root already has
a `scripts/` folder. A game made only of files has no `src/sim/` or
`src/view/`; a pure program has no `game/`.

## Layers and what they may import

- **The rules** (`src/sim/`) are plain functions over plain data. They never
  touch the page, the clock, storage, the network, drawing or sound, and never
  call `Math.random()` or `Date.now()`. This is what lets a test play the
  game.
- **Drawing** (`src/view/`) and **sound** (`src/sound/`) read the state and
  the events of the rules. They never change them.
- **The application** (`src/app/`) turns keys, touches and gamepads into the
  intentions the rules understand ("move left", "jump"), and owns saves and
  settings.
- In a game made of files, the same border runs through `game/code/main.ts`:
  what happens goes in the fixed step, what is seen goes in the drawing.

Oxlint enforces the border around `src/sim/`, so a broken layer fails the
quality gate.

## The game loop

- The state changes only in fixed steps of 1/60 of a second. Drawing happens
  as often as the screen allows, between two states.
- Randomness comes from one seeded generator (`savableMulberry32` in the
  engine), whose position, `save()`, is part of the state. Time is counted in
  steps.
- Nothing is created or thrown away in every frame: lists, vectors and pools
  are made once and reused. Otherwise the game stutters.
- Numbers that shape the feeling (speed, gravity, waiting times, distances)
  have a name, a unit and one place. They are never buried in the code.

## TypeScript

- `strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`,
  `noImplicitOverride`, `noFallthroughCasesInSwitch`,
  `noPropertyAccessFromIndexSignature`, `verbatimModuleSyntax` and
  `isolatedModules` are on.
- No `any`, no non-null assertions (`!`), no `@ts-ignore`. A
  `@ts-expect-error` needs a comment that explains it.

## Tests and playthroughs

- **Rules** that are right or wrong (score, damage, collisions, winning,
  saving) have unit tests, written first.
- **Playthroughs** play the real game without a screen, through the same
  intentions a person would send. Every game has at least:
  1. one that finishes it, playing well but not perfectly;
  2. one that does nothing, and does not win;
  3. one that repeats the same moves twice and gets the same result.
  A game with no ending proves instead that its main thing can be done, that
  nothing gets stuck, and that an hour of play stays healthy.
- For a game made of files, playthroughs use `tryOut` from `@driftengine/game`
  with the project's own scripts and code loaded, as in the example that the
  scaffold leaves in `tests/playthroughs/`.
- Each level, enemy or puzzle that could become impossible has its own
  playthrough.
- Playthroughs prove that the game works. They say nothing about fun.

## Seeing and measuring

- After every visible change, run `npm run look` and open both pictures. They
  show the start of the game and nothing after it. To see further, the
  engine's `play` tool presses keys and takes pictures along the way, and
  `@driftengine/core/scripts/play.mjs` does the same from a script, with keys
  and with fingers on the screen of a phone.
- The engine's `measure` tool tells how long a frame takes and where the time
  goes. Measure before making anything faster.
- Target 60 frames a second on the devices named in the concept. On phones,
  first lower the drawing resolution, the number of lights and how many things
  are on the screen. The engine can adapt these by itself while the game runs
  (`DensityGovernor`).
- A phone's speed is known only by trying a phone. Over a plain local address
  a phone cannot use WebGPU, so it shows the WebGL 2 version.

## Saves and settings

- Saves and settings stay on the player's device, through the engine's store.
  Each key starts with the name of the game.
- Every save carries a version number. A new version of the game reads the
  saves of the previous ones, and a test proves it.
- A damaged or missing save never stops the game from starting.
- Reading from outside (saves, files, the network) always checks what it
  reads.

## Pictures, models, sounds

- What can be made here is preferred, by the engine, by code or by a script in
  a 3D program: it belongs to the project and can be changed by talking.
- 3D models follow `docs/engineering/3d-models.md`. What makes a model, a
  script or somebody's own file, is in `models/`, and is committed with the
  file it makes.
- Every file that comes from outside is listed in `docs/design/assets.md`
  before it is committed: where it comes from, who made it, its licence and
  what the licence asks for.
- Keep the first download small. Players leave while waiting: load the start
  first, and the rest while they play.
- Browsers start sound only after the first touch, click or key. The first
  screen asks for one.

## Security and privacy

- The game asks for nothing about the player and contacts nobody, unless a
  decision record says otherwise.
- Nothing secret is in the game: everything in it can be read by whoever plays
  it. A score kept online cannot be trusted without a server that checks it.
- Text written by players is never shown to others without a decision about
  how to moderate it.

## Git hooks and continuous integration

- Lefthook manages the hooks; `npm install` installs them through the
  `prepare` script.
  - **pre-commit**: Prettier and Oxlint on the staged code files, and
    `sh scripts/check-docs.sh` when Markdown files are staged.
  - **commit-msg**: `sh scripts/check-commit-message.sh`.
  - **pre-push**: `npm run check` when the pushed commits change the game;
    only `sh scripts/check-docs.sh` when they change documents alone. In a
    repository that was not cloned, the first push of a new branch runs
    everything; `git remote set-head origin main`, once, avoids it.
- Prettier, Oxlint, Vitest and Knip ignore `uttermade/`, `.worktrees/`,
  `.claude/`, `.agents/` and every Markdown file.
- Continuous integration runs `sh scripts/check-docs.sh` and
  `npm run check:static` on Linux, macOS and Windows, on every pull request
  and on every push to `main`. It does not run the picture check, because
  hosted machines rarely have a graphics card. The pull request says that
  `npm run check` passed locally and shows the pictures.

## Resolving conflicts in generated files

- `package-lock.json`: take the version from `main`, then run `npm install` to
  apply the branch's own changes on top.
- Scenes and other JSON files of the game: keep both sides' objects, then run
  the playthroughs. When both sides changed the same object, look at the game
  with each version before choosing.
