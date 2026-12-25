# Pull request description

Copy the block below into the description of every pull request and fill
it in. Never add AI attribution: no `Co-Authored-By` line for an agent, no
session link, no "generated with" footer, even when a tool adds one by
default.

```markdown
## What and why

<What changed, in two or three sentences, and the reason. Link the spec and
the plan when they exist.>

## How it was verified

- Quality gate: <command> passed locally.
- Acceptance criteria: <each criterion and the test that proves it>.
- Independent review: <done, and what it found>.
- Product Owner: <confirmed on YYYY-MM-DD, or waiting>.

## Screenshots

<Before and after, for anything visible. "Nothing visible changed." otherwise.>

## Delicate work

<"None." or what is delicate here, what the second review tried in order to
break it, and how to go back.>

## Definition of Done

- [ ] Product Owner tried and confirmed
- [ ] Quality gate and continuous integration pass
- [ ] AGENTS.md rules respected, including project-specific ones
- [ ] No real personal data in the change
- [ ] Status file and tracker updated
- [ ] A test for every acceptance criterion (or "DoD skipped" with reason)
- [ ] Documents updated (or "DoD skipped" with reason)
- [ ] Independent review done (or "DoD skipped" with reason); for delicate
      work, two reviews
- [ ] Screenshots for visible changes (or "DoD skipped" with reason)
- [ ] Accessibility checks and keyboard pass (or "DoD skipped" with reason)
- [ ] Narrowest and widest sizes tried (or "DoD skipped" with reason)
```
