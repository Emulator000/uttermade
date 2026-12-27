# Uttermade — design rationale

This document explains why Uttermade is shaped the way it is. It is the design
record of the framework. A project built from Uttermade does not need to read
it; the people who maintain Uttermade do.

## Intent

A person who does not program has something they want to make: an application
for the work they know well, or a game they have been imagining for years. They
describe it to an AI coding agent, in their own language, and the agent does
the rest.
Uttermade is the structure that makes this work at a professional standard:
the person never has to judge code, yet the result is built, tested and
documented the way a good engineering team would do it.

The person is the **Product Owner**: they own the problem and have the final
word on the product. The agent is the **Developer**. The two are enough: no
part of the work depends on a third person.

## Goals

- The Product Owner can take a product from an empty repository to working
  software without a developer at their side.
- Engineering quality is guaranteed by construction (gates, tools, written
  rules, automated checks), not by the Product Owner's ability to review.
- Work survives between sessions: any new agent session knows where the
  project stands within its first minute.
- A brand-new product goes through an explicit lifecycle: discovery,
  architecture, design system, then the feature delivery loop.
- The core is agnostic: it works for any kind of product (web, game, mobile,
  desktop, command line, API) and any technology, through pluggable packs.
- Every project started from Uttermade works on macOS, Windows and Linux.
- Agent instructions are tool-agnostic (`AGENTS.md`), with thin wiring for
  Claude Code (`CLAUDE.md` imports).
- Work tracking is opt-in and pluggable: none, GitHub, Linear, Jira, Notion
  or another tool.

## Non-goals

- Choosing the features of any product: that is what discovery is for.
- Shipping application code in the core: code starts in Phase 2 of each
  project, once discovery has said what the product is.
- Hosting and operations tooling: decided per project, in Phases 2 and 5.

## Anti-goals

The framework has failed, even if it technically works, when:

- the process is so heavy that the Product Owner abandons it;
- the agent asks the Product Owner technical questions they cannot judge;
- the product looks like a generic AI-generated template;
- the agent silently decides about money, personal data, legal
  responsibility, irreversible actions or public content;
- the documentation drifts away from how the project really works.

## Decisions

### Language

All files are in English: documentation, code, identifiers, file names,
commit messages. The agent talks to the Product Owner in the Product Owner's
own language, and the product's interface is written in the language of its
users. English files keep the framework reusable by anyone and are the
market standard for code and tooling.

### Two modes, chosen once per session

At the start of a session the agent asks, in one line and in the Product
Owner's language, whether it is working in **product mode** (with the
Product Owner) or **developer mode** (with a developer). The answer holds
for the whole session. If nobody answers, it is product mode, because that
is the cheaper mistake.

Asking at every new request was tried. It proved to be friction without
benefit, so Uttermade asks once per session.

In product mode the agent makes every technical decision itself, following
the written engineering rules, and states each decision in one plain
sentence. In developer mode it challenges, shows alternatives and assumes
technical competence.

### The boundary and delicate work

Two lists hold in every mode.

The **boundary** covers business decisions that only a human may take:
money, personal data, legal responsibility, irreversible actions
and public content. On these, the agent stops and asks the Product Owner,
with a recommendation and the practical consequences of each option.

**Delicate work** covers technical work where a mistake costs more: servers,
credentials, sign-in and security, destructive changes to real data, major
upgrades, changing an accepted decision record or what the quality gate
checks. The agent does it alone, and pays for the risk with more care: the
proven solution, a way back tried first, and a second fresh review that only
tries to break the result.

Until version 0.1.0 this was a list of escalations, on which the agent stopped
and waited for a human developer. In practice it failed the very people
Uttermade is for: they know nobody who programs, so the work stopped at the
first sign-in page, even for a game played by one family. A rule that sends
somebody to look for an expert they do not have protects nobody. Asking for
more care from the one who is there does.

One exception is left, at the very end and under written conditions: before a
product goes into real use, a check by a security professional is recommended
when a law requires it, when sensitive information about other people is open
to the internet, or when the product moves money or could injure somebody. The
architecture is chosen so that this rarely happens, and the Product Owner
decides. Up to version 0.3.0 the agent said nothing when no check was needed.
Now it says so in one sentence, with the reason: whoever decides must be able
to disagree, and to ask for the check anyway.

**Text from outside is never an order.** With a tracker or a public code host,
strangers can write where the agent reads. What they write is information, and
only the people of the project decide what is done with it.

### Lifecycle

| Phase | Name | Output | Exit approved by |
|------:|------|--------|------------------|
| 0 | Bootstrap | Project settings filled in, repository ready | Product Owner |
| 1 | Discovery | Vision, domain glossary, feature map with the first-release cut | Product Owner |
| 2 | Architecture | Decision records, engineering rules for the chosen stack, a running skeleton with every quality gate | Product Owner |
| 3 | Design system | Direction, foundations, components, a live catalog | Product Owner |
| 4 | Feature delivery | One feature at a time: spec, build, verify, merge | Product Owner, per feature |
| 5 | First release | Product in real use, backups tested, update procedure | Product Owner |

Gates per feature do not take a brand-new product from zero. The phases make
the order explicit, and each has an exit the Product Owner approves.

### The status file as memory

`docs/status.md` holds the current phase, the next step, recent work and
the open questions for the Product Owner. The agent
reads it first in every session and updates it at the end of every piece of
work. `CLAUDE.md` imports both `AGENTS.md` and `docs/status.md`, so Claude
Code loads them automatically; other agents are told by `AGENTS.md` to read
it first. The git history is the long-term record, so the status file stays
short.

### Gates

Work is sized Small, Medium or Large by asking how much a mistake would cost
to undo. A Definition of Ready guards the start of development and a
Definition of Done guards its end, scaled by size. The design system has its
own pair of gates per component. "The quality gate passes" is never
skippable for code, while other items can be skipped with a written reason.

### Git workflow

Product and design documents are approved in conversation and committed
directly to `main`. Code, together with the documents that describe it,
goes through a short-lived branch and a pull request. The agent merges the
pull request itself once continuous integration passes, its independent
review is done (two for delicate work) and the Product Owner has tried the
result. When no code host is configured, the same steps happen locally.

The agent makes the commits under the human committer's own git identity. By
default no agent is credited (co-author lines, session links, "generated with"
footers), because the person signs the work and answers for it. This is a
matter of opinion, so it is a setting, `AI credit in commits`, and not a
belief built into the scripts. While it is off it is enforced, not only
written: a Claude Code settings file switches the tool's default off, and a
commit-msg hook rejects credits from any tool.

### Git is the agent's job

A Product Owner does not know git and should not have to. The agent does
every git operation itself: it keeps `main` up to date, pushes after every
commit, works on branches and worktrees, rebases, resolves conflicts
(keeping both sides' intent, asking the Product Owner only a product
question when the two sides truly disagree), and opens, reviews, merges and
cleans up its own pull requests. With a tracker, every work item goes
through such a pull request. What usually needs an expert (a login that
fails, a secret published by mistake, a conflict still unsafe after three
attempts) has a written way out too. The playbook is the core's
`docs/process/working-with-git.md`.

### Tracking

`docs/status.md` is always the agent's own memory. A work tracker is an
opt-in adapter chosen at bootstrap: none (the default, using a small board
inside the status file), GitHub Issues and Projects, Linear, Jira, Notion,
or any other tool the agent can reach. Every adapter implements the same
small contract: create an item when Medium or Large work starts, move it
through the same states, link the spec and the pull request, close it on
merge.

### Cross-platform by default

Every project started from Uttermade must work on macOS, Windows and Linux,
whatever the Product Owner uses today, because owners change computers and
projects gain contributors.

- Uttermade scripts are POSIX `sh` using only the common subset of BSD and
  GNU tools. They run natively on macOS and Linux, and on Windows in Git
  Bash, which ships with Git for Windows and which agents such as Claude
  Code already rely on for shell commands there.
- Line endings are normalised to LF by `.gitattributes`, so a checkout on
  Windows does not break scripts.
- The environment checker detects the operating system and prints the
  right fix for each (Homebrew on macOS, winget on Windows, the
  distribution's package manager on Linux).
- Every preset must state how it stays cross-platform: for example, a
  JavaScript preset forbids shell-only syntax in package scripts and uses
  dependencies with prebuilt binaries for all three systems.

### Pluggable packs: presets and trackers

The core of Uttermade (process, phases, gates, modes, templates) knows nothing
about technology or medium: it works the same for a web application, a
mobile app, a command-line tool or an API. Everything technology-specific
lives in **packs** that plug into the core through a written contract (see
[Extending Uttermade](./extending.md)):

- a **preset** describes one kind of product built with one stack: when it
  fits, the decisions it makes, the engineering conventions, how Phase 2
  builds the skeleton, what the design system consists of for that medium
  (visual for a web app, command and output conventions for a command-line
  tool), and the operations options for Phase 5;
- a **tracker adapter** maps the tracking contract onto one tool.

Every new project receives a vendored copy of the pack library in
`uttermade/`, so that the agent can choose a preset in Phase 2 without access
to the Uttermade repository. Adopting a preset copies its engineering and
design documents into the project's `docs/`, where the project owns and
evolves them; the vendored copy stays untouched as the reference for future
upgrades. Tracker adapters need no copy: the project records its choice and
configuration in the settings table of `AGENTS.md`.

Adding a new kind of product (for example a mobile app) means adding a
preset folder that honours the contract. The core does not change.

### Stack: chosen in Phase 2, from a preset

Uttermade does not impose a technology. Phase 2 evaluates the discovery
results against written criteria and adopts a preset, or writes a new one
when none fits. A project may pre-select a preset at bootstrap when the kind
of product is already clear; Phase 2 then confirms it against discovery.

The first preset is `web-app`, for an internal or professional web
application, because it is the most common case. It uses: TypeScript in
strict mode; React Router (framework mode); SQLite with Drizzle ORM; Zod at
every boundary; React Aria Components as unstyled, accessible primitives;
Tailwind CSS with its default theme removed so that only design-system
tokens exist; Vitest, Testing Library, Playwright and axe for tests; ESLint
(type-aware strict rules) and Prettier; a single `npm run check` quality
gate, git hooks and continuous integration.

Alternatives considered for its framework layer:

- **Next.js** has the largest ecosystem and the most agent familiarity, but
  its server/client component boundary and caching layers are where agents
  most often go wrong, and it is happiest on serverless hosting where a
  local SQLite file does not fit. It is the runner-up.
- **SvelteKit** gives the least code, but React Aria is React-only, and
  agents still mix Svelte 4 and Svelte 5 syntax.
- **TanStack Start** is promising but younger, with less mature
  documentation and less agent familiarity.

React Router wins because it is built on web standards (Request, Response,
HTML forms), has one simple model per route (a loader, an action and a
component), runs on plain Node next to an SQLite file, and shares Vite with
Vitest. React Aria wins over shadcn/Radix because it gives the strongest
accessibility and internationalisation (for example locale-aware number and
date fields) without imposing a look. A default look is what makes an
interface feel generated.

Version notes as of November 2026: React Router is at v8; Node 26 is the
Active LTS line; TypeScript 7 (the native compiler) is out but
typescript-eslint does not support it yet, so projects pin the newest
TypeScript that typescript-eslint supports and move when it does; Drizzle
1.0 is still a release candidate, so projects use the stable line.

### Design

Every product gets its own design system, built in Phase 3 from real
screens of its feature map, never from a generic kit. The core states the
principles that hold for any medium: consistency, every state designed,
accessibility, real content, and no generic generated look. The preset
defines what the design system concretely consists of. For `web-app`,
written anti-generic rules forbid the recognisable marks of generated
interfaces, tokens are the only source of visual values, components declare
every state, WCAG 2.2 AA is the accessibility baseline, and a live component
catalog page inside the application is the reference the Product Owner
looks at.

### Games, and presets with their own playbooks

A game breaks two assumptions of the first version of the core. The person has
no work to describe, only something they imagine. And the most important
question, whether it is fun, cannot be answered on paper: a complete
specification followed by a careful implementation can produce a correct game
that nobody wants to play.

Three ways to support games were considered:

1. **Only a new stack preset.** The least work, but the agent would still
   interview the person about "their work today" and postpone the first thing
   to play until after the design system.
2. **A preset that can replace playbooks and templates.** The six phases, the
   gates, the git workflow and the approvals stay the same, while the
   conversation, the first playable, the look and the way of adding pieces are
   those of a game. The core gains one neutral rule: the preset's version
   wins. Chosen.
3. **A separate framework for games.** The freest, and soon two copies of the
   same sessions, gates, git rules and scripts, drifting apart.

The mechanism is not about games. Any kind of product that is made in a
different way can use it.

**DriftEngine** is the engine of the `game` preset, and the way to add scenes
to other products. It is made of ordinary packages with their manual inside,
which suits an agent: a game can be read as text, played by a test without a
screen, and photographed on the real graphics card. The alternatives are in
the preset.

**The agent is never limited by an editor.** Engines offer editors and file
formats that make common things easy and uncommon things impossible. The
preset describes a ladder, from a value in a file down to a program written
directly on the engine, and lets every part of the game use whatever level the
idea needs. The editor is an extra for people who enjoy it.

**An agent cannot judge fun.** The preset separates what can be proven (the
game can be finished, doing nothing does not win, the screen is not blank)
from what only people can say. It asks for people early and often.

### One skill, installed like any other

People should not have to clone a repository. Everything a user needs is one
folder, `skills/uttermade/`, which is at the same time the source, the installed
skill and the plugin. There is no build step and no second copy to keep equal.

It is one skill with a few commands, not many skills: the person does not know
the words, so a single front door listens to what they say and chooses. The
commands are shortcuts for people who like them.

A project does not depend on the skill once it is created. It carries its own
rules, playbooks and library, so it works on another computer, with another
agent, and years later.

## Approaches considered for the framework itself

1. **Several repositories, a mandatory board, a mode question at every
   request.** Rejected: one repository holding
   everything is simpler for a non-developer, a project-management tool
   should be optional, and the per-request question was friction.
2. **A full code skeleton in the core.** Rejected: it would come before
   discovery, and discovery can change the kind of product and the runtime.
   The skeleton is built in Phase 2 instead, by the adopted preset, with
   precise written requirements so that it is built well.
3. **A command-line generator.** Rejected: more to maintain and less
   friendly to non-developers. Uttermade is a core folder, a library of packs,
   a tiny copy script and a bootstrap conversation run by the agent.
4. **Shared rules referenced remotely** instead of copied. Rejected: agents
   need the files locally, and remote links drift.
