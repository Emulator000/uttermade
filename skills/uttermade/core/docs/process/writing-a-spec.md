# Writing a spec

A spec (short for specification) says what a feature must do and how to
check that it does it. This document explains how the agent writes one, and
how it conducts the **challenge**: the systematic questioning every spec
goes through before anyone writes code.

## Why the challenge exists

An incomplete spec does not produce broken code. It produces code that
solves the wrong problem, which is worse: that code works, raises no
errors, is shown proudly to the Product Owner, and only weeks later does
someone notice that it answered a question nobody had really asked. The
challenge catches this while it costs one question instead of a rewrite.

The answers collected in the challenge are exactly what the
[Definition of Ready](./definition-of-ready.md) asks for, item by item. The
two are not separate processes: the challenge is how each item gets a real
answer instead of an assumption.

## Who does what

The agent asks the questions, drafts the spec from the
[template](../templates/feature-spec.md), and keeps it updated during the
conversation. The Product Owner answers, reads the draft (the agent
explains it in their language) and approves it. Specs live in
`docs/product/features/`, numbered in order: `001-export-list.md`,
`002-...`.

## The eight families of questions

The questions to ask before declaring a spec ready fall into eight
families. A family name alone produces nothing: "have you considered the
edge cases?" can be answered "yes" without thinking. The questions must be
concrete, about this product and this feature, and impossible to answer
without deciding something. The examples below show the shape; real
questions are written for the real feature.

### 1. User and problem

Who, why, and what happens if we do nothing.

- Who opens this feature, at which moment of their day, and what are they
  trying to get done?
- What do they do today without it: a spreadsheet, paper, another program,
  a phone call? Is what we are about to build better, or only different?
- If this feature never existed, what would go wrong? "Little" is a valid
  answer, and it changes the priority.

### 2. Boundaries

What is inside and what is outside.

- Does this feature also cover the case where the person changes their mind
  halfway, or only the straight path?
- Is it for every kind of user of the product, or only for one role?
- Where does this feature stop and the next one begin, so that we know what
  to leave for later?

### 3. Data

Where it comes from, who keeps it current, what happens when it is missing.

- Who enters this information, and who updates it when it changes?
- What do we show when a piece of information is missing: an empty space,
  a warning, a default value? Is it ever acceptable to guess?
- Does this information come from an outside source? Can we rely on it, and
  are we allowed to use it?

### 4. Edge cases

Empty, too much, error, slow, duplicate.

- What does the person see when there is nothing to show yet?
- What happens with a thousand items instead of ten?
- What happens when something fails halfway: is anything lost, and how
  does the person find out?
- What if the same thing is entered twice?

### 5. Legal and privacy

Personal data, sensitive data, responsibility.

- Does this feature collect or show information about a real person? Is any
  of it sensitive, such as money, health or opinions?
- Who can see it, and is that what the person concerned would expect?
- If the information shown is wrong and someone acts on it, who is
  responsible?

### 6. Reversibility

Can it be undone, and what happens if we get it wrong.

- Can the person undo this action? For how long?
- If we change our mind about how this works, can existing data be adapted,
  or does it stay as it is forever?
- What is the worst realistic mistake, and how would we repair it?

### 7. Verification

How we know it works, and how the Product Owner checks it.

- Which exact steps will the Product Owner follow to see it working with
  their own eyes?
- Which signal, after release, will tell us that it is used and useful?
- Which example data do we need to try it, without using anyone's real
  data?

### 8. Proportion and feasibility

Is this the smallest version that really solves the problem.

- What is the smallest version that would already be useful?
- Which part could wait for a second iteration, once we see it in use?
- Does it depend on something we do not have yet?

## How to conduct the challenge

**One question at a time.** Ask one concrete question, wait for a real
answer, then ask the next. Ten questions in one message produce ten hurried
answers; one at a time produces considered ones.

**Build on the last answer.** The best next question follows from what the
Product Owner just said, or from a consequence they may not have seen.

**Write the answer into the spec immediately.** An answer given in
conversation and never written down is lost within two weeks. If it is not
in the document, for the purposes of the spec the question was never
asked.

**"We'll decide later" is a valid answer, never an implicit one.**
Postponing is fine, but the postponed decision becomes an explicit entry
under **Out of scope**. A spec with ten declared postponements is healthier
than one with none that hides the same ten questions.

**Recommend when there are options.** When a decision has clear options,
present them with their practical consequences, recommend one, and say
why. The Product Owner decides.

**Play back before approval.** When the draft is complete, summarise it in
the Product Owner's language, in a few sentences, and ask what is wrong or
missing before asking for approval.

## Signals that a spec is not ready

Some signals show without any challenge. If one of these appears in the
text, the spec is not ready.

- **"Etc." or "and so on."** The writer stopped listing before finishing.
  Which ones, exactly?
- **"Obviously" or "of course."** An assumption taken for granted instead
  of checked.
- **Unmeasurable adjectives**, such as "fast", "simple", "intuitive". Two
  developers would build two different things. Replace each with a number
  or an observable behaviour.
- **No word about missing data.** Missing information handled silently is
  the most common source of wrong results.
- **"Like in program X."** Which part of X, exactly? Name the behaviour,
  not the reference.

When one of these signals appears, development does not start: the agent
goes back to the challenge, asks the missing question, and writes the
answer down.
