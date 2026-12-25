# Start a new project

The goal is a folder with everything needed to work on the product, already
set up, with the conversation about the idea ready to begin.

The procedure is the bootstrap playbook,
[`core/docs/phases/0-bootstrap.md`](../core/docs/phases/0-bootstrap.md),
"From Uttermade itself", with these additions. In it, `uttermade/` means the
[`packs/`](../packs/README.md) folder here, until the project exists.

1. **Have the conversation** (step 1 of the playbook), one question at a
   time. It is very short: the person came to talk about an idea, and the
   idea comes right after.
   - Decide **where the project goes** without a technical question. When
     the current folder is empty, or holds only agent settings, use it and
     say so. Otherwise propose a new folder named after the project, next to
     the current one, show the full path and confirm it.
2. **Play back** what you understood (step 2) and wait for a yes.
3. **Create the project**: `sh "<skill folder>/new-project.sh" "<path>"`.
   The skill folder is the one that holds `SKILL.md`. The script refuses a
   folder that already holds somebody's files. When the project is in
   another folder, tell the person that their agent may ask permission to
   work there, and that this is expected.
4. **Fill it in** by following steps 3 and 4 of the playbook inside the new
   project, in that order.
5. **Carry on.** When the project is in the current folder, read its
   `AGENTS.md` and offer to start talking about the idea right away. You
   already know who you are talking to, so do not ask again. When it is
   elsewhere, say how to open it.

Never write project files inside the skill folder, and never change the
skill while creating a project.
