# Definition of Ready

The Definition of Ready is the gate a piece of work passes before
development starts. While any relevant item below is missing, the work is
not ready and the build does not begin.

It serves two readers. The agent, writing the spec, uses it to make sure
nothing was forgotten before asking the Product Owner for approval. A
developer uses it to check that what is asked is really clear, and to
refuse, rightly, a spec that is not.

## Sizing the work

Not every piece of work weighs the same, and the process scales with what
is at stake. Applying the whole list to a typo would be waste, and waste
makes people abandon a process.

| Size | When | What it needs |
|------|------|---------------|
| **Small** | Typos, wording, obvious fixes, small visual adjustments | No spec. A one-line description of the change and the [Definition of Done](./definition-of-done.md). |
| **Medium** | A contained feature whose purpose is already clear | A short spec with the relevant items below, acceptance criteria, the Definition of Done. |
| **Large** | A new product area, personal or sensitive data, money, anything hard to undo | The full list below, with no shortcuts. |

When in doubt, ask: **if we get this wrong, how much does it cost to put
right?** If the answer is "a few minutes", it is Small. If it involves real
people's data, money or a lot of rework, it is Large.

## The list

- [ ] **Problem and user**: who has this problem, and what they do today
      without the feature.
- [ ] **Acceptance criteria**: written as behaviour someone can observe,
      each one checkable as true or false.
- [ ] **Edge cases**: nothing to show, too much to show, missing data, an
      error, slowness, duplicates, someone without permission.
- [ ] **Data**: which information is needed, who enters it, who updates it,
      and what is shown when it is missing.
- [ ] **Out of scope**: what this work explicitly does not do, including
      every decision postponed on purpose.
- [ ] **Privacy and responsibility**: whether it touches personal or
      sensitive data, and who is responsible if the information is wrong.
- [ ] **Success signal**: the observable sign that will tell, after
      release, whether it worked, decided before building it.
- [ ] **Feasibility**: possible with today's resources; if not, reduced
      until it is.
- [ ] **Design impact**: which screens, components or outputs it touches,
      and whether the design system already covers them (from Phase 3).
- [ ] **How the Product Owner verifies**: the exact steps the Product
      Owner follows to check the result, without programming.

The last item is the one that keeps the Product Owner independent: it
obliges the spec to contain checks that someone who does not program can
run. Without it, the only way to know whether the work is right would be to
trust whoever built it.

## An example, before and after

A common feature in many products is exporting a list. Here is how the same
idea reads before and after the challenge.

### Before: ambiguous, not verifiable

> The user can export the list of records.

It sounds complete, yet two developers would build two different features
from it:

- Which list: everything in the database, or what is on screen right now,
  with its search and filters applied?
- In which format, and does it have to open in the spreadsheet programs the
  Product Owner actually uses?
- Which columns, in which order, and with which date and number formats?
- What happens when the list is empty, or has tens of thousands of rows?
- What is the file called, so that two exports on the same day are not
  confused?

None of these questions has an answer in the sentence. The developer would
have to guess, and whoever verifies later would have nothing to compare the
result with.

### After: precise, verifiable

> On the list page, an "Export" button downloads exactly the rows currently
> shown, with the active search and filters applied.
>
> - The file opens correctly in Excel, Numbers and LibreOffice, including
>   accented letters.
> - Columns follow the order shown on screen. Dates and numbers use the same
>   format the Product Owner sees in the product.
> - When no rows are shown, the button is disabled and its tooltip says
>   "Nothing to export: the list is empty."
> - Up to 50,000 rows export in under ten seconds. Above that, the product
>   asks to narrow the filters first.
> - The file is named after the list and the current date and time, for
>   example `records-2026-03-14-1530`.
>
> **How the Product Owner verifies:** open the list, filter it down to a
> handful of rows you recognise, press "Export", and open the file in your
> spreadsheet program: you see exactly those rows, in the same order, with
> accents intact. Then filter until nothing is shown, and check that the
> button is disabled and explains why.

The difference is not length, it is verifiability. The first version leaves
at least three items of the list uncovered: acceptance criteria, edge cases
and data. The second covers them, and says how to check the result, which
makes it possible to agree, without arguing, on whether the work is done.
