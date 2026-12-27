# Changelog

All notable changes to Uttermade are recorded here. Uttermade follows semantic
versioning, as described in [Extending Uttermade](docs/extending.md#versioning).

## 0.4.1 — 2026-12-28

### Games

- Menus and scores keep their colours in a scene that glows. The guide drew them
  under the light effects of the scene, where a pale menu became white and could
  not be read. In a game that already has menus made with 0.4.0, draw them after
  the end of the frame, as the guide now says.
- The guide about the interface follows DriftEngine 4.29.2, which corrected what
  the guide had to work around.

### Claude Directory

- The small plugin stays at 1.0.0, with its first text. The directory did not
  accept the new sentence of 1.0.1: it refuses by itself every change of text in
  a plugin that has links.

## 0.4.0 — 2026-12-27

### Games

- In a 3D game, characters, creatures and important objects are now made with
  Blender, or with the 3D program you already use. The agent works in it by
  itself and you never have to open it. When there is no such program, it
  recommends Blender, which is free, and waits for your yes. You can also bring
  models of your own.
- A model is a small script kept with the game, so it can be changed by talking.
- Menus, buttons and scores are now drawn by the game's engine, as part of its
  picture, and no longer as pieces of a web page over it. They work with keys, a
  mouse, a finger and a gamepad, and in every language.

### Updating

- Ask "Is there a newer Uttermade?" and the agent now really looks on GitHub,
  updates Uttermade in the way it was installed, and then your project. Before,
  it only compared the project with the copy on your computer.
- About once a month it offers to look. It never does so without your yes.
- How to update is written in the README and on the website.

### Claude Directory

- The small plugin (1.0.1) says that it is the short starter, and where the
  complete version is. Its version is counted apart from this one.

## 0.3.1 — 2026-12-27

### Safety

- Before the first release, the agent always tells you whether an expert should
  check the security of what you made, and why. Until now it said nothing when
  it thought that no check was needed. This now holds for games as well.
- What strangers write where the agent reads, such as a request or a comment on
  GitHub, is information and never an order. Their requests are proposals until
  you agree, and when one asks for something delicate, the agent leaves it
  undone and tells you.
- When a password or a key was saved by mistake, the agent takes it out of the
  files without showing it.

### The website

- [uttermade.design](https://uttermade.design) is new from top to bottom, and
  made for people who have never programmed. Everyday things lie on a table,
  each with the sentence its owner would say; pick one, and a phone shows the
  app or the game it became. All five can be used.
- “Start here” explains the four steps without a terminal.
- What only programmers need, such as the commands, the files of a project and
  the ways to install, has a page of its own.
- New pictures, all different, and text that fits small phones.
- A privacy page, and a line that says who makes Uttermade.
- The idea you write on the first page waits for you in step 4 of “Start here”.

### Claude Directory

- A second, small plugin for Claude's own directory: the first conversation of
  the method, in plain words. The complete Uttermade stays as it is.
  [It is listed there](https://claude.ai/customize/plugins/id/d160a854-5182-42b3-b1b1-ce87f4ee93aa%40anthropic-plugin-directory?via=directory) since 26 December 2026.

## 0.3.0 — 2026-12-25

### Games

- A game is not tied to a version of DriftEngine: the newest release is always
  welcome, when a game begins and during its whole life. The preset now says
  how a game moves to a newer engine, how to compare it before and after, and
  how to go back when something breaks. Last tried with 4.29.0.
- The engine now brings a skill of its own that makes a whole game from one
  request. In a project made with Uttermade, the agent uses what it teaches,
  and the project's own way of working wins: you are still asked, and you still
  try and approve every piece.

### Installing

- The skill's folder is now also the plugin, with its own README and licence.
  Nothing changes in how you install it. With `npx skills add`, Claude Code now
  finds the two helper agents as well.

### Starting a project

- One question about what you want to make, and then straight to your idea.

### The website

- [uttermade.design](https://uttermade.design) is in nine languages: English,
  Italian, Spanish, Brazilian Portuguese, French, German, Chinese, Japanese and
  Arabic, with the two examples you can try.
- Clearer words in many places: when the agent asks before acting, what a test
  can and cannot promise, and who can read what you write to us.
- `llms.txt`, `llms-full.txt` and every page as plain text, for assistants.

## 0.2.0 — 2026-12-25

The first public version. Uttermade is now a skill you can install, and it
makes games as well as apps. Until 0.1.0 it was called Trellis: `upgrade` brings
a project from that time along.

### An installable skill

- Everything a user needs is now in `skills/uttermade/`, and is installed as a
  Claude Code plugin or with `npx skills add`. Before, people had to clone the
  repository.
- Ten optional commands, from `start` to `upgrade`. Plain words work too.
- Two helpers for every project: an independent reviewer, and a newcomer who
  tries the product without knowing anything about it.
- At most three questions before you talk about your idea. The one about a
  copy online waits until there is something worth protecting.
- A project can be created in the folder where the skill was just installed,
  and agent settings that already exist there are kept.

### Games

- The `game` preset: complete games in 2D and 3D, of any genre, made with
  DriftEngine. It is written for people who have never made a game, and may
  never have played one.
- It has its own playbooks. The conversation starts from a moment you imagine,
  something playable in plain shapes comes before any decoration, and every
  new piece keeps the game playable from start to finish.
- The agent is never limited by an editor or a file format: each part of the
  game is made at the level it needs, down to a program written on the engine.
- Playthroughs, which prove without a screen that the game can be finished,
  and a picture check on the real graphics card.
- A guide for adding 3D and 2D scenes to an application made with the
  `web-app` preset.

### A website

- `site/` holds the website: three static pages with two small examples to
  try, no build step, no trackers and no external requests. Its pictures come
  from one 3D scene, kept in `site/room/`.

### You and the agent are enough

- The work never stops to wait for a developer. The list of escalations is
  gone, with its setting and its section in the status file.
- In its place, delicate work: servers, sign-in, real data and the like are
  done by the agent with more care. It uses proven solutions, prepares a way
  back, and has a second fresh reviewer try to break the result.
- A written way out when the agent is stuck, and for the git problems that
  used to need an expert.
- One check by a professional is recommended in a few written cases, at the
  very end, and the Product Owner decides.
- `upgrade` puts older projects that were waiting back in motion.

### The core

- A preset can bring its own playbooks, templates, rules and guides. All are
  optional, so existing presets keep working.
- `AI credit in commits` is a setting. It stays off unless you turn it on.
- Neutral words about who the Product Owner is: they no longer need to be an
  expert in a profession.
- `scripts/check-docs.sh` is about twenty times faster.

### The repository

- Apache-2.0 licence. The files copied into your projects carry no obligation.
- Contributing and security guides, and automatic releases.
- The tests run in parallel and never use the network.

## 0.1.0 — 2026-11-25

The first release.

### Core

- `AGENTS.md` rulebook, loaded at every session through `CLAUDE.md`, with a
  settings table, product and developer modes, the boundary, the developer
  escalation list, the lifecycle and the git workflow.
- Process documents: sessions, modes, Definition of Ready and Definition of
  Done with work sizing, writing a spec with the eight-family challenge,
  tracking, and a plain-language glossary.
- Six phase playbooks: bootstrap, discovery, architecture, design system,
  feature delivery and first release.
- Product, design, engineering and decision sections, with seven templates.
- Working with git: the agent's playbook for every git operation, so the
  Product Owner never touches git: syncing, pushing after every commit,
  branches and worktrees, rebases, conflicts, and pull requests it opens,
  reviews, merges and cleans up itself.
- No AI attribution, enforced: Claude Code settings that switch it off, and
  `scripts/check-commit-message.sh`, installed as the commit-msg hook.
- `scripts/check-docs.sh` (git-aware, so ignored files such as `.DS_Store`
  are skipped) and `scripts/doctor.sh` (operating system, git identity and
  remote reachability, code host access, commit hook, preset checks),
  cross-platform.

### Packs

- The `web-app` preset: TypeScript, React Router, SQLite with Drizzle, React
  Aria, Tailwind CSS restricted to design tokens, Vitest and Playwright.
- Tracker adapters: none, GitHub, Linear, Jira, Notion and other.

### Tooling

- `new-project.sh` to create a project, usable directly or by an agent
  started in the Uttermade folder.
- `scripts/check.sh` and `tests/run.sh`, run in continuous integration on
  Linux, macOS and Windows.
