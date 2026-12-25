# Engineering

These rules hold for any technology. They are written for developers and
for the agent; the Product Owner never needs to read them, because the agent
applies them in every mode. The stack-specific conventions and commands
live in `stack.md`, written in [Phase 2](../phases/2-architecture.md) from
the adopted preset.

## Architecture

- **A functional core in a thin shell.** The rules of the domain
  (calculations, validations, decisions) live in plain modules that do not
  know about the screen, the database or the network. The outer shell
  (routes, screens, storage, outside services) is thin and calls the core.
  The core is where most tests live, and it is easy to test because it has
  no side effects.
- **Modules by feature, not by technical layer.** Code that changes together
  lives together. A feature's screen, logic and storage sit close to each
  other instead of being spread across "all screens" and "all models"
  folders.
- **One way to do each thing.** When the codebase already has a pattern for
  something, follow it. A second pattern needs a decision record.
- **No speculative generality.** Build what the current specs need. A layer,
  a setting or an abstraction "for later" is added later, when a spec needs
  it.

## Types and boundaries

- The strictest settings the language offers are on, and the code passes
  them without exceptions.
- **Parse, don't trust.** Every piece of data that enters from outside (a
  form, a file, an outside service, the database) is validated against a
  schema at the boundary and becomes a typed value. Inside, the code trusts
  its types.
- Impossible states are made unrepresentable: prefer precise types to
  loose ones and flags that can contradict each other.
- Domain names come from the [domain glossary](../product/README.md): one
  English name per concept, used everywhere.

## Tests

- **Test first** for domain logic and bug fixes: the test is written, seen
  failing, then the code makes it pass.
- **Every acceptance criterion** of a spec has at least one automated test,
  at the level that proves it (domain test, integration test, or end-to-end
  test through the real interface).
- **Every bug fix** starts with a test that reproduces the bug.
- Tests use invented data, never real personal data.
- Tests are deterministic: no dependence on the current date, the network or
  the order of execution unless controlled.

## Data

- Changes to the data structure are **migrations**: versioned, reviewed,
  forward-only, never edited once applied.
- Before a migration touches real data, a backup is taken and its restore
  is proven. Destructive changes to real data are
  [delicate work](../process/agent-modes.md#delicate-work).
- Data that must never be lost is protected by the backups described in
  `docs/engineering/operations.md` from Phase 5.

## Dependencies

- Prefer the platform and the standard library. Add a dependency only when
  it saves real work and is widely used, actively maintained, compatibly
  licensed (MIT, Apache-2.0, BSD, ISC or similar) and works on macOS,
  Windows and Linux.
- Significant dependencies (a framework, a database, anything at the core)
  are recorded in a decision record. Replacing one is delicate work.
- Versions are pinned through the lockfile. Updates happen deliberately,
  with the quality gate; major upgrades are delicate work.

## Security

- No secrets in the repository: they live in an ignored `.env` file,
  described by a committed `.env.example`.
- Every input is validated on the side that trusts it (for a web product,
  the server), whatever the interface already checks.
- The product asks for the least access it needs, and gives each user the
  least access they need.
- Sign-in, permissions and anything security-sensitive are delicate work.
  Never write your own way to store passwords, sign people in, encrypt or
  take payments: use a maintained library or service, as its documentation
  shows.

## Cross-platform

The project works on macOS, Windows and Linux. Scripts are POSIX `sh`, run
on Windows through Git Bash; line endings are LF; paths are never hard-coded
with one system's separators; every documented command works on all three
systems, or the document gives the equivalent for each.

## The quality gate

One command runs every automatic check: formatting, the static checks of
the language, the tests. Its name is in `stack.md`. It passes locally before
a pull request is opened, and again in continuous integration before the
merge. It is never weakened to let a change pass (disabling a check, skipping
a test, lowering a threshold). When a check itself is wrong, correcting it is
delicate work.

## Review

Every change to code gets an independent review before the merge, by a
fresh reviewer that did not write it, given the spec, the plan, the change
and these rules. The review looks for defects and broken rules; style is the
tools' job.

## Language

Code, identifiers, comments, commit messages and these documents are in
English. The text people read in the product is in the users' language, and
the domain glossary maps the two.
