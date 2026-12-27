# Upgrade

Two things can be old: Uttermade itself on this computer, and the copy of its
rules that a project keeps. Bring the first up to date, then the second.

## Get the newest Uttermade

1. **Look.** <https://github.com/Emulator000/uttermade/releases/latest> leads to
   the newest version, and says what is new in it. When you cannot reach it, say
   so. Never answer that nothing is newer without having looked there.
2. **Compare** it with the [`VERSION`](../VERSION) of this skill. When they are
   the same, say so, and go on with the project.
3. **Ask once**, for this and for the project together: say in one or two
   sentences what the new version brings for them, and that nothing they made
   will be lost.
4. **Update it the way it was installed.** The folder this page is in tells you
   how:

   | Where it is | What to do |
   |-------------|------------|
   | Inside the `plugins` folder of Claude Code | `claude plugin marketplace update uttermade`, then `claude plugin update uttermade@uttermade` |
   | In a project whose `skills-lock.json` names it | `npx skills update uttermade -p -y` |
   | For every project, and `npx skills list -g` names it with the place it came from, not as `untracked` | `npx skills update uttermade -g -y` |
   | A clone of the repository | `git pull --ff-only` |
   | A folder that was copied there | Download `uttermade-<version>.zip` from the page of step 1. Move the old folder out of the place where skills are kept, and put the new one there. Never mix the files of two versions. Delete the old one after the project is upgraded. |

5. **Go on from the new version.** Read this page again where the new version
   is, and follow that one: in Claude Code it is in a folder named after the
   version, next to the old one. The person sees the change in the next session,
   or after `/reload-plugins` in Claude Code.

## Upgrade the project

Outside a project there is nothing more to do. A project may have adapted its
copy of the rules, so an upgrade never overwrites them blindly.

1. Until 0.1.0 Uttermade was called Trellis, and its folder in a project was
   `trellis/`. In such a project, read `trellis/` wherever this page says
   `uttermade/`, until step 4 replaces it.
2. Compare the project's `uttermade/VERSION` with the [`VERSION`](../VERSION)
   of this skill. When they are the same, say so and stop.
3. Unless they have agreed already, tell the person in one sentence what the
   new version brings for them, and ask whether to do it now. Nothing they made
   will be lost.
4. Work on a branch. Replace the project's `uttermade/` folder with this
   skill's [`packs/`](../packs/README.md) folder plus `VERSION`. That copy is
   never edited in a project, so it can be replaced as a whole.
5. Compare the project's `AGENTS.md`, `docs/process/`, `docs/phases/`,
   `docs/templates/`, `scripts/` and `.claude/` with [`core/`](../core/README.md),
   and the lines at the top of `docs/status.md` with those in `core/`.
   Bring over what is new or corrected, and keep every rule the project
   changed on purpose. The `core/` of the old version tells the two apart: what
   differs from it in the new version was changed by Uttermade, and what
   differs from it in the project was changed by the project. When both changed
   the same rule, keep the project's and mention it in the pull request.
6. When the project's preset changed, compare its new version with
   `docs/engineering/stack.md`, `docs/design/` and `scripts/doctor.d/`, and
   adopt what applies through a decision record.
7. When the project comes from 0.1.0, change the old name in its files, and
   the links into `trellis/`. It may be waiting for a developer. From
   0.2.0 nothing does. Take up yourself what `docs/status.md` lists under
   "Waiting on the developer", as "Delicate work" in
   `docs/process/agent-modes.md` describes, tell the person in one sentence
   what is moving again, and remove that section and the `Developer
   escalations` setting.
8. Update `Uttermade version` in the settings of `AGENTS.md`, run
   `sh scripts/check-docs.sh` and the quality gate, and merge as
   `chore: upgrade Uttermade to <version>`. There is nothing in it for the person
   to try: tell them in one sentence that it is done. Write today's date next to
   `Last asked about a newer Uttermade:` in `docs/status.md`.
