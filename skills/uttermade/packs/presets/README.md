# Presets

A preset is a tested recipe for one kind of product built with one stack.
It holds every technology-specific decision, so that the Uttermade core can
stay the same for a web application, a game, a mobile app, a command-line
tool or an API. A project adopts one preset in Phase 2 (see
`docs/phases/2-architecture.md` in the project), and may name it already at
bootstrap when the kind of product is clear.

## Available presets

| Preset | For | Stack in one line |
|--------|-----|-------------------|
| [`web-app`](./web-app/preset.md) | Internal or professional web applications, used in a browser, with their own data | TypeScript, React Router, SQLite with Drizzle, React Aria, Tailwind CSS, Vitest and Playwright |
| [`game`](./game/preset.md) | Video games in 2D or 3D, of any genre, played in a browser, on a computer or on a phone | TypeScript, DriftEngine, Vite, Vitest with playthroughs, a picture check on the real graphics card |

## The preset contract

A preset is a folder `presets/<name>/`, with a lowercase kebab-case name,
containing the files below.

### Required files

| File | Purpose | What happens at adoption |
|------|---------|--------------------------|
| `preset.md` | The manifest: when the preset fits, the decisions it makes and why. | Read during stack selection; stays here. |
| `engineering.md` | The stack's conventions: layout, layering, libraries, commands, the quality gate, testing strategy. | Copied to `docs/engineering/stack.md`. |
| `scaffold.md` | How Phase 2 builds the walking skeleton, and the acceptance checks that prove it is right. | Followed during Phase 2; stays here. |
| `design/README.md` | What the design system consists of for this medium, and how it is built in Phase 3. | Copied to `docs/design/method.md`. |
| `operations.md` | The ways this kind of product can run, with backups and updates, for Phase 5. | Read in Phase 5; its chosen option is written into `docs/engineering/operations.md`. |

### Optional files

| File | Purpose | What happens at adoption |
|------|---------|--------------------------|
| `design/*.md` | Companion documents of the design method: foundations, components, gates, checklists. | Copied to `docs/design/` under the same names. |
| `phases/*.md` | The preset's own version of a playbook, for a kind of product that is made in a different way. Same file name as the core playbook it replaces (`1-discovery.md` to `5-first-release.md`; the bootstrap cannot be replaced), with the same parts. | Followed from here instead of the core playbook, from the moment the `Preset` setting names this preset; stays here. |
| `templates/*.md` | The preset's own version of a core template. Same file name as the one it replaces. | Used from here instead of the core template. |
| `rules.md` | The few rules an agent must have in mind at every session for this kind of product, as a list. | Copied under "Project-specific rules" in `AGENTS.md`, at bootstrap when the preset is pre-selected, otherwise at adoption. |
| `guides/*.md` | How to add a capability that only some products of this kind need. | Copied to `docs/engineering/` when discovery shows the need. |
| `doctor.sh` | Extra environment checks for this stack. | Copied to `scripts/doctor.d/<name>.sh`. |
| `files/` | Files copied verbatim into the project root, for example a CI workflow. | Copied into the project root. |

### Required sections of `preset.md`

Each as a second-level heading, in this order:

1. `## Summary` — the kind of product and the stack, in a few sentences.
2. `## Fits when` — the discovery findings that make this preset a good
   choice.
3. `## Does not fit when` — the findings that rule it out, with what to
   consider instead.
4. `## Decisions` — a table of each layer, the choice, and why.
5. `## Alternatives considered` — the serious alternatives and why they
   lost.
6. `## Cross-platform` — how the project stays developable and runnable on
   macOS, Windows and Linux.
7. `## Version policy` — how versions are chosen at scaffold time and how
   upgrades happen, with dated notes about the current state of the
   ecosystem.
8. `## Extra delicate work` — what else needs the care of delicate work with
   this stack, beyond the core list, or "None."

### `doctor.sh` hooks

The project's `scripts/doctor.sh` **sources** each hook, so a hook:

- reports with the functions `ok "<message>"`, `warn "<message>" "<fix>"`
  and `fail "<message>" "<fix>"`;
- can call `install_hint <homebrew-name> <winget-id> <linux-package>` to
  print the right install command for the current system;
- can read `$os`, which is `macOS`, `Windows`, `Linux` or `unknown`;
- must be POSIX `sh`, must not call `exit`, and must not change the current
  folder.

### Rules for every preset

- Everything is in English, and nothing refers to a particular project.
- Everything works on macOS, Windows and Linux.
- **Documents that are copied into a project** (`engineering.md`, `rules.md`
  and every file in `design/` and `guides/`) **contain no relative links**,
  because they move to a different folder. They name paths in code spans instead, and link only to
  external addresses.
- **Its own playbooks keep the lifecycle.** A phase keeps its number, its
  place, its output files and the Product Owner's approval, so that the rest
  of the core still works. Bring a playbook only when the core one would lead
  the agent astray, and point to the core for the steps that do not change.
- Exact versions are chosen at scaffold time, never frozen in the preset's
  prose; the version policy explains how.
- A preset is checked against this contract by Uttermade's own self-check
  before it is released.
