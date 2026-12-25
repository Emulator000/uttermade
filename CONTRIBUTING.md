# Contributing

Thank you for helping. Uttermade is used by people who cannot check the agent's
work, so every line in it has to be true and tried.

## Before you start

- For anything bigger than a correction, open an issue first and describe the
  situation it improves: who was doing what, and what went wrong.
- Read the [design rationale](docs/rationale.md). For a new preset or tracker
  adapter, read [Extending Uttermade](docs/extending.md).

The most useful contributions are honest reports from people who do not
program: what you asked, what the agent did, where you got lost.

## Making a change

1. Work on a branch.
2. When you change a script, write the failing test first, in `tests/`.
3. When you write a command or a piece of code in a document, run it first.
4. Write for the reader: plain English, whole sentences, no unexplained words.
   Examples do not name real people, companies or projects.
5. `sh scripts/check.sh` must end with `Uttermade is consistent.` It takes a few
   seconds and needs only `sh` and `git`.
6. Describe in `CHANGELOG.md` what changes for the people who use Uttermade.
7. Use [Conventional Commits](https://www.conventionalcommits.org).

If an agent wrote part of the change, you are still its author: read it,
understand it, and answer for it. Do not credit the agent in commits.

By contributing you agree that your work is shared under the licences described
in [LICENSE](LICENSE) and [NOTICE](NOTICE).

## Being kind

Nobody is asked to prove that they belong here. Beginners' questions are
welcome, criticism is about the work, and insults, harassment and contempt are
not accepted. Maintainers may remove what breaks this, and block whoever
insists.
