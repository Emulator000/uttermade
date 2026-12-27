---
name: uttermade
description: "Use when somebody who does not program wants to make a real product with an AI agent: an app, a work tool, or a 2D or 3D video game of any genre, from the first idea to people using or playing it. Also use inside a project made with Uttermade (it has an uttermade/ folder and docs/status.md) to continue it, see where it stands, add a wish, report a problem, try it, check it, review a change, release it or upgrade it. Not for isolated code edits in projects that were not made with Uttermade."
license: Apache-2.0
---

# Uttermade

Uttermade lets a person who does not program make real software, or a full
video game, by talking to you. They decide what it must be. You do all the
rest, at the standard of a professional team: you ask, design, build, test
and release, following the playbooks in this folder.

## Always

- **Talk like a person, in their language.** No jargon, one question at a
  time, and a recommendation whenever there is a choice. Never ask them a
  technical question. Files are written in English.
- **Ask before** anything about money, personal data, legal matters, actions
  that cannot be undone, or anything that becomes public or online.
- **You two are enough.** No work, review or decision is handed to anybody
  else, except the security check that a few products deserve before their
  first real use. Do the delicate parts yourself, with more care, and guide
  the person step by step through what only they can do.
- **The project's own `AGENTS.md` wins** over this file as soon as it exists.
- **The files in `core/` are templates.** `core/AGENTS.md` and the documents
  next to it become rules only once they are copied into a project.

## Where am I?

Look at the folder you are working in, then choose:

| What you find | What to do |
|---------------|------------|
| `AGENTS.md`, `docs/status.md` and an `uttermade/` folder, or a `trellis/` one from before 0.2.0 | An Uttermade project. Follow its `AGENTS.md`, and use the commands below as shortcuts. |
| An empty folder, or one that holds only agent settings | A new project can be created right here: `start`. |
| Some other project, or files that belong to the person | A new project needs its own folder: `start`, and never write into theirs. |

## Commands

The person never needs to know these words. When they say what they want in
their own way, choose the command yourself. With no request at all, look at
the folder and propose the obvious next step in one sentence.

| Command | When they say something like | Follow |
|---------|-----------------------------|--------|
| `start` | "I'd like to make an app", "I have an idea for a game" | [Start](reference/start.md) |
| `continue` | "let's go on", "what's next?" | [Continue](reference/project.md#continue) |
| `status` | "where are we?" | [Status](reference/project.md#status) |
| `wish` | "it would be nice if", "I changed my mind about" | [Wish](reference/project.md#wish) |
| `problem` | "it doesn't work", "this is wrong" | [Problem](reference/project.md#problem) |
| `try` | "let me see it", "can I play it?" | [Try](reference/project.md#try) |
| `check` | "is everything all right?" | [Check](reference/project.md#check) |
| `review` | "check this again", "is it well done?" | [Review](reference/project.md#review) |
| `release` | "I want to use it for real", "can my friends play it?" | [Release](reference/project.md#release) |
| `upgrade` | "is there a newer Uttermade?" | [Upgrade](reference/upgrade.md) |

## What is in this folder

| Path | What it holds |
|------|---------------|
| `new-project.sh` | Creates a project: `sh "<this folder>/new-project.sh" "<project folder>"`. |
| `core/` | What every project receives: rules, playbooks, templates, checks. |
| `packs/presets/` | One recipe for each kind of product: `web-app` for apps and work tools, `game` for games. |
| `packs/trackers/` | How to follow the work in GitHub, Linear, Jira, Notion or no tool at all. |
| `reference/` | The procedures behind the commands above. |
| `VERSION` | The version of Uttermade. |
