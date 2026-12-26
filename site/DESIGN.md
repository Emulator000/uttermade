---
name: Uttermade
description: Everyday things on a table, what their owners say, and the phone that shows what came out.
colors:
  ink: "#14181c"
  ink-hover: "#38414a"
  soft: "#4b535b"
  edge: "#7d868e"
  rule: "#dcdfe2"
  mist: "#f3f4f5"
  sheet: "#ffffff"
  scroll-handle: "#a4abaf"
  sun: "#ffbf26"
  tomato: "#e8401c"
  sky: "#9fd6f7"
  rose: "#ffb0c0"
  lilac: "#d3c4ff"
  leaf-pale: "#7fd4ac"
  table-ground: "#f4b32f"
  asks-ground: "#0a6347"
  need-ground: "#97d0f6"
  wish-ground: "#ee4c28"
  start-ground: "#1c46b8"
  programmers-ground: "#262b33"
  mark-screen: "#e2461b"
typography:
  display: { fontFamily: "'Rubik', 'Segoe UI', system-ui, sans-serif", fontSize: "5.3cqw", fontWeight: 600, lineHeight: 1, letterSpacing: "-0.04em" }
  opening: { fontFamily: "'Rubik', 'Segoe UI', system-ui, sans-serif", fontSize: "clamp(2.6rem, 1rem + 4cqw, 5.6rem)", fontWeight: 600, lineHeight: 1.04, letterSpacing: "-0.035em" }
  headline: { fontFamily: "'Rubik', 'Segoe UI', system-ui, sans-serif", fontSize: "clamp(2.1rem, 1.35rem + 2.9cqw, 4.1rem)", fontWeight: 600, lineHeight: 1.04, letterSpacing: "-0.035em" }
  title: { fontFamily: "'Rubik', 'Segoe UI', system-ui, sans-serif", fontSize: "1.4rem", fontWeight: 600, lineHeight: 1.2, letterSpacing: "-0.018em" }
  lead: { fontFamily: "'Rubik', 'Segoe UI', system-ui, sans-serif", fontSize: "1.25rem", fontWeight: 400, lineHeight: 1.5 }
  bubble: { fontFamily: "'Rubik', 'Segoe UI', system-ui, sans-serif", fontSize: "clamp(1.0625rem, .9rem + .5cqw, 1.3rem)", fontWeight: 500, lineHeight: 1.32 }
  body: { fontFamily: "'Rubik', 'Segoe UI', system-ui, sans-serif", fontSize: "1.0625rem", fontWeight: 400, lineHeight: 1.55 }
  code: { fontFamily: "'Site Mono', ui-monospace, 'Cascadia Mono', Menlo, monospace", fontSize: ".92em", fontWeight: 450, lineHeight: 1.55 }
rounded:
  corner: ".25em"
  button: "12px"
  line: "16px"
  box: "20px"
  panel: "26px"
  bubble: "1.2em"
spacing:
  side: "clamp(1.25rem, 3.9cqw, 5.5rem)"
  gap: "clamp(4.5rem, 9cqw, 9rem)"
components:
  button-primary: { backgroundColor: "{colors.ink}", textColor: "{colors.sheet}", rounded: "{rounded.button}", padding: ".95rem 1.5rem 1rem" }
  button-primary-hover: { backgroundColor: "{colors.ink-hover}" }
  button-on-dark: { backgroundColor: "{colors.sheet}", textColor: "{colors.ink}", rounded: "{rounded.button}" }
  button-plain: { textColor: "{colors.ink}", rounded: "{rounded.button}", padding: ".85rem 1.2rem" }
  bubble-ai: { backgroundColor: "{colors.sheet}", textColor: "{colors.ink}", typography: "{typography.bubble}", rounded: "{rounded.bubble}", padding: ".7em 1.05em .78em" }
  bubble-you: { backgroundColor: "{colors.ink}", textColor: "{colors.sheet}", typography: "{typography.bubble}", rounded: "{rounded.bubble}", padding: ".7em 1.05em .78em" }
  copy-line: { backgroundColor: "{colors.mist}", textColor: "{colors.ink}", rounded: "{rounded.line}", padding: ".4rem" }
  language-current: { backgroundColor: "{colors.sun}", textColor: "{colors.ink}" }
---

# Design System: Uttermade

## Overview

**Creative North Star: "Things on a Table"**

A key, a tin, a bell, a tuning fork and a toy lighthouse lie on a table. Each has the sentence its owner would say. Choose one, and the phone beside them shows what that sentence became. This explains Uttermade without explaining any technology.

The things look real, lie in strong light, and have one flat colour under them. Between the coloured parts there is white paper. Large, heavy, tight headlines and speech bubbles do the rest. The last bubble on the first page is empty: it is the visitor's turn.

The site has two readers. The first page and "Start here" are for people who do not program. Commands, file names and technologies are on the programmers' page, which the foot of every page leads to.

**Key Characteristics:**
- Ordinary things, each with a sentence, before any explanation.
- One colour for each part of the page, on white paper.
- White and black speech bubbles, the same shape as the mark.
- Small apps that really answer, lying exactly over the pictures.
- Nine languages, with a layout that turns round for Arabic.

## Colors

Strong, flat, everyday colours under real things. Black does the work: text, buttons, chosen things.

### Primary
- **Ink** (`ink`, hover `ink-hover`): text, the main button, what "you" say, what is chosen, the focus ring.
- **Sun** (`sun`): the colour of the table, and the small signs of "here": the current language, the first step, the note for phones.

### Secondary
- **Rose, Sky, Lilac, Sun, Pale Leaf** (`rose`, `sky`, `lilac`, `sun`, `leaf-pale`): one for each step of "how it goes". The first four, in the order sun, rose, sky, lilac, also number the steps of "Start here", like the blocks in its picture.
- **Tomato** (`tomato`): filled places in the food bank's app and the text cursor. It is a fill, not a text colour: on white it reaches only 4.05:1.

### Tertiary
The ground under each picture. It is the colour seen before the picture arrives, so it stays close to the picture's own.
- **Table** (`table-ground`), **It asks** (`asks-ground`), **What you need** (`need-ground`), **Your wish** (`wish-ground`): the first page.
- **Start** (`start-ground`), **Programmers** (`programmers-ground`): the top of those pages. The page for wrong addresses uses `table-ground`.

### Neutral
- **Sheet** (`sheet`): the page, and white bubbles. **Mist** (`mist`): quiet boxes, and what the pointer is on.
- **Soft** (`soft`): second text, 7.8:1 on white. **Edge** (`edge`): borders of plain buttons. **Rule** (`rule`): lines between rows. **Scroll Handle** (`scroll-handle`): scrollbars.
- **Mark Screen** (`mark-screen`): only the small screen inside the mark.

### Named Rules
**The One Colour Rule.** Each part of a page has one colour, and its picture has the same one. Two neighbours never share a colour. White paper needs no picture.

**The No Twins Rule.** No two pictures on a page show the same things, the same colour or the same angle. If a new picture could be swapped with an old one, it is not needed. The small tiles are the exception: they are the five things of the table, one by one, for narrow screens.

## Typography

**Text Font:** Rubik, Latin and Arabic, served by the site itself, with 'Segoe UI' and the system font behind it.
**Code Font:** Site Mono, only on the programmers' page.

Rubik is round enough to be friendly and heavy enough to stand beside the things. It is one variable file for each script.

### Hierarchy
- **Display** (`display`): the headline of the first screen, in two lines that the page sets itself. On narrower screens `clamp(2.5rem, 6.4cqw, 4.6rem)`, on phones `clamp(2.2rem, 10.3cqw, 4.4rem)`.
- **Opening** (`opening`): the headline at the top of the other pages.
- **Headline** (`headline`): each part of a page. Smaller on the programmers' page: `clamp(1.8rem, 1.3rem + 1.7cqw, 2.8rem)`.
- **Title** (`title`): steps, and headings inside a part.
- **Lead** (`lead`): the sentence under a headline, at most 34em wide.
- **Bubble** (`bubble`): everything that somebody says.
- **Body** (`body`): the rest, at most 46rem wide. **Code** (`code`): commands and files.

### Languages
- Chinese and Japanese use the visitor's own system fonts after Rubik (PingFang SC, Microsoft YaHei, Noto Sans; Hiragino Sans, Yu Gothic UI, Noto Sans). Nothing is downloaded for them.
- The tight letter spacing is only for Latin. Chinese, Japanese and Arabic have none, and headlines at line height 1.2.
- Chinese headlines break after commas or at a zero-width space; Japanese ones break between phrases.

### Named Rules
**The Good Break Rule.** Headlines are balanced and text avoids lone last words. A bubble is as wide as its longest line, not wider; `page.js` measures it.

## Layout

The page is the container: sizes use `cqw`, a share of its width. `side` is the margin at both sides, `gap` the space above each part. Pictures and coloured parts go from edge to edge.

### The first screen
| Screen | Layout |
|---|---|
| Wide, from 78rem | One picture (`table`). Words at the upper start, key, tin and bell below with their bubbles, the phone right of the middle, fork and lighthouse at the edge. |
| Tablet, up to 77.9rem | Words and the five sentences in one column, each with its small tile. The tall picture (`table-tall`) beside them, partly over the edge. |
| Phone, up to 43.7rem | Words, then five tiles in a row with one bubble for the chosen one, then the phone as large as it can be. |

At 56rem the coloured parts become one column with the picture below, and the links at the top go away; "Start here" stays. At 24rem the language menu keeps only its sign.

### The rest
- "How it goes" is two wide steps and then three; "What would you ask for?" is one mosaic of five pictures, each with its sentence.
- Other pages open with one picture, its things on the end side and the words at the lower start.

### Named Rules
**The Exact Place Rule.** Live elements lie exactly over the picture: the app over the phone's screen, the text box over the empty bubble. Blender prints the place as `PLACE …`, in shares of the picture, and `styles.css` holds the same numbers. Change both or neither.

**The Turn Round Rule.** Use `inset-inline`, `margin-inline` and `start`/`end`, so that Arabic turns the layout round. The wide table and the pictures of the coloured parts, the keys and the jigsaw are mirrored, because nothing on them is written. The numbered blocks have their own Arabic picture (`blocks-rtl`), because a mirrored number is wrong. The tall table and the mosaic stay as they are.

## Elevation & Depth

Depth is in the pictures: real light and real shadows. Page elements are flat.

### Shadow Vocabulary
- **Menu** (`0 18px 40px -14px rgb(20 24 28 / .45)`): the open list of languages.
- **Offer** (`0 22px 50px -16px rgb(20 24 28 / .5)`): the small box that offers another language.

### Named Rules
**The Only Floating Rule.** Only what lies over the page for a moment has a shadow. Bubbles, panels and buttons have none.

## Shapes

- The speech bubble is the shape of the site, and of its mark: round corners (`bubble`) and one sharp one (`corner`).
- On the table, where a bubble belongs to a thing, a small tail points at it instead.
- Buttons `button`, lines to copy `line`, white boxes `box`, coloured panels `panel`. The step numbers are small bubbles too.
- Lists and tables are divided by lines of 1.5px, without boxes.

## Components

### Speech bubbles
- **White** (`bubble-ai`): the AI, and sentences on pictures. The sharp corner is at the bottom start.
- **Black** (`bubble-you`): what "you" say, at the end side, sharp corner at the bottom end. On the table, a chosen sentence turns black too.
- Screen readers hear who speaks from hidden words, not from the colour.

### Things (signature)
Five radio buttons with the look of sentences. Pointer: the bubble moves up by .2em. Chosen: black. Focus: a 3px ink ring. The choice works with CSS alone.

### The phone and its five apps (signature)
Five products by five people, so each has its own look on purpose. Do not give them one style, and do not use their colours outside the phone.
- **Rota of the food bank:** white and tomato, read at a glance.
- **The house in August:** sea and sand, one week a line.
- **Repairs:** a dark workshop with large labels.
- **The choir:** lilac, a dot for each voice.
- **The game:** a lighthouse at night.

### Buttons
- **Main** (`button-primary`): black; white on dark pictures (`button-on-dark`), also under the pointer. Pressed, it shrinks to .97.
- **Plain** (`button-plain`): no fill, a 1px edge that darkens under the pointer.
- The first screen has one main button and one link beside it.

### Lines to copy
A mist box with the text and a Copy button that says when it is done. A message for the agent is set in Rubik with a sharp corner, because it is something you say; a command is set in Site Mono and is only on the programmers' page.

### Questions, steps and files
- **Questions:** native `details`, with a plus that becomes a minus. The first one is open.
- **Steps:** a coloured number, a heading and the text; one column on phones.
- **Files:** a list of radio buttons beside the chosen file, on mist.

### Empty bubble (signature)
The last part of the first page: a real text box on a drawn bubble. It has a 2px border and turns ink when it has the focus. Nothing is sent.

### Navigation
Transparent, over the picture; white text on the dark tops. Links get their underline under the pointer. The language list is a `details` element that closes with Escape.

### Accessibility and motion
- WCAG 2.2 AA. Text on pictures has a contrast of at least 4.5:1, checked where the picture is least kind to it.
- Without scripts everything can be read. The rota and the game are then pictures. Hide a control that would do nothing.
- After loading, the five sentences appear once, one after the other (.8s each, .1s apart). Changes take .2s to .4s.
- Nothing repeats by itself except the game, and only while it is on the phone and in view.
- With reduced motion there are no transitions, and the game waits until somebody presses Play.

## Do's and Don'ts

### Do:
- **Do** begin with a thing people know and the sentence its owner would say.
- **Do** make every picture with `things/things.py` and list it in `things/make.py`.
- **Do** give a new picture other things, another colour, light and angle.
- **Do** keep words out of pictures, so that no picture needs a translation.
- **Do** check all nine languages, small phones and Arabic after every change of layout.
- **Do** say that the examples are made up.

### Don't:
- **Don't** use stock photographs or pictures from an AI model.
- **Don't** put a terminal line, a command or a programmer's word on the first page. `check.mjs` looks for them.
- **Don't** move a phone or a bubble in Blender without changing its numbers in `styles.css`.
- **Don't** make the five apps look alike.
- **Don't** mirror a picture that has numbers or letters.
- **Don't** put text straight on a busy part of a picture: use a bubble or an empty part.
- **Don't** use tomato for small text.
- **Don't** add anything that moves by itself, or load anything from another site.
- **Don't** use purple gradients, glowing shapes or a dark page with a prompt box: the usual signs of a page about AI.
