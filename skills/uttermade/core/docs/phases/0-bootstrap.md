# Phase 0: Bootstrap

## Goal

Turn a freshly created Uttermade project into this project: its name, its
settings and its first rules recorded, the computer checked, the first
commit made. It takes one short conversation.

## Inputs

A folder created from Uttermade, with `{{...}}`-style placeholders still in
`AGENTS.md`, `README.md` and `docs/status.md`.

There are two ways to arrive here, and the steps are the same:

- **From Uttermade itself.** Someone asked for a new product through the
  Uttermade skill, or opened the Uttermade repository with an agent. The agent
  there runs the conversation below, creates the folder with
  `new-project.sh`, and then fills it in.
- **Inside the new folder.** The folder was created with `new-project.sh` or
  from a copy of the core, and the agent finds the placeholders on its first
  session. It runs the conversation here.

## Steps

### 1. The conversation

When the person is the future Product Owner, the conversation runs in
**product mode** (see [Product mode and developer mode](../process/agent-modes.md)):
no technical question is put to them. The agent asks about their product
and their situation, recommends, and takes the technical decisions itself.

The person came to talk about an idea, so the road to it is short: **at most
three questions**, one at a time, in the language they write in, skipping
whatever they already answered.

1. **The product**, with one question: what they would like to make. If their
   first message already says it, play it back in one sentence and ask nothing
   more. This becomes the project summary. Who it is for, how it will be used
   and what it must do are for discovery, which comes right after.
2. **Who owns it**, only when something suggests that they are preparing the
   project for someone else. In that case the rest is about the Product
   Owner, and names are never written into files.
3. **Its name.** Propose a working name taken from their own words, and say
   that it can change. The folder and code name derived from it are ASCII,
   lowercase and kebab-case (accents removed, spaces turned into hyphens);
   show it only when a new folder is created.

Three other things matter, but mean little to somebody who has not started
yet. Do not ask about them now. Take the safe default, say it in one sentence
in the play-back, and list the question about the safe copy under "Open
questions for the Product Owner" in the status file, to be asked **at the end
of Phase 1**. When the person has already spoken about one of them, or is a
developer preparing the project, settle it now.

| Matter | Default | What to ask at the end of Phase 1 |
|--------|---------|-----------------------------------|
| **A safe copy of the work** | `none`: only on this computer | Explain in plain words that the project can keep a private copy online, so that nothing is lost if the computer breaks. Recommend a private repository on GitHub (a free account is enough); GitLab is equally good if they already use it. Creating the account is done by the person, with your guidance. Creating the repository is an outward-facing action: only after an explicit yes, and always private. |
| **Existing tools** | `none` | Nothing, unless they mentioned a tool where they follow their work. Then use its adapter in `uttermade/trackers/` and record its configuration. |
| **Sensitive information** | None, unless the description says otherwise | Discovery covers it. When the product clearly holds information about real people, even only their names, write a rule about it now under "Project-specific rules" in `AGENTS.md`, and a stricter one for money, health, minors or legal matters. You may name the regulation that probably applies as a point to verify, never as legal advice. |

Three more things are never asked. The agent decides them:

- **The language for conversations** comes from how the person writes; it
  is confirmed in the play-back.
- **The Product Owner's computer**: detect it with `uname -s` when the
  Product Owner is the person in front of you; when someone prepares the
  project for them, ask which computer the Product Owner uses.
- **A preset**: read the index in `uttermade/presets/README.md`, and
  pre-select a preset when the description leaves no doubt about the kind of
  product. Its own "Fits when" and "Does not fit when" sections say what
  counts as a doubt. Pre-selecting matters most for a preset with its own
  playbooks (a `phases/` folder), because they start from discovery. When in
  doubt, leave `none`: Phase 2 decides after discovery.

### 2. Play back

Summarise the answers and the defaults in a few sentences, in the person's
language, and ask for confirmation before creating or changing anything. For
example: "I will prepare everything in this folder. For now it stays only on
this computer; when there is something worth protecting, I will propose a
private copy online."

### 3. Filling in

1. Replace every placeholder. These are the keys:

   | Placeholder | Where | Value |
   |-------------|-------|-------|
   | `{{PROJECT_NAME}}` | `AGENTS.md`, `README.md` | The name |
   | `{{PROJECT_SUMMARY}}` | `AGENTS.md`, `README.md` | The product, in English, in two or three sentences |
   | `{{PO_LANGUAGE}}` | `AGENTS.md` | For example `Spanish` |
   | `{{PO_PLATFORM}}` | `AGENTS.md` | `macOS`, `Windows` or `Linux` |
   | `{{CODE_HOST}}` | `AGENTS.md` | `none`, unless a safe copy was already chosen: `github` or `gitlab` |
   | `{{TRACKER}}` | `AGENTS.md` | `none`, or the name of the adapter |
   | `{{UTTERMADE_VERSION}}` | `AGENTS.md`, `README.md`, `docs/status.md` | The content of `uttermade/VERSION` |
   | `{{BOOTSTRAP_DATE}}` | `docs/status.md` | Today, as `YYYY-MM-DD` |

2. Complete the settings table: `Tracker configuration`, and `Preset` when
   one was pre-selected (its folder name as the value, "pre-selected at
   bootstrap, confirmed in Phase 2" as the note). When the pre-selected preset has a
   `rules.md`, copy the rules in it under "Project-specific rules" in
   `AGENTS.md`, in place of the paragraph that says there are none, so that
   every session loads them.
3. When a code host was chosen, connect it. When the repository already
   exists, add it as `origin`. When it does not, and the person has said
   yes, create it as private, for example with
   `gh repo create <owner>/<name> --private --source . --remote origin` on
   GitHub.
4. Run `sh scripts/doctor.sh`. For each failing check, explain in plain
   words what is missing and offer to install it; installing software on the
   Product Owner's computer needs their agreement. When git does not know
   who is committing, ask for the name and email to sign their work with:
   explain that it labels the saved versions as theirs, and that it is
   stored in the computer's git settings, never in the project's files.
   When git cannot reach the remote, guide the person through the code
   host's own login (with GitHub: `gh auth login`, then `gh auth setup-git`).
5. Run `sh scripts/check-docs.sh`. It must end with `All good.`: a remaining
   placeholder means a step was missed.
6. Only now update `docs/status.md`: Phase 0 done, Phase 1 next, the
   recently done list, and any open question from the conversation. When the
   bootstrap ran from Uttermade itself, for a folder that somebody will open
   later, write the next step so that it applies once the person in front of
   the agent is confirmed as the Product Owner. Either way the next step is:
   explain in two or three plain sentences what discovery is, and, after
   their agreement, ask the opening question of the discovery playbook that
   applies (the preset's own, when it has one).
7. Commit with the message `chore: bootstrap project from Uttermade` (the
   commit-msg hook installed by `new-project.sh` keeps agent credits out),
   then push with `git push -u origin main` when a code host is configured.
   `.gitignore` leaves out the Uttermade skill when it is installed in this
   folder. Other skills that were already there are committed with the rest.

### 4. Handing over

Tell the Product Owner, in their language, what was set up and what
discovery is: a series of conversations in which the agent asks about their
idea, one question at a time, and writes down what the product must be.

- **Inside the new folder**, offer to start discovery right away.
- **From Uttermade itself**, when the project was created in the folder the
  agent is already working in, offer to start discovery right away too. When
  it is another folder, tell them where the project is and how to open it in
  the agent they use: in a desktop application, open the folder
  from the application; in a terminal, `cd "<path>"`, then the agent's
  command (for example `claude`). In the new folder they simply say hello,
  and the agent there continues. If the person prepared the project for
  someone else, tell them what to hand over to the Product Owner.

## Outputs

- `AGENTS.md`, `README.md` and `docs/status.md` with every placeholder
  replaced and the settings table complete.
- The first commit, pushed when a code host is configured.

## Exit criteria

- `sh scripts/check-docs.sh` ends with `All good.`
- `sh scripts/doctor.sh` reports no failure, or every failure is recorded
  as an open question with a plan.
- The first commit exists, and is pushed when a code host is configured.
- The Product Owner knows what comes next: inside the folder, they agreed
  to start discovery; from Uttermade itself, they know how to open the
  project and start it.

## What the Product Owner does

Answers at most three questions, confirms what the agent understood, and
agrees to installations on their computer when needed. Nothing technical is
asked of them.

## Common mistakes

- Making the person wait for the idea: asking about copies or tools
  before they have talked about what they want to make.
- Turning the bootstrap into discovery: questions about features belong in
  Phase 1.
- Asking a non-developer to choose a technology, a tracker or a preset:
  recommend and decide instead.
- Creating a repository, or any online resource, without an explicit yes,
  or making it public.
- Marking Phase 0 done before the checks pass.
- Leaving a placeholder behind: the documentation check catches it.
- Writing the summary in the Product Owner's language: files are in
  English, and only the conversation is in their language.
