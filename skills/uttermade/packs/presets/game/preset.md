# Preset: game

## Summary

A complete video game, in 2D or 3D, of any genre, made with DriftEngine and
played in a browser, with the option of a desktop or Android program made
from the same game. The Product Owner is the **game owner**: they have the
idea and the taste, and need no knowledge of games or of programming. The
agent does every other job in the team: game designer, programmer, artist,
animator, sound maker, writer and tester.

This preset has its own playbooks for Phases 1 to 5 (in `phases/`), because a
game is not made like a work tool: whether it is fun cannot be decided on
paper, so something playable comes before almost everything else.

## Fits when

- The result is something to **play**: arcade, platform, puzzle, racing,
  fighting, adventure, role-playing, strategy, simulation, cards, words,
  music, stories with choices, a toy with no goal at all, or a mix that has
  no name.
- It is 2D or 3D, seen from any point of view, for one player or several, in
  the same room or online.
- People play it on a computer, on a phone, with a keyboard, a mouse, a
  finger or a gamepad.

## Does not fit when

- **The product is a tool with a 3D or 2D scene in it** (a configurator, a
  map, a visualiser): use the preset of the tool. The `web-app` preset has a
  guide for adding DriftEngine scenes to it.
- **It must run on a games console**: this needs the console maker's own
  programme, licences and tools. The game can be made and proven here first.
- **Thousands of people play in one shared world that never stops**: the
  world itself is a large online service. A game with rooms of a few players
  fits.
- **It must be built with another engine**, for example to extend an
  existing game.

A game that looks too big is not a reason to refuse. Phase 1 finds the
smallest version that is already fun, and the rest grows from there.

## Decisions

| Layer | Choice | Why |
|-------|--------|-----|
| Engine | DriftEngine, always the newest release | One engine for 2D and 3D, made of plain packages an agent can read, test without a screen and photograph. Open source under Apache-2.0. |
| Freedom | The agent chooses how each part is made, from a value in a file to a program written directly on the engine | The idea decides the tool. Nothing is cut because an editor or a file format lacks it. |
| Language | TypeScript, strictest settings; DriftScript where numbers and decisions are tuned while the game runs | The type checker catches mistakes before anyone sees them. |
| Runtime | Node.js, Active LTS line, only to develop | The finished game is static files. |
| Package manager | npm, with the lockfile committed | Comes with Node.js: nothing else to install. |
| Development and build | Vite | What the engine's own projects use. |
| Drawing | WebGPU, with WebGL 2 as the fallback | The engine chooses; every change is checked on both. |
| Simulation | Fixed steps, seeded randomness, separate from drawing | The same moves always give the same result, so a test can play the game. |
| 3D models | Made by the agent with scripts in Blender, or in the 3D program the person already has; shapes made in code when there is none and they prefer not to install one | Characters and creatures look better, and can still be changed by talking. See `guides/3d-models.md`. |
| Interface | The engine's own, in the picture of the game; no page elements over it | It belongs to the world of the game, works with keys, mouse, finger and gamepad, and is the same in a browser and in a program. See `guides/interface.md`. |
| Art and sound | Made with the engine and by the agent | They cost nothing and belong to the project. Anything taken from elsewhere needs a licence; anything paid needs a yes. |
| Tests | Vitest, with **playthroughs**: small programs that play the game without a screen | They prove that the game can be won, and that it cannot be won by doing nothing. |
| Picture check | The engine's `look` | Opens the real game on the real graphics card, on both backends, and fails when it is blank or reports an error. |
| Static checks | Oxlint with type-aware rules, Prettier, Knip | They support the TypeScript version the engine uses. |
| Git hooks | Lefthook | One cross-platform program, one configuration file. |
| Saves | On the player's own device | No account, no server, no personal data. |
| Accounts, scores online, several players online | None, until discovery asks for it | Each brings costs, personal data and care: a decision for the game owner, and delicate work. |

## Alternatives considered

- **Unity, Unreal Engine and Godot** are complete and proven, and much of
  their work is done by hand in a visual editor. An agent cannot see or
  operate that editor well, so the person would have to learn it. Their
  projects are also harder to test without a screen.
- **Three.js and Babylon.js** draw very well, and leave physics, sound,
  input, saves and the game loop to be assembled from separate parts.
- **Phaser** is excellent for 2D and does not cover 3D.
- **Making everything in DriftEngine's visual editor** is pleasant for small
  changes by hand. It can only express what it was made to express, so it is
  offered as an extra for the person and is never what the agent depends on.

## Cross-platform

- The game is developed on macOS, Windows and Linux, and played in current
  browsers on all of them, on Android and on iPhone.
- Package scripts never use shell-only syntax (no `rm -rf`, no
  `NAME=value command`): anything beyond a single command is a small Node.js
  script in `scripts/`.
- Paths are built with `node:path` or `URL`, never by joining strings.
- Upper and lower case in file names matter: assets are lowercase
  kebab-case.
- The picture check needs a real graphics card and Chrome, Chromium or Edge.
  Hosted continuous integration rarely has a graphics card, so it runs
  `npm run check:static`, and the picture check runs on the computer in use.

## Version policy

- **No version of the engine is fixed here.** At scaffold time the engine and
  every other dependency are installed at their latest stable release, and the
  lockfile records the exact versions. A version named in this preset says
  what it was last tried with: it is never a reason to install an older one,
  or to stay on it.
- **Engine facts come from the installed version.** The manual, the API and
  the examples of that release are available locally through the engine's
  tools (see `engineering.md`). Never rely on memory, on an older project, or
  on another version's documentation.
- The engine moves fast, and its newer releases are welcome during the whole
  life of a game. Its packages are upgraded together, on their own branch,
  with every playthrough and the picture check, as described in "Moving to a
  newer engine" in `engineering.md`. A major upgrade is delicate work.
- Installing with `--force` or `--legacy-peer-deps` is never allowed.

Notes as of December 2026, to be checked again at scaffold time:

- The guide about the interface was tried with DriftEngine 4.29.2, in a game
  made of files and in a program.
- The guide about 3D models was tried with DriftEngine 4.29.1 and Blender 5.2
  on Linux. Blender's scripts change between major versions: when a call is
  refused, read the documentation of the version that is installed.
- The preset was last tried with DriftEngine 4.29.0. Its packages do not all
  share one version number, and it needs Node.js 22.12 or later.
- Since 4.29 the engine brings a second skill, `make-a-game`. It has its own
  process, made for a single request: `rules.md` says which one wins.
- Its starter uses TypeScript 7, which typescript-eslint does not support
  yet. This is why the preset uses Oxlint.
- The engine describes its iOS packaging as not yet tried on a Mac.

## Extra delicate work

- Anything online shared between players: rooms, scores, accounts, chat.
- Signing keys and store accounts. Losing the Android signing key means that
  nobody can update the game they already have.
- Payments, advertising or analytics inside the game.
- Code or assets under a licence that restricts how the game is shared.
