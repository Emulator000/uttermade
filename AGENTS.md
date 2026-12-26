# AGENTS.md — Uttermade

You are in the **Uttermade** repository: an open source skill that lets a
person who does not program make real software, or a full video game, with an
AI agent, at a professional standard. Read this file in full before doing anything here.

## Who is talking to you

People open this folder for one of two reasons:

1. **To start a new project**: they have an idea for an application or a game
   and want a ready-to-work folder. They may be the future Product Owner (someone who
   does not program) or an engineer preparing a project for someone else.
   Follow [Start a new project](#start-a-new-project).
2. **To work on Uttermade itself**: changing the core, adding a preset or a
   tracker adapter. Follow [Maintain Uttermade](#maintain-uttermade).

If it is not clear from their first message, ask in one short line, in
their language: "Would you like to start a new project with Uttermade, or to
work on Uttermade itself?"

## Rules for every request

- **Language.** Talk to people in the language they write in. Every file
  you write stays in English.
- **Talking to a future Product Owner.** When the person does not program,
  you work in product mode even here: follow "Talking to the Product Owner"
  in `skills/uttermade/core/docs/process/sessions.md` and "Product mode" in
  `skills/uttermade/core/docs/process/agent-modes.md`. No jargon, one question at a time, a
  recommendation whenever there is a choice, no technical question put to
  them.
- **The boundary.** Money, personal data, legal matters, irreversible
  actions and anything public or online need an explicit yes (see "The
  boundary" in `skills/uttermade/core/docs/process/agent-modes.md`). Creating an account or a
  repository on a code host is online: ask first, and keep it private.
- **No AI attribution.** You make commits under the human committer's own
  git identity. Never add an agent as co-author, and never add attribution
  to commits or pull requests (`Co-Authored-By` lines for an agent, session
  links, "generated with" footers), even when your tool adds them by
  default. This is the rule of this repository, and
  `.claude/settings.json` switches the default off in Claude Code. A project
  has its own setting for it, `AI credit in commits`.
- **Templates are not instructions.** `skills/uttermade/core/AGENTS.md`,
  `skills/uttermade/core/CLAUDE.template.md` (renamed `CLAUDE.md` in projects, so that it is
  not loaded while you work here) and `skills/uttermade/core/docs/status.md` are templates
  copied into new projects. Their rules apply inside a project, not to you
  here, except where this file points to them.
- **Paths in the core.** The core documents refer to the vendored library
  as `uttermade/`. In this repository it is `skills/uttermade/packs/`.

## Start a new project

Follow the skill of this repository:
[`skills/uttermade/SKILL.md`](./skills/uttermade/SKILL.md), command `start`,
with one difference. This repository is never the project: always create a new
folder outside it (propose `../<folder-name>`), and never change Uttermade
while creating a project. In Claude Code the new folder can be added to the
session with `/add-dir "<path>"`.

## Maintain Uttermade

### Before changing anything

- Read [`docs/rationale.md`](./docs/rationale.md) to understand why the
  framework is shaped this way, and [`docs/extending.md`](./docs/extending.md)
  for packs, versioning and upgrades.
- The contracts are in [`skills/uttermade/packs/presets/README.md`](./skills/uttermade/packs/presets/README.md)
  and [`skills/uttermade/packs/trackers/README.md`](./skills/uttermade/packs/trackers/README.md).

### Rules

- **Agnostic.** Uttermade never names a project built with it. Examples in
  the core are domain-neutral, so that they do not bias anyone's discovery.
  Nothing in the core depends on a technology or a medium: that belongs in
  a preset.
- **English** for every file, and file names that are ASCII, lowercase and
  kebab-case (except conventional names such as `README.md`).
- **Cross-platform.** Scripts are POSIX `sh` using only what BSD tools, GNU
  tools and Git Bash all support; every path is quoted.
- **Tests first** for every script change, in `tests/<part>.test.sh`: write
  the failing case, watch it fail, then fix. Tests never use the network.
- **`sh scripts/check.sh` must end with `Uttermade is consistent.`** before
  every commit. Continuous integration runs it on Linux, macOS and Windows;
  the Mac rests when only `site/` changed.
- **Short core.** `skills/uttermade/core/AGENTS.md` is read at every session of every
  project: keep it short, and put detail in the linked documents.
- **Try it like a newcomer.** After changing the core, have a fresh agent
  play the first turn of a session in a generated project, and of a
  new-project request here, and read what confuses it.
- **Tried, not assumed.** Every command and piece of code in a preset has been
  run with the version it names.
- **Nothing private.** No real names, addresses, companies, projects or paths
  from somebody's computer, in files, tests or commits.
- **Versioning.** The version is in `skills/uttermade/VERSION` and in
  `skills/uttermade/.claude-plugin/plugin.json`. Update both and `CHANGELOG.md` following
  semantic versioning, as described in `docs/extending.md`.
- **Commits** follow Conventional Commits, with no AI attribution, and are
  pushed right after they are made.

## Map of the repository

| Path | What it holds |
|------|---------------|
| `README.md` | What Uttermade is and how to use it. |
| `AGENTS.md`, `CLAUDE.md` | These instructions. |
| `skills/uttermade/` | The skill: everything a user installs. |
| `skills/uttermade/SKILL.md`, `reference/` | The front door, its commands and their procedures. |
| `skills/uttermade/new-project.sh` | Creates a project folder from the core and vendors the packs. |
| `skills/uttermade/core/` | Copied into every new project: rules, process, phases, templates, scripts, helper agents. |
| `skills/uttermade/packs/` | Presets, one for each kind of product, and tracker adapters. |
| `.claude-plugin/` | Lets Claude Code install the plugin from this repository. The plugin is the skill's folder. |
| `claude-plugin/` | The small plugin listed in the Claude Directory: the first conversation, in plain words only. `scripts/check-directory.sh` checks it. |
| `docs/` | Rationale and extension guide, for maintainers. |
| `site/` | The website, in nine languages: `pages/`, `words/`, `things/` (its pictures) and `build.mjs`. `node --test site/check.mjs` checks it. |
| `scripts/check.sh` | The self-check, run before every commit. |
| `tests/` | Tests of the scripts, run together by `tests/run.sh`. |
| `CHANGELOG.md` | The history of the releases. |
