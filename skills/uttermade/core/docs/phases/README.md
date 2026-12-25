# The lifecycle

A product goes from an empty folder to real use through six phases. Each
phase has a playbook: the procedure the agent follows, the outputs it
produces and the exit criteria the Product Owner approves.

| Phase | Playbook | What it produces | Exit approved by |
|------:|----------|------------------|------------------|
| 0 | [Bootstrap](./0-bootstrap.md) | Settings filled in, repository ready | Product Owner |
| 1 | [Discovery](./1-discovery.md) | Vision, domain glossary, feature map with the first-release cut | Product Owner |
| 2 | [Architecture](./2-architecture.md) | Stack, decision records, a running skeleton with every quality gate | Product Owner |
| 3 | [Design system](./3-design-system.md) | Direction, foundations, components, a live catalog | Product Owner |
| 4 | [Feature delivery](./4-feature-delivery.md) | One feature at a time: spec, build, verify, merge | Product Owner, per feature |
| 5 | [First release](./5-first-release.md) | The product in real use, with backups and updates | Product Owner |

## Rules that hold in every phase

- **One phase at a time.** The current phase is in
  [`docs/status.md`](../status.md). The agent works on it, following its
  playbook, and does not start the next one early. The one exception is
  Phase 4, which keeps running after Phase 5 for the life of the product.
- **The Product Owner approves every exit.** The agent checks the exit
  criteria, shows the outputs, and asks for approval in plain words. The
  approval is recorded in the status file.
- **Going back is normal.** When a later phase reveals something that
  changes an earlier one (a forgotten user, a legal constraint), the agent
  updates the earlier outputs, records why in the status file, and
  continues.
- **A preset can bring its own playbooks.** A kind of product that is made
  in a different way replaces a playbook with its own version, in
  `uttermade/presets/<preset>/phases/` under the same file name. From the
  moment the `Preset` setting in `AGENTS.md` names the preset, that version
  is followed instead of the one here, and the same holds for the templates
  in its `templates/` folder. The phase, its place in the order, its output
  files and the Product Owner's approval stay the same. A project that needs
  to adapt such a playbook writes the difference under "Project-specific
  rules" in `AGENTS.md`, because the vendored copy is never edited.
- **Every playbook has the same parts**: goal, inputs, steps, outputs, exit
  criteria, what the Product Owner does, and common mistakes to avoid.
