# web-app: building the walking skeleton

This is the procedure Phase 2 follows to build the walking skeleton of a
`web-app` project: an empty application that already runs, with every
convention of `docs/engineering/stack.md` in place and every automatic
check working. An agent follows it without asking the Product Owner
anything; the boundary questions were settled earlier in Phase 2.

Read `docs/engineering/stack.md` first: the skeleton must match it exactly.
When this procedure and `stack.md` disagree, `stack.md` wins, because the
project may have adapted it in its decision record.

## Before starting

1. `sh scripts/doctor.sh` reports no failure. The preset hook is already in
   `scripts/doctor.d/web-app.sh`.
2. Work on a branch named `chore/walking-skeleton`.
3. Look up the current state of the ecosystem: the Node.js Active LTS line,
   the latest stable React Router, and the TypeScript versions that
   typescript-eslint supports. Compare with the notes in the preset's
   version policy and write what you find in the pull request.

## Steps

### 1. Generate the base

Generate a React Router application in framework mode with the official
command (`npx create-react-router@latest`) **in a temporary folder outside
the project**, then copy into the project root only what the layout in
`stack.md` needs: `app/root.tsx`, `app/routes.ts`, `app/entry.server.tsx`
when present, `react-router.config.ts`, `vite.config.ts`, `tsconfig.json`
and `package.json`. Merge the generated `.gitignore` into the project's.
Remove the template's demo content.

### 2. Runtime and package settings

- `.nvmrc` holds the Active LTS major version; `package.json` has
  `"engines": { "node": ">=<that major>" }`, `"type": "module"` and
  `"private": true`.
- The project name in `package.json` is the project's name in kebab-case.

### 3. Dependencies

Install the latest stable versions, through npm, of:

- **runtime**: `react`, `react-dom`, `react-router`, `@react-router/node`,
  `@react-router/serve`, `isbot`, `react-aria-components`,
  `tailwind-variants`, `zod`, `@conform-to/react`, `@conform-to/zod`,
  `drizzle-orm`, `better-sqlite3`;
- **development**: `@react-router/dev`, `vite`, `typescript` (the newest
  version typescript-eslint supports), `@types/node`, `@types/react`,
  `@types/react-dom`, `@types/better-sqlite3`, `tailwindcss`,
  `@tailwindcss/vite`, `tailwindcss-react-aria-components`, `prettier`,
  `prettier-plugin-tailwindcss`, `eslint`, `@eslint/js`, `typescript-eslint`,
  `eslint-plugin-react-hooks`, `eslint-plugin-jsx-a11y`, `globals`, `vitest`,
  `@testing-library/react`, `@testing-library/user-event`, `jsdom`,
  `@playwright/test`, `@axe-core/playwright`, `drizzle-kit`, `knip`,
  `lefthook`.

Nothing else. Every later dependency is justified by a spec.

Choose the newest set of versions whose peer dependency ranges agree. Never
install with `--force` or `--legacy-peer-deps`: when two packages cannot
agree, use the previous major version of the one that blocks, and say so in
the pull request. With Zod 4, Conform's adapter is imported from
`@conform-to/zod/v4`.

### 4. TypeScript

Turn on every option listed in the TypeScript section of `stack.md`, on top
of what React Router generates.

### 5. Structure

Create the folders of the layout in `stack.md`, and:

- `app/lib/locale.ts`, exporting the users' locale and time zone, and
  `app/lib/log.server.ts`, the structured logger;
- `app/root.tsx` with the `lang` attribute, React Aria's `I18nProvider`
  with the locale, an empty application shell and a top-level error
  boundary;
- `app/entry.server.tsx` (create it with `npx react-router reveal
  entry.server` when the template does not include it), setting the
  security headers;
- the request-safety rule of the security baseline in `stack.md`: reject
  requests for a host that is not allowed, and changing requests that come
  from another site, before any route runs;
- a home route that shows the product's name and an empty state, in the
  users' language, saying that nothing is here yet;
- a `/health` resource route answering `{ "status": "ok" }` with a check
  that the database answers;
- a `/catalog` route, available only in development, showing a heading and
  "The design system is built in Phase 3." in its empty state.

### 6. Styling

- `app/styles/app.css` imports Tailwind, resets the theme with
  `@theme { --*: initial; }`, registers the React Aria plugin, and imports
  `app/design-system/tokens.css`.
- `tokens.css` holds a small, neutral, provisional set of tokens (a grey
  scale, one accent, a type scale on the system font stack, the `--spacing`
  base and a spacing scale, the breakpoints `--breakpoint-sm` to
  `--breakpoint-xl`, two radii, one focus ring), marked in a comment as
  provisional until Phase 3. The theme reset removes Tailwind's own
  breakpoints and spacing base, so the responsive and spacing utilities
  exist only through these tokens.
- `scripts/check-tokens.mjs` scans `app/**/*.{ts,tsx}` and fails when a
  class name contains an arbitrary value: square brackets holding a raw
  colour, length, number or URL. It allows arbitrary variants whose bracket
  starts a `data-` or `aria-` selector. `npm run lint` runs it after ESLint.

### 7. Database

- `app/db/client.server.ts` opens `DATABASE_PATH` (default
  `data/app.sqlite`), creating the folder if needed, with WAL journaling,
  foreign keys on and a busy timeout of five seconds.
- `app/db/schema.ts` defines one table, `app_meta` (`key` text primary key,
  `value` text, `updated_at` integer milliseconds), to prove the migration
  path.
- `drizzle.config.ts` points at the schema and at `app/db/migrations/`.
  Generate the first migration with `npm run db:generate` and commit it.
- At server start-up, pending migrations are applied after a copy of the
  database is written to `backups/pre-migration-<timestamp>.sqlite` next to
  the database file, through better-sqlite3's `backup()`.
- `scripts/seed.mjs` fills a database with invented example data.

### 8. Package scripts

Write the scripts listed in the Commands table of `stack.md`, without
shell-only syntax. `start` runs `node scripts/start.mjs`, a small script
that loads `.env` when it exists (`process.loadEnvFile`), sets `HOST` to
`127.0.0.1` and `PORT` to `3000` when they are not set, and then starts the
`@react-router/serve` program on `build/server/index.js` with Node.js
directly (`process.execPath`), never through a shell. `check:static` runs, in order: `prettier --check .`,
`npm run lint`, `npm run typecheck`, `knip`, `vitest run`, `npm run build`.
`check` runs `check:static`, then `npm run test:e2e`. `prepare` runs
`lefthook install`.

### 9. Static checks

- `eslint.config.js` (flat configuration): `@eslint/js` recommended,
  typescript-eslint `strictTypeChecked` and `stylisticTypeChecked` with type
  information, react-hooks recommended, jsx-a11y recommended, and the
  `no-restricted-imports` patterns that enforce the layers in `stack.md`.
- `.prettierrc` with `"endOfLine": "lf"`, the Tailwind plugin and its
  `tailwindStylesheet` option pointing at `app/styles/app.css`;
  `.prettierignore` excluding every Markdown file, `docs/`, `uttermade/`,
  `.worktrees/`, the build output, the migrations and the Playwright
  reports.
- ESLint, Vitest and Knip ignore `uttermade/` and `.worktrees/`.
- `knip.json` configured for React Router, so that route modules are not
  reported as unused.

### 10. Tests

- `vitest.config.ts` reuses the Vite configuration; the default environment
  is Node, and component tests opt into `jsdom`.
- One domain test and one integration test against an in-memory database,
  as working examples of the conventions.
- `playwright.config.ts` builds the application and starts it on a test
  port with `DATABASE_PATH` pointing at a fresh temporary file, seeded with
  invented data. It runs Chromium by default.
- `e2e/smoke.spec.ts`: the home page loads, shows the product name and has
  no axe violations; `/health` answers `ok`.

### 11. Hooks, environment and continuous integration

- `lefthook.yml`, as the hooks section of `stack.md` describes: pre-commit
  runs Prettier and ESLint on staged code files and
  `sh scripts/check-docs.sh` when Markdown is staged; commit-msg runs
  `sh scripts/check-commit-message.sh {1}`; pre-push runs `npm run check`
  when the pushed commits change code, and `sh scripts/check-docs.sh`
  otherwise. Lefthook replaces the commit-msg hook that `new-project.sh`
  installed, with the same check.
- `.env.example` lists `DATABASE_PATH`, `HOST` (`127.0.0.1`) and `PORT`
  (`3000`) with comments.
- `.gitignore` adds `node_modules/`, `build/`, `.react-router/`, `data/`,
  `playwright-report/`, `test-results/` and `coverage/`.
- A continuous integration workflow for the configured code host (GitHub
  Actions or GitLab CI) with two jobs, on every pull request and every push
  to `main`: Linux runs `npm ci`, installs the Playwright browsers with their
  system dependencies, and runs `sh scripts/check-docs.sh` and
  `npm run check`; macOS and Windows run `npm ci` and
  `npm run check:static`. Node.js comes from `.nvmrc`.

### 12. Documents

- Check that every command in the Commands table of `stack.md` works as
  described, and correct the table if the project needed a difference.
- Add `npm run dev` and `npm run check` to the "Useful commands" table of
  the project's `README.md`.
- In `AGENTS.md`, set the `Preset` row to `web-app` with the note "adopted
  in Phase 2".

## Acceptance checks

The skeleton is done when every check below has been run and has passed.
Each "must fail" check proves that a gate really stops a mistake: introduce
the mistake, watch `npm run check` fail for the right reason, then undo it.

1. A fresh clone, then `npm ci`, then `npm run check`: passes.
2. `npm run dev`: the home page at `http://localhost:5173` shows the
   product's name and the empty state, in the users' language.
3. `npm run build`, then `npm start`: the application answers at
   `http://127.0.0.1:3000`, and does not answer on the computer's network
   address. With `PORT=3100` in `.env`, it answers on port 3100 instead.
4. `/health` answers `ok` and confirms the database answers.
5. With `data/` deleted, the next start creates the database and applies
   the migrations; with a pending migration, a pre-migration copy appears in
   the `backups/` folder next to the database.
6. **Must fail**: a type error; an ESLint error; a failing unit test; a
   class with an arbitrary colour such as `bg-[#ff0000]`; a component
   importing `react-aria-components` outside the design system; a domain
   file importing the database.
7. **Must be rejected by the running application**: a `POST` with the
   header `Sec-Fetch-Site: cross-site`; a `POST` whose `Origin` is
   `https://example.com`; any request whose `Host` is `evil.example`.
8. **Must be rejected by the hooks**: a commit whose message carries an
   agent `Co-Authored-By` line. A `git push` of code runs the pre-push
   check.
9. Continuous integration passes on Linux, macOS and Windows.
10. `sh scripts/doctor.sh` reports no failure on the Product Owner's
    computer, and `sh scripts/check-docs.sh` ends with `All good.`
