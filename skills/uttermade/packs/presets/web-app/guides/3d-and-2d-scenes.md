# 3D and 2D scenes

Adopted from the Uttermade `web-app` preset, because this product shows
something that ordinary page elements cannot: a model to turn around, a
configurator, a floor plan, a map, a simulation, a dense drawing with
thousands of parts. The rest of the product stays an ordinary web
application.

## When to use a scene

- The person must **see or handle** something in space, or a picture has too
  much in it for the page to draw smoothly.
- Not for decoration, and not for ordinary charts, tables, icons or
  photographs. HTML and SVG are lighter and easier to use for everybody.
- When the scene is the product and people play with it, it is a game: the
  `game` preset fits better.

## The engine

Scenes are drawn with **DriftEngine** (`@driftengine/core`, plus
`@driftengine/ui2d` for flat drawings and other packages of the engine when
needed). It draws with WebGPU and falls back to WebGL 2.

- Engine facts come from the installed version: install `@driftengine/mcp` as
  a development dependency, read its manual in
  `node_modules/@driftengine/mcp/content/manual/`, and look names up before
  using them. Do not rely on memory.
- `npm create @driftengine@latest . -- --skill --mcp` adds the engine's skills
  and tools for agents, and changes none of the project's documents. Its skill
  for making whole games is not meant for a scene in an application.
- The newest release of the engine is always welcome: upgrade its packages
  together, run that command again, and look at the scene before and after.
- Anything can be built directly on the engine's packages. A visual editor is
  never required.

## How a scene lives in the application

- **Only in the browser.** The scene is a module whose name ends in
  `.client.ts`, loaded with a dynamic `import()` inside an effect. The server
  never loads the engine, and people who never open the page never download
  it.
- **A component of the design system** holds the canvas and gives it its size,
  its name and its states: loading, ready, not available, failed. Features use
  that component.
- **One function starts it, and returns the function that stops it.** Stopping
  ends the loop, removes the listeners and releases the renderer. React runs
  effects twice in development, so starting and stopping in a row must leave
  nothing behind.

```ts
import { createRenderer, startLoop } from '@driftengine/core';

export async function mountScene(canvas: HTMLCanvasElement): Promise<() => void> {
  const { renderer } = await createRenderer(canvas, { maxDevicePixelRatio: 1.75 }, { splash: false });
  renderer.resize();
  const watch = new ResizeObserver(() => { renderer.resize(); });
  watch.observe(canvas);
  const stop = startLoop({
    simulate: () => { /* change the state, in fixed steps */ },
    render: () => { /* beginFrame, draw, endFrame */ },
  });
  return () => {
    stop();
    watch.disconnect();
    renderer.dispose();
  };
}
```

```tsx
useEffect(() => {
  let left = false;
  let leave: (() => void) | undefined;
  void import('./plan.client').then(async ({ mountScene }) => {
    if (left || canvas.current === null) return;
    leave = await mountScene(canvas.current);
    if (left) leave();
  });
  return () => {
    left = true;
    leave?.();
  };
}, []);
```

- **The application owns the data.** The scene receives it as plain values and
  reports what the person did ("this part was chosen"). It never reads or
  writes the database.
- **Calculations live in `*.domain.ts`**, without the engine, with their own
  tests. A scene shows a measure; it does not decide it.
- Stop drawing when nothing moves or the scene is out of sight. A page that
  stays open all day must not warm the computer.

## Everybody can use it

- A canvas is a blank for a screen reader. Everything that can be read or done
  in the scene can also be read or done with ordinary elements next to it: a
  list of the parts, a table of the measures, fields for the values.
- The canvas has a name that says what it shows. If it can be operated, it can
  be reached and used with the keyboard, and what is selected is announced.
- Movement follows the person's setting for less movement.
- When neither WebGPU nor WebGL 2 is available, the ordinary elements remain,
  with one calm sentence.

## Security and weight

- The engine works with a strict content security policy that allows scripts
  only from the application itself. If a package asks for more, find out why
  before loosening it: weakening the policy is delicate work.
- A model that does not exist yet can be made with a script in Blender, as
  `uttermade/presets/game/guides/3d-models.md` describes.
- Models and pictures are files of the application, checked like any upload
  when people can add their own, and listed with their licence when they come
  from outside.
- The engine is loaded only on the pages that use it. Check the size of the
  build before and after.

## Tests

- The rules and the measures: unit tests, without the engine.
- The page: an end-to-end test that uses the ordinary elements next to the
  scene, and checks that the page works while the scene is not available.
- The picture: the engine's `look` opens the running application on the real
  graphics card with both backends, and fails when it is blank or reports an
  error. Hosted continuous integration rarely has a graphics card, so run it
  on the computer in use, and open the pictures.
