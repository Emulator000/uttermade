"""The pictures of the website: everyday things on a coloured table, rendered with Blender.

blender -b --python things.py -- <scene> <width in pixels> <samples> <out.png>

Each scene has its own things, colour, light and angle: they are the functions at the end. A scene that
holds something live, such as the phone, prints where its screen is, as shares of the picture:
styles.css places the page's own elements there. THREADS uses fewer cores."""
import bpy, json, math, os, random, sys
from mathutils import Matrix, Vector
from bpy_extras.object_utils import world_to_camera_view

name, width, samples, out = sys.argv[sys.argv.index('--') + 1:]
width, samples, out = int(width), int(samples), os.path.abspath(out)
random.seed(4)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
TAU = 2 * math.pi
rad = math.radians


# ---- materials
def srgb(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c)

def mat(colour, rough=.5, metal=0, grain=None, **more):
    m = bpy.data.materials.new(colour); m.use_nodes = True
    t = m.node_tree; b = t.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*srgb(colour), 1)
    b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    for k, v in more.items(): b.inputs[k.replace('_', ' ')].default_value = v
    if grain:
        size, strength, depth = grain
        n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = size; n.inputs['Detail'].default_value = 7
        c = t.nodes.new('ShaderNodeTexCoord'); u = t.nodes.new('ShaderNodeBump')
        u.inputs['Strength'].default_value = strength; u.inputs['Distance'].default_value = depth
        t.links.new(c.outputs['Object'], n.inputs['Vector']); t.links.new(n.outputs[0], u.inputs['Height']); t.links.new(u.outputs[0], b.inputs['Normal'])
    return m

def two_tones(a, b_, size, stretch=(1, 1, 1), rough=.55, at=(.4, .65)):
    """Wood grain, speckles and other marks: one colour laid over another by noise."""
    m = mat(a, rough); t = m.node_tree
    c = t.nodes.new('ShaderNodeTexCoord'); p = t.nodes.new('ShaderNodeMapping'); p.inputs['Scale'].default_value = stretch
    n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = size; n.inputs['Detail'].default_value = 6
    r = t.nodes.new('ShaderNodeValToRGB'); e = r.color_ramp.elements
    e[0].position, e[1].position = at; e[0].color = (*srgb(a), 1); e[1].color = (*srgb(b_), 1)
    t.links.new(c.outputs['Object'], p.inputs['Vector']); t.links.new(p.outputs[0], n.inputs['Vector']); t.links.new(n.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], t.nodes['Principled BSDF'].inputs['Base Color'])
    return m

def paint(colour, rough=.32): return mat(colour, rough, 0, Coat_Weight=.35, Coat_Roughness=.12)
def light(colour, power): return mat(colour, .5, 0, Emission_Color=(*srgb(colour), 1), Emission_Strength=power)

def turned(colour, rough=.3):
    m = mat(colour, rough, 1, (300, .04, .006), Anisotropic=.86); t = m.node_tree; g = t.nodes.new('ShaderNodeTangent'); g.direction_type = 'RADIAL'; g.axis = 'Z'
    t.links.new(g.outputs[0], t.nodes['Principled BSDF'].inputs['Tangent']); return m

INK, WHITE, TOMATO = '#14181c', '#f7f6f2', '#e8401c'
steel = mat('#d9dcde', .2, 1); brushed = mat('#c3c7ca', .34, 1, (240, .05, .01)); brass = mat('#e2b45f', .24, 1); disc, gold = turned('#c9cdd0'), turned('#e6b658')
ink = mat(INK, .3); white = paint(WHITE); red = paint(TOMATO)
wood = two_tones('#dcae72', '#c08c50', 5, (3, 3, .35)); across = two_tones('#dcae72', '#c08c50', 5, (3, .35, 3)); pale = two_tones('#ecd0a0', '#d9b27a', 3, (3, 3, .4))


# ---- shapes
def link(o): sc.collection.objects.link(o); return o

def mesh(v, f, m, smooth=True):
    d = bpy.data.meshes.new('m'); d.from_pydata(v, [], f); d.update(); d.materials.append(m)
    for p in d.polygons: p.use_smooth = smooth
    return link(bpy.data.objects.new('o', d))

def bevel(o, w, seg=6, angle=.55):
    b = o.modifiers.new('b', 'BEVEL'); b.width = w; b.segments = seg; b.limit_method = 'ANGLE'; b.angle_limit = angle; b.harden_normals = True
    for p in o.data.polygons: p.use_smooth = True
    return o

def box(x, y, z, m, b=.03):
    v = [(i * x / 2, j * y / 2, k * z / 2) for k in (-1, 1) for j in (-1, 1) for i in (-1, 1)]
    return bevel(mesh(v, [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)], m), b)

def lathe(profile, m, seg=160, wide=lambda a: 1):
    v, f, n = [], [], len(profile)
    for i in range(seg):
        a = TAU * i / seg; k = wide(a); v += [(r * k * math.cos(a), r * k * math.sin(a), z) for r, z in profile]
    for i in range(seg):
        j = (i + 1) % seg; f += [(i * n + q, j * n + q, j * n + q + 1, i * n + q + 1) for q in range(n - 1)]
    return mesh(v, f, m)

def curve(points, r, m, closed=False):
    c = bpy.data.curves.new('c', 'CURVE'); c.dimensions = '3D'; c.bevel_depth = r; c.bevel_resolution = 10; c.use_fill_caps = True
    s = c.splines.new('POLY'); s.points.add(len(points) - 1); s.use_cyclic_u = closed; s.use_smooth = True
    for p, q in zip(s.points, points): p.co = (*q, 1)
    c.materials.append(m); return link(bpy.data.objects.new('c', c))

def ring(r, z=0, x=0, y=0, n=72, a=0, b=360):
    full = b - a == 360; return [(x + r * math.cos(rad(a + (b - a) * i / (n if full else n - 1))), y + r * math.sin(rad(a + (b - a) * i / (n if full else n - 1))), z) for i in range(n)]

def rounded(w, h, r, n=14):
    p = []
    for cx, cy, a in ((w / 2 - r, h / 2 - r, 0), (r - w / 2, h / 2 - r, 90), (r - w / 2, r - h / 2, 180), (w / 2 - r, r - h / 2, 270)):
        p += [(cx + r * math.cos(rad(a + 90 * i / n)), cy + r * math.sin(rad(a + 90 * i / n))) for i in range(n + 1)]
    return p

def slab(outline, z0, z1, m, b=.04):
    k = len(outline); v = [(x, y, z0) for x, y in outline] + [(x, y, z1) for x, y in outline]
    f = [tuple(range(k))[::-1], tuple(range(k, 2 * k))] + [(i, (i + 1) % k, (i + 1) % k + k, i + k) for i in range(k)]
    o = mesh(v, f, m); return bevel(o, b) if b else o

def holed(outer, inner, h, m, n=192, b=.03):
    """A flat thing with a round hole: washers, nuts, gears. `outer` gives the radius at each angle."""
    v = []
    for i in range(n):
        a = TAU * i / n; c, s, o = math.cos(a), math.sin(a), outer(a); v += [(o * c, o * s, 0), (o * c, o * s, h), (inner * c, inner * s, h), (inner * c, inner * s, 0)]
    f = [(4 * i + q, 4 * ((i + 1) % n) + q, 4 * ((i + 1) % n) + (q + 1) % 4, 4 * i + (q + 1) % 4) for i in range(n) for q in range(4)]
    return bevel(mesh(v, f, m), b, 4, .9)

def ball(r, m, at=(0, 0, 0), scale=(1, 1, 1), seg=96):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=seg, ring_count=seg // 2, location=at); o = bpy.context.object
    o.scale = scale; o.data.materials.append(m)
    for p in o.data.polygons: p.use_smooth = True
    return o

def put(parts, at=(0, 0, 0), turn=(0, 0, 0), size=1):
    e = link(bpy.data.objects.new('e', None))
    for o in parts: o.parent = e
    e.location = at; e.rotation_euler = [rad(a) for a in turn]; e.scale = (size,) * 3
    return e

def moved(o, at=(0, 0, 0), turn=(0, 0, 0)): o.location = at; o.rotation_euler = [rad(a) for a in turn]; return o


# ---- the things
hexagon = lambda r: (lambda a: r * math.cos(math.pi / 6) / math.cos((a + math.pi / 6) % (math.pi / 3) - math.pi / 6))

def key(tag=TOMATO):
    p = [curve(ring(.56), .13, brass, True), moved(box(.22, 2.2, .19, brass, .06), (0, -1.6, 0)), moved(lathe([(0, -.1), (.2, -.1), (.21, 0), (.2, .1), (0, .1)], brass), (0, -.68, 0), (90, 0, 0))]
    for w, y in ((.5, -2.5), (.34, -2.22), (.42, -1.96)): p.append(moved(box(w, .17, .16, brass, .025), (w / 2 + .04, y, 0)))
    tag = slab(rounded(1.15, 2.15, .32), -.07, .07, paint(tag, .5), .035); hole = moved(holed(lambda a: .2, .11, .03, steel, 64, .008), (0, .78, .065))
    p.append(put([tag, hole], (-1.62, 1.12, -.02), (0, 0, 58))); p.append(curve(ring(.42, .06, -.62, .5), .045, steel, True))
    return p

def bell():
    dome = [(0, 1.0), (.1, 1.0), (.12, .965), (.4, .93), (.68, .82), (.9, .62), (1.03, .36), (1.075, .12), (1.09, .06), (1.075, .02), (1.03, .04)]
    lever = [(1.0 + .42 * math.sin(rad(a)), -1.2 + .95 * math.cos(rad(a)), .16 + .0005 * a) for a in range(0, 91, 6)]
    return [lathe(dome, paint('#2255dd', .18)), lathe([(0, 1.12), (.12, 1.11), (.16, 1.06), (.16, .98)], brass), curve(lever, .07, ink), moved(ball(.2, red, seg=48), (1.42, -1.3, .22)), lathe([(.9, 0), (.9, .1), (0, .1)], ink)]

def fork():
    u = [(-.3, 2.7, 0), (-.3, .3, 0)] + [(.3 * math.cos(rad(a)), .3 + .3 * math.sin(rad(a)), 0) for a in range(190, 351, 10)] + [(.3, .3, 0), (.3, 2.7, 0)]
    return [curve(u, .1, steel), curve([(0, .02, 0), (0, -1.15, 0)], .09, steel), ball(.17, steel, (0, -1.25, 0), seg=48)]

def tin():
    can = [(0, .06), (.9, .06), (.93, 0), (1, 0), (1.02, .04), (1, .1), (.985, .14), (.985, 2.5), (1, 2.54), (1.02, 2.6), (1, 2.64), (.94, 2.64), (.92, 2.56), (.9, 2.54), (.7, 2.54), (.68, 2.56), (.5, 2.56), (.48, 2.54), (0, 2.54)]
    label = mat(TOMATO, .42); t = label.node_tree; o = lathe([(.995, .24), (.995, 2.4)], label, 256)
    image = t.nodes.new('ShaderNodeTexImage'); image.image = bpy.data.images.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'label.png')); t.links.new(image.outputs[0], t.nodes['Principled BSDF'].inputs['Base Color'])
    uv = o.data.uv_layers.new()
    for p in o.data.polygons:
        for li, (c, h) in zip(p.loop_indices, ((0, 0), (1, 0), (1, 1), (0, 1))): uv.data[li].uv = ((p.index + c) / 256, h)
    pull = [curve([(x * .3, y * .42 - .3, 2.62) for x, y, _ in ring(1)], .045, steel, True), moved(lathe([(0, .09), (.12, .08), (.13, 0)], steel, 48), (0, .2, 2.55))]
    return [lathe(can, steel, 200), o] + pull

def lighthouse(lit=.8):
    p, z = [], 0
    for i in range(6): r0, r1 = 1 - .085 * i, 1 - .085 * (i + 1); p.append(lathe([(r0, z), (r1, z + .66)], (white, red)[i % 2])); z += .66
    p += [lathe([(0, -.22), (1.22, -.22), (1.25, -.19), (1.25, -.03), (1.22, 0), (0, 0)], wood), lathe([(0, z), (.72, z), (.74, z + .03), (.74, z + .13), (.71, z + .16), (0, z + .16)], ink), lathe([(.4, z + .16), (.4, z + .76)], light('#ffd76a', lit)), lathe([(.52, z + .76), (.5, z + .82), (.3, z + 1.1), (.06, z + 1.28), (0, z + 1.29)], red), ball(.09, brass, (0, 0, z + 1.36), seg=32)]
    p += [curve([(.44 * math.cos(a), .44 * math.sin(a), z + .16), (.44 * math.cos(a), .44 * math.sin(a), z + .76)], .025, ink) for a in [TAU * i / 8 for i in range(8)]]
    p += [moved(box(.34, .06, .56, ink, .02), (0, -.965, .3), (-7, 0, 0))]
    return p

def pencil(colour='#2255dd', long=4.2):
    six = [(.15 * math.cos(rad(a)), .15 * math.sin(rad(a))) for a in range(0, 360, 60)]
    body = mesh([(x, y, 0) for x, y in six] + [(x, y, long) for x, y in six], [tuple(range(6))[::-1], tuple(range(6, 12))] + [(i, (i + 1) % 6, (i + 1) % 6 + 6, i + 6) for i in range(6)], paint(colour), False)
    return [bevel(body, .015, 3), lathe([(.142, long), (.042, long + .5)], pale, 6 * 8), lathe([(.043, long + .5), (.006, long + .66), (0, long + .665)], ink, 32), lathe([(.155, -.36), (.16, -.3), (.153, -.24), (.16, -.18), (.153, -.1), (.158, 0)], brass, 64), lathe([(0, -.7), (.12, -.68), (.15, -.62), (.152, -.36)], mat('#ff9fb4', .8), 64)]

def bolt(long=2.2, r=.24):
    head = holed(hexagon(.5), .001, .34, steel); rings = [curve(ring(r, -.12 - .085 * i, n=40), .036, steel, True) for i in range(int(long / .085))]
    return [head, lathe([(r, 0), (r, -long - .1), (r * .7, -long - .22), (0, -long - .22)], steel, 64)] + rings

def nut(): return [holed(hexagon(.52), .27, .36, steel)] + [curve(ring(.27, .05 + .07 * i, n=40), .025, steel, True) for i in range(5)]
def washer(o=.55, i=.28, m=None): return [holed(lambda a: o, i, .09, m or disc, 160, .022)]

def egg(m): return [lathe([(max(0, .78 * math.sin(t) * (1 - .16 * math.cos(t))), -1.02 * math.cos(t)) for t in [math.pi * i / 60 for i in range(61)]], m)]

def spoon():
    o = ball(1, across, seg=128)
    for v in o.data.vertices:
        if v.co.z > 0: v.co.z = -v.co.z * .62 + .1 * (1 - min(1, abs(1 - (v.co.x ** 2 + v.co.y ** 2)) * 8))
    o.scale = (.72, 1.02, .42)
    return [o, moved(lathe([(0, 0), (.2, 0), (.15, .8), (.13, 3.2), (.17, 4.3), (.13, 4.45), (0, 4.47)], wood, 48), (0, .9, -.03), (-90, 0, 0))]

def whisk():
    p = [lathe([(0, 0), (.2, 0), (.23, .1), (.2, .6), (.24, 1.4), (.22, 2.0), (.15, 2.2), (.13, 2.3)], brushed, 64)]
    for i in range(6):
        a = math.pi * i / 6; loop = []
        for q in range(61):
            t = TAU * q / 60; w = .95 * math.sin(t / 2) ** 1.0 * math.cos(t / 2) * 1.55; loop.append((w * math.cos(a), w * math.sin(a), 2.25 + 2.75 * math.sin(t / 2) ** 1.25))
        p.append(curve(loop, .035, steel))
    return p

def marble(colour, r=.8):
    glass = mat('#ffffff', .0, 0, Transmission_Weight=1, IOR=1.46); core = mat(colour, .3, 0, Emission_Color=(*srgb(colour), 1), Emission_Strength=.25)
    v, f = [], []
    for i in range(61):
        t = i / 60; z = (t - .5) * 1.5 * r; w = .5 * r * math.sin(math.pi * t) ** .7
        for q in range(3): a = 3.2 * t + TAU * q / 3; v += [(0, 0, z), (w * math.cos(a), w * math.sin(a), z)]
    for i in range(60):
        for q in range(3): b = 6 * i + 2 * q; f.append((b, b + 1, b + 7, b + 6))
    ribbon = mesh(v, f, core); s = ribbon.modifiers.new('s', 'SOLIDIFY'); s.thickness = .07 * r
    return [ball(r, glass, seg=160), ribbon]

def tennis():
    felt = mat('#cfe545', .95, 0, (34, .8, .05), Sheen_Weight=.8); a, b, c = .78, .22, 2 * math.sqrt(.78 * .22); seam = []
    for i in range(240): t = TAU * i / 240; q = Vector((a * math.cos(t) + b * math.cos(3 * t), a * math.sin(t) - b * math.sin(3 * t), c * math.sin(2 * t))); seam.append(tuple(q.normalized() * 1.0))
    return [ball(1, felt, seg=160), curve(seam, .045, mat('#f4f6e6', .8), True)]

def mug(colour=TOMATO):
    m = paint(colour, .25)
    return [lathe([(0, 0), (.8, 0), (.88, .06), (.92, .3), (.92, 1.9), (.89, 1.96), (.84, 1.96), (.82, 1.9), (.82, .25), (.7, .14), (0, .14)], m), lathe([(0, 1.55), (.82, 1.55)], mat('#3a1f12', .12)), curve([(.9 + .52 * math.sin(math.pi * i / 24) ** .8, 0, 1.6 - 1.2 * i / 24) for i in range(25)], .11, m)]

def push(colour, sign=()):
    marks = [curve([(x, y, .885 + .012 * (1 - x * x - y * y)) for x, y in line], .075, mat('#ffffff', .4)) for line in sign]
    return marks + [lathe([(1.28, 0), (1.28, .22), (1.2, .32), (1.02, .34), (1.0, .26)], brushed), lathe([(.98, .1), (.98, .62), (.95, .72), (.86, .8), (.5, .88), (0, .9)], paint(colour, .22))]

def bubble(w, h, r, thick, m, b=.1):
    """The mark of Uttermade: a speech bubble. Its tail leaves the lower left corner."""
    p = rounded(w, h, r); end = max(i for i, (x, y) in enumerate(p) if x < 0 and y < 0)
    tail = [(-w / 2 + r * .98, -h / 2 - r * .9), (-w / 2 + r * 1.02, -h / 2 - r * .97), (-w / 2 + r * 1.1, -h / 2 - r * .95), (-w / 2 + r * 2.0, -h / 2)]
    return slab(p[:end + 1] + tail + p[end + 1:], 0, thick, m, b)

def figure(text, size, m, thick=.02):
    c = bpy.data.curves.new('t', 'FONT'); c.body = text; c.font = bpy.data.fonts.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'figures.ttf'), check_existing=True)
    c.size = size; c.align_x = 'CENTER'; c.align_y = 'CENTER'; c.extrude = thick; c.bevel_depth = .006; c.materials.append(m); return link(bpy.data.objects.new('t', c))

def block(n, colour): return [box(2.1, 2.1, 2.1, paint(colour, .42), .2), moved(figure(n, 1.75, ink), (0, -1.055, -.06), (90, 0, 0)), moved(figure(n, 1.75, ink), (0, -.06, 1.055))]

def cap(colour, sign='', wide=1.0):
    """A key of a keyboard: narrower at the top, which is a little hollow."""
    m = paint(colour, .5); v, f, k = [], [], 0; steps = [(1, 0), (.985, .12), (.80, .92), (.77, .985), (.73, 1.0), (.5, .955), (.25, .93), (.02, .92)]
    for share, z in steps:
        trim = 1.86 * (1 - share); p = rounded(1.86 * wide - trim, 1.86 - trim, max(.012, .3 * share), 10); k = len(p); v += [(x, y + .05 * z, z) for x, y in p]
    for r in range(len(steps) - 1): f += [(r * k + i, r * k + (i + 1) % k, (r + 1) * k + (i + 1) % k, (r + 1) * k + i) for i in range(k)]
    f.append(tuple(range((len(steps) - 1) * k, len(steps) * k))); return [mesh(v, f, m)] + ([moved(figure(sign, .86, ink if colour not in ('#2a5be0', '#4a525c') else white, .004), (0, .05, .95))] if sign else [])

def phone(w, h, m=None):
    r = w * .15; return [slab(rounded(w, h, r), -.32, 0, m or mat('#1b1e23', .3, .7), .07), slab(rounded(w - .1, h - .1, r - .05), -.02, .012, mat('#0a0c0f', .12), .01)]


# ---- the table, the light and the eye
def table(colour, rough=.82, **more): return mesh([(-90, -90, 0), (90, -90, 0), (90, 90, 0), (-90, 90, 0)], [(0, 1, 2, 3)], mat(colour, rough, 0, (90, .07, .012), **more))

def lamp(at, size, power, colour='#ffffff', to=(0, 0, 0)):
    l = bpy.data.lights.new('l', 'AREA'); l.size = size; l.energy = power; l.color = srgb(colour); l.shape = 'DISK'
    o = link(bpy.data.objects.new('l', l)); o.location = at; o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler(); return o

def air(colour, power):
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; b = w.node_tree.nodes['Background']; b.inputs[0].default_value = (*srgb(colour), 1); b.inputs[1].default_value = power

def eye(shape, wide, tilt, to=(0, 0, 0), turn=0, lens=85, blur=0, focus=None):
    """Looks at `to` from `tilt` degrees off the vertical, and sees `wide` units there."""
    c = bpy.data.cameras.new('c'); c.lens = lens; o = link(bpy.data.objects.new('c', c)); sc.camera = o; far = wide * lens / 36
    if shape < 1: c.sensor_fit = 'HORIZONTAL'
    a, b = rad(tilt), rad(turn); n = Vector((math.sin(b) * math.sin(a), -math.cos(b) * math.sin(a), math.cos(a)))
    o.location = Vector(to) + n * far; o.rotation_euler = (a, 0, b)
    if blur: c.dof.use_dof = True; c.dof.aperture_fstop = blur; c.dof.focus_distance = (Vector(focus or to) - o.location).dot(-n)
    sc.render.resolution_x = width; sc.render.resolution_y = round(width / shape); return o

def facing(parts, x, y, tilt, h, lift=.14):
    """Stands a flat thing so that it faces the eye, with its lower edge on the table. x and y are seen from the eye."""
    a = rad(tilt); up = Vector((0, math.cos(a), math.sin(a))); n = Vector((0, -math.sin(a), math.cos(a)))
    d = (lift + (h / 2 - y) * math.sin(a)) / math.cos(a); e = put(parts); e.location = Vector((x, 0, 0)) + up * y + n * d; e.rotation_euler = (a, 0, 0); return e

def tell(label, e, w, h):
    bpy.context.view_layer.update(); p = [world_to_camera_view(sc, sc.camera, e.matrix_world @ Vector((x, y, .012))) for x, y in ((-w / 2, h / 2), (w / 2, -h / 2))]
    print('PLACE', name, label, json.dumps({'left': round(p[0].x * 100, 3), 'top': round((1 - p[0].y) * 100, 3), 'width': round((p[1].x - p[0].x) * 100, 3), 'height': round((p[0].y - p[1].y) * 100, 3)}))

def morning(power=1, warm='#fff3e2'): lamp((-15, 11, 15), 3.2, 6200 * power, warm); lamp((10, -4, 16), 15, 620 * power, '#eaf1ff'); air('#ffffff', .42)

exposure = .1


# ---- the scenes
def hero(shape, wide, tilt, w, h, px, py):
    table('#ffbf26'); morning(); eye(shape, wide, tilt)
    e = facing(phone(w, h), px, py, tilt, h); tell('phone', e, w - .34, h - .34)

def scene_table():
    hero(1.6, 17, 36, 3.62, 7.55, 3.62, -.12)
    put(key(), (-6.0, -3.15, .15), (0, 0, 44), .84); put(tin(), (-2.55, -3.7, 0), (0, 0, -28), .9); put(bell(), (.05, -3.75, 0), (0, 0, 8), .86)
    put(fork(), (6.95, 2.55, .12), (0, 0, -30), .84); put(lighthouse(), (6.85, -4.0, .16), (0, 0, 8), .68)

def scene_table_tall():
    hero(.52, 8, 30, 5.0, 10.9, 0, .15)
    put(fork(), (3.05, 7.4, .12), (0, 0, -24), .85); put(tin(), (-3.0, 6.3, 0), (0, 0, -28), .9)

def tile(parts, at=(0, 0, 0), turn=(0, 0, 0), size=1, wide=4.4, to=(0, 0, .4)): table('#ffbf26'); morning(); eye(1, wide, 36, to); put(parts, at, turn, size)
def scene_tile_tin(): tile(tin(), turn=(0, 0, -28), wide=4.6, to=(0, 0, 1.2))
def scene_tile_key(): tile(key(), (.45, .75, .15), (0, 0, 32), .82, 5.0, (-.1, 0, .1))
def scene_tile_bell(): tile(bell(), (-.15, .1, 0), (0, 0, 8), 1, 3.9)
def scene_tile_fork(): tile(fork(), (-.55, -.6, .12), (0, 0, -42), 1, 4.3, (0, .2, .1))
def scene_tile_lighthouse(): tile(lighthouse(), (0, 0, .2), (0, 0, 20), .8, 5.0, (0, 0, 2.0))

def scene_workshop():
    table('#2a5be0'); lamp((-12, 7, 11), 2.0, 4200, '#fff3e2'); lamp((8, -6, 16), 14, 700, '#e8f0ff'); air('#ffffff', .4); eye(1.5, 12.5, 12, (0, 0, 0), 0)
    rule = [box(8.6, 1.05, .07, brushed, .02)]
    for i in range(81): long = .5 if i % 10 == 0 else (.36 if i % 5 == 0 else .24); rule.append(moved(box(.022, long, .01, ink, .002), (-4.1 + i * .1025, .5 - long / 2, .037)))
    put(rule, (1.0, 2.75, .05), (0, 0, -7))
    for i, (x, y) in enumerate(((-4.4, 1.2), (-2.9, .75), (-1.5, .1))): put(washer(.62 - .1 * i, .3 - .05 * i), (x, y, 0))
    put(washer(.55, .27, gold), (-3.95, 1.55, .095), (3, 4, 0))
    put(bolt(2.6), (1.2, -.2, .5), (90, 0, 58), 1.05); put(bolt(1.5), (4.6, -1.9, .47), (90, 0, 128), .92); put(nut(), (3.55, .75, 0), (0, 0, 14)); put(nut(), (5.0, .55, 0), (0, 0, 40), .8); put(nut(), (1.75, -2.7, 0), (0, 0, 24))

def scene_court():
    table('#d2552d', .95); lamp((-9, 5, 5.5), 1.3, 2400, '#ffe9c9'); lamp((8, -5, 12), 12, 420, '#dfe9ff'); air('#ffffff', .42); eye(.62, 7.4, 55, (.2, 1.3, .7), -14, 70, 2.8, (-.6, -.7, .9))
    line = mat('#f5efe6', .9, 0, (24, .35, .03)); put([box(40, .62, .012, line, .003)], (0, 1.6, .003), (0, 0, 0)); put([box(.62, 40, .012, line, .003)], (3.1, -18.0, .004))
    put(tennis(), (-.75, -.9, .98), (30, 20, 40)); put(tennis(), (4.0, 7.2, .98), (80, 10, 10))

def scene_kitchen():
    table('#ff9db1', .8); lamp((11, 9, 12), 3.4, 4700, '#fff4e6'); lamp((-9, -6, 14), 14, 620, '#f1ecff'); air('#ffffff', .46); eye(1, 12, 26, (0, -1.6, .2))
    brown = two_tones('#d29a6c', '#b97a4c', 26, at=(.62, .72), rough=.5); cream = mat('#f6ead8', .5, 0, Subsurface_Weight=.12); blue = two_tones('#b9d4d2', '#8fb3b2', 22, at=(.64, .72), rough=.5)
    put(egg(brown), (-2.55, 1.9, .73), (90, 0, 32)); put(egg(cream), (-.7, 2.85, .73), (90, 0, -38)); put(egg(blue), (-2.3, 3.95, .73), (90, 0, 96))
    put(whisk(), (2.35, -3.9, .75), (97, 0, 168), .92); put(spoon(), (-3.1, -2.6, .42), (0, 0, -34), .95)

def scene_marbles():
    table('#c9b6ff', .7); lamp((-8, 6, 5), .9, 1900, '#fff2df'); lamp((7, -6, 12), 12, 420, '#e6ecff'); air('#ffffff', .5); eye(1.5, 10.5, 50, (0, .2, .4), 10, 85, 4, (-.4, -.6, .8))
    for c, r, x, y, t in (('#e8401c', 1.02, -.9, -.9, 30), ('#1c6fe0', .74, 1.35, -.45, 80), ('#ffb400', .74, .55, 1.35, 140), ('#0f8f5f', .74, -3.2, .9, 10), ('#e8407c', .6, 3.6, 1.6, 60), ('#1c6fe0', .6, -2.2, 3.4, 120), ('#ffb400', .55, 3.0, -2.0, 160)): put(marble(c, r), (x, y, r), (t, 25, t * 2))

def scene_dusk():
    global exposure; exposure = .5
    table('#1a2f6b', .55); lamp((-9, 13, 9), 2.2, 2600, '#a9bcff'); lamp((-12, -6, 8), 8, 260, '#5f7de0'); lamp((11, -4, 6), 6, 170, '#ff9a6a'); air('#4a62bd', .34); eye(1.4, 14.6, 60, (-.2, .6, 1.5), 16, 70, 4, (0, -1.2, 1.4))
    grass = two_tones('#4c9468', '#2f6e4c', 1.6, rough=.95); rock = mat('#5b6684', .9, 0, (3, .9, .25)); leaf = mat('#2c7a5b', .8, 0, (9, .5, .06)); lit = light('#ffcf70', 9); frame = paint('#f4efe4', .5)
    put([lathe([(0, .62), (2.2, .6), (3.9, .42), (4.7, .12), (4.78, -.02), (4.6, -.1)], grass, 220, lambda a: 1 + .05 * math.sin(3 * a + 1) + .025 * math.sin(7 * a)), lathe([(4.62, -.06), (4.5, -.4), (4.05, -.62), (3.9, -.75)], rock, 220, lambda a: 1 + .05 * math.sin(3 * a + 1) + .03 * math.sin(11 * a))], (0, 0, .72))
    wall = paint('#fbeedb', .7); w = [moved(box(1.7, 1.3, 1.1, wall, .03), (0, 0, .55)), mesh([(-.82, -.63, 1.08), (.82, -.63, 1.08), (.82, .63, 1.08), (-.82, .63, 1.08), (-.82, 0, 1.72), (.82, 0, 1.72)], [(0, 4, 3), (1, 2, 5), (0, 1, 5, 4), (3, 4, 5, 2)], wall, False)]
    for side in (-1, 1): w.append(moved(box(2.02, 1.02, .1, red, .03), (0, side * .43, 1.44), (-side * 42, 0, 0)))
    w += [moved(box(.24, .24, .62, mat('#b9573a', .8), .02), (.5, .3, 1.86)), moved(box(.32, .32, .07, ink, .02), (.5, .3, 2.18)), moved(box(.34, .06, .66, mat('#2a5be0', .5), .02), (0, -.66, .35)), moved(ball(.03, brass, seg=24), (.1, -.71, .34)), moved(box(.5, .34, .06, rock, .02), (0, -.82, .03))]
    for x in (-.52, .52): w += [moved(box(.36, .04, .42, lit, .005), (x, -.655, .62)), moved(box(.46, .05, .05, frame, .01), (x, -.68, .85)), moved(box(.5, .09, .05, frame, .01), (x, -.69, .39)), moved(box(.035, .05, .42, frame, .005), (x, -.68, .62)), moved(box(.36, .05, .035, frame, .005), (x, -.68, .62))] + [moved(box(.05, .05, .5, frame, .01), (x + q * .2, -.68, .62)) for q in (-1, 1)]
    put(w, (.15, -.45, 1.3), (0, 0, 12), 1.18)
    for i in range(6): put([slab(rounded(.62 - .03 * i, .34, .12), 0, .05, rock, .02)], (.35 + .16 * i + .1 * math.sin(i * 2), -1.75 - .42 * i, 1.285 - .012 * i * i), (0, 0, 10 * math.sin(i * 3)))
    glow = bpy.data.lights.new('g', 'POINT'); glow.energy = 55; glow.color = srgb('#ffb860'); glow.shadow_soft_size = .3; link(bpy.data.objects.new('g', glow)).location = (.35, -2.0, 2.0)
    for x, y, s_ in ((-2.5, .2, 1.2), (-1.65, 1.35, .95), (-3.3, -.8, .8), (2.75, .5, 1.1), (3.45, -.75, .72), (2.0, 1.55, .9), (-3.2, 1.2, .7)):
        z = .72 + .62 - .035 * (x * x + y * y); put([lathe([(.13, -.2), (.11, .4)], wood, 32)] + [lathe([(0, z0 + h_), (.05, z0 + h_), (r_, z0 + .06), (r_ - .04, z0), (0, z0 + .12)], leaf, 40, lambda a: 1 + .07 * math.sin(9 * a)) for z0, r_, h_ in ((.32, .78, .95), (.85, .6, .85), (1.35, .42, .85))], (x, y, z), (0, 0, x * 40), s_)
    moon = mat('#fff0cf', .9, 0, (1.7, .6, .16), Emission_Color=(*srgb('#ffe9bd'), 1), Emission_Strength=.75); ball(.95, moon, (-5.4, 6.4, 3.3)); halo = bpy.data.lights.new('h', 'POINT'); halo.energy = 260; halo.color = srgb('#c9d5ff'); halo.shadow_soft_size = 1; link(bpy.data.objects.new('h', halo)).location = (-5.1, 5.0, 3.3)

def scene_buttons():
    table('#0a7552', .8); lamp((14, 9, 12), 2.8, 5200, '#fff3e2'); lamp((2, -9, 14), 14, 520, '#e8f4ff'); air('#ffffff', .4); eye(1.9, 17, 44, (-3.75, .55, .3), -20)
    put([slab(rounded(6.9, 3.7, .7), 0, .95, paint('#f3f2ec', .45), .16)] + [moved(holed(lambda a: .1, .001, .05, steel, 48, .02), (x, y, .94)) for x in (-3.05, 3.05) for y in (-1.45, 1.45)])
    put(push('#17a86f', [[(-.36, .0), (-.1, -.26), (.36, .26)]]), (-1.55, 0, .94)); put(push(TOMATO, [[(-.27, -.27), (.27, .27)], [(-.27, .27), (.27, -.27)]]), (1.55, 0, .94))
    cable = [(3.3, .4, .5), (3.9, .5, .42), (4.7, .3, .2), (5.6, .9, .13), (6.6, 2.0, .13), (8.2, 2.4, .13), (12, 2.0, .13)]; c = curve(cable, .13, ink); c.data.splines[0].type = 'NURBS'; c.data.splines[0].order_u = 4; c.data.splines[0].use_endpoint_u = True; c.data.splines[0].resolution_u = 16

def scene_desk():
    table('#8fcdf5', .8); lamp((-13, 8, 12), 3, 5200, '#fff3e2'); lamp((9, -6, 15), 15, 620, '#eef3ff'); air('#ffffff', .44); eye(1.9, 27.5, 52, (-5.7, -1.0, 1.3), 17)
    shell = mat('#d7dade', .34, .85); keys = mat('#22262b', .55); base = [slab(rounded(8, 5.4, .38), 0, .26, shell, .06), moved(slab(rounded(2.7, 1.55, .14), 0, .012, mat('#c6cace', .3, .7), .004), (0, -1.72, .26))]
    base.append(moved(slab(rounded(7.1, 2.75, .14), 0, .01, mat('#b9bdc2', .5, .5), .003), (0, .78, .256)))
    for row in range(5):
        n = (13, 13, 12, 11, 7)[row]; total = 6.8; w = total / n
        for i in range(n): wide = w - .09; base.append(moved(box(wide, .43, .06, keys, .02), (-total / 2 + w * (i + .5), 1.86 - row * .54, .28)))
    lid = [slab(rounded(8, 5.3, .38), -.09, .09, shell, .05), moved(slab(rounded(7.72, 5.02, .28), 0, .012, mat('#0a0c0f', .15), .004), (0, 0, .088)), moved(slab(rounded(7.3, 4.6, .14), 0, .006, light('#fbfaf6', .92), .002), (0, 0, .1))]
    said = lambda w, h, x, y, m: moved(slab(rounded(w, h, .2), 0, .006, m, .002), (x, y, .108)); blue, grey = light('#2a5be0', .85), light('#d3d6da', .85)
    lid += [said(3.3, .62, 1.6, 1.62, blue), said(3.9, .95, -1.3, .55, grey), said(2.5, .62, 2.0, -.5, blue), said(3.4, .62, -1.55, -1.45, grey)]
    l = put(lid, (0, 0, 0)); l.location = (0, 2.72 + 2.65 * math.cos(rad(68)), .2 + 2.65 * math.sin(rad(68))); l.rotation_euler = (rad(68), 0, 0); put(base)
    put(mug(TOMATO), (5.7, -1.0, 0), (0, 0, -40), 1.05)
    f = mat('#ffb71c', .75); put([slab(rounded(4.1, 5.3, .16), 0, .05, f, .02), moved(slab(rounded(1.5, .8, .16), 0, .05, f, .02), (-1.1, 2.72, 0)), moved(slab(rounded(3.85, 5.0, .06), 0, .06, mat('#fbfaf6', .8), .008), (.06, -.06, .05)), moved(slab(rounded(4.1, 5.05, .16), 0, .05, f, .02), (0, -.12, .115), (.6, 0, 0))], (-5.35, -2.5, 0), (0, 0, 14), .6)

def scene_wish(shape=1.6, wide=17, w=12.4, h=6.6, y=.35, tilt=18):
    table('#f2512c', .8); lamp((-14, 11, 14), 3.4, 5600, '#fff3e2'); lamp((9, -6, 15), 15, 640, '#eef3ff'); air('#ffffff', .44); eye(shape, wide, tilt)
    e = facing([moved(bubble(w, h, 1.05, .5, paint('#fbfaf6', .5), .13), (0, 0, -.5))], 0, y, tilt, h + 2.1, .1); tell('bubble', e, w, h); return e
def scene_wish_wide(): scene_wish(); put(pencil('#2a5be0', 4.4), (.6, -4.45, .15), (90, 0, 84))
def scene_wish_tall(): scene_wish(.62, 9, 8.0, 10.2, .5, 16); put(pencil('#2a5be0', 4.0), (-.9, -6.2, .15), (90, 0, 84), .72)

def scene_blocks(way=1):
    table('#2450c9', .85); lamp((16 * way, 11, 15), 3.4, 7600, '#fff1dc'); lamp((-6 * way, -9, 14), 14, 640, '#e8f0ff'); air('#ffffff', .42); eye(2.3, 20.5, 50, (-4.6 * way, .75, .4))
    for n, colour, x, y, z, turn in (('1', '#ffbf26', -3.3, -1.7, 1.05, 12), ('2', '#ff9db1', -.9, -.3, 1.05, -9), ('3', '#8fcdf5', 1.5, .7, 1.05, 7), ('4', '#c9b6ff', 3.85, 2.1, 1.05, -13)): put(block(n, colour), (x * way, y, z), (0, 0, turn * way))
def scene_blocks_rtl(): scene_blocks(-1)

def scene_padlock():
    table('#6fcaa0', .85); lamp((13, 10, 12), 2.6, 4600, '#fff3e2'); lamp((-6, -8, 14), 14, 560, '#e8f0ff'); air('#ffffff', .42); eye(2.3, 19, 40, (-4.3, .05, .5), 12)
    body = slab(rounded(3.6, 3.1, .5), -.62, .62, mat('#e6b658', .3, 1, (160, .05, .008)), .16); face = moved(slab(rounded(2.9, 2.4, .3), 0, .03, mat('#d9a648', .36, 1, (160, .05, .008)), .012), (0, 0, .62))
    hole = [moved(lathe([(0, .02), (.27, .02), (.31, .05), (.33, .05), (.33, 0)], steel, 64), (0, .12, .645)), moved(lathe([(0, .012), (.17, .012)], ink, 48), (0, .16, .655)), moved(box(.13, .42, .012, ink, .004), (0, -.08, .662))]
    bow = [(-1.12, 1.3, 0), (-1.12, 2.35, 0)] + [(1.12 * math.cos(rad(a)), 2.35 + 1.12 * math.sin(rad(a)), 0) for a in range(172, 7, -8)] + [(1.12, 2.35, 0), (1.12, 1.3, 0)]
    put([body, face, curve(bow, .25, steel)] + hole, (.1, -1.0, .64), (0, 0, 14)); put(key(TOMATO), (3.55, .5, .15), (0, 0, -18), .74)

def scene_jigsaw():
    table('#ffbf26', .8); lamp((-17, 13, 17), 4.5, 9000, '#fff3e2'); lamp((9, -6, 14), 14, 600, '#e8f0ff'); air('#ffffff', .42); eye(2.3, 25.5, 30, (-5.9, 1.5, 0), -12)
    tones = [paint(c, .45) for c in ('#2a5be0', '#3f6fee', '#1f4cc6')]
    def edge(a, b, s):
        if s == 0: return [Vector(a)]
        a, b = Vector(a), Vector(b); d = b - a; n = Vector((-d.y, d.x)) * s; p = [a, a + d * .2, a + d * .36 + n * .01, a + d * .405 + n * .045]
        return p + [a + d * (.5 + .135 * math.cos(rad(t))) + n * (.155 + .135 * math.sin(rad(t))) for t in range(222, -43, -14)] + [a + d * .595 + n * .045, a + d * .64 + n * .01, a + d * .8]
    across = {(i, j): random.choice((-1, 1)) for i in range(5) for j in range(4)}; along = {(i, j): random.choice((-1, 1)) for i in range(5) for j in range(4)}
    def piece(i, j, m, z=.42):
        c = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]; s = [across[i, j] if j > 0 else 0, along[i + 1, j] if i < 3 else 0, -across[i, j + 1] if j < 2 else 0, -along[i, j] if i > 0 else 0]
        p = [q for k in range(4) for q in edge(c[k], c[(k + 1) % 4], s[k])]; mid = Vector((i + .5, j + .5)); return slab([tuple(mid + (q - mid) * .988 - Vector((2, 1.5))) for q in p], 0, z / 1.9, m, .035)
    put([piece(i, j, tones[(i * 2 + j) % 3]) for i in range(4) for j in range(3) if (i, j) != (2, 1)], (-1.0, .25, 0), (0, 0, 7), 1.9)
    put([moved(piece(2, 1, red), (-.5, 0, 0))], (4.75, -2.1, 0), (0, 0, -24), 1.9)

def scene_keys():
    table('#262b33', .8); lamp((15, 10, 13), 2.8, 6400, '#fff3e2'); lamp((-6, -9, 14), 13, 620, '#dfe9ff'); air('#ffffff', .4); eye(2.3, 21.5, 38, (-4.4, -.35, .4), 14)
    dark, pale_ = '#4a525c', '#f1efe8'; w = 2.0
    for sign, colour, x, y in (('{', pale_, 0, 1), ('}', pale_, 1, 1), ('<', dark, 2, 1), ('>', dark, 3, 1), ('(', dark, .25, 0), ('=', '#ffbf26', 1.25, 0), (')', dark, 2.25, 0), ('*', pale_, .55, -1), ('+', pale_, 1.55, -1)): put(cap(colour, sign), (-3.4 + x * w, y * w, 0))
    put(cap(TOMATO, '', 1.62), (-3.4 + 3.56 * w, 0, 0)); put(cap('#2a5be0', '/'), (-3.4 + 3.05 * w, -2.35, 0), (0, 0, -24))


globals()['scene_' + name.replace('-', '_')]()
sc.render.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 10; sc.cycles.transmission_bounces = 10
if os.environ.get('THREADS'): sc.render.threads_mode = 'FIXED'; sc.render.threads = int(os.environ['THREADS'])
sc.view_settings.view_transform = 'Khronos PBR Neutral'; sc.view_settings.exposure = exposure
sc.render.image_settings.file_format = 'PNG'; sc.render.filepath = out
bpy.ops.render.render(write_still=True)
