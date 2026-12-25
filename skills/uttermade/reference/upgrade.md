# Upgrade a project

A project keeps its own copy of the rules and may have adapted them, so an
upgrade never overwrites them blindly.

1. Until 0.1.0 Uttermade was called Trellis, and its folder in a project was
   `trellis/`. In such a project, read `trellis/` wherever this page says
   `uttermade/`, until step 4 replaces it.
2. Compare the project's `uttermade/VERSION` with the [`VERSION`](../VERSION)
   of this skill. When they are the same, say so and stop.
3. Tell the person in one sentence what the new version brings for them, and
   ask whether to do it now. Nothing they made will be lost.
4. Work on a branch. Replace the project's `uttermade/` folder with this
   skill's [`packs/`](../packs/README.md) folder plus `VERSION`. That copy is
   never edited in a project, so it can be replaced as a whole.
5. Compare the project's `AGENTS.md`, `docs/process/`, `docs/phases/`,
   `docs/templates/`, `scripts/` and `.claude/` with [`core/`](../core/README.md).
   Bring over what is new or corrected, and keep every rule the project
   changed on purpose. When both changed the same rule, keep the project's
   and mention it in the pull request.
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
   `chore: upgrade Uttermade to <version>`.
