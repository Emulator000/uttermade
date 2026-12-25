# Documentation

This folder holds everything the project knows about itself: how the work is
done, what the product is, how it looks and how it is built. No document here
assumes that the reader can program, except the engineering section, which
says so.

## Start here

- [Status](./status.md) — where the project stands right now and what comes
  next. The agent reads it at the start of every session.
- [How we work](./process/how-we-work.md) — roles, lifecycle, the feature
  loop and the git workflow, in one place.

## Process

- [Sessions](./process/sessions.md) — what the agent does at the start and
  at the end of every session, and how it talks to the Product Owner.
- [Working with git](./process/working-with-git.md) — the agent's playbook
  for every git operation, from saving work to merging pull requests, so the
  Product Owner never has to touch git.
- [Product mode and developer mode](./process/agent-modes.md) — how the
  agent behaves with each role, the boundary it never crosses, how it does
  delicate work and what it does when it is stuck.
- [Definition of Ready](./process/definition-of-ready.md) — the gate a piece
  of work passes before development starts, and how work is sized.
- [Definition of Done](./process/definition-of-done.md) — the gate a piece of
  work passes before it is called finished.
- [Writing a spec](./process/writing-a-spec.md) — how a specification is
  challenged and written.
- [Tracking](./process/tracking.md) — how work items are tracked, with or
  without an external tool.
- [Glossary](./process/glossary.md) — technical words explained in plain
  language.

## Phases

- [The lifecycle](./phases/README.md) — the six phases, from an empty
  folder to a product in real use, each with its own playbook.

## The product, the design and the engineering

- [Product](./product/README.md) — vision, domain glossary, feature map and
  feature specifications.
- [Design](./design/README.md) — the design system.
- [Engineering](./engineering/README.md) — engineering rules, the stack and
  implementation plans. Written for developers.
- [Decisions](./decisions/README.md) — the record of important decisions,
  so they are not argued again.
- [Templates](./templates/) — the starting point for every new document.

## Reading order for a new Product Owner

Nobody has to read everything. A Product Owner who wants to understand how
the project works reads [How we work](./process/how-we-work.md), then the
[lifecycle](./phases/README.md), and keeps the
[glossary](./process/glossary.md) at hand. Everything else, the agent
explains when it becomes relevant.

## Reading order for a new developer

Read [`AGENTS.md`](../AGENTS.md), [How we work](./process/how-we-work.md),
[Product mode and developer mode](./process/agent-modes.md), the
[engineering rules](./engineering/README.md) and, once it exists,
`engineering/stack.md`.
