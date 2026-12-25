# Phase 1: Discovery

> When the `Preset` setting in `AGENTS.md` names a preset that has its own
> version of this playbook (`uttermade/presets/<preset>/phases/1-discovery.md`),
> follow that one instead.

## Goal

Understand the product well enough to write down what it is, for whom, and
what its first release contains, before choosing any technology or drawing
any screen. Discovery is a series of conversations in which the agent asks
and the Product Owner answers, one question at a time.

Discovery is the most important phase. A product built on a misunderstood
need works perfectly and helps nobody.

## Inputs

- The settings and the summary from the bootstrap.
- Anything the Product Owner already has: documents they produce today,
  spreadsheets, notes, examples of other products they like or dislike.

## How to conduct it

- **Open questions first.** Until you understand why the Product Owner
  wants something, ask them to describe it in their own words, with no
  options attached. Their own words carry intent that a list of options
  cannot.
- **One question at a time**, each built on the previous answer or on a
  consequence they may not have considered. Say why you are asking when the
  reason is not obvious.
- **Ask for real examples.** The richest input is a real artifact: a
  document they produce today, the spreadsheet they use, a photo of their
  paper notes. If it contains personal data about real people, ask for a
  version with the personal details removed or invented. Real personal data
  never enters the repository.
- **Walk through one real case, end to end.** "Tell me about the last time
  you did this, step by step, from the moment it started to the moment it
  was finished." A concrete story reveals the steps, the exceptions and the
  outputs that an abstract description hides.
- **Separate facts from wishes.** "I do this every day" and "it would be
  nice if" are different things; note which is which.
- **No solutions yet.** When the Product Owner describes screens or
  buttons, note them as ideas, then ask what they are trying to achieve.
  Screens are designed in Phases 3 and 4.
- **Play back often.** After each topic, summarise in a few sentences, in
  their language, and ask what is wrong or missing.
- **Write as you go.** Put each answer in the document it belongs to during
  the conversation, not at the end, and commit the drafts as you go. When a
  document is created from its template, every `[[fill: …]]` marker is
  replaced at once, with "Not discussed yet." where there is no answer yet.
- **Raise boundary questions early.** Where the data lives, who may see it,
  what it costs to run: these shape the architecture, and they are the
  Product Owner's decisions (see [the boundary](../process/agent-modes.md#the-boundary)).

## Ground to cover

This is a map of the territory, not a script to read aloud. The order
follows the conversation; every area must be covered before the exit.

1. **Their work today.** Their role, a typical day or week, the job the
   product will help with, how often and how much, the tools they use now,
   what is painful, and what works well and must not be lost.
2. **The people involved.** Who else would use the product, who receives
   what it produces, on which devices, where (office, home, on the move),
   and how comfortable they are with technology.
3. **The core workflows**, each walked through with a real, anonymised
   example: what goes in, which decisions are made, what comes out.
4. **The information.** What the product must keep, where it comes from
   (typed in, imported, taken from an outside source), who keeps it
   current, what must never be wrong, and whether past versions matter.
   For every outside source: may we use it, under which licence, and how
   is it cited?
5. **What the product produces.** Documents, printouts, exports, messages,
   and how they must look. Outputs are often the real product.
6. **Personal data and where it lives.** Whose personal data the product
   holds, whether any of it is sensitive (money, health, minors), who may
   see it, how long it is kept, whether it may live online or must stay on
   one computer, and which rules govern the Product Owner's profession.
   These are boundary decisions.
7. **What exists already.** Other products they tried or know, what they
   liked and disliked, and why none of them is enough.
8. **Success.** What would make them say, three months after the first
   release, that it was worth it, and which observable signal would show
   it.
9. **Non-goals and anti-goals.** What the product will deliberately not do,
   and what would make it a failure even if it worked.
10. **Constraints.** Running costs they accept, deadlines, devices, the
    languages of the interface.
11. **Identity, lightly.** The name, and a few words about how it should
    feel. Phase 3 goes deep; here, only capture what comes up.
12. **The first release.** The smallest set of capabilities they would
    already use for real, every day. Everything else goes to "later".

## Steps

1. Start with area 1, using an open question about their work today.
2. Cover the areas, writing the answers into the outputs below as you go.
3. When the information about data and its location is clear, record the
   decisions taken in [decision records](../decisions/README.md), and add
   any rule that follows to "Project-specific rules" in `AGENTS.md`.
4. Draft the feature map, then agree the first-release cut with the Product
   Owner. Push back, kindly, when everything is marked as essential: ask
   which capabilities they would use in the first week.
5. Play back the whole vision, in their language, and ask for approval of
   the three outputs.
6. Now that there is something worth protecting, ask what was left open at
   bootstrap: the safe copy of the work (the table in step 1 of
   [the bootstrap](./0-bootstrap.md) says how). Connect the code host when
   they say yes, and update the settings in `AGENTS.md`.
7. Update the status file at the end of every session, so discovery can
   span several sessions without losing anything.

## Outputs

- `docs/product/vision.md`, from [the template](../templates/vision.md): the
  problem, the people, today's way of working, goals, non-goals, anti-goals,
  constraints, success signals.
- `docs/product/domain.md`, from [the template](../templates/domain.md): the
  domain glossary. Each term in the Product Owner's language, its meaning,
  and the English name the code will use, plus the domain rules with their
  sources. This glossary is what lets the code speak the Product Owner's
  language.
- `docs/product/feature-map.md`, from [the template](../templates/feature-map.md):
  every capability, grouped by area, each marked "First release", "Later" or
  "Not planned", in the order they will be built.
- Decision records for the boundary decisions taken, and updated
  project-specific rules in `AGENTS.md`.

## Exit criteria

- The Product Owner has approved the vision, the domain glossary and the
  feature map with its first-release cut.
- The questions about personal data, its location and running costs are
  answered and recorded.
- No open question blocks the architecture.
- If a preset was pre-selected at bootstrap, nothing found in discovery
  contradicts it; if something does, it is noted for Phase 2.
- `sh scripts/check-docs.sh` ends with `All good.`

## What the Product Owner does

Talks about their work, shares examples, reads the playbacks and corrects
them, and decides the first-release cut. This phase needs several
conversations; there is no rush.

## Common mistakes

- Asking several questions in one message.
- Offering options before understanding the need.
- Designing screens instead of understanding work.
- Accepting "everything" as the first release.
- Saving a real document with personal data in the repository.
- Forgetting the outputs: the printout or the document the product
  produces is often what matters most to the Product Owner.
- Inventing domain facts. Every figure and rule comes from the Product
  Owner or from a cited source.
