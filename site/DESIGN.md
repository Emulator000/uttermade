---
name: Uttermade
description: One real room in real light, with living things on its screen.
colors:
  tomato: "#d23b12"
  tomato-mark: "#e2461b"
  ground: "#eff0ef"
  wall: "#e7e9e9"
  sheet: "#ffffff"
  ink: "#14181c"
  ink-hover: "#343c43"
  soft: "#50585f"
  soft-on-wall: "#373e45"
  rule: "#d3d6d6"
  edge: "#858d93"
  scroll-handle: "#a4abaf"
  night-wall: "#3b3d41"
  night-ink: "#f5f2ec"
  night-soft: "#dcdcda"
typography:
  display:
    fontFamily: "'Site Sans', 'Segoe UI', system-ui, sans-serif"
    fontSize: "min(6rem, calc(96 * var(--u)))"
    fontWeight: 560
    lineHeight: 1
    letterSpacing: "-0.028em"
    fontVariation: "'wdth' 112"
  headline:
    fontFamily: "'Site Sans', 'Segoe UI', system-ui, sans-serif"
    fontSize: "clamp(2rem, 1.3rem + 2.5vw, 3.5rem)"
    fontWeight: 560
    lineHeight: 1.04
    letterSpacing: "-0.028em"
    fontVariation: "'wdth' 112"
  title:
    fontFamily: "'Site Sans', 'Segoe UI', system-ui, sans-serif"
    fontSize: "clamp(1.35rem, 1.1rem + .8vw, 1.75rem)"
    fontWeight: 560
    lineHeight: 1.15
    letterSpacing: "-0.022em"
    fontVariation: "'wdth' 108"
  subtitle:
    fontFamily: "'Site Sans', 'Segoe UI', system-ui, sans-serif"
    fontSize: "1.25rem"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.012em"
  body:
    fontFamily: "'Site Sans', 'Segoe UI', system-ui, sans-serif"
    fontSize: "1.0625rem"
    fontWeight: 400
    lineHeight: 1.55
  code:
    fontFamily: "'Site Mono', ui-monospace, 'Cascadia Mono', Menlo, monospace"
    fontSize: ".92em"
    fontWeight: 450
    lineHeight: 1.55
rounded:
  button: "9px"
  option: "10px"
  control: "12px"
  panel: "16px"
spacing:
  side-tablet: "1.5rem"
  side-phone: "1.25rem"
  section: "clamp(4.5rem, 9.5vw, 9.5rem)"
components:
  button-primary:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.sheet}"
    rounded: "{rounded.button}"
    padding: ".9rem 1.35rem"
  button-primary-hover:
    backgroundColor: "{colors.ink-hover}"
  button-primary-night:
    backgroundColor: "{colors.night-ink}"
    textColor: "{colors.ink}"
  button-plain:
    backgroundColor: "transparent"
    rounded: "{rounded.button}"
    padding: ".8rem 1.15rem"
  copy-line:
    backgroundColor: "{colors.sheet}"
    typography: "{typography.code}"
    rounded: "{rounded.control}"
    padding: ".3rem"
  file-panel:
    backgroundColor: "{colors.sheet}"
    rounded: "{rounded.panel}"
  file-option-chosen:
    backgroundColor: "{colors.ground}"
    rounded: "{rounded.option}"
    padding: ".95rem 1.1rem 1rem"
---

# Design System: Uttermade

## Overview

**Creative North Star: "The Lit Room"**

The first screen is a wall and a table in real light, with a screen standing on it. The room is one 3D scene. What is on its screen is alive: a small app or game that the visitor can use. The things around it belong to the people who would use it: tins, apples and van keys for the food bank; a mug, a paper boat and sardines for the lighthouse.

The rest of the page stays quiet: a pale neutral ground, near-black ink, thin rules and black buttons. It shows pieces of the thing being made instead of describing it. The pictures and the live things carry the character, so the page needs no decoration.

The example app (`public/js/rota.js`) and game (`public/js/keeper.js`) have looks of their own. They are content: do not take site styles from them.

**Key Characteristics:**

- One room, one table, one light; the night is the same room.
- Live elements fitted exactly into rendered pictures.
- One tomato orange, found on things.
- Large, slightly wide headlines; plain, readable text.
- Quiet at rest: one large change, small answers to touch.

## Colors

A cool, pale neutral page with one warm colour. `public/styles.css` holds the tokens.

### Primary

- **Tomato** (#d23b12, `--accent`): taken seats, and the tins and key ring in the pictures. The page also uses it for the selection, the writing caret, the focus ring of the wish screen and the step numbers of the guide.
- **Mark Tomato** (#e2461b): only the small screen inside the logo.

### Neutral

- **Ground** (#eff0ef) is the page; **Wall** (#e7e9e9) is behind the room; **Sheet** (#ffffff) is for things to copy, read or write in.
- **Ink** (#14181c): text, main buttons, chosen states. **Ink Hover** (#343c43): the main button under the pointer.
- **Soft** (#50585f): secondary text. In the room, `--soft` becomes the darker **Soft on Wall** (#373e45), because the picture behind it varies.
- **Rule** (#d3d6d6): separating lines only. **Edge** (#858d93): the border of a plain button.
- **Scroll Handle** (#a4abaf).
- **Night Wall** (#3b3d41), **Night Ink** (#f5f2ec), **Night Soft** (#dcdcda).

Measured contrast: ink on ground 15.6:1; soft on ground 6.3:1; white on tomato 4.8:1; tomato on ground 4.2:1. In a sampled night capture, night soft on the lit wall beside the introduction is about 4.7:1, so do not make it darker.

### Named Rules

**The Tomato Rule.** Orange belongs to things. A new use needs an object or a taken place behind it, not a wish for emphasis. As text on the ground it is only safe at 24px or more.

**The Quiet Ground Rule.** Sections share one ground. Separate them with space and thin rules, not coloured bands.

## Typography

**Display and Body Font:** Site Sans (with Segoe UI, system-ui)
**Code Font:** Site Mono (with ui-monospace, Cascadia Mono, Menlo)

One modern sans, a little wide in headlines. Chinese, Japanese and Arabic are set in the visitor's own system fonts, without tight spacing (end of `styles.css`). The two files in `public/fonts/` are reduced copies of Mona Sans and Mona Sans Mono, Latin only: `site-sans.woff2` has weights 400 to 700 and widths 100% to 115%; `site-mono.woff2` has weights 400 to 600. There is no italic. Keep the changed names and `OFL.txt`, as the licence asks.

### Hierarchy

- **Display** (560, width 112%, up to 6rem, line 1): the first headline. The wish headline uses 84 units; other pages use `clamp(2.7rem, 1.4rem + 5vw, 6rem)`.
- **Headline** (560, width 112%, 2 to 3.5rem, line 1.04): sections, at most 15em wide.
- **Title** (560, width 108%, 1.35 to 1.75rem): steps. Table heads and guide steps are close variants.
- **Subtitle** (600, 1.25rem): small lists; questions use 1.22rem.
- **Body** (400, 1.0625rem, line 1.55): blocks of text stay within 30em or 44rem. Notes go down to .97rem.
- **Code** (450, .92em): only what is typed, or read in files.

Emphasis is weight 560 to 640 and ink against soft, never a coloured word.

## Layout

Content is 1296 units wide; `--side` is the margin. Sections are asymmetric two-column grids (5:7, 5:8, 7:6), with `clamp(4.5rem, 9.5vw, 9.5rem)` above each.

**The picture unit.** `--u` is one design unit of the room picture: one CSS pixel when the page is 1440 wide.

`--u: max(min(100cqw / 1440, 1.2px), 100cqw / 1800)`

It is written on `:root` but resolves where it is used, against the `body`, which has `container-type: inline-size`. So the scrollbar does not count. It stops growing at 1.2px, until the 1800-unit picture would no longer fill the page.

The pictured screen and the live one are the same rectangle:

| | Wide picture | Tall picture |
|---|---|---|
| Size | 1800 x 1180 | 560 x 768 |
| Screen body: left, top, width, height | 632, 452, 916, 584 | 105, 40, 350, 560 |
| Live screen, 12 units inside | 644, 464, 892, 560 | 117, 52, 326, 536 |

**The Same Rectangle Rule.** The body values are `PX, PY, PW, PH` in `room/room.py`; the live ones are in `.made` and `.screen`. Change both or neither. Inside a room, do not place an element that has its own `container-type`, do not register `--u` with `@property`, and do not position live things in percentages or rem.

**Breakpoints.** At 82rem the conversation gets tighter. At 72.5rem the words go above the table, the room is centred on its screen (`--middle: 1090`), and `--u` is `(100cqw - 3rem) / 916`. At 37.5rem the tall picture takes over (`--u: 100cqw / 390`) and columns stack. At 22.4rem the last link of the top menu goes. The `sizes` of the room images repeat this arithmetic: change them together.

### Making a picture

Every scene comes from `room/room.py`, with Blender 5.3. From this folder:

```sh
blender -b --python room/room.py -- morning wide 2 48 day.png
cwebp -q 90 -m 5 -sharp_yuv -resize 1800 0 day.png -o public/img/room-day-1800.webp
```

The arguments are scene (`morning`, `night`, `wish`), format (`wide`, `tall`, `close`, `pair`), scale, samples and output. `THREADS=4` uses fewer cores; `WIND=1` moves the leaves. `room/README.md` lists every picture and its settings: add each new one there.

- For a new picture, reuse `close` or `pair`, or add a format; keep the materials, the sun and the table.
- Wide pictures are saved 1260, 1800, 2520 and 3600 pixels wide. Phones get a `tall` one.
- Day, wind and night must share camera and objects' screen position, because they fade into each other.
- If the wall changes, make `wall.webp` again and match the night gradient in `.room::before` to the picture's upper edge.
- Leave space for the words where they stand on the wall, and check their contrast there.

## Elevation & Depth

Depth comes from the light in the pictures. Outside them the page is flat, except for a few sheets that hold something.

### Shadow Vocabulary

- **Line** (`0 0 0 1px rgb(20 24 28 / .1), 0 1px 1px rgb(20 24 28 / .05), 0 8px 18px -10px rgb(20 24 28 / .22)`): a line to copy.
- **Panel** (`0 0 0 1px rgb(20 24 28 / .07), 0 24px 48px -36px rgb(20 24 28 / .35)`): the file reader.
- **Message** (`0 10px 24px -16px rgb(20 24 28 / .4)`): the message in the last step.
- **Table shade** (a gradient from `rgb(20 24 28 / .26)` to nothing in 1.9rem): on the element right below a room, across the full width.

**The Real Light Rule.** A gradient is allowed only as light, shade, or a picture fading into the page.

### Reading from the right

Arabic turns the page around: write spacing and sides with logical properties (`margin-inline-start`, `inset-inline-end`). The room is a picture of a place and does not turn: `.scene`, `.said` and `.screen` keep their physical positions, and only the words in them turn. Code and file excerpts always read from the left.

## Shapes

Radii grow with the object: 9px for buttons, 10px for options, 12px for controls and copy lines, 16px for pictures and panels (12px for pictures on phones). The live screen has the radius of the pictured one: 8 units wide, 14 tall. Rules are 1px. Chosen states use a 2px line or a filled shape. Icons are few, drawn as simple SVG lines: a check, an arrow, a plus.

## Components

### Buttons

Compact and certain. The main button (`.go`) is ink with white text, weight 560; it lightens on hover and shrinks to .97 when pressed. The plain one (`.plain`) has a 1px border that takes the text colour on hover. Focus is a 2px ink outline, 3px away, white at night. No disabled style exists for these two.

### Line to copy

A white sheet with code and a main button of the same height (`.line`). The button answers with a word, "Copied" or "Selected"; the install form answers in the line below. Keep a way to copy by hand.

### Choices

They are radio buttons, so they work without JavaScript. The two-part switch (`.pick`) slides an ink block; the moments (`.moments`) draw a 2px underline; the file list (`.folder`) fills the chosen row with ground. The agent list is a native select with only a bottom line.

### Lists, table and questions

Thin rules, no cards. The list of what needs a yes uses ink rules and weight 560. Questions are native `details`, with a plus that turns into a minus. On phones the table becomes stacked rows.

### Navigation

The logo and plain text links; the underline appears on hover and on the current page. The top menu lies over the picture. Phones and small tablets keep only "First time here?" and the languages. The menu of languages is a native `details` with a small globe; it opens a white panel, also at night. The offer to read the page in another language is one white sheet in the lower corner, shown once.

### The room

`.room` holds a decorative `.scene` (empty `alt`), the words, and a live `.screen`. Text on the wall uses the room's own `--soft`. Choosing the game brings the night: a `:has()` rule changes the colours and fades in the night picture in .9s. Only the room, its controls and the top menu change; the page below stays light. This is a state of the story, not a dark theme.

### Scrollbars

A slim, rounded #a4abaf handle on a clear track: soft on hover, ink when dragged. WebKit parts are used where they exist, and `scrollbar-width` and `scrollbar-color` elsewhere. Do not set both: the standard properties switch the drawn ones off.

### Motion

Small answers take .2 to .3s, controls .4 to .5s, the night .9s. Most movement uses `cubic-bezier(.16, 1, .3, 1)`. Leaves move once after loading (4.8s, not on phones or with data saving), and new words of the conversation rise in .7s.

**The Ready Rule.** No transition runs before `page.js` adds `ready` to `html`, two frames after the first drawing. Without this, a restored choice would make the room fade at load. The rule covers transitions only: the words of the conversation are a CSS animation and do play at load.

With reduced motion, all CSS transitions and animations stop, the wind picture is not fetched, and the game stays still until it is played. Canvas movement must check the preference itself.

## Do's and Don'ts

### Do:

- **Do** begin a new page with `.opening`: the wall in its light, fading into the ground.
- **Do** make new pictures from the same room, and record how in `room/README.md`.
- **Do** show a real piece of the thing being made, and say that examples are examples.
- **Do** keep pages readable without JavaScript, by keyboard and with reduced motion.
- **Do** serve everything from the site: no inline styles, inline scripts or outside requests. `public/_headers` blocks them.

### Don't:

- **Don't** use marker lettering, pins, or tilted and paper-like pages.
- **Don't** mark words with colour, or give the person and the agent a colour each.
- **Don't** make a dark page. Night happens in the room, when the game is chosen.
- **Don't** use a floating browser window, purple gradients, glowing shapes, or a dark page with a prompt box.
- **Don't** use stock photographs or pictures from an AI model.
- **Don't** let anything on the page repeat by itself. The game, before it is played, is the one exception.
