# Stack selection

The stack is chosen in [Phase 2](../phases/2-architecture.md), after
discovery, from the presets in
[`uttermade/presets/`](../../uttermade/presets/README.md). This document gives
the criteria and the procedure, so the choice is reasoned and recorded the
same way every time.

## Criteria

Score each candidate preset against the discovery outputs. The order is the
order of importance.

1. **Fit to the product.** Does it build this kind of product (web, mobile,
   desktop, command line, documents) for these users, on these devices,
   with these outputs?
2. **Data and where it runs.** Does it respect what discovery decided about
   personal data and its location (only on one computer, on a private
   server, online)?
3. **Cross-platform.** Can the project be developed and run on macOS,
   Windows and Linux?
4. **Agent familiarity.** Is it widely used, with abundant, current
   documentation, so that the agent builds it correctly and without
   inventing interfaces that do not exist?
5. **Maturity and maintenance.** Stable releases, active maintenance, a
   predictable upgrade path, compatible licences.
6. **Standards.** Does it build on open standards rather than one vendor's
   proprietary platform?
7. **Testability.** Can every layer be tested automatically, including the
   real interface from end to end?
8. **Operational simplicity.** Can a non-developer run it, back it up and
   update it with written instructions, without a specialist?
9. **Cost.** What it costs to run, now and as usage grows. Any cost is a
   boundary decision for the Product Owner.

## Procedure

1. List the requirements that shape the architecture (Phase 2, step 1).
2. Read the `preset.md` of each preset in `uttermade/presets/`: its "Fits
   when" and "Does not fit when" sections usually settle the choice quickly.
3. For the candidates that remain, note how each criterion is met, in a few
   words each.
4. **If a preset fits**, adopt it as Phase 2 describes, recording every
   deviation.
5. **If none fits**, write the stack in `docs/engineering/stack.md` with the
   same structure a preset uses (see the contract in
   `uttermade/presets/README.md`): decisions with reasons, conventions,
   commands, the skeleton's acceptance checks, the design method for the
   medium and the operations options. Suggest contributing it back to
   Uttermade as a new preset.
6. **Record the decision** in a decision record: the candidates, how each
   met the criteria, the choice and its consequences.

## When the stack changes later

Changing a core technology after Phase 2 replaces a core dependency: it is
[delicate work](../process/agent-modes.md#delicate-work), and it is recorded
in a new decision record that supersedes the original one.
