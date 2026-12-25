# Glossary

This glossary explains, in plain language, the technical words that appear
in the project's documents and conversations. It is written for someone who
has never programmed. The entries are not in alphabetical order: each one
relies only on words explained before it.

## Working together

### Product Owner

The person who owns the product: they decide what it must do and for whom,
and they are the only one who can confirm that a result is right. They do
not need to program.

### Developer

Whoever builds the product technically. It can be a person, several people
or an AI agent. In this project it is the agent.

### Agent

An AI program that can read and write files and run commands, and that
works on the project by talking with the Product Owner. It follows the rules
written in the project, starting from `AGENTS.md`.

### Session

One sitting of work with the agent, from opening the project to closing it.
At the start of each session the agent reads the status file, so it knows
where the previous session stopped.

### Product mode and developer mode

The two ways the agent works. In product mode it talks with the Product
Owner, makes the technical decisions itself and explains them in one plain
sentence. In developer mode it talks with a developer and discusses the
technical options openly.

### Delicate work

Work where a mistake would be costly, for example letting people sign in, or
changing real data. The agent prepares a way back first, and has it checked
twice.

### Phase

One of the six stages a product goes through, from an empty folder to real
use: bootstrap, discovery, architecture, design system, feature delivery
and first release.

## Describing what to build

### Specification (spec)

A short document that says exactly what a feature must do and how to check
that it does it. It is written before building anything.

### Acceptance criteria

The list of behaviours, inside a spec, that must be true for a feature to
be accepted. Each one can be checked as true or false by looking at the
product.

### Edge case

An unusual situation a feature must still handle well: an empty list, a very
long name, a missing piece of information, two people changing the same
thing.

### MVP and first release

MVP stands for Minimum Viable Product: the smallest version of a product
that already works and is useful to real people. The first release is the
moment that version goes into real use.

### Decision record

A short document that records an important decision: the situation, the
options considered, the choice and its consequences. It exists so that the
same decision is not argued again months later by people who forgot why it
was taken.

## Keeping the work safe

### Repository

The folder that holds all the files of the project together with their full
history: every saved version is kept, so it is always possible to see what
changed and to go back.

### Commit

One saved step in the repository's history: a group of changes with a short
description of what they do and why. Commits are kept forever.

### Branch

A separate line of work inside the repository. Changes are made on a branch
so that the main version, called `main`, stays untouched until they are
ready and checked.

### Pull request

A request to bring the changes of a branch into `main`. Before it is
accepted, the changes are checked automatically and reviewed.

### Merge

Bringing the changes of a branch into `main`, once the pull request is
approved. From that moment they are part of the product.

### Code host

The online service that keeps a copy of the repository and handles pull
requests, for example GitHub or GitLab.

### Automated test

A small program that checks automatically that a part of the product
behaves as expected. Tests run in seconds, many times a day, so a mistake is
noticed as soon as it is made.

### Quality gate

The single command that runs every automatic check of the project: the
tests, and the tools that look for mistakes in the code. Nothing is
considered finished until it passes.

### Continuous integration (CI)

A service of the code host that runs the quality gate automatically on
every pull request, on a clean computer, so that "it works on my machine"
is never enough.

### Bug

A mistake that makes the product behave differently from what it should.
When a bug is found, the agent first writes a test that shows it, then fixes
it, so the same bug cannot come back unnoticed.

### Regression

Something that used to work and stopped working after a change. Automated
tests exist mainly to catch regressions.

### Refactoring

Changing how the code is organised inside, to make it clearer or easier to
change, without changing what the product does.

## How a product is built

### Framework and library

Ready-made building blocks for software. A library solves one specific
problem; a framework gives the overall structure the product is built in.

### Dependency

A library or framework the product relies on. Each one is a piece of
someone else's work the project trusts, so they are chosen with care.

### Stack

The set of technologies a product is built with: the programming language,
the framework, the database and the main tools.

### Preset

A ready-made, tested recipe for one kind of product (for example a web
application), with its stack and its rules. In Phase 2 the agent adopts the
preset that fits the product.

### Frontend and backend

The frontend is the part of a product that people see and touch: screens,
buttons, forms. The backend works behind the scenes: it applies the rules
and stores the information.

### API

A set of agreed rules that lets two programs, or two parts of the same
product, exchange information in an orderly way.

### Database

The organised store where the product keeps its information, so that it is
still there when the product is closed and opened again.

### Migration

A controlled change to the structure of the database, for example adding a
new kind of information. Migrations on real data are always preceded by a
backup.

### Backup

A copy of the product's data kept somewhere else, so it can be restored if
something goes wrong. A backup counts only once restoring it has been
tested.

### Environment

A copy of the product used for a specific purpose: the local one on the
developer's computer for building and trying changes, and the real one,
called production, used by real people.

### Deploy

Making a new version of the product available in an environment, usually
production, in place of the previous one.

## How a product looks

### Design system

The complete set of rules and ready-made pieces that give a product a
consistent look and behaviour: colours, type, spacing, components and the
way the product writes.

### Design token

A named design value, such as a colour or a spacing, defined once and used
everywhere. Changing the token in one place updates every screen that uses
it.

### Component

A reusable piece of the interface, such as a button, a form field or a
table, built once and used on every screen that needs it.

### Accessibility

Making the product usable by everyone, including people who see poorly,
use only a keyboard, or rely on software that reads the screen aloud.

### WCAG

The Web Content Accessibility Guidelines: the international rules for
accessibility. The "AA" level is the standard most serious products follow.

### Contrast ratio

A number that says how easy it is to tell two colours apart, usually a text
and its background. The higher it is, the easier the text is to read; WCAG
sets the minimum.

### Responsive

Able to adapt to the size of the screen, so that the same product stays
usable on a phone, a tablet and a large monitor.

## Tracking the work

### Tracker

A tool that lists the pieces of work and their state, such as GitHub
Issues, Linear or Jira. It is optional: without one, the status file keeps a
small work board.

### Work item

One entry in the tracker or in the work board: a feature, a bug, a
deliverable, with its state.
