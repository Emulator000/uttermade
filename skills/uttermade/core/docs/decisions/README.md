# Decisions

A decision record captures an important decision once, with its reasons,
so that nobody has to argue it again months later without remembering why
it was taken. Records are written from [the template](../templates/decision.md).

## When to write one

- Any boundary decision taken by the Product Owner (where data lives, what
  it may cost, what is collected).
- The stack and every significant dependency.
- Any deviation from an adopted preset.
- Identity choices in the design system.
- Any change to an earlier decision.

## Rules

- Files are numbered in order with a short English slug:
  `0001-data-stays-local.md`. Numbers are never reused.
- A record starts as **Proposed** and becomes **Accepted** when the person
  who owns the decision agrees: the Product Owner for decisions about the
  product, the agent for technical ones.
- An accepted record is not edited afterwards, except to mark it
  superseded. When a decision changes, a new record explains the change and
  the old one is marked **Superseded by NNNN**. Changing an accepted record
  is [delicate work](../process/agent-modes.md#delicate-work).

## Index

| # | Decision | Status |
|---|----------|--------|
| | No decisions recorded yet. | |
