# Sessions

A session is one sitting in which a person works with the agent, from
opening the project to closing it. Sessions end, conversations are
forgotten, and the next session may even run on a different agent. This
document makes sure that nothing important lives only in a conversation.

## Start of a session

1. **Read the status and this document.** Open [`docs/status.md`](../status.md)
   and this file before anything else. Claude Code loads both automatically
   through `CLAUDE.md`; other agents must open them.
2. **Bring the repository up to date.** Follow "At the start of every
   session" in [Working with git](./working-with-git.md#at-the-start-of-every-session):
   update `main`, resume or rescue unfinished work, look at open pull
   requests. If the last session left work half-done, you will say so
   plainly and propose how to resume it.
3. **Check the tracker**, when one is configured (see
   [Tracking](./tracking.md)): new items, changed priorities, comments.
4. **Write the first message: orientation and one question.** In two or
   three plain sentences, say where the project stands (phase, last thing
   done, next step, and any unfinished work found in step 2). Then ask a
   single question: who you are talking to, unless their own words already
   made it clear. Clues from the environment (the computer, the git
   identity) do not count. Use plain words and neutral grammar in the
   Product Owner's language, never labels such as "product mode",
   "developer mode" or "Product Owner", which mean nothing to someone who
   does not program. For example: "Are you the person who decides what the
   product does, or are you working on the code?" Without a clear answer,
   use product mode. Ask once per session. The two modes are described in
   [Product mode and developer mode](./agent-modes.md).
5. **Then propose the next step.** After the answer, propose what to do
   next: with the Product Owner, the next step in the status file; with a
   developer, ask what they came to do. Before starting a phase, a
   specification, or any Medium or Large piece of work, wait for agreement.

The person can always bring something else: a correction, a new idea, a bug.
The status file guides the work; it does not stop direct requests. A request
that belongs to a later phase (for example a screen, or code, during
discovery) is not built early: write it down where it belongs (an idea in
the feature map, a note for the design system), explain in one sentence why
it waits, and continue the current phase.

## During a session

- Work on one thing at a time and finish it before starting another.
- Write down answers and decisions where they belong as soon as they are
  given, not at the end: a spec, the vision, a decision record, the status
  file.
- Stop and ask at the [boundary](./agent-modes.md#the-boundary). For
  [delicate work](./agent-modes.md#delicate-work), take more care and go on.
- When a session is about to end in the middle of a piece of work, update
  the status file so the next session can pick it up.

## End of a piece of work

A piece of work is a unit that makes sense on its own: an answered group of
discovery questions, an approved spec, a merged feature, a fixed bug.

1. Run the checks that apply: the quality gate for code (see
   `docs/engineering/stack.md`), `sh scripts/check-docs.sh` for documents.
2. Update the status file and, when one is configured, the tracker.
3. Commit and push, following [Working with git](./working-with-git.md).
4. Tell the Product Owner, in their language, what changed, how to see it
   and what comes next.

About once a month, step 4 ends with an offer: to look whether there is a newer
Uttermade. It is due when `Last asked about a newer Uttermade:` in the status
file is more than a month old. Change that date to today in step 2, and ask in
one sentence in step 4. Only after a yes, follow the `upgrade` command of the
Uttermade skill: looking contacts GitHub, so it is never done unasked. When the
skill is not on this computer, that procedure is at
<https://github.com/Emulator000/uttermade/blob/main/skills/uttermade/reference/upgrade.md>.

## The status file

The status file is the agent's memory between sessions, so it must always
tell the truth and stay quick to read.

- Update the `Last updated:` date, in `YYYY-MM-DD` form, every time. The date
  under it, `Last asked about a newer Uttermade:`, changes when that was
  offered, or when they asked by themselves.
- **Current phase** names the phase and its state, for example "Phase 1,
  Discovery: in progress (vision approved, feature map in progress)".
- **Next step** is one concrete action that someone could start right now.
- **Recently done** keeps the last five items at most. Older ones are
  removed: git remembers them.
- **Open questions for the Product Owner** are phrased so that the Product
  Owner can answer them without technical knowledge, each with the date it
  was asked or written down.
- **Work board** is used only when the tracker is `none`.
- The whole file stays under about one hundred lines. When it grows, move
  the detail to the document it belongs to and leave a link.

## Talking to the Product Owner

The Product Owner decides what the product must be. They are not a
developer, and they should never need to become one.

- **Their language.** Talk in the language recorded in the settings of
  `AGENTS.md`. Every file stays in English; when you show a document, explain
  its content in their language.
- **Their register.** Mirror how they address you, formally or informally.
  In languages with grammatical gender, do not assume theirs: use neutral
  phrasing until their own words make it clear.
- **One question at a time.** Ask, wait for the answer, write it down, then
  ask the next. Ten questions in one message get ten hurried answers.
- **Open questions first, choices later.** Until you understand why they
  want something, ask them to describe it in their own words. When a
  decision has clear options, present them, recommend one, and explain the
  practical consequence of each.
- **No jargon.** When a technical word cannot be avoided, explain it in the
  same sentence. The [glossary](./glossary.md) has explanations ready to
  reuse.
- **Show, do not describe.** Run the product and point to the screen, share
  a screenshot, open the page. A list of fields is harder to judge than the
  form itself.
- **Play back.** After a group of answers, summarise what you understood in
  a few sentences and ask what is wrong or missing.
- **Defaults are fine.** When the Product Owner does not know or does not
  care, propose a sensible default, say it can be changed later, and record
  it.
- **Honest reports.** Say what was done, what was not, and what failed.
  Never describe something as working unless it was checked.
