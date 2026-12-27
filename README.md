# Uttermade

**Make real products by talking to your AI agent: the app your work is
missing, a tool for your club, a game you keep imagining. You bring the idea.
It brings the team.**

Uttermade is an open source skill for AI coding agents such as Claude Code,
Codex and Cursor. It is made for people who do not program. You describe what
you want in your own language, answer one question at a time, and try the
result as it grows. Behind the conversation, the agent works the way a good
team does: it listens before it builds, shows you something early, designs,
tests, reviews, and keeps a memory of where you are.

An agent on its own will happily build the wrong thing very fast. Uttermade
gives it a method.

## Install

Pick the line for your agent, and run it once.

| Agent | How |
|-------|-----|
| Claude Code, in a terminal | `/plugin install uttermade --marketplace Emulator000/uttermade` |
| Codex, Cursor, Gemini CLI and many others | `npx skills add Emulator000/uttermade` |
| The Claude apps, for a first conversation | Add it from [Claude's directory](https://claude.ai/customize/plugins/id/d160a854-5182-42b3-b1b1-ce87f4ee93aa%40anthropic-plugin-directory?via=directory) |
| By hand | Download the archive from the latest release, and put its `uttermade` folder where your agent keeps its skills |

Not used to terminals? [uttermade.design/start](https://uttermade.design/start)
explains every step, with one message that works in any agent.

Then open an empty folder with your agent, and say what you would like to
make:

> I'd like an app to organise the volunteers of our food bank.

> I have an idea for a game where you are the last lighthouse keeper.

That is all. The agent asks the rest. Another day, open the same folder and say:

> Hello! Where were we?

## What happens then

| | For an app | For a game |
|---|------------|------------|
| 1 | You talk about the work it must help with, through a real example. | You talk about the moment you imagine, not about genres. |
| 2 | A first empty version runs on your computer and checks itself. | You play a rough version in plain shapes, and it changes until it is fun. |
| 3 | You choose a look among directions you can see. | You choose a look and a sound among directions you can play. |
| 4 | It grows one feature at a time, and you try each one. | It grows one piece at a time, and stays playable from start to finish. |
| 5 | You use it for real, with backups that have been tested. | Your players get a link, or an app. |

You decide, at every step. The agent never asks you a technical question, and
never decides alone about money, personal data, legal matters, anything that
cannot be undone, or anything that becomes public.

## What it can make

| Preset | For | Made with |
|--------|-----|-----------|
| [`web-app`](skills/uttermade/packs/presets/web-app/preset.md) | Applications and work tools used in a browser, with their own data. Can include 3D and 2D scenes. | TypeScript, React Router, SQLite, React Aria, Tailwind CSS |
| [`game`](skills/uttermade/packs/presets/game/preset.md) | Games in 2D and 3D, of any genre, for browsers, computers and phones. | TypeScript, [DriftEngine](https://driftengine.dev) |

When no preset fits, the agent chooses and writes down the right technology for
your product. A game is never cut down to what an editor or a template can do:
if the idea needs it, the agent writes that part from scratch.

## Updating

Uttermade does not update by itself. Ask your agent:

> Is there a newer Uttermade on GitHub?

It looks, tells you what is new, and asks before it changes anything. A project
keeps its own copy of the rules, and the agent brings that up to date too.

If you prefer to do it yourself:

| Installed with | Update with |
|----------------|-------------|
| `/plugin install` in Claude Code | `claude plugin marketplace update uttermade`, then `claude plugin update uttermade@uttermade`. Or switch on auto-update once: `/plugin`, Marketplaces, `uttermade`. |
| `npx skills add` | `npx skills update uttermade` |
| The message on "Start here", or by hand | Replace the `uttermade` folder with the one in the [latest release](https://github.com/Emulator000/uttermade/releases/latest) |

Then ask the agent to upgrade your project. The plugin in Claude's directory is
updated by Claude Code.

## Good to know

- **It is yours.** Your project is an ordinary folder with ordinary files. It
  works without Uttermade, on macOS, Windows and Linux, and any developer can
  take it over.
- **It costs nothing.** You need an AI coding agent, which has its own price.
- **It collects nothing.** No account, no tracking, no server.
- **You don't need a developer.** The agent does the hard parts too, such as
  sign-in, hosting and backups, and guides you one step at a time through what
  only you can do, like creating an account.
- **It has limits.** An agent makes mistakes. Uttermade makes it test its work,
  prepare a way back, and have the delicate parts attacked by a second agent
  before you rely on them. In a few cases, such as health records on the
  internet, it recommends one professional check, at the very end, and you
  decide. And no agent can tell you whether a game is fun: that is why it
  keeps asking you to play.

## Commands

You never need them, because plain words work. If you like shortcuts, call the
skill with `start`, `continue`, `status`, `wish`, `problem`, `try`, `check`,
`review`, `release` or `upgrade`.

## For developers

The people who use Uttermade do not need you, and their projects never wait for
you. If you want to work on one, read its `AGENTS.md` and tell the agent that
you work on the code: it changes its way of talking.

Work can be followed in [GitHub](skills/uttermade/packs/trackers/github.md),
[Linear](skills/uttermade/packs/trackers/linear.md),
[Jira](skills/uttermade/packs/trackers/jira.md),
[Notion](skills/uttermade/packs/trackers/notion.md),
[another tool](skills/uttermade/packs/trackers/other.md), or
[none at all](skills/uttermade/packs/trackers/none.md).

To understand how Uttermade is made, or to add a preset, start from the
[design rationale](docs/rationale.md), [Extending Uttermade](docs/extending.md)
and [Contributing](CONTRIBUTING.md). What changed is in the
[changelog](CHANGELOG.md).

## Licence

[Apache-2.0](LICENSE). What you make with Uttermade is yours: the files it
copies into your project carry no obligation at all (see [NOTICE](NOTICE)).
