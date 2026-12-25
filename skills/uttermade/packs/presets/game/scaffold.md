# game: building the foundation

This is the procedure Phase 2 follows to build the foundation of a `game`
project: a tiny game that already runs, is played by a test, and is
photographed on both graphics backends, with every convention of
`docs/engineering/stack.md` in place. An agent follows it without asking the
game owner anything.

Read `docs/engineering/stack.md` first: the foundation must match it. When
this procedure and `stack.md` disagree, `stack.md` wins, because the project
may have adapted it in its decision record.

The code below was last tried with DriftEngine 4.29.0. That is a record, not a
limit: install the latest release, and when it behaves differently, its own
manual wins.

## Before starting

1. `sh scripts/doctor.sh` reports no failure. The preset hook is already in
   `scripts/doctor.d/game.sh`.
2. Work on a branch named `chore/foundation`.
3. Know which level of the ladder in `stack.md` the game starts at, from the
   decision record: **in files** or **as a program**.
4. Look up the current Node.js Active LTS line and the latest DriftEngine
   release (`npm view @driftengine/core version`). Compare with the notes in
   the preset's version policy, and write what you find in the pull request.
   When this computer has an older Node.js than the Active LTS, install that
   first: the doctor refuses it as soon as `.nvmrc` exists.

## Steps

### 1. Package settings

- `.nvmrc` holds the Active LTS major version. `package.json` has the
  project's name in kebab-case, `"private": true`, `"type": "module"` and
  `"engines": { "node": ">=<that major>" }`.
- Never generate the engine's starter project over this folder. To see it,
  create it in a temporary folder
  (`npm create @driftengine@latest <temporary folder> -- --template first-game`)
  and read it as an example.
- `.gitignore` adds `node_modules/`, `dist/` and `.driftengine/`, before
  anything is installed.

### 2. Dependencies

Install the latest stable versions, through npm, of:

- **the engine**: `@driftengine/core`, plus what the game needs:
  `@driftengine/game` for a game in files, `@driftengine/ui2d` for flat
  pictures, tiles and drawn interfaces, and others from the manual's list of
  packages when a piece of the game asks for them;
- **development**: `@driftengine/mcp`, `vite`, `vitest`, `typescript`,
  `@types/node`, `oxlint`, `oxlint-tsgolint`, `prettier`, `knip`, `lefthook`.

When a package of the engine asks for an exact version of another one, respect
it.

### 3. The engine's help for agents

Run `npm create @driftengine@latest . -- --skill --mcp`. It adds the engine's
skills to `.claude/skills/` and `.agents/skills/`, and its tools to `.mcp.json`,
`.cursor/` and `.codex/`. It changes none of the project's documents. Commit
these files. One of the skills, `make-a-game`, has a process of its own: this
procedure and the playbooks take its place.

Agent tools load them when they start. Until the next session, read the manual
in `node_modules/@driftengine/mcp/content/manual/`. The engine's `check_game`
and `try_game` tools appear only when `game.json` is at the root of a project:
here, the playthroughs do that job.

### 4. TypeScript and Vite

- `tsconfig.json` with every option listed in `stack.md`, plus
  `"target": "ES2023"`, `"module": "ESNext"`, `"moduleResolution": "bundler"`,
  `"lib": ["ES2023", "DOM", "DOM.Iterable"]`, `"noEmit": true`,
  `"skipLibCheck": true`, `"allowImportingTsExtensions": true` and
  `"types": ["node"]`. It includes `src`, `tests`, `game/code`, `showroom` and
  the configuration files.
- `src/vite-env.d.ts` holds `/// <reference types="vite/client" />`.
- `vite.config.ts` sets `base: './'`, so that the finished game works from any
  address, and `build.target: 'es2023'`. A game in files also needs
  `optimizeDeps: { exclude: ['@driftengine/game'] }`.
- `index.html` has the language of the players, the game's name as the title,
  an icon, and a canvas that fills the window:

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Name of the game</title>
    <link rel="icon" href="data:," />
    <style>
      html,
      body {
        margin: 0;
        height: 100%;
      }
      canvas {
        display: block;
        width: 100vw;
        height: 100vh;
        touch-action: none;
      }
    </style>
  </head>
  <body>
    <canvas></canvas>
    <script type="module" src="/src/main.ts"></script>
  </body>
</html>
```

Without an icon the browser reports a missing file, and the picture check
fails because of it. The real icon arrives in Phase 3.

### 5a. The tiny game, in files

Create the first files with the engine itself rather than by hand. In a small
script that you run once and do not keep, `createProject(name)` makes a new
game and `toFiles(project)` gives a map from path to content: write each one
under `game/`. Then add three things to collect and a rule that wins when none
is left.

`src/project.ts` reads the folder, for the page and for the tests alike:

```ts
import {
  fromFiles,
  shaped,
  useOwnKinds,
  validate,
  type GameCode,
  type ProjectData,
} from '@driftengine/game';

const texts: Record<string, string> = import.meta.glob('../game/**/*.{json,drs,glsl,wgsl,ts}', {
  query: '?raw',
  import: 'default',
  eager: true,
});
const urls: Record<string, string> = import.meta.glob('../game/assets/**/*', {
  query: '?url',
  import: 'default',
  eager: true,
});
const modules: Record<string, { default: GameCode }> = import.meta.glob('../game/code/main.ts', {
  eager: true,
});

const inside = (path: string): string => path.replace('../game/', '');
export const code: GameCode | null = Object.values(modules)[0]?.default ?? null;
export const assetUrl = new Map(Object.entries(urls).map(([path, url]) => [inside(path), url]));

export function loadProject(components: ReadonlySet<string> = new Set()): {
  project: ProjectData;
  problems: string[];
} {
  const files = new Map(Object.entries(texts).map(([path, text]) => [inside(path), text]));
  const paths = new Set([...files.keys(), ...assetUrl.keys()]);
  useOwnKinds(code?.components ?? []);
  const read = fromFiles(
    paths,
    (path) => files.get(path),
    (path) => files.get(path)?.length ?? 0,
  );
  const made = shaped(read.project);
  if ('why' in made) throw new Error(made.why);
  return {
    project: made.project,
    problems: [
      ...read.problems.map((one) => `${one.path}: ${one.message}`),
      ...validate(made.project, components).map(
        (one) => `${one.severity} ${one.path.join('/')}: ${one.message}`,
      ),
    ],
  };
}
```

`src/main.ts` starts the page:

```ts
import { GamePlayer } from '@driftengine/game/player';
import { assetUrl, code, loadProject } from './project.ts';

const canvas = document.querySelector('canvas');
if (canvas === null) throw new Error('The page has no canvas.');
const { project, problems } = loadProject();
for (const problem of problems) console.error(problem);
const player = await GamePlayer.create({
  canvas,
  project,
  code,
  immediate: new URLSearchParams(location.search).has('immediate'),
  assets: {
    read: async (path) => {
      const url = assetUrl.get(path);
      return url === undefined ? null : (await fetch(url)).blob();
    },
  },
  log: (line) => {
    console[line.level === 'error' ? 'error' : 'log'](line.text);
  },
});
// While the game is developed, a script that plays it can see what a player sees.
if (import.meta.env.DEV) Object.assign(globalThis, { game: player });
```

`game/code/main.ts` is where the game's own code begins. This one adds a
component that did not exist:

```ts
import { component, defineCode, field } from '@driftengine/game';

const bob = component('bob', {
  help: 'Goes up and down where it stands.',
  fields: { height: field.number(0.5, 'How far, in metres.', { min: 0, max: 20, step: 0.1 }) },
});

export default defineCode({
  components: [bob],
  scene: (play) => ({
    step: (dt) => {
      for (const thing of play.having('bob')) {
        const { position } = thing.node;
        thing.node.setPosition(
          Number(position[0]),
          Number(thing.home[1]) + Math.sin(play.tick * dt * 3) * thing.number('bob', 'height'),
          Number(position[2]),
        );
      }
    },
  }),
});
```

`tests/playthroughs/` plays it. The names in `go_to` are the objects of the
scene:

```ts
import { compileScripts, hostFor, linkScripts, tryOut } from '@driftengine/game';
import { expect, it } from 'vitest';
import { code, loadProject } from '../../src/project.ts';

const { project, problems } = loadProject();
const { scripts, diagnostics } = await compileScripts(project.scripts);
const play = async (inputs: Parameters<typeof tryOut>[1]['inputs'], seconds: number) => {
  const failures: string[] = [];
  const host = hostFor({
    scripts: await linkScripts(scripts),
    code,
    say: (text) => failures.push(text),
  });
  const result = tryOut(project, { seconds, inputs: inputs ?? [], scripts: host });
  return { ...result, failures };
};
it('has no problem in its files', () => {
  expect(problems).toEqual([]);
  expect(diagnostics).toEqual([]);
});
it('can be won by taking every coin', async () => {
  const run = await play(
    [
      { at: 0, for: 4, go_to: 'coin-1' },
      { at: 4, for: 5, go_to: 'coin-2' },
      { at: 9, for: 6, go_to: 'coin-3' },
    ],
    20,
  );
  expect(run.failures).toEqual([]);
  expect(run.won).toBe(true);
});
it('is not won by standing still', async () => {
  expect((await play([], 10)).won).not.toBe(true);
});
it('ends the same way with the same moves', async () => {
  const moves = [{ at: 0, for: 4, go_to: 'coin-1' }];
  expect((await play(moves, 6)).text).toBe((await play(moves, 6)).text);
});
```

The text that `tryOut` returns tells the story of the run in words. Read it
when a playthrough fails.

### 5b. The tiny game, as a program

- `src/sim/` holds a small complete game as plain data and one function that
  advances it by one step, with a phase that becomes "won" or "lost".
- `src/main.ts` creates the renderer, starts the engine's loop with
  `startLoop`, calls the step from `simulate` and draws from `render`. The
  engine's `ActionMap` turns keys, mouse buttons and gamepads into intentions.
  Fingers come through `TouchControls`: read both, and use whichever is pushed
  furthest.
- For flat pictures, `@driftengine/ui2d` draws sprites, tiles and interfaces.
  Its working example is `content/examples/sprites/` in `@driftengine/mcp`.
- `tests/playthroughs/` calls the same step function in a loop, with a small
  function that plays:

```ts
import { expect, it } from 'vitest';
import { createWorld, step, type World } from '../../src/sim/world.ts';

const play = (player: (world: World) => number, seconds: number): World => {
  const world = createWorld();
  for (let count = 0; count < seconds * 60; count += 1) step(world, { move: player(world) });
  return world;
};
/** Plays well, with small mistakes: a perfect player can get stuck in a loop. */
const good = (world: World): number =>
  Math.max(-1, Math.min(1, (world.ball.x + Math.sin(world.tick / 97) - world.paddle) * 4));

it('can be won by playing well', () => {
  expect(play(good, 180).phase).toBe('won');
});
it('is lost by doing nothing', () => {
  expect(play(() => 0, 180).phase).toBe('lost');
});
it('ends the same way with the same moves', () => {
  expect(play(good, 20)).toEqual(play(good, 20));
});
```

A game that waits for its player, such as a puzzle with turns, never ends by
itself. There, check that doing nothing does not win, and that somebody who
plays badly on purpose can lose.

### 6. The picture check

`scripts/look.mjs` starts the project's own Vite server, looks at the game and
stops the server:

```js
import { existsSync } from 'node:fs';
import { formatLook, look } from '@driftengine/core/scripts/look.mjs';
import { createServer } from 'vite';

const browser = process.env.CHROME_PATH;
if (browser && !existsSync(browser)) {
  console.error(`CHROME_PATH names a browser that does not exist: ${browser}`);
  process.exit(2);
}

const server = await createServer({
  logLevel: 'error',
  server: { host: '127.0.0.1', port: 0, strictPort: false },
});
await server.listen();
const url = server.resolvedUrls?.local[0];

try {
  if (url === undefined) throw new Error('the development server did not report an address');
  const headless = !process.argv.includes('--headed');
  const report = await look({ url: `${url}?immediate`, out: '.driftengine/look', headless });
  console.log(formatLook(report));
  process.exitCode = report.ok ? 0 : 1;
} catch (error) {
  // Not a problem of the game: there is no browser, or no real graphics card.
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 2;
} finally {
  await server.close();
}
```

`?immediate` starts a game in files without its opening screen, so that the
picture shows the game and not the word "Play". A program can read it from the
address and do the same. When a game waits for its player, `look` may note
that nothing moves: that is expected, and not a failure.

### 7. Lint and formatting

`.oxlintrc.json` protects the rules of the game from the page and from the
clock:

```json
{
  "$schema": "./node_modules/oxlint/configuration_schema.json",
  "ignorePatterns": [
    "node_modules/",
    "dist/",
    "uttermade/",
    ".worktrees/",
    ".driftengine/",
    ".claude/",
    ".agents/"
  ],
  "plugins": ["typescript", "import", "unicorn", "oxc"],
  "categories": { "correctness": "error", "suspicious": "error" },
  "rules": {
    "typescript/no-explicit-any": "error",
    "typescript/no-non-null-assertion": "error",
    "typescript/ban-ts-comment": [
      "error",
      { "ts-ignore": true, "ts-nocheck": true, "ts-expect-error": "allow-with-description" }
    ]
  },
  "overrides": [
    {
      "files": ["src/sim/**/*.ts"],
      "rules": {
        "no-restricted-imports": [
          "error",
          {
            "patterns": [
              {
                "group": [
                  "**/view/**",
                  "**/sound/**",
                  "**/app/**",
                  "@driftengine/audio",
                  "@driftengine/ui2d"
                ],
                "message": "The rules of the game do not know how it is drawn or heard."
              }
            ]
          }
        ],
        "no-restricted-globals": [
          "error",
          "document",
          "window",
          "performance",
          "localStorage",
          "fetch"
        ],
        "no-restricted-properties": [
          "error",
          { "object": "Math", "property": "random" },
          { "object": "Date", "property": "now" }
        ]
      }
    }
  ]
}
```

- `.prettierrc.json` is
  `{ "endOfLine": "lf", "singleQuote": true, "printWidth": 100 }`.
  `.prettierignore` excludes every Markdown file, `docs/`, `uttermade/`,
  `.worktrees/`, `.claude/`, `.agents/`, `.codex/`, `.cursor/`, `.mcp.json`,
  `.driftengine/`, `dist/`, `package-lock.json` and `game/**/*.json`, which
  the engine writes in its own style. Run `npm run format` once.
- Knip knows `src/main.ts` and `scripts/*.mjs` as entry points, and
  `game/code/main.ts` when the game is in files.

### 8. Package scripts

| Script | Command |
|--------|---------|
| `dev` | `vite` |
| `build` | `vite build` |
| `preview` | `vite preview` |
| `typecheck` | `tsc --noEmit` |
| `lint` | `oxlint --type-aware` |
| `format` | `prettier --write .` |
| `test` | `vitest run` |
| `look` | `node scripts/look.mjs` |
| `check:static` | `prettier --check . && npm run lint && npm run typecheck && knip && npm test && npm run build` |
| `check` | `npm run check:static && npm run look` |
| `prepare` | `lefthook install` |

### 9. Hooks and continuous integration

- `lefthook.yml`, below. Installing Lefthook has already written a sample file
  with this name: replace it, then run `npx lefthook install`. It takes the
  place of the commit-msg hook that `new-project.sh` installed, with the same
  check.
- A continuous integration workflow for the configured code host, with Node.js
  from `.nvmrc`: `npm ci`, `sh scripts/check-docs.sh` and
  `npm run check:static` on Linux, macOS and Windows.

```yaml
# With "doublestar", ** also matches no folder at all, so src/main.ts counts.
glob_matcher: doublestar

pre-commit:
  jobs:
    - name: format
      glob: '**/*.{ts,js,mjs,json,html,yml,yaml}'
      run: npx prettier --check --ignore-unknown {staged_files}
    - name: lint
      glob: '**/*.{ts,js,mjs}'
      run: npx oxlint --type-aware {staged_files}
    - name: documents
      glob: '**/*.md'
      run: sh scripts/check-docs.sh

commit-msg:
  jobs:
    - run: sh scripts/check-commit-message.sh {1}

pre-push:
  jobs:
    - name: documents
      run: sh scripts/check-docs.sh
    - name: game
      glob:
        - '{src,game,tests,scripts,public}/**/*'
        - '{index.html,package.json,package-lock.json,tsconfig.json,vite.config.ts}'
      run: npm run check
```

### 10. Documents

- Check that every command in the Commands table of `stack.md` works as
  described, and correct the table if the project needed a difference.
- Add `npm run dev` and `npm run check` to the "Useful commands" table of the
  project's `README.md`.
- In `AGENTS.md`, set the `Preset` row to `game` with the note "adopted in
  Phase 2".
- Create `docs/design/assets.md` with the table described in
  `docs/design/look-and-sound.md`, even if it is still empty.

## Acceptance checks

The foundation is done when every check below has been run and has passed. Each
"must fail" check proves that a gate really stops a mistake: introduce the
mistake, watch the right command fail for the right reason, then undo it.

1. A fresh clone, then `npm ci`, then `npm run check`: passes.
2. `npm run dev`: the tiny game can be played at `http://localhost:5173`.
3. `npm run build`, then `npm run preview`: the finished build can be played,
   and still works when `dist/` is served from inside another folder.
4. Both pictures in `.driftengine/look/` were opened, and show the game.
5. **Must fail** in `npm run check:static`: a type error; a lint error;
   `Math.random()` in `src/sim/` (for a program); a scene that names an object
   or a component that does not exist (for a game in files); a change that
   makes the game impossible to finish.
6. **Must fail** in `npm run look`: an error thrown while the game starts, and
   a page where the game is never drawn. Each takes about a minute, because
   the check waits for each backend.
7. **Must be rejected by the hooks**: a commit whose message credits an agent,
   while the setting `AI credit in commits` is `off`. A `git push` of code
   runs the pre-push check; without a code host, push to an empty repository
   made with `git init --bare` in a temporary folder, then remove it.
8. Continuous integration passes on Linux, macOS and Windows.
9. `sh scripts/doctor.sh` reports no failure on the game owner's computer, and
   `sh scripts/check-docs.sh` ends with `All good.`
