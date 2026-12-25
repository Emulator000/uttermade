# Uttermade

Make real products by talking to your AI agent: an app for your work, a tool
for your club, a game you keep imagining. Uttermade is made for people who do
not program. It gives the agent a method, so that it listens before it builds,
shows you something early, tests what it makes, and keeps a memory of where you
are.

## Install

In Claude Code: `/plugin install uttermade --marketplace Emulator000/uttermade`

In Codex, Cursor, Gemini CLI and many others:
`npx skills add Emulator000/uttermade`

[uttermade.design/start](https://uttermade.design/start) explains every step to
people who have never used an agent.

## Use

Open an empty folder with your agent and say what you would like, in your own
language:

- "I'd like an app to organise the volunteers of our food bank."
- "I have an idea for a game where you are the last lighthouse keeper."
- "Hello! Where were we?", another day, in the same folder.

## What it does on your computer

- It creates the folder of your project with `new-project.sh`, a readable shell
  script that copies the files in `core/` and `packs/` and starts a local
  history of your work. It refuses a folder that already holds your files.
- The project receives a few small scripts that check its documents, its commit
  messages and the programs it needs. The agent runs them while it works.
- For an app or a game, the agent installs free tools and libraries in the
  project's folder, and says why.
- It sends nothing anywhere: no account, no tracking, no server. It asks for a
  yes before anything about money, personal data, legal matters, actions that
  cannot be undone, or anything that becomes public.

Help: [tell us what happened](https://github.com/Emulator000/uttermade/issues).
The whole project, with the reasons behind it, is at
[github.com/Emulator000/uttermade](https://github.com/Emulator000/uttermade).
