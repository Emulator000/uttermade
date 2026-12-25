# Security

Uttermade is text and small shell scripts that an agent reads and runs on
people's computers, so we take mistakes in it seriously.

**Report a problem privately** with "Report a vulnerability" in the Security
tab of this repository. Please do not open a public issue for it. Tell us what
could happen, and how to repeat it.

Examples of what we want to know: a script that could write or delete outside
the project folder, an instruction that could lead an agent to expose secrets
or personal data, a preset that creates an unsafe application by default.

Fixes are made for the latest version.

## What Uttermade does on a computer

- It has no server, sends nothing to its authors and downloads nothing by
  itself. The project's own tools are installed by the agent, with the
  person's permission.
- `new-project.sh` writes only in the folder it is given, refuses one that
  already holds files, and installs one git hook in the new project.
- The agent acts with the permissions its own tool gives it. Keep asking for
  confirmation switched on if you are not sure what it is about to do.
