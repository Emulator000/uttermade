# {{PROJECT_NAME}}

{{PROJECT_SUMMARY}}

> 🧭 **Where are we?** The current phase and the next step are always in
> [`docs/status.md`](docs/status.md).

## 👋 Working on this project

**If you are the Product Owner**, open this folder with your AI coding agent
(for example Claude Code) and write to it in your own language, the way you
would talk to a colleague. The agent knows where the project stands, asks
the questions it needs, one at a time, and does the engineering, including
saving and publishing every change. You decide what the product does; it
never asks you to judge code or to use git.

**If you are a developer**, read [`AGENTS.md`](AGENTS.md) first, then tell
the agent you are working in developer mode. The project does not wait for
you: everything you do not take on, the agent does.

## 🗺️ How the work is organised

| | Phase | What happens |
|---|-------|--------------|
| 🌱 | 0. Bootstrap | The project is set up. |
| 🔍 | 1. Discovery | The agent interviews the Product Owner and writes down what the product is. |
| 🏗️ | 2. Architecture | The technology is chosen and a first small version runs and checks itself. |
| 🎨 | 3. Design system | The look, the components and the writing style are designed. |
| 🚀 | 4. Feature delivery | Features are specified, built, verified and merged one at a time. |
| 📦 | 5. First release | The product goes into real use, with backups and updates. |

## 📁 What's inside

```
AGENTS.md            rules for agents and people (start here as a developer)
CLAUDE.md            loads AGENTS.md and the status into Claude Code
docs/status.md       where the project stands right now
docs/process/        how we work: modes, sessions, gates, specs, glossary
docs/phases/         one playbook per phase
docs/product/        vision, domain glossary, feature map, feature specs
docs/design/         the design system
docs/engineering/    engineering rules, stack, implementation plans
docs/decisions/      decision records
docs/templates/      templates for all of the above
scripts/             documentation, commit and environment checks
uttermade/             the vendored Uttermade pack library (do not edit)
.claude/             settings and helper agents (reviewer, newcomer)
```

## 🛠️ Useful commands

| Command | What it does |
|---------|--------------|
| `sh scripts/doctor.sh` | Checks that this computer has every tool the project needs. |
| `sh scripts/check-docs.sh` | Checks that the documentation is consistent. |

From Phase 2, the application's own commands are listed in
`docs/engineering/stack.md`.

## 💻 Platforms

The project works on macOS, Windows and Linux. On Windows, run the scripts
from Git Bash, which comes with Git for Windows; from PowerShell, use
`& "$env:ProgramFiles\Git\bin\sh.exe" scripts/doctor.sh`.

## 🌱 Built with Uttermade

This project was started from Uttermade {{UTTERMADE_VERSION}}, a framework
that lets a non-developer build real software with an AI agent while keeping a
professional engineering standard. See
[`uttermade/README.md`](uttermade/README.md).
