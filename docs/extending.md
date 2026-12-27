# Extending Uttermade

Uttermade has a technology-agnostic **core** and a library of **packs** that
plug into it. This guide explains how to add a pack, how Uttermade is
versioned, and how projects upgrade.

## The two kinds of pack

- A **preset** describes one kind of product built with one stack. Its
  contract (required files, required sections, how adoption copies it into
  a project, the rules for its documents) is in
  [`skills/uttermade/packs/presets/README.md`](../skills/uttermade/packs/presets/README.md).
- A **tracker adapter** maps the tracking contract onto one tool. Its
  contract is in [`skills/uttermade/packs/trackers/README.md`](../skills/uttermade/packs/trackers/README.md).

The contracts live inside the pack library on purpose: every project
vendors the library as `uttermade/`, so the agent in a project can read them
without access to this repository.

## Adding a preset

1. Create `skills/uttermade/packs/presets/<name>/`, with a lowercase
   kebab-case name that says what it builds (`web-app`, `game`, `mobile-app`,
   `cli-tool`).
2. Write the five required files and any optional ones, following the
   contract. Bring your own playbooks, templates or rules only when this kind
   of product is really made in a different way, as `game` does. Start from an existing preset to keep the same structure and
   tone.
3. Make the preset honest about its limits: "Does not fit when" matters as
   much as "Fits when".
4. Write `scaffold.md` so that an agent can build the walking skeleton
   without asking anything, and so that its acceptance checks prove the
   skeleton is right on macOS, Windows and Linux.
5. Remember that `engineering.md`, `rules.md` and the files in `design/` and
   `guides/` are copied into projects: they contain no relative links.
6. Add the preset to the index in `skills/uttermade/packs/presets/README.md`.
7. Run `sh scripts/check.sh`. It verifies the contract and the links.
8. Try the preset end to end: generate a project, adopt the preset, build the
   skeleton, and run its acceptance checks. Every command and every line of
   code in `scaffold.md` has been run by somebody before it is written down.

## Adding a tracker adapter

1. Create `skills/uttermade/packs/trackers/<name>.md` with the six required sections, in
   order.
2. Prefer official access: the tool's own MCP server or command-line tool.
   Authentication always goes through the tool's own login; an adapter never
   contains credentials.
3. Add it to the index in `skills/uttermade/packs/trackers/README.md`.
4. Run `sh scripts/check.sh`.

## Changing the core

The core (`skills/uttermade/core/`) is copied into every new project, which then owns its
copy. Changes to the core reach existing projects only through an upgrade,
so they are made with care:

- keep it agnostic: no technology, no medium, no project names;
- keep `AGENTS.md` short enough to be read at every session;
- remember that `skills/uttermade/core/CLAUDE.template.md` becomes `CLAUDE.md` in projects:
  it is stored under another name so that Claude Code does not load it
  while someone works on Uttermade;
- keep every illustrative example domain-neutral, so that it does not bias
  discovery;
- when a rule changes, check every document that repeats or links it;
- run `sh scripts/check.sh` before committing.

## Changing the skill

`skills/uttermade/` is what people install, so it holds everything a user needs
and nothing else. `SKILL.md` is the front door: it decides what to do and
points to `reference/` for the procedures. It never repeats a rule that lives
in the core, because two copies drift apart. The two helper agents live in
`core/.claude/agents/`, so that every project receives them, and
`.claude-plugin/plugin.json`, inside the skill's folder, points to the same
files. That folder is also the plugin, and it travels alone: `LICENSE` and
`NOTICE` in it are copies of the ones of the repository, and the self-check
fails when they differ.

## Versioning

Uttermade follows semantic versioning. The version is in
`skills/uttermade/VERSION`, is repeated in
`skills/uttermade/.claude-plugin/plugin.json`, and is described in
`CHANGELOG.md`:

- **major** when a contract changes incompatibly: the settings keys, the
  placeholders, the phase names, the preset or tracker contract;
- **minor** when something is added: a preset, an adapter, a new section;
- **patch** for corrections that change no contract.

### The plugin in the Claude Directory

`claude-plugin/` is a second, small plugin, for people who look for Uttermade in
Claude's own directory. Without the "Verified" status, the directory takes only
text: no scripts, and not even words that belong to commands, set-up files or
programs. So it holds the first conversation of the method in plain words, and
leads to the page where the complete Uttermade is added. `scripts/check-directory.sh`
knows the refused words, and runs with every self-check.

It has a version of its own, in its `plugin.json`. Every new version is read
again by the directory, and an update has a stricter rule than a first version:
while the plugin has links, any change of its text is refused, also a harmless
one. Then only an appeal or a plugin without links gets through. The links lead
people to the complete Uttermade, so leave its text alone unless it is worth
that. The folder and the repository of a listing cannot be changed later.

## How a project upgrades

A project records its Uttermade version in `uttermade/VERSION` and in the
settings table of `AGENTS.md`. To upgrade, install the new version of the
skill and ask the agent to upgrade the project. The procedure it follows is in
[`skills/uttermade/reference/upgrade.md`](../skills/uttermade/reference/upgrade.md).
In short: the vendored `uttermade/` folder is replaced as a whole, because it
is never edited; what changed in the core is brought into the project's own
documents by hand, because the project may have adapted them.

## Making a release

1. On a branch, set the new version in `skills/uttermade/VERSION` and in
   `skills/uttermade/.claude-plugin/plugin.json`, and write its entry in
   `CHANGELOG.md`, in the words of the people who will use it.
2. `sh scripts/check.sh` must end with `Uttermade is consistent.` It fails when
   the two versions differ or the changelog has no entry.
3. Merge, then tag the merge commit: `git tag -a v<version> -m "v<version>"`,
   and push the tag.
4. The `release` workflow runs the self-check again, then publishes a GitHub
   release with that changelog entry and an archive of the skill, for people
   who install it by hand.
