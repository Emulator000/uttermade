# Uttermade pack library

This folder is the library of **packs** that plug into the Uttermade core:

- 🧩 [**Presets**](./presets/README.md) — one kind of product built with one
  stack: its decisions, conventions, skeleton, design method, operations and,
  when it is made in a different way, its own playbooks. A project adopts one
  in Phase 2, or names it already at bootstrap.
- 📋 [**Tracker adapters**](./trackers/README.md) — how the tracking contract
  maps onto a specific tool. A project chooses one, or none, at bootstrap.

Each folder starts with the contract its packs must honour, followed by the
index of the packs available.

## Inside a project

In a project created from Uttermade, this library is vendored as `uttermade/`,
next to a `VERSION` file that records which Uttermade release it came from.

- **Do not edit it.** It is the reference copy used to choose a preset or a
  tracker, and to compare with future Uttermade releases when upgrading.
- **Adopting a preset copies its documents into the project's `docs/`**,
  where the project owns and evolves them. Changes to the project's stack
  happen there, not here.
- **A tracker adapter is used in place**: the project records its choice
  and configuration in the settings table of `AGENTS.md`.
