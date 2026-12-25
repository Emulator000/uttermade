# Stack: web-app

The conventions of this project's stack, adopted from the Uttermade `web-app`
preset in Phase 2. The reasons behind each choice are in the decision
record that adopted the preset. The general engineering rules in
`docs/engineering/README.md` apply on top of everything here.

## Commands

| Command | What it does |
|---------|--------------|
| `npm run dev` | Starts the development server with live reload at `http://localhost:5173`. |
| `npm run build` | Builds the production version. |
| `npm start` | Runs the production build through `scripts/start.mjs`, which loads `.env` and listens on `http://127.0.0.1:3000` unless `HOST` and `PORT` say otherwise. |
| `npm run typecheck` | Generates the route types and runs the TypeScript checker. |
| `npm run lint` | Runs ESLint and the design-token check. |
| `npm run format` | Formats every file with Prettier. |
| `npm test` | Runs the unit and integration tests with Vitest. |
| `npm run test:e2e` | Runs the end-to-end tests with Playwright, against a fresh database. |
| `npm run db:generate` | Creates a migration from a change to `app/db/schema.ts`. |
| `npm run db:migrate` | Applies pending migrations to the local database. |
| `npm run db:seed` | Fills the local database with invented example data. |
| `npm run check:static` | Formatting check, lint, type check, Knip, unit tests and build. |
| `npm run check` | **The quality gate**: `check:static`, then the end-to-end tests. |

## Folder layout

```
app/
  root.tsx                  document shell and top-level error boundary
  routes.ts                 the route table, written explicitly
  routes/                   route modules: loader, action, component; thin
  features/<feature>/
    <feature>.domain.ts     the rules and calculations; pure, no I/O
    <feature>.server.ts     data access and orchestration; server only
    <feature>.schema.ts     Zod schemas shared by forms and server
    components/             the feature's own UI, built from the design system
    *.test.ts(x)            tests, next to the code they test
  design-system/
    tokens.css              the design tokens: the only visual values
    components/<name>/      one folder per component, for example button/button.tsx
    catalog/                the content of the live catalog page
  db/
    schema.ts               the Drizzle schema of every table
    client.server.ts        the single database connection
    migrations/             generated SQL migrations, committed and reviewed
  lib/                      small shared helpers: locale, formatting, logging
  styles/app.css            Tailwind entry point: tokens and theme reset
e2e/                        Playwright tests, one file per feature
scripts/                    project scripts (POSIX sh and Node.js .mjs), start.mjs
public/                     static files: favicon, fonts
data/                       the development database and its backups; ignored by git
.worktrees/                 git worktrees for parallel work; ignored by git and by every tool
```

## Layers and what they may import

- **Route modules** parse their input (URL parameters, form data) with Zod,
  call the feature's server functions, and render components. They contain
  no business rules and no queries.
- **`*.domain.ts`** files are pure functions. They never import the
  database, React, or Node.js APIs. Most unit tests live here.
- **`*.server.ts`** files read and write data with Drizzle, run
  transactions and call domain functions. React Router keeps `.server`
  modules out of the browser bundle; never import them from components.
- **Components** receive typed props and render. They do not fetch data.
- **Only the design system imports `react-aria-components`.** Features use
  the design-system components.
- A feature does not import another feature's internals. Shared code moves
  to `app/lib/` or into a feature both depend on.

ESLint enforces these rules with `no-restricted-imports` patterns, so a
broken layer fails the quality gate.

## TypeScript

- `strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`,
  `noImplicitOverride`, `noFallthroughCasesInSwitch`,
  `noPropertyAccessFromIndexSignature`, `verbatimModuleSyntax`,
  `isolatedModules` and `forceConsistentCasingInFileNames` are on.
- No `any`, no non-null assertions (`!`), no `@ts-ignore`. A
  `@ts-expect-error` needs a comment that explains it.
- Exhaustive `switch` statements over union types end with a `never` check.

## Data

- The database is one SQLite file, at the path in `DATABASE_PATH` (default
  `data/app.sqlite`), opened once in `app/db/client.server.ts` with WAL
  journaling, `foreign_keys = ON` and a busy timeout.
- Identifiers are text, generated with `crypto.randomUUID()`.
- Times are stored as integer milliseconds since the epoch, in UTC, and
  shown in the users' time zone.
- Exact quantities (money, measured amounts) are stored as integers in the
  smallest unit that matters, never as floating-point numbers. Rounding
  happens only for display, following a rule written in the domain
  glossary.
- **Migrations**: change `app/db/schema.ts`, run `npm run db:generate`, read
  the generated SQL, commit it with the change. Applied migrations are
  never edited.
- At start-up the server applies pending migrations, after copying the
  database to a `backups/` folder next to the database file
  (`pre-migration-<timestamp>.sqlite`), with SQLite's backup API. Backups
  always live next to `DATABASE_PATH`, never in the project folder.
- Example data is always invented. Tests use an in-memory database with the
  migrations applied.

## Forms and changes

- Every change goes through a route action and a `<Form>`; the page works
  even before JavaScript has loaded.
- Validation runs on the server with the feature's Zod schema, through
  Conform; the same schema gives the browser its instant hints.
- After a successful change, the action redirects (post, redirect, get), so
  that refreshing the page never repeats the change.

## Errors

- Each route has an error boundary that shows a calm message in the users'
  language, saying what happened and what to do next.
- Technical details go to the server log, never to the screen.
- Logs are structured lines written by `app/lib/log.server.ts`. They never
  contain personal data: log identifiers, not names.

## Text, locale and formats

- The product's text is in the users' language, written in the components.
  The single locale (for example `fr-FR`) is exported by `app/lib/locale.ts`
  and used by every `Intl` formatter and by React Aria's `I18nProvider`.
- The `<html>` element carries the matching `lang` attribute.
- Supporting a second language is a decision record of its own.

## Styling

- `app/styles/app.css` imports Tailwind, removes its default theme with
  `--*: initial`, and imports `app/design-system/tokens.css`. Only the
  design tokens exist as utilities.
- Arbitrary values in class names (a raw colour, length or URL inside
  square brackets) fail `npm run lint`, through `scripts/check-tokens.mjs`.
  Arbitrary variants for `data-*` and `aria-*` attributes are allowed.
- No inline `style` attributes with visual values.
- Component variants are declared with `tailwind-variants`, in the
  component's own file.
- React Aria states (`hovered`, `pressed`, `focus-visible`, `selected`,
  `disabled`) are styled through the `tailwindcss-react-aria-components`
  plugin.

## Tests

- **Domain**: Vitest unit tests next to the code, written first.
- **Server and data**: Vitest integration tests against an in-memory
  database with the migrations applied.
- **Components**: Testing Library, for design-system components with
  interaction logic.
- **End-to-end**: Playwright, one file per feature in `e2e/`, one `test()`
  per acceptance criterion, named after it. Every run starts from a fresh
  database seeded with invented data; each test creates the data it needs
  and never relies on another test's data. Each test checks the page with
  axe and saves screenshots at 375 and 1440 pixels wide as artifacts for the
  pull request.
- Screenshots are evidence, not assertions: fonts render differently on each
  system, so visual comparisons are not used as tests.

## Security baseline

- The server listens on `127.0.0.1` unless `HOST` says otherwise, because
  `scripts/start.mjs` sets that default. Changing it is delicate work.
- **Other websites cannot drive the product.** Every request whose `Host`
  header is not an allowed host (`127.0.0.1` and `localhost`, plus the hosts
  a decision record allows) is rejected. Every request that changes something
  (any method other than `GET` and `HEAD`) is rejected when its
  `Sec-Fetch-Site` header says `cross-site`, or when its `Origin` header is
  present and does not match the allowed hosts. This protects an
  unauthenticated local server from forged requests and DNS rebinding.
- Secrets live in `.env`, loaded with Node.js's built-in support; `.env.example`
  lists every variable with an invented value.
- Every input is validated on the server, whatever the browser checks.
- Responses carry basic security headers (content security policy,
  `X-Content-Type-Options`, `Referrer-Policy`), set in `entry.server.tsx`.

## Git hooks and continuous integration

- Lefthook manages the hooks; `npm install` installs them through the
  `prepare` script.
  - **pre-commit**: Prettier and ESLint on the staged code files, and
    `sh scripts/check-docs.sh` when Markdown files are staged.
  - **commit-msg**: `sh scripts/check-commit-message.sh`, which rejects AI
    attribution.
  - **pre-push**: `npm run check` when the pushed commits change code; only
    `sh scripts/check-docs.sh` when they change documents alone.
- Prettier formats code, never documents: `.prettierignore` excludes every
  Markdown file, `docs/`, `uttermade/` and `.worktrees/`. ESLint, Vitest and
  Knip ignore `uttermade/` and `.worktrees/` too.
- Continuous integration runs `sh scripts/check-docs.sh` and
  `npm run check` on Linux, and `npm run check:static` on macOS and
  Windows, on every pull request and on every push to `main`.

## Resolving conflicts in generated files

- `package-lock.json`: take the version from `main`, then run
  `npm install` to apply the branch's own dependency changes on top.
- Migrations: when both sides added a migration, delete the branch's
  generated migration, then run `npm run db:generate` again on top of
  `main`'s migrations.
- Route types in `.react-router/`: never committed; `npm run typecheck`
  regenerates them.
