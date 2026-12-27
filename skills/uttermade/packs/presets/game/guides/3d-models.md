# 3D models

Adopted from the Uttermade `game` preset, because this game is in 3D. A 3D
program makes better characters, creatures and objects than shapes put
together in code, and the engine reads what it makes. The agent works in the
program with scripts: the game owner never has to open it.

## What to model

- **Model** what the player looks at: characters, creatures, vehicles, tools,
  the few objects that give a place its character.
- **Make in code** what is simple, repeated or changes while playing: ground,
  walls, plain props, effects, whatever the game builds by itself.
- The first playable needs no models. They come in Phase 3, one of each kind
  first, seen in the game before the next ones are made.

## Which program

1. **Look at what is here.** `sh scripts/doctor.sh` names Blender, and how to
   start it, when it finds it. When it says nothing, look for other programs
   that make 3D models.
2. **Ask the game owner once**, in plain words, whether they already draw or
   build in 3D, and with what. Their program and their own work come first.
3. **With no program here**, recommend Blender: free, open source, on every
   system. Say what it changes for this game, how large the download is today,
   and that they never have to open it. Install it only after a yes, from
   blender.org or the system's own shop of programs. If they prefer not to,
   make the pieces in code and go on: nothing waits for it.
4. **Write the answer** in a decision record, so that nobody asks again.

When Blender is in an unusual place, the `BLENDER` variable names it. Blender
is what this guide was tried with. Another program fits when it can
save a `.glb` or `.gltf` file. If it can be run by a script, work as below. If
it only works by hand, guide the person through the export, one step at a time.
When your own tools include a connection to a 3D program, use it to look and to
try, and still keep the script or the source file in the project.

## How a model is made

Each model is a small script in `models/`, kept with the project. It makes one
file: in `public/models/` when the game is a program, in `game/assets/models/`
when it is made of files. To change the model, change the script and run it
again: a longer tail is one number.

```sh
<how to start Blender> --background --factory-startup --python-exit-code 1 \
  --python "$PWD/models/toy.py" -- "$PWD/public/models/toy.glb"
```

- `--background` opens no window, and `--factory-startup` leaves the person's
  own settings alone.
- Write every path in full. Blender installed as a Flatpak starts in a folder
  of its own, and sees only the folders named by `--filesystem`.
- The command fails when the script fails. Read what it printed before going
  on.

`models/kit.py` holds what all the models share, so that they look like one
family. Take the colours from the foundations of the game, and add to the kit
the shapes this game needs. It starts with five: `ball`, `box`, `tube` for what
is bent, `turned` for what is round like a pot, and `melt`, which turns
overlapping pieces into one smooth body. `melt` is what makes a 3D program
worth having: use it for whatever is alive. Python leaves a
`models/__pycache__/` folder behind: ignore it in git.

```python
"""What every model of this game shares: the colours, how pieces are made, the skeleton, the movements, the export."""
import math
import os
import sys

import bpy

FPS = 30
# The colours of docs/design/identity.md, as they look on a screen.
COLOURS = {'main': 'c8643c', 'light': 'f2dcb8', 'dark': '2b2430', 'glow': 'ffd36b'}


def start():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = FPS


def material(colour, rough=0.8, glow=0.0):
    """One plain colour. Blender counts in linear light, so what the eye picked is converted."""
    name = f'{colour}-{rough}-{glow}'
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    made = bpy.data.materials.new(name)
    made.use_nodes = True
    surface = made.node_tree.nodes['Principled BSDF'].inputs
    screen = [int(COLOURS[colour][i:i + 2], 16) / 255 for i in (0, 2, 4)]
    linear = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in screen]
    surface['Base Color'].default_value = (*linear, 1)
    surface['Roughness'].default_value = rough
    if glow:
        surface['Emission Color'].default_value = (*linear, 1)
        surface['Emission Strength'].default_value = glow
    return made


def skeleton(name, bones):
    """bones: name -> (where it turns, where it ends, its parent or None). Parents come first."""
    rig = bpy.data.objects.new(name, bpy.data.armatures.new(name))
    bpy.context.scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode='EDIT')
    for bone, (head, tail, parent) in bones.items():
        made = rig.data.edit_bones.new(bone)
        made.head, made.tail = head, tail
        if parent:
            made.parent = rig.data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    for bone in rig.pose.bones:
        bone.rotation_mode = 'XYZ'
    return rig


def _select(thing):
    bpy.context.scene.collection.objects.link(thing)
    bpy.ops.object.select_all(action='DESELECT')
    thing.select_set(True)
    bpy.context.view_layer.objects.active = thing


def _apply(piece):
    for modifier in list(piece.modifiers):
        bpy.ops.object.modifier_apply(modifier=modifier.name)


def _finish(size, colour, bones, look):
    piece = bpy.context.object
    piece.scale = size
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    piece.data.materials.append(material(colour, **look))
    piece['bones'] = [bones] if isinstance(bones, str) else list(bones or [])
    return piece


def ball(at, size, colour, bones=None, turn=(0, 0, 0), detail=3, **look):
    """A rounded piece. `bones`: the bone it follows, or several to bend between them."""
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=1, location=at, rotation=turn)
    piece = _finish(size, colour, bones, look)
    bpy.ops.object.shade_smooth()
    return piece


def box(at, size, colour, bones=None, turn=(0, 0, 0), soft=0.03, **look):
    """A box, by its half sizes, with soft edges that catch the light."""
    bpy.ops.mesh.primitive_cube_add(size=2, location=at, rotation=turn)
    piece = _finish(size, colour, bones, look)
    edge = piece.modifiers.new('soft', 'BEVEL')
    edge.width, edge.segments = soft, 3
    _apply(piece)
    bpy.ops.object.shade_auto_smooth(angle=math.radians(40))
    _apply(piece)
    return piece


def tube(points, colour, bones=None, **look):
    """A bent piece, for tails, necks, arms and handles. points: (x, y, z, how thick it is there)."""
    line = bpy.data.curves.new('tube', 'CURVE')
    line.dimensions, line.bevel_depth, line.bevel_resolution, line.use_fill_caps = '3D', 1, 3, True
    along = line.splines.new('BEZIER')
    along.resolution_u = 6
    along.bezier_points.add(len(points) - 1)
    for knot, (x, y, z, thick) in zip(along.bezier_points, points):
        knot.co, knot.radius = (x, y, z), thick
        knot.handle_left_type = knot.handle_right_type = 'AUTO'
    _select(bpy.data.objects.new('tube', line))
    bpy.ops.object.convert(target='MESH')
    piece = _finish((1, 1, 1), colour, bones, look)
    bpy.ops.object.shade_auto_smooth(angle=math.radians(50))
    _apply(piece)
    return piece


def turned(at, outline, colour, bones=None, around=24, **look):
    """A round piece, as from a potter's wheel. outline: (distance from the middle, height), from the bottom up."""
    shape = bpy.data.meshes.new('turned')
    shape.from_pydata([(away, 0, up) for away, up in outline], [(i, i + 1) for i in range(len(outline) - 1)], [])
    piece = bpy.data.objects.new('turned', shape)
    piece.location = at
    _select(piece)
    wheel = piece.modifiers.new('wheel', 'SCREW')
    wheel.steps = wheel.render_steps = around
    wheel.use_merge_vertices = wheel.use_normal_calculate = True
    _apply(piece)
    piece = _finish((1, 1, 1), colour, bones, look)
    bpy.ops.object.shade_auto_smooth(angle=math.radians(40))
    _apply(piece)
    return piece


def melt(pieces, colour, bones=None, grain=0.025, **look):
    """Turns overlapping pieces into one smooth body, as if they were clay. `bones`: every bone it follows.
    A smaller `grain` keeps more detail and makes more faces."""
    whole = _together(pieces)
    whole.data.materials.clear()
    for kind, settings in (
        ('REMESH', {'mode': 'VOXEL', 'voxel_size': grain}),
        ('SMOOTH', {'factor': 0.6, 'iterations': 25}),
        ('DECIMATE', {'ratio': 0.5}),
    ):
        step = whole.modifiers.new(kind, kind)
        for setting, value in settings.items():
            setattr(step, setting, value)
        bpy.ops.object.modifier_apply(modifier=step.name)
    whole = _finish((1, 1, 1), colour, bones, look)
    bpy.ops.object.shade_smooth()
    return whole


def _together(pieces):
    bpy.ops.object.select_all(action='DESELECT')
    for piece in pieces:
        piece.select_set(True)
    bpy.context.view_layer.objects.active = pieces[0]
    if len(pieces) > 1:
        bpy.ops.object.join()
    return bpy.context.object


def _share(point, bones):
    """How much each bone moves a point: the nearer the bone, the more. The engine takes four at most."""
    near = []
    for bone in bones:
        a, b = bone.head_local, bone.tail_local
        along = max(0, min(1, (point - a).dot(b - a) / (b - a).length_squared))
        near.append((1 / max((point - a.lerp(b, along)).length, 0.01) ** 4, bone.name))
    near = sorted(near, reverse=True)[:4]
    whole = sum(pull for pull, _ in near)
    return [(name, pull / whole) for pull, name in near]


def join(name, pieces, rig=None):
    """Makes one object of the pieces, and ties each point to its bones."""
    for piece in pieces if rig else []:
        bones = [rig.data.bones[bone] for bone in piece['bones']]
        if not bones:
            raise ValueError(f'a piece of {name} follows no bone')
        groups = {bone.name: piece.vertex_groups.new(name=bone.name) for bone in bones}
        for point in piece.data.vertices:
            for bone, share in _share(point.co, bones):
                groups[bone].add([point.index], share, 'REPLACE')
    whole = _together(pieces)
    whole.name = name
    if rig:
        whole.parent = rig
        whole.modifiers.new('rig', 'ARMATURE').object = rig
    return whole


def clip(rig, name, seconds, moves, steps=8):
    """A movement that repeats. moves: (bone, 'turn' or 'move') -> a function from 0..1 to x, y, z
    in the bone's own directions: y runs along the bone, and in an upright one x goes to the side. At 1 it must be back where it was at 0."""
    rig.animation_data_create()
    rig.animation_data.action = bpy.data.actions.new(name)
    for step in range(steps + 1):
        frame = round(step / steps * seconds * FPS)
        for (bone, what), at in moves.items():
            path = 'rotation_euler' if what == 'turn' else 'location'
            setattr(rig.pose.bones[bone], path, at(step / steps))
            rig.pose.bones[bone].keyframe_insert(path, frame=frame)
    # A track of its own, and its name is the name of the movement in the game.
    track = rig.animation_data.nla_tracks.new()
    track.name = name
    track.strips.new(name, 0, rig.animation_data.action)
    rig.animation_data.action = None
    for bone in rig.pose.bones:
        bone.rotation_euler = bone.location = (0, 0, 0)


def wave(size, start=0.0, times=1):
    """There and back around x, in radians. `start` shifts it: 0.5 is the opposite leg."""
    return lambda t: (size * math.sin(2 * math.pi * (times * t + start)), 0, 0)


def save():
    out = os.path.abspath(sys.argv[sys.argv.index('--') + 1])
    os.makedirs(os.path.dirname(out), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_yup=True, export_animation_mode='NLA_TRACKS')
    shapes = [thing.data for thing in bpy.context.scene.objects if thing.type == 'MESH']
    triangles = sum(len(face.vertices) - 2 for shape in shapes for face in shape.polygons)
    print(f'made {out}: {os.path.getsize(out)} bytes, {triangles} triangles')
```

A character, `models/toy.py`. It shows how the kit is used, not how your
characters should look:

```python
"""A toy with two legs. Its feet stand at 0, and it looks towards -Y."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import ball, box, clip, join, save, skeleton, start, wave

start()
rig = skeleton('toy', {
    'root': ((0, 0, 0), (0, 0, 0.1), None),
    'body': ((0, 0, 0.3), (0, 0, 0.6), 'root'),
    'head': ((0, 0, 0.72), (0, 0, 1.0), 'body'),
    'legL': ((0.12, 0, 0.32), (0.12, 0, 0.0), 'root'),
    'legR': ((-0.12, 0, 0.32), (-0.12, 0, 0.0), 'root'),
})
pieces = [
    box((0, 0, 0.5), (0.22, 0.16, 0.2), 'main', 'body', soft=0.06),
    ball((0, -0.01, 0.88), (0.2, 0.19, 0.18), 'light', 'head'),
    ball((0, 0, 1.09), (0.04, 0.04, 0.04), 'glow', 'head', detail=2, glow=3.0),
]
for side, leg in ((1, 'legL'), (-1, 'legR')):
    pieces.append(ball((side * 0.075, -0.175, 0.91), (0.028, 0.02, 0.036), 'dark', 'head', detail=2, rough=0.3))
    pieces.append(box((side * 0.12, 0, 0.18), (0.05, 0.05, 0.13), 'light', leg))
    pieces.append(box((side * 0.12, -0.04, 0.04), (0.07, 0.11, 0.04), 'dark', leg))
join('toyBody', pieces, rig)

clip(rig, 'idle', 2.0, {('body', 'move'): lambda t: (0, 0.01 * math.sin(2 * math.pi * t), 0), ('head', 'turn'): wave(0.05, 0.1)})
clip(rig, 'walk', 0.7, {('legL', 'turn'): wave(0.5), ('legR', 'turn'): wave(0.5, 0.5),
                        ('body', 'move'): lambda t: (0, 0.03 * abs(math.sin(2 * math.pi * t)), 0), ('head', 'turn'): wave(0.06, 0, 2)})
save()
```

An animal has one body that bends. Overlap balls along its shape, melt them,
and name every bone the body follows. The face stays in pieces of its own:

```python
body = melt([
    ball((0, 0.02, 0.3), (0.27, 0.42, 0.26), 'main'),
    ball((0, -0.32, 0.4), (0.2, 0.24, 0.21), 'main'),
    tube([(0, 0.1, 0.28, 0.2), (0, 0.45, 0.24, 0.16), (0, 0.95, 0.18, 0.05)], 'main'),
], 'main', ['chest', 'head', 'waist', 'tail'], grain=0.022)
join('sealBody', [body, *face], rig)
```

An object that does not move, `models/lamp.py`, needs only its pieces, with no
bones and no skeleton:

```python
"""A lamp on a bent post: an object that does not move, so it has no skeleton."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import ball, join, save, start, tube, turned

start()
join('lamp', [
    turned((0, 0, 0), [(0, 0), (0.24, 0), (0.24, 0.05), (0.1, 0.12), (0.06, 0.3), (0, 0.3)], 'dark'),
    tube([(0, 0, 0.2, 0.045), (0, 0, 1.6, 0.035), (0, -0.2, 1.95, 0.03), (0, -0.45, 1.85, 0.03)], 'dark'),
    turned((0, -0.45, 1.6), [(0.2, 0), (0.17, 0.12), (0.05, 0.24), (0, 0.25)], 'main'),
    ball((0, -0.45, 1.6), (0.1, 0.1, 0.1), 'glow', glow=2.0),
])
save()
```

## What the engine expects

- **Size**: one unit is a metre. Compare each model with the player and a door.
- **Place**: what stands on the ground has its lowest point at 0, in the
  middle.
- **Direction**: in Blender up is Z and the front looks towards -Y. In the game
  up is Y, and the same front looks towards +Z.
- **Colours**: plain materials, as the kit makes them, are light and look alike
  everywhere. A glow is seen when `nightFactor` of the environment is above 0.
  A model with pictures on it is loaded with `DrftLoader`: read "Importing
  models" in the manual of the installed engine.
- **Movements**: each is on a track of its own, and the track's name is what
  the game asks for. Call the usual ones `idle`, `walk`, `run` and `jump`, also
  when the creature crawls or swims. The end equals the beginning, or the
  movement jumps.
- **Weight**: a few thousand triangles are plenty for a character, and each
  material is one more thing to draw: use few. Before
  publishing, `npx driftengine-pack public/models/toy.glb -o <new file>` makes
  the file two or three times smaller, and the game loads it the same way.

## In the game

**A game made of files** needs no code: the engine's `model` component shows
the file, and picks `idle`, `walk`, `run` and `jump` by itself as it moves.

**A game that is a program** needs `@driftengine/assets` and
`@driftengine/animation`, next to the other packages of the engine. One loader
serves every model, `src/view/model.ts`:

```ts
import { Skeleton, bindPose } from '@driftengine/animation';
import type { AnimationClip } from '@driftengine/animation';
import { readModel } from '@driftengine/assets';
import type { MeshHandle, RendererApi, ShadowCasterSink } from '@driftengine/core';

/** A model made by a script in `models/`: its pieces and, when it moves, its skeleton. */
export interface Model {
  readonly meshes: readonly MeshHandle[];
  readonly skeleton: Skeleton | null;
  readonly joints: number;
  /** How it stands when nothing moves it. */
  readonly rest: ReturnType<typeof bindPose> | null;
  /** The movement with this name. A name that is not there is an error, at once. */
  clip(name: string): AnimationClip;
}

export async function loadModel(renderer: RendererApi, url: string): Promise<Model> {
  const answer = await fetch(url);
  if (!answer.ok) throw new Error(`${url} could not be loaded (${answer.status})`);
  const read = await readModel({ name: url, bytes: new Uint8Array(await answer.arrayBuffer()) });
  if (read.warnings.length > 0) console.warn(`${url}: ${read.warnings.join('; ')}`);
  const skin = read.skins?.[0];
  return {
    meshes: read.meshes.map((mesh, i) => renderer.createMesh(mesh, { label: `${url} ${i}` })),
    skeleton: skin === undefined ? null : new Skeleton(skin.joints, skin.inverseBind),
    joints: skin?.joints.length ?? 0,
    rest: skin === undefined ? null : bindPose(skin.joints, skin.inverseBind),
    clip(name) {
      const found = read.clips?.find((one) => one.name === name);
      if (found === undefined) throw new Error(`${url} has no movement called "${name}"`);
      return found;
    },
  };
}

/** For the function that draws the world: the picture and the shadow then come from the same place. */
export function drawModel(sink: ShadowCasterSink, model: Model, at: Float32Array): void {
  for (const mesh of model.meshes) {
    if (model.skeleton === null) sink.mesh(mesh, at);
    else sink.skinnedMesh(mesh, at, model.skeleton.palette);
  }
}
```

A character that stands and walks, `src/view/walker.ts`. `pace` is how many
metres a second it walks when the movement plays at its own speed:

```ts
import { BlendTree, createPose } from '@driftengine/animation';
import type { Model } from './model.ts';

/** Goes from standing to walking. The steps follow the ground covered, so the feet do not slide. */
export function walker(model: Model, pace: number) {
  const { skeleton, rest, joints } = model;
  if (skeleton === null || rest === null) throw new Error('this model has no skeleton');
  const walk = model.clip('walk');
  const tree = new BlendTree(
    {
      kind: 'oneDimensional',
      parameter: 'speed',
      children: [
        { at: 0, node: { kind: 'clip', clip: model.clip('idle') } },
        { at: pace, node: { kind: 'clip', clip: walk, clock: 'steps' } },
      ],
    },
    joints,
    rest,
  );
  const pose = createPose(joints);
  let covered = 0;
  /** Once a frame: the time of the game, the speed in metres a second, and how long the frame was. */
  return (seconds: number, speed: number, frame: number): void => {
    covered += speed * frame;
    tree.set('speed', Math.min(speed, pace));
    tree.set('steps', covered / pace);
    tree.evaluate(seconds, pose);
    skeleton.applyPose(pose);
  };
}
```

Load the models before the loop starts, call the walker once a frame, and call
`drawModel` in the function that the picture and the shadows share. A model has
one skeleton: two characters that move differently are loaded twice.

A model that takes the place of a simple shape needs five more things:

- **Height.** The physics counts from the middle of the body, and the model from
  its feet: draw it lower by half the height of the body.
- **Direction.** Turn it towards where it goes, a little each frame.
- **Speed.** Give the walker the ground really covered, not what the player
  asks for, and 0 in the air, in a pause and when the round is over.
- **Size.** A body longer than it is wide goes into walls with its face. Make
  the body of the physics wider, or draw the model a little further back.
- **Camera.** Come closer when the character is small on the screen.

## Look before using it

Put each model in the showroom (see `docs/design/method.md`), and look at the
pictures of both backends:

- first from where the camera of the game sees it most, which is often from
  behind and above, and as far away as in the game. What makes the character
  who it is must be visible from there;
- from the front, the side and the back;
- next to the player and to the other models, for its size and its family;
- in every movement: no foot slides, nothing tears, nothing goes through
  something else;
- as a dark shape on a light background: it can still be recognised.

The first version is a draft. Improve the outline first, then the proportions,
then the colours, and the small details last. Show the game owner two different
versions and let them choose.

## When somebody brings a model

Whoever made it, original files stay as they are and in the project, in
`models/`. Look at the size, the direction and the movements like those of any
other model.

- **The game owner made it.** Ask for a `.glb` file when their program can save
  one: then nothing is installed here.
- **Somebody they know made it.** Ask the game owner whether that person agrees
  that it is in the game, changed when needed, also if the game is sold one
  day, and how they want to be named. For somebody under age, a parent agrees
  too. It is listed in `docs/design/assets.md` with that permission.
- **It comes from somewhere else.** Its licence decides, and it is listed in
  `docs/design/assets.md` before it is committed.

A `.blend` file needs Blender here. This script, `models/export.py`, reads it
and makes the model for the game. Its movements are the actions of the file,
under their own names:

```python
"""Turns a .blend file into a model for the game. The .blend file is only read."""
import sys

import bpy

bpy.ops.export_scene.gltf(filepath=sys.argv[sys.argv.index('--') + 1], export_format='GLB', export_yup=True, export_apply=True)
```

```sh
<how to start Blender> --background --factory-startup --disable-autoexec \
  "$PWD/models/<file>.blend" --python-exit-code 1 \
  --python "$PWD/models/export.py" -- "$PWD/public/models/<name>.glb"
```

`--disable-autoexec` keeps scripts inside a `.blend` file from running: never
leave it out. `export_apply` finishes the modifiers of the model and loses its
shape keys: set it to `False` for a face that changes expression.
