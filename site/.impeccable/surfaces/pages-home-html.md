---
version: 1
slug: "pages-home-html"
primary_target: "pages/home.html"
related_targets: ["pages/start.html","pages/programmers.html","pages/lost.html"]
---

# The website

- **Scope:** `pages/home.html`, with `pages/start.html`, `pages/programmers.html` and `pages/lost.html` in the same world.
- **Mode:** Persuade.
- **Audience:** people who do not program and wish something existed. The friend who programs has a page of their own.
- **Job:** understand in seconds, without knowing what an agent or a skill is, that an ordinary sentence can become a real app or game, and go to “Start here”.
- **Proof:** five small apps in a phone, each with the sentence it came from, all of them alive; how the first one was made; what the AI always asks before doing. All made for the page, and labelled so. No users, figures or testimonials exist.
- **Constraints:** no build dependencies, no external requests, strict content security policy, WCAG 2.2 AA, readable without JavaScript, nine languages.
- **Why it was redone:** the owner found the earlier page (a grey room with a screen, shown four times) generic, hard to understand without technical knowledge, with pictures that repeated and looked cheap, and text that broke badly on small screens.

## Direction contract

- **THESIS:** The things people look after say what they need. A key, a tin, a bell, a tuning fork and a toy lighthouse lie on a table, each with the sentence its owner would say; the phone shows what that sentence became. It refuses to explain the technology, and refuses the terminal line as the first thing to do.
- **OWN-WORLD:** Real-looking things in strong light on fields of one flat colour: sun yellow, tomato, leaf green, sea blue, sky, rose, lilac. White speech bubbles with one sharp corner, black for what you say. Rubik, heavy and tight in headlines. White paper between the colours.
- **STORY:** I know that sentence, I say it every week. It became an app. It started like a chat, I would only talk and try. It asks before anything big. I need a computer, an agent and half an hour. My turn: the last speech bubble is empty.
- **FIRST VIEWPORT:** The headline in two lines at the upper left, the introduction and one black button under it. Key, tin and bell along the lower left with their bubbles, the phone upright right of the middle at almost the full height, fork and lighthouse at the right edge. The phone runs the app of the chosen sentence.
- **FORM:** The mail-order catalogue and its things, first in the ordered list and chosen by the owner from three drawn first screens over the assigned one, the office-machine poster (fifth). seed:40fdb8750bb5ccd5
- **MOTION:** Once, after loading, the five sentences are said one after the other. The apps answer to touch. Nothing repeats by itself except the game while it is on the phone.
- **RASTER:** All pictures come from `things/things.py`, listed in `things/make.py`. `rota.webp` and `keeper.webp` are pictures of the page's own apps, only shown without JavaScript.
- **FINISH:** "unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance"
