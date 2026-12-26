# Product

<!-- impeccable:product-schema 1 -->

What the website is for. Lines marked *(assumed)* have not been checked with
real visitors yet.

## Platform

web

## Stack

delegated: static HTML, CSS and a little JavaScript, served by Cloudflare's
free static hosting. The pages are HTML in `pages/`; one Node script without
dependencies, `build.mjs`, writes them in every language into `dist/`. It has
nothing to update and little to break.

## Languages

English, Italian, Spanish, Brazilian Portuguese, French, German, Simplified
Chinese, Japanese and Arabic. English stays at `/`; the others have their own
folder. Nobody is sent to a language: a page offers the one the browser asks
for, once. `words/README.md` says how the texts should sound and how to add a
language.

## Being found

Every page names its versions in the other languages, and carries as data what
it says in words: what Uttermade is, the questions and answers, the steps.
`build.mjs` also writes `sitemap.xml`, `robots.txt`, each page as Markdown, and
`llms.txt` and `llms-full.txt` for assistants. Never write there something that
the pages do not say.

## Users

People who do not program and have something they want to exist: an application
for work they know well, or a game they have been imagining. Many have never
used a coding agent, and do not know the words *agent*, *skill* or *terminal*.
A second reader is the friend, relative or colleague who does program, and is
asked "is this any good?".

The two readers have separate pages. The first page and “Start here” are for
whoever does not program: no command, no name of a technology, no file. All of
that is on `/programmers`, which the foot of every page leads to.

## Product Purpose

An open source skill for AI coding agents. It gives the agent a method, so that
a person can go from an idea to a real app or a complete game by talking.
Success is a finished thing that its owner uses, plays or shares.

## Positioning

The agent asks one plain question at a time, shows something early, and grows
it in small steps that the person tries and approves. It never asks a technical
question, and never decides alone about money, personal data, legal matters,
irreversible actions or publishing. Agents alone build the wrong thing fast.

The person and the agent are enough. Nobody else has to check, approve or
rescue anything during the work. A check by a professional is suggested in a
few written cases, at the very end, and the person decides.

## Operating Context

The person has a computer, an empty folder and an AI coding agent such as
Claude Code, Codex or Cursor. The site is read before installing, often on a
phone, and often without knowing what a skill is.

## Capabilities and Constraints

- Two presets: `web-app` for applications used in a browser, which can include
  3D and 2D scenes, and `game` for 2D and 3D games of any genre, made with
  DriftEngine for browsers, computers and phones.
- Six phases, optional commands, two helper agents, adapters for work trackers.
- Projects are ordinary folders that work without the skill.
- Free. The AI agent it runs on has its own price, and this must be said.
- Collects nothing. The site has no trackers and no external requests.
- The name is Uttermade: made by saying it. The site is `uttermade.design`.

## Brand Commitments

The mark is a speech bubble with a small screen inside: something said that
becomes something made. The voice is warm, plain and exact, with no jargon.

The look is professional, light and modern, with an identity of its own: nothing handmade, playful or paper-like, nothing that looks
like a stock template, and none of the usual signs of a page about AI (purple
gradients, glowing shapes, a dark page with a prompt box). Pictures vary: no two
show the same things, colour or angle. Details count, down to the scrollbars and
to where a line of text breaks on a small phone.

## Evidence on Hand

There are no users, testimonials, figures or press yet. Do not invent any. The
example conversations, the example game and app, and the excerpts from their
files are made for the site, and say so.

## Product Principles

1. Real products come first: applications and tools that people use. Games are
   the second thing it can make, and never the first example.
2. The person's words come first, on the screen too.
3. Show the thing being made, do not describe the technology.
4. Say what it cannot do as plainly as what it can.
5. Nobody should feel that they do not belong here.

## Accessibility & Inclusion

WCAG 2.2 AA. Readable without JavaScript, with a keyboard, with a screen
reader, and with movement reduced.
