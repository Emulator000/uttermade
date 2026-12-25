"""The room of the website: a wall, a table, a screen and a few things, rendered with Blender.

blender -b --python room.py -- <morning|night|wish> <wide|tall|close|pair> <scale> <samples> <out.png>

wide and tall are the first screen, on computers and on phones. close is the keys. pair is a phone among
things. Set WIND=1 for the second morning, with the leaves a little further, and THREADS to use fewer cores.

One design unit, which is one CSS pixel at the reference width, is U metres on the plane of the screen. The
place of the screen (PX, PY, PW, PH) is the same as in styles.css: change both or neither."""
import bpy, os, sys, math, random
from mathutils import Vector
scene_name, fmt, scale, samples, out = sys.argv[sys.argv.index('--')+1:]
scale = float(scale); samples = int(samples)
TEX = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'textures', '')
out = os.path.abspath(out)
night = scene_name == 'night'
random.seed(7)

U = 0.0006
if fmt == 'pair':
    IW, IH = 1200, 860; PX = PY = PW = PH = 0; TABLE = 600; CAMH = .3; U = .00036
elif fmt == 'close':
    IW, IH = 1500, 1100; PX = PY = PW = PH = 0; TABLE = 420; CAMH = 1.55; U = .00021
elif fmt == 'wide':
    IW, IH = 1800, 1180          # picture, in design units
    PX, PY, PW, PH = 632, 452, 916, 584   # screen body: left, top, width, height
    TABLE = 1072                 # where the body of the screen stands, seen from the front
    CAMH = 0.46
else:
    IW, IH = 560, 768
    PX, PY, PW, PH = 105, 40, 350, 560
    TABLE = 636
    CAMH = 0.62
D = 3.0                          # camera to the plane of the screen

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
C = bpy.data.collections.new('room'); sc.collection.children.link(C)

# plane coordinates: x to the right, z up, y away from the camera. The screen is at y = 0; table top at z = 0.
def X(px): return (px - IW/2) * U
def Z(py): return (TABLE - py) * U

def link(o): C.objects.link(o); return o
def mesh(name, verts, faces, mat=None, smooth=False):
    m = bpy.data.meshes.new(name); m.from_pydata(verts, [], faces); m.update()
    o = link(bpy.data.objects.new(name, m))
    if mat: m.materials.append(mat)
    if smooth:
        for p in m.polygons: p.use_smooth = True
    return o
def bevel(o, w, seg=4):
    b = o.modifiers.new('b', 'BEVEL'); b.width = w; b.segments = seg; b.limit_method = 'ANGLE'; b.angle_limit = math.radians(40)
    for p in o.data.polygons: p.use_smooth = True
    return o
def box(name, x0, x1, y0, y1, z0, z1, mat, bev=0):
    v = [(x,y,z) for z in (z0,z1) for y in (y0,y1) for x in (x0,x1)]
    f = [(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)]
    o = mesh(name, v, f, mat)
    return bevel(o, bev) if bev else o
def lathe(name, prof, mat, seg=96, at=(0,0,0), uv=None):
    v, f = [], []
    n = len(prof)
    for i in range(seg):
        a = 2*math.pi*i/seg
        for r, z in prof: v.append((r*math.cos(a), r*math.sin(a), z))
    for i in range(seg):
        j = (i+1) % seg
        for k in range(n-1): f.append((i*n+k, j*n+k, j*n+k+1, i*n+k+1))
    o = mesh(name, v, f, mat, True); o.location = at
    if uv:
        z0, z1 = uv; layer = o.data.uv_layers.new()
        for p in o.data.polygons:
            i = p.index // (n-1)
            for li, corner in zip(p.loop_indices, (0,1,1,0)):
                z = o.data.vertices[o.data.loops[li].vertex_index].co.z
                layer.data[li].uv = ((i+corner)/seg, (z-z0)/(z1-z0))
    return o

def mat(name, col, rough=.5, metal=0, **kw):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    for k, v in kw.items(): b.inputs[k.replace('_', ' ')].default_value = v
    return m
def srgb(h):
    h = h.lstrip('#'); c = [int(h[i:i+2], 16)/255 for i in (0,2,4)]
    return tuple(x/12.92 if x <= .04045 else ((x+.055)/1.055)**2.4 for x in c)
def noise_bump(m, scale_, strength, dist=.001, detail=6):
    t = m.node_tree; n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = scale_; n.inputs['Detail'].default_value = detail
    co = t.nodes.new('ShaderNodeTexCoord'); t.links.new(co.outputs['Object'], n.inputs['Vector'])
    b = t.nodes.new('ShaderNodeBump'); b.inputs['Strength'].default_value = strength; b.inputs['Distance'].default_value = dist
    t.links.new(n.outputs[0], b.inputs['Height']); t.links.new(b.outputs[0], t.nodes['Principled BSDF'].inputs['Normal'])
    return n

wall_m = mat('wall', srgb('#e9ebeb'), .92); noise_bump(wall_m, 130, .22, .0012, 8)
table_m = mat('table', srgb('#e4e4e0'), .42); noise_bump(table_m, 700, .05, .0004)
alu = mat('aluminium', srgb('#cfd3d6'), .28, 1)
black = mat('glass', srgb('#07090b'), .12)
steel = mat('steel', srgb('#c9ccce'), .24, 1)
noise_bump(steel, 900, .035, .0002, 2)
ceramic = mat('ceramic', srgb('#f4f2ec'), .22, Coat_Weight=.4)
brass = mat('brass', srgb('#c9a45c'), .3, 1)

# wall and table
yw = .36                                              # the wall, behind
box('wall', -3, 3, yw, yw+.05, -1, 3, wall_m)
front = -.24
T = .0226                                             # the edge ends where the picture ends
box('top', -3, 3, front, yw, -.0012, 0, table_m, .0005)
def veneer(name, tone, end_grain):
    # long grain is pale with fine lines; end grain is darker, with short marks
    m = mat(name, srgb(tone), .62); t = m.node_tree
    co_ = t.nodes.new('ShaderNodeTexCoord'); mp = t.nodes.new('ShaderNodeMapping')
    mp.inputs['Scale'].default_value = (420, 420, 900) if end_grain else (14, 14, 2600)
    n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 1; n.inputs['Detail'].default_value = 4
    big = t.nodes.new('ShaderNodeTexNoise'); big.inputs['Scale'].default_value = 9; big.inputs['Detail'].default_value = 2
    add = t.nodes.new('ShaderNodeMath'); add.operation = 'MULTIPLY_ADD'; add.inputs[1].default_value = .55
    r = t.nodes.new('ShaderNodeValToRGB'); c = srgb(tone)
    r.color_ramp.elements[0].position = .52; r.color_ramp.elements[1].position = 1.02
    r.color_ramp.elements[0].color = (*(x*.66 for x in c), 1); r.color_ramp.elements[1].color = (*(min(1, x*1.18) for x in c), 1)
    t.links.new(co_.outputs['Object'], mp.inputs['Vector']); t.links.new(mp.outputs[0], n.inputs['Vector']); t.links.new(co_.outputs['Object'], big.inputs['Vector'])
    t.links.new(big.outputs[0], add.inputs[0]); t.links.new(n.outputs[0], add.inputs[2]); t.links.new(add.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], t.nodes['Principled BSDF'].inputs['Base Color'])
    return m
# plywood: veneers of uneven thickness, that take turns between long and end grain
z = -.0012
for i, share in enumerate((.10, .17, .12, .19, .13, .18, .11)):
    end_grain = i % 2 == 1; z0 = z - share*(T-.0012)
    box(f'ply{i}', -3, 3, front-(.0002 if end_grain else .0005), front+.01, z0, z, veneer(f'ply{i}', ('#a98358', '#b08a5e', '#a27b50')[i//2 % 3] if end_grain else ('#dcc49c', '#d6bb90', '#e0caa4', '#d8be94')[i//2], end_grain), .00018)
    z = z0
box('under', -3, 3, front+.05, yw, -1, -T, mat('under', srgb('#c9ccce'), .8))

# the screen: a thin slab with round corners
has_screen = fmt not in ('close', 'pair')
def slab(name, x0, x1, z0, z1, r, y0, y1, material, seg=14):
    pts = []
    for cx, cz, a0 in ((x1-r, z1-r, 0), (x0+r, z1-r, 90), (x0+r, z0+r, 180), (x1-r, z0+r, 270)):
        for i in range(seg+1):
            a = math.radians(a0 + 90*i/seg); pts.append((cx+r*math.cos(a), cz+r*math.sin(a)))
    n = len(pts)
    v = [(x,y0,z) for x,z in pts] + [(x,y1,z) for x,z in pts]
    f = [tuple(range(n)), tuple(range(2*n-1, n-1, -1))] + [(i, i+n, (i+1)%n+n, (i+1)%n) for i in range(n)]
    return mesh(name, v, f, material)
if has_screen:
    x0, x1, z1, z0 = X(PX), X(PX+PW), Z(PY), Z(PY+PH)
    R = (20 if fmt == 'wide' else 26) * U
    body = slab('body', x0, x1, z0, z1, R, 0, .009, alu); bevel(body, .0012, 3)
    B = 3*U
    slab('glass', x0+B, x1-B, z0+B, z1-B, R-B, -.0004, .002, black)
    bez = 12*U
    lit = bpy.data.materials.new('lit'); lit.use_nodes = True
    lt = lit.node_tree; em = lt.nodes.new('ShaderNodeEmission'); lt.links.new(em.outputs[0], lt.nodes['Material Output'].inputs['Surface'])
    if night:
        em.inputs['Color'].default_value = (*srgb('#8fb0b8'), 1); em.inputs['Strength'].default_value = 1.5
    else:
        em.inputs['Color'].default_value = (*srgb('#f6f7f7'), 1); em.inputs['Strength'].default_value = .75
    slab('lit', x0+bez, x1-bez, z0+bez, z1-bez, R-bez if R > bez else .001, -.0007, .0002, lit)
    # its foot
    cx = (x0+x1)/2
    if fmt == 'wide':
        box('neck', cx-.045, cx+.045, .012, .02, 0, z0+.1, alu, .002)
        box('foot', cx-.085, cx+.085, -.055, .10, 0, .005, alu, .0022)
    else:
        box('foot', cx-.05, cx+.05, -.03, .08, 0, .006, alu, .002)
        box('neck', cx-.03, cx+.03, .012, .02, 0, z0+.1, alu, .002)

# things on the table
def tin(x, y, r, h, label, turn, base=0):
    rim = .0022
    prof = [(0,0.003),(r-.006,.003),(r-.004,0),(r-.0005,0),(r+.0004,.0012),(r,.003),(r-.001,.0045)]
    prof += [(r-.001, h-.0045),(r,h-.003),(r+.0004,h-.0012),(r-.0005,h),(r-.004,h),(r-.0045,h-.004),(r-.009,h-.0045),(r-.011,h-.0035),(r-.02,h-.0035),(r-.0215,h-.0042),(0,h-.0042)]
    lathe('tin', prof, steel, 128, (x,y,base))
    m = mat('label'+label, (1,1,1), .46); t = m.node_tree
    im = t.nodes.new('ShaderNodeTexImage'); im.image = bpy.data.images.load(TEX+label+'.png', check_existing=True)
    t.links.new(im.outputs[0], t.nodes['Principled BSDF'].inputs['Base Color'])
    o = lathe('paper', [(r-.0006,.0062),(r-.0004,h-.0062)], m, 128, (x,y,base), (.0062,h-.0062)); o.rotation_euler[2] = math.radians(turn)
def apple(x, y, r, col, tilt, turn):
    prof = []
    for i in range(41):
        a = math.pi*i/40
        rr = r*(math.sin(a)**.86)*(1+.06*math.cos(a)); zz = -r*.93*math.cos(a)
        zz -= .32*r*math.exp(-((math.pi-a)/.33)**2); zz += .14*r*math.exp(-(a/.3)**2)
        prof.append((max(rr,0), zz))
    m = mat('apple'+col, srgb(col), .3, Coat_Weight=.25)
    t = m.node_tree; b = t.nodes['Principled BSDF']
    n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 34; n.inputs['Detail'].default_value = 5
    co = t.nodes.new('ShaderNodeTexCoord'); mp = t.nodes.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (1,1,.18)
    t.links.new(co.outputs['Object'], mp.inputs['Vector']); t.links.new(mp.outputs[0], n.inputs['Vector'])
    rmp = t.nodes.new('ShaderNodeValToRGB'); rmp.color_ramp.elements[0].position = .4; rmp.color_ramp.elements[1].position = .68
    c = srgb(col); rmp.color_ramp.elements[0].color = (*c,1); rmp.color_ramp.elements[1].color = (min(1,c[0]*1.25+.06), min(1,c[1]*1.5+.05), c[2]*1.1+.01, 1)
    t.links.new(n.outputs[0], rmp.inputs[0]); t.links.new(rmp.outputs[0], b.inputs['Base Color'])
    o = lathe('apple', prof, m, 72, (x,y,r*.9)); o.rotation_euler = (math.radians(tilt), 0, math.radians(turn))
    s = lathe('stem', [(.0012,0),(.0011,.008),(.0016,.014),(0,.0142)], mat('stem', srgb('#5a4028'), .8), 12); s.parent = o; s.location = (0,0,r*.5); s.rotation_euler = (.25,0,0)
def mug(x, y, turn, base=0):
    r, h = .041, .092
    prof = [(0,.004),(r-.006,.004),(r-.004,0),(r-.001,.002),(r,.006),(r,h-.0015),(r-.0012,h),(r-.0028,h-.0004),(r-.0036,h-.003),(r-.0036,.012),(r-.008,.008),(0,.008)]
    lathe('mug', prof, ceramic, 96, (x,y,base))
    lathe('coffee', [(0,h-.018),(r-.0037,h-.018)], mat('coffee', srgb('#2a170d'), .08), 64, (x,y,base))
    cu = bpy.data.curves.new('handle','CURVE'); cu.dimensions = '3D'; cu.bevel_depth = .0046; cu.bevel_resolution = 6
    s = cu.splines.new('BEZIER'); pts = [(r-.002,0,h*.80),(r+.026,0,h*.66),(r+.02,0,h*.33),(r-.002,0,h*.24)]
    s.bezier_points.add(len(pts)-1)
    for p, c in zip(s.bezier_points, pts): p.co = c; p.handle_left_type = p.handle_right_type = 'AUTO'
    o = link(bpy.data.objects.new('handle', cu)); cu.materials.append(ceramic); o.location = (x,y,base); o.rotation_euler[2] = math.radians(turn)
def ring(x, y, z, R_, r_, m, rx=0, ry=0):
    v, f = [], []; A, Bn = 64, 12
    for i in range(A):
        a = 2*math.pi*i/A
        for j in range(Bn):
            b = 2*math.pi*j/Bn; v.append(((R_+r_*math.cos(b))*math.cos(a), (R_+r_*math.cos(b))*math.sin(a), r_*math.sin(b)))
    for i in range(A):
        for j in range(Bn): f.append((i*Bn+j, ((i+1)%A)*Bn+j, ((i+1)%A)*Bn+(j+1)%Bn, i*Bn+(j+1)%Bn))
    o = mesh('ring', v, f, m, True); o.location = (x,y,z); o.rotation_euler = (rx, ry, 0); return o
def extrude(name, pts, t, m, holes=()):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '2D'; cu.fill_mode = 'BOTH'; cu.extrude = t/2; cu.bevel_depth = t*.16; cu.bevel_resolution = 3
    for loop in (pts, *holes):
        sp = cu.splines.new('POLY'); sp.points.add(len(loop)-1); sp.use_cyclic_u = True
        for p, (px, py) in zip(sp.points, loop): p.co = (px, py, 0, 1)
    cu.materials.append(m); return link(bpy.data.objects.new(name, cu))
def arc(cx, cy, r, a0, a1, n=28): return [(cx+r*math.cos(math.radians(a0+(a1-a0)*i/n)), cy+r*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+1)]
def key(x, y, z, turn, m, length=.034, teeth=(3,1.4,2.6,.9,2.1)):
    # the hole of the head is at the origin, the blade points down
    w = .0034; pts = arc(0, -.0075, .0112, -72, 252, 48)
    yb = -.0182 - length; pts += [(-w, -.0186), (-w, yb+.003), (-w+.0025, yb)]
    step = (length-.007)/len(teeth); yy = yb+.0008; pts += [(w-.0018, yb)]
    for d in teeth:
        pts += [(w-d*.0011, yy+step*.3), (w-d*.0011, yy+step*.5), (w, yy+step*.85)]; yy += step
    pts += [(w, -.0186)]
    o = extrude('key', pts, .0021, m, [arc(0, -.0015, .0029, 0, 360, 24)[:-1]]); o.location = (x, y, z); o.rotation_euler = (0, 0, math.radians(turn)); return o
def keys(x, y, turn=0):
    t0 = math.radians(turn)
    def at(px, py): return (x + px*math.cos(t0)-py*math.sin(t0), y + px*math.sin(t0)+py*math.cos(t0))
    ring(x, y, .0034, .0135, .00085, steel, math.radians(4)); ring(x, y, .0050, .0135, .00085, steel, math.radians(4), math.radians(2))
    for a, z, m, l, th in ((-118, .0022, brass, .036, (3,1.4,2.6,.9,2.1)), (-152, .0046, steel, .031, (1.2,2.8,1.8,2.4,1))):
        p = at(.0125*math.cos(math.radians(a)), .0125*math.sin(math.radians(a))); o = key(*p, z, turn + a + 90, m, l, th)
        o.rotation_euler[1] = math.radians(1.5)
    fm = mat('fobm', (1,1,1), .42, Coat_Weight=.15); tt = fm.node_tree
    im = tt.nodes.new('ShaderNodeTexImage'); im.image = bpy.data.images.load(TEX+'fob.png', check_existing=True)
    co_ = tt.nodes.new('ShaderNodeTexCoord'); mp = tt.nodes.new('ShaderNodeMapping'); mp.vector_type = 'POINT'
    fw, fl = .022, .055
    mp.inputs['Scale'].default_value = (1/fw, 1/fl, 1); mp.inputs['Location'].default_value = (.5, (fl-.005)/fl, 0)
    tt.links.new(co_.outputs['Object'], mp.inputs['Vector']); tt.links.new(mp.outputs[0], im.inputs['Vector']); tt.links.new(im.outputs[0], tt.nodes['Principled BSDF'].inputs['Base Color'])
    r_ = .0075; hx, ty, by = fw/2, .005, .005-fl
    pts = arc(hx-r_, ty-r_, r_, 0, 90, 10)+arc(-hx+r_, ty-r_, r_, 90, 180, 10)+arc(-hx+r_, by+r_, r_, 180, 270, 10)+arc(hx-r_, by+r_, r_, 270, 360, 10)
    a = -58; p = at(.0128*math.cos(math.radians(a)), .0128*math.sin(math.radians(a)))
    o = extrude('fob', pts, .0044, fm, [arc(0, 0, .0026, 0, 360, 24)[:-1]]); o.location = (*p, .0026); o.rotation_euler = (0, 0, math.radians(turn + a + 90))
def boat(x, y, s, turn):
    # a folded paper boat, one sheet thick
    p = mat('paper', srgb('#fbfaf6'), .8, Subsurface_Weight=.15)
    v = [(-1,0,.52),(1,0,.52),(-.52,-.26,0),(.52,-.26,0),(-.52,.26,0),(.52,.26,0),(0,-.30,.36),(0,.30,.36),(0,-.04,.98),(0,.04,.98),(-.46,0,.2),(.46,0,.2)]
    f = [(0,2,3,6),(1,6,3),(0,7,5,4),(1,5,7),(0,4,2),(1,3,5),(8,10,6),(8,6,11),(9,7,10),(9,11,7)]
    o = mesh('boat', [(a*s,b*s,c*s) for a,b,c in v], f, p); o.location = (x,y,0); o.rotation_euler[2] = math.radians(turn)
    sol = o.modifiers.new('s','SOLIDIFY'); sol.thickness = .0005

def phone(x, y0, lean, picture, strength):
    w, h, t, rr = .0715, .1490, .0078, .0112
    body = slab('phone', -w/2, w/2, 0, h, rr, 0, t, mat('phone', srgb('#22262a'), .3, 1)); bevel(body, .0014, 4)
    g = slab('phone glass', -w/2+.0009, w/2-.0009, .0009, h-.0009, rr-.0009, -.0003, .001, black)
    m = mat('shown', srgb('#050607'), .08); tt = m.node_tree; pb = tt.nodes['Principled BSDF']
    im = tt.nodes.new('ShaderNodeTexImage'); im.image = bpy.data.images.load(TEX+picture+'.png'); im.extension = 'EXTEND'
    co_ = tt.nodes.new('ShaderNodeTexCoord'); se = tt.nodes.new('ShaderNodeSeparateXYZ'); cb = tt.nodes.new('ShaderNodeCombineXYZ')
    b_ = .0028; x0_, x1_, z0_, z1_ = -w/2+b_, w/2-b_, b_, h-b_
    tt.links.new(co_.outputs['Object'], se.inputs[0])
    for src, a, c, to in ((0, x0_, x1_, 0), (2, z0_, z1_, 1)):
        mr = tt.nodes.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = a; mr.inputs['From Max'].default_value = c
        tt.links.new(se.outputs[src], mr.inputs['Value']); tt.links.new(mr.outputs[0], cb.inputs[to])
    tt.links.new(cb.outputs[0], im.inputs['Vector']); tt.links.new(im.outputs[0], pb.inputs['Emission Color']); pb.inputs['Emission Strength'].default_value = strength
    s_ = slab('shown', x0_, x1_, z0_, z1_, rr-b_, -.0006, 0, m)
    for o in (body, g, s_): o.location = (x, y0, 0); o.rotation_euler[0] = -math.radians(lean)
if fmt == 'pair':
    if night:
        mug(.0, .075, 28); phone(-.012, -.004, 17, 'phone-game', 1.15)
        boat(.092, -.028, .040, 22); tin(-.098, .062, .0375, .110, 'c', -8)
    else:
        tin(-.050, .085, .0375, .110, 'a', 16); tin(.046, .100, .0375, .110, 'b', -4)
        phone(-.012, .004, 17, 'phone-app', .95)
        apple(.084, .008, .034, '#9fae3e', 9, 40); keys(-.112, -.028, 66)
elif fmt == 'wide':
    if scene_name == 'morning':
        tin(X(306), .085, .0375, .110, 'a', 14)
        tin(X(432), .125, .0375, .110, 'b', 4)
        tin(X(556), .09, .0375, .110, 'a', -4)
        apple(X(368), -.05, .038, '#9fae3e', 9, 40)
        apple(X(462), -.105, .035, '#c23a22', -8, 150)
        keys(X(730), -.115, 62)
        mug(X(1668), -.02, -35)
    elif scene_name == 'night':
        mug(X(330), .05, 200)
        boat(X(480), -.07, .062, 24)
        tin(X(1690), .12, .0375, .110, 'c', 8)
    else:
        boat(X(400), -.03, .05, -18)
        mug(X(1668), -.02, -35)
elif fmt == 'close':
    keys(-.018, -.008, 24)
else:
    if scene_name == 'morning':
        apple(X(405), -.185, .033, '#c23a22', 9, 40); keys(X(190), -.165, 62)
    elif scene_name == 'night':
        boat(X(210), -.17, .046, 24)
    else:
        boat(X(360), -.17, .046, -18)

# the window: outside the picture, between the sun and the wall
def aim(o, direction): o.rotation_euler = Vector(direction).to_track_quat('-Z','Y').to_euler()
sun_dir = Vector((.86, .62, -.60)).normalized() if scene_name != 'wish' else Vector((-.80, .66, -.44)).normalized()
hit = Vector((X(IW*.47 if fmt == 'wide' else IW*.5), yw, Z(330 if fmt == 'wide' else 260))) if fmt not in ('close', 'pair') else Vector((.046, -.03, 0)) if fmt == 'close' else Vector((.05, yw, .10))
dist = 1.55
centre = hit - sun_dir*dist
hold = bpy.data.objects.new('window', None); C.objects.link(hold); hold.location = centre
hold.rotation_euler = sun_dir.to_track_quat('Y','Z').to_euler()
blind = mat('blind', (.6,.6,.6), 1)
def pane(x0, x1, z0, z1, y=0):
    o = mesh('pane', [(x0,y,z0),(x1,y,z0),(x1,y,z1),(x0,y,z1)], [(0,1,2,3)], blind); o.parent = hold; o.visible_camera = False
    o.visible_diffuse = False; o.visible_glossy = False
WW, WH = (.40, .33) if fmt == 'wide' else (.17, .30) if fmt == 'tall' else (.085, .075) if fmt == 'close' else (.20, .17)
big = 6
pane(-big, -WW, -big, big); pane(WW, big, -big, big); pane(-WW, WW, WH, big); pane(-WW, WW, -big, -WH)
bar = .005 if fmt == 'close' else .009 if fmt == 'pair' else .013
for x in ((-WW/3, WW/3) if fmt == 'wide' else (0,)): pane(x-bar, x+bar, -WH, WH)
for z in ((0,) if fmt == 'wide' else (-.1, .1)): pane(-WW, WW, z-bar, z+bar)
# leaves outside the window, further away, so their shadows are softer
leaf_v = [(0,0,0),(.20,0,.30),(.17,0,.68),(0,0,1),(-.17,0,.68),(-.20,0,.30)]
verts, faces = [], []
for branch in range(16 if fmt == 'wide' else 9):
    bx = random.uniform(-WW*1.0, WW*1.1); bz = random.uniform(WH*.1, WH*1.5); ang = random.uniform(-2.4, -.8)
    ln = random.uniform(.18, .40)
    for i in range(15):
        t = i/15; px = bx + math.cos(ang)*ln*t; pz = bz + math.sin(ang)*ln*t - .05*t*t
        a = ang - math.pi/2 + (1 if i % 2 else -1)*random.uniform(.5, 1.0); s = random.uniform(.030, .052)*(1-.35*t); k = len(verts)
        for vx, vy, vz in leaf_v:
            verts.append((px + s*(vx*math.cos(a)-vz*math.sin(a)), random.uniform(-.5,-.42), pz + s*(vx*math.sin(a)+vz*math.cos(a))))
        faces.append(tuple(range(k, k+6)))
if scene_name != 'wish':
    lv = mesh('leaves', verts, faces, blind); lv.parent = hold; lv.visible_camera = False; lv.visible_diffuse = False; lv.visible_glossy = False
    if os.environ.get('WIND'): lv.location = (.012, 0, -.009); lv.rotation_euler[1] = .035

L = bpy.data.lights.new('sun', 'SUN'); so = link(bpy.data.objects.new('sun', L)); aim(so, sun_dir)
L.angle = math.radians(1.1)
if night: L.energy = .34; L.color = (.62,.76,1)
elif scene_name == 'wish': L.energy = 2.5; L.color = (1,.86,.70)
else: L.energy = 3.0; L.color = (1,.925,.80)
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes['Background']
if night: bg.inputs[0].default_value = (.30,.38,.52,1); bg.inputs[1].default_value = .13
else: bg.inputs[0].default_value = (.86,.915,1,1); bg.inputs[1].default_value = .80
# a large soft light from the left, like the rest of the window
A = bpy.data.lights.new('soft','AREA'); A.shape = 'RECTANGLE'; A.size = 2; A.size_y = 1.6; ao = link(bpy.data.objects.new('soft', A))
ao.location = (-2.2 if scene_name != 'wish' else 2.2, -1.5, 1.6); aim(ao, Vector((0,.1,.2)) - ao.location)
A.energy = 1.2 if night else 22; A.color = (.5,.7,1) if night else (1,.98,.95)

if night:
    W = bpy.data.lights.new('lamp','AREA'); W.shape = 'DISK'; W.size = .16; wo = link(bpy.data.objects.new('lamp', W)); W.color = (1,.66,.34); W.energy = 1.5
    wo.location = (X(IW)+.34, -.30, .46); aim(wo, Vector((X(IW*.62), .15, .02)) - wo.location)
    if fmt == 'pair': L.energy = .9; bg.inputs[1].default_value = .24; W.energy = 2.1; W.size = .12; W.color = (1,.70,.40)
# camera: horizontal, so that what faces it is never distorted. The picture is placed with the lens shift.
cam = bpy.data.cameras.new('cam'); co = link(bpy.data.objects.new('cam', cam)); sc.camera = co
co.location = (0, -D, CAMH); co.rotation_euler = (math.radians(90), 0, 0)
cam.sensor_fit = 'HORIZONTAL'; cam.sensor_width = 36
cam.lens = 36*D/(IW*U)
cam.shift_y = (Z(IH/2) - CAMH)/(IW*U)
cam.dof.use_dof = False
if fmt == 'close':
    co.location = (0, -.34, .46); aim(co, Vector((0, -.02, 0)) - co.location); cam.lens = 112; cam.shift_y = 0

if fmt == 'pair':
    co.location = (0, -1.15, .36); aim(co, Vector((-.004, .02, .070)) - co.location); cam.lens = 128; cam.shift_y = 0
    cam.dof.use_dof = True; cam.dof.focus_distance = (co.location - Vector((-.012, .01, .08))).length; cam.dof.aperture_fstop = 5.0
if fmt in ('close', 'pair'):
    # a room for the metal to reflect: soft windows and dark corners, seen by reflections only
    rm = bpy.data.materials.new('reflected'); rm.use_nodes = True; rt = rm.node_tree
    e = rt.nodes.new('ShaderNodeEmission'); n = rt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 5.5; n.inputs['Detail'].default_value = 1
    rp = rt.nodes.new('ShaderNodeValToRGB'); rp.color_ramp.elements[0].position = .40; rp.color_ramp.elements[1].position = .60
    lo, hi = ((.02,.03,.05), (.75,.5,.3)) if night else ((.16,.18,.2), (1.9,1.9,1.85))
    rp.color_ramp.elements[0].color = (*lo, 1); rp.color_ramp.elements[1].color = (*hi, 1)
    oc = rt.nodes.new('ShaderNodeTexCoord'); rt.links.new(oc.outputs['Object'], n.inputs['Vector']); rt.links.new(n.outputs[0], rp.inputs[0]); rt.links.new(rp.outputs[0], e.inputs['Color'])
    rt.links.new(e.outputs[0], rt.nodes['Material Output'].inputs['Surface'])
    rc = mesh('reflected', [(-3,-3,1),(3,-3,1),(3,4,1),(-3,4,1)], [(0,1,2,3)], rm)
    rc.visible_camera = rc.visible_diffuse = rc.visible_shadow = rc.visible_transmission = False
sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = samples; sc.cycles.use_denoising = True
sc.cycles.use_adaptive_sampling = True; sc.cycles.adaptive_threshold = .012; sc.cycles.max_bounces = 6; sc.cycles.caustics_reflective = False; sc.cycles.caustics_refractive = False
sc.render.threads_mode = 'FIXED'; sc.render.threads = int(os.environ.get('THREADS','12'))
sc.render.resolution_x = round(IW*scale); sc.render.resolution_y = round(IH*scale); sc.render.resolution_percentage = 100
sc.view_settings.view_transform = 'Khronos PBR Neutral'; sc.view_settings.exposure = 0
sc.render.image_settings.file_format = 'PNG'; sc.render.filepath = out
bpy.ops.render.render(write_still=True)
