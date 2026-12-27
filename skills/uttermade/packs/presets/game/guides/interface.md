# The interface of the game

Adopted from the Uttermade `game` preset. Everything the player reads or
presses is drawn by the engine, in the picture of the game: the start, the
menus, the pause, the settings, the score, the end.

## The rule

**No page elements over the game.** No HTML and no CSS for menus, buttons,
scores, messages or windows. The engine draws them with the same letters,
colours and light as the rest, so they belong to the world, look the same in a
browser and in a program, are in every picture and recording, and work with
keys, a mouse, a finger and a gamepad.

The page keeps only what the engine cannot do:

- the canvas, the title of the page and its icon;
- one plain sentence when the game cannot start, for example because there is
  no graphics card it can use: then there is no engine to draw it;
- what is chosen, said to people who use a screen reader, and never shown;
- a hidden field while the player types a name on a phone, because it opens the
  keyboard. What is typed is drawn by the engine.

For a game made of files, look the names up in the manual of the installed
engine: "Menus and screens" and "Screens of its own". What draws a program's
interface, `@driftengine/ui2d/interface`, is described in the README and the
types of `@driftengine/ui2d`: the manual shows an older way.

## A game made of files

Menus, shops and score are files in `game/screens/`. With `holds`, the game
waits while the screen is up. What the ready-made player shows by itself is
made of page elements, so replace it:

| Ready-made | Instead |
|------------|---------|
| The score and the messages | `"hud": "engine"` in the settings of `game/game.json` |
| The pause | `"pause": false` in the same settings, a button of your own in `input`, and a rule that shows the screen `pause` when it is pressed |
| The first screen | `immediate: true` in `GamePlayer.create`, and a rule that shows the screen `start` when the scene starts |
| The end | A rule that shows the screen `ended`, in the place of the steps `win` and `lose`. The playthroughs then look at the variable that rule waits for. |

A screen that asks for more than files can say is made one level deeper, in the
game's own code, and still with the engine.

## A game that is a program

Add `@driftengine/ui2d` to its packages. All the screens are one tree, and one
pass draws it, once a frame: `src/view/interface.ts`.

```ts
import { srgbColor } from '@driftengine/core';
import type { RendererApi } from '@driftengine/core';
import {
  addUiChild,
  createUiInput,
  createUiNode,
  layoutUiTree,
  resetUiInput,
  routeUiKey,
  routeUiPointer,
  setUiFocus,
  uiFocusNext,
  uiFocusPrevious,
  uiNodeNamed,
} from '@driftengine/ui2d';
import type { UiNode, UiNodeOptions } from '@driftengine/ui2d';
import {
  GlyphAtlas,
  TextLines,
  UiStore,
  createPagePainter,
  createPixelPainter,
  createUiPass,
  drawUiBox,
  drawUiText,
} from '@driftengine/ui2d/interface';

/** Red, green, blue and how solid it is, from 0 to 1. Without the fourth number nothing is seen, and nothing complains. */
export type Paint = readonly [red: number, green: number, blue: number, solid: number];

/** A colour as the eye picked it, in six figures: `paint('d2382c')`. */
export function paint(hex: string, solid = 1): Paint {
  const part = (at: number): number => Number.parseInt(hex.slice(at, at + 2), 16) / 255;
  const [r, g, b] = srgbColor(part(0), part(2), part(4));
  return [r, g, b, solid];
}

/** How a piece looks. Sizes are in pixels of the page. */
export interface Look {
  readonly ink?: Paint;
  readonly size?: number;
  readonly weight?: number;
  /** Large letters: they become smaller where the screen is narrow or low. */
  readonly fits?: boolean;
  readonly box?: Paint;
  readonly round?: number;
  readonly line?: Paint;
  readonly lineWidth?: number;
  readonly shadow?: Paint;
  /** The same piece when it is the one that Enter would press. It is drawn a little larger too. */
  readonly chosen?: { readonly ink: Paint; readonly box: Paint; readonly line?: Paint };
}

/** From one line of letters to the next, in heights of a letter. */
const LINE = 1.4;
const NONE: Paint = [0, 0, 0, 0];

/** What is drawn for a piece, made once and written over, so that a frame makes nothing new. */
interface Drawn {
  look: Look;
  readonly lines: TextLines;
  readonly style: {
    face: { family: string; weight: number };
    size: number;
    wrap: number;
    density: number;
  };
}

/**
 * The menus, the words and the numbers of the game, drawn by the engine in the picture of the game.
 *
 * All screens are in one tree, drawn once a frame: a pass is drawn only once a frame, and the pointer followed only once.
 * What always shows, such as the score, is a screen that is not hidden. A menu is opened with `open`, and then the keys
 * and the pointer are its alone.
 */
export function createInterface(renderer: RendererApi, canvas: HTMLCanvasElement, family: string) {
  const atlas = new GlyphAtlas(createPagePainter() ?? createPixelPainter());
  const pass = createUiPass(new UiStore(atlas), { label: 'interface' });
  const handle = renderer.registerPass(pass);
  const everything = createUiNode({ width: 'grow', height: 'grow' });
  const drawn = new Map<UiNode, Drawn>();
  const input = createUiInput();
  /** The menu that is open. */
  let front: UiNode | null = null;

  /** One pointer at a time: the last that landed. `landed` keeps a tap that began and ended between two frames. */
  const pointer = { id: -1, x: -1, y: -1, down: false, landed: false, moved: false, finger: false };
  function place(event: PointerEvent): void {
    const box = canvas.getBoundingClientRect();
    pointer.x = event.clientX - box.left;
    pointer.y = event.clientY - box.top;
  }
  function forget(): void {
    pointer.x = -1;
    pointer.y = -1;
  }
  canvas.addEventListener('pointermove', (event) => {
    if (pointer.down && event.pointerId !== pointer.id) return;
    place(event);
    pointer.moved = true;
  });
  canvas.addEventListener('pointerdown', (event) => {
    place(event);
    pointer.id = event.pointerId;
    pointer.finger = event.pointerType === 'touch';
    pointer.down = true;
    pointer.landed = true;
  });
  addEventListener('pointerup', (event) => {
    if (event.pointerId !== pointer.id) return;
    place(event);
    pointer.down = false;
  });
  addEventListener('pointercancel', (event) => {
    if (event.pointerId !== pointer.id) return;
    forget();
    pointer.down = false;
  });
  canvas.addEventListener('pointerleave', (event) => {
    if (event.pointerType === 'mouse') forget();
  });

  /** For people who listen to the screen: what is chosen is said, and nothing is shown. */
  const spoken = document.createElement('p');
  spoken.setAttribute('aria-live', 'polite');
  spoken.style.cssText =
    'position:fixed;top:0;left:0;margin:0;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)';
  canvas.after(spoken);

  function add(parent: UiNode, options: UiNodeOptions, look?: Look): UiNode {
    const node = addUiChild(parent, createUiNode(options));
    if (look !== undefined) restyle(node, look);
    return node;
  }

  function restyle(node: UiNode, look: Look): void {
    const own = drawn.get(node);
    if (own !== undefined) own.look = look;
    else {
      const face = { family, weight: look.weight ?? 400 };
      drawn.set(node, {
        look,
        lines: new TextLines(),
        style: { face, size: 0, wrap: 0, density: 1 },
      });
    }
  }

  function measure(node: UiNode): void {
    if (node.hidden) return;
    const own = drawn.get(node);
    if (own !== undefined && node.text !== '') {
      const { look, lines, style } = own;
      const size = look.size ?? 20;
      style.size = look.fits
        ? Math.min(size, renderer.cssWidth * 0.135, renderer.cssHeight * 0.15)
        : size;
      style.density = devicePixelRatio;
      lines.set(atlas, node.text, style);
      node.contentWidth = lines.width;
      node.contentHeight = style.size * LINE * lines.lines;
    }
    for (const child of node.children) measure(child);
  }

  /* Written over for every piece, so that a frame makes nothing new. */
  const at = { x: 0, y: 0, w: 0, h: 0, tall: 0, align: 0.5, density: 1, swell: 1, down: 0 };
  const ink = { size: 0, color: NONE, opacity: 1, soft: 0 };

  function drawPiece(node: UiNode): void {
    if (node.hidden) return;
    const own = drawn.get(node);
    if (own !== undefined) {
      const { look, lines, style } = own;
      const isChosen = node.interactive && (node.focusable ? input.focused === node : node.hovered);
      const chosen = isChosen ? look.chosen : undefined;
      const larger = chosen !== undefined && !node.pressed ? 3 : 0;
      const { x, y, w, h } = node.rect;
      const round = look.round ?? 0;
      const { batch } = pass;
      if (look.shadow !== undefined)
        drawUiBox(batch, x, y + 8, w, h, look.shadow, 1, round, NONE, 0, 16);
      const box = chosen?.box ?? look.box;
      if (box !== undefined || look.line !== undefined) {
        drawUiBox(
          batch,
          x - larger,
          y - larger,
          w + larger * 2,
          h + larger * 2,
          box ?? NONE,
          1,
          round + larger,
          chosen?.line ?? look.line,
          look.line === undefined ? 0 : (look.lineWidth ?? 2),
        );
      }
      if (node.text !== '') {
        ink.size = style.size;
        ink.color = chosen?.ink ?? look.ink ?? NONE;
        at.x = x + node.paddingLeft;
        at.y = y + node.paddingTop;
        at.w = w - node.paddingLeft - node.paddingRight;
        at.h = h - node.paddingTop - node.paddingBottom;
        at.tall = ink.size * LINE;
        at.density = devicePixelRatio;
        drawUiText(batch, lines, at, ink);
      }
    }
    for (const child of node.children) drawPiece(child);
  }

  /** Gives the pointer to the menu that is open, or to what always shows. Answers the button that was pressed. */
  function follow(): UiNode | null {
    const root = front ?? everything;
    if (pointer.landed) {
      // Whatever the frame before saw, this is a new press.
      routeUiPointer(input, root, pointer.x, pointer.y, false);
      routeUiPointer(input, root, pointer.x, pointer.y, true);
      pointer.landed = false;
    }
    const pressed = routeUiPointer(input, root, pointer.x, pointer.y, pointer.down);
    // One button is chosen, never two: a pointer that moves onto a button takes the choice from the keys.
    if (pointer.moved && input.hovered?.focusable) setUiFocus(input, input.hovered);
    pointer.moved = false;
    // A finger that was lifted points at nothing.
    if (pointer.finger && !pointer.down) forget();
    return pressed;
  }

  return {
    /** A whole screen, hidden to begin with. What is in it is put in a column, in the middle, unless `options` say else. */
    screen(options: UiNodeOptions = {}, look?: Look): UiNode {
      const whole = { width: 'grow', height: 'grow', absolute: true, hidden: true } as const;
      return add(
        everything,
        { direction: 'column', align: 'center', justify: 'center', ...options, ...whole },
        look,
      );
    },
    add,
    restyle,
    /** Opens a menu with its first button chosen, in the place of the one that was open. `null` closes it. */
    open(menu: UiNode | null): void {
      if (front !== null) front.hidden = true;
      if (menu !== null) menu.hidden = false;
      front = menu;
      resetUiInput(input);
      // A finger that is down already did not land on this menu, so lifting it presses nothing.
      input.wasDown = pointer.down;
      pointer.landed = false;
      setUiFocus(input, menu === null ? null : uiFocusNext(menu, null));
    },
    /** Where the middle of a button is, in pixels of the page: for the script that plays the game. */
    middle(name: string): { x: number; y: number } | null {
      const node = uiNodeNamed(front ?? everything, name);
      return node && { x: node.rect.x + node.rect.w / 2, y: node.rect.y + node.rect.h / 2 };
    },
    /** The pointer or the finger is on a button, so it is not for the game. */
    get holding(): boolean {
      return input.pressed !== null;
    },
    /** One key for the menu that is open, by its `KeyboardEvent.key`: a gamepad sends the key each of its buttons stands for. */
    key(key: string, shift = false): UiNode | null {
      if (front === null) return null;
      if (key === 'ArrowDown') setUiFocus(input, uiFocusNext(front, input.focused));
      else if (key === 'ArrowUp') setUiFocus(input, uiFocusPrevious(front, input.focused));
      else return routeUiKey(input, front, key, shift);
      return null;
    },
    /** Once a frame, last of all that is drawn. Answers the button that was pressed. */
    draw(): UiNode | null {
      measure(everything);
      layoutUiTree(everything, 0, 0, renderer.cssWidth, renderer.cssHeight);
      const pressed = follow();
      const said = input.focused?.text ?? '';
      if (spoken.textContent !== said) spoken.textContent = said;
      pass.reset();
      pass.setScreen(renderer.cssWidth, renderer.cssHeight);
      drawPiece(everything);
      renderer.drawPass(handle);
      return pressed;
    },
  };
}

export type Interface = ReturnType<typeof createInterface>;
```

A score that always shows, and a pause menu. The colours and the letters are the
foundations of the game, not these:

```ts
const PAPER = paint('f5e6c7');
const INK = paint('2b2430');
const BUTTON: Look = {
  size: 22,
  weight: 600,
  ink: INK,
  round: 16,
  box: paint('e0cca8'),
  chosen: { ink: PAPER, box: paint('c8643c') },
};

const ui = createInterface(renderer, canvas, 'Georgia, serif');
const score = ui.screen({ align: 'end', justify: 'start', padding: 16 });
const points = ui.add(score, { padding: 10 }, { size: 24, weight: 700, ink: PAPER, box: INK, round: 14 });
score.hidden = false;

const pause = ui.screen();
const sheet = ui.add(pause, { padding: 28, gap: 12, align: 'stretch' }, { box: PAPER, round: 28 });
ui.add(sheet, { text: 'Paused', padding: 6 }, { size: 44, weight: 700, ink: INK, fits: true });
for (const [name, text] of [
  ['carryOn', 'Carry on'],
  ['again', 'Start again'],
] as const) {
  ui.add(sheet, { name, text, padding: 14, interactive: true, focusable: true }, BUTTON);
}
```

`ui.open(pause)` opens a menu and `ui.open(null)` closes it. While one is open,
give it each key with `ui.key(event.key)`. Set `points.text` when the number
changes, and call `ui.draw()` last in the frame, before `renderer.endFrame()`.
Both `key` and `draw` answer the button that was pressed, by its `name`.

- **A gamepad** sends no keys: read `input.pad(0)` once a frame, and give the
  menu `ArrowDown`, `ArrowUp` or `Enter` for the cross, the stick and the lower
  button. The stick counts once each time it is pushed.
- **A finger** has no Escape: show a small pause button while the game is played.
  When `ui.holding` is true, the finger is on a button and not for the game.
- **The press that closes a menu is not a move in the game.** Space or the lower
  button would also jump: ignore them until they are let go. And when a round
  ends, wait half a second before a button can be pressed, because somebody is
  still playing.
- **Letters** come from the fonts of the player's device, in any language,
  joined and from right to left where the language wants it. For letters of your
  own, load the font file with `FontFace` before the first screen, and list it
  in `docs/design/assets.md`.
- **Colours have four numbers**, and the fourth says how solid they are. Without
  it nothing is seen and nothing complains.
- **Sizes** are in pixels of the page. `fits` makes a title smaller on a small
  screen; try every other row on a phone 320 pixels wide.
- What is in a piece goes down in a column, unless it says `direction: 'row'`.

## Look at it

- Open the pictures with each screen up, on both backends, on a wide screen and
  on a phone, upright and sideways. A menu can answer every key and still be
  invisible.
- Go through each screen with keys only, with a gamepad only and with a finger
  only. What is chosen is always clear.
- Try the longest language, and one that is read from right to left when the
  game has one.
