"""The 2010 hot dog as one path-traced photograph.   python film_still.py ASSET_DIR OUT.exr WIDTH SAMPLES [region x0,x1,y0,y1]
ASSET_DIR holds hotdog.blend (hotdog.py final) and riders/crowd/fg.blend (film_people.py). Finish with film_grade.py.
Space: the hot dog flies along +X at the origin, 6.2 m up; the camera is a seat across the floor at -Y; the stage is off frame to the right."""
import bpy, sys, math, numpy as np
from mathutils import Vector, Matrix, Euler
AD, OUT, PX, SPP = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]); rng = np.random.default_rng(31)
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; ROOT = sc.collection
ZD = 6.2; CAM = Vector((-1.6, -24., 10.6)); LOOK = Vector((.55, 0, ZD+.02)); FIELD = 11.6
def append(f):
    with bpy.data.libraries.load(f'{AD}/{f}.blend') as (a, b): b.collections = [c for c in a.collections]; b.objects = [] if a.collections else list(a.objects)
    return {c.name: c for c in b.collections}, [o for o in b.objects if o]+[o for c in b.collections for o in c.objects]
def link(o, c=ROOT): c.objects.link(o); return o
def mat(name, col=(.5, .5, .5), rough=.6, emit=None, **k):
    m = bpy.data.materials.new(name); b = m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = rough
    if emit: b.inputs['Emission Color'].default_value = (*emit[0], 1); b.inputs['Emission Strength'].default_value = emit[1]
    for a, v in k.items(): b.inputs[a.replace('_', ' ')].default_value = v
    return m
def mesh(name, v, f, m, smooth=False): me = bpy.data.meshes.new(name); me.from_pydata([tuple(map(float, q)) for q in v], [], [tuple(map(int, q)) for q in f]); me.materials.append(m); me.polygons.foreach_set('use_smooth', [smooth]*len(me.polygons)); return link(bpy.data.objects.new(name, me))
def aim(o, p, t): o.location = p; o.rotation_euler = (Vector(t)-Vector(p)).to_track_quat('-Z', 'Y').to_euler(); return o
def lamp(kind, p, t, e, col=(1, 1, 1), **k):
    l = bpy.data.lights.new('l', kind); l.energy = e; l.color = col; fog = k.pop('fog', True); only = k.pop('only', False); [setattr(l, a, v) for a, v in k.items()]; o = link(bpy.data.objects.new('l', l)); o.visible_volume_scatter = fog; o.visible_diffuse = o.visible_glossy = o.visible_transmission = not only; return aim(o, p, t)
# ---------------------------------------------------------------- hot dog
dogc = bpy.data.collections.new('dog'); ROOT.children.link(dogc); _, objs = append('hotdog'); skip = ('Rider', 'Hands', 'Legs', 'Hair', 'Mini'); rig = bpy.data.objects.new('rig', None); link(rig, dogc); rig.location = (0, 0, ZD); rig.rotation_euler = (math.radians(1.0), math.radians(-1.6), math.radians(-7))
def foam(o, scale, amt, rough, coat=0.):                                   # brushed latex paint over carved foam
    m = o.data.materials[0]; t = m.node_tree; b = t.nodes['Principled BSDF']; co = t.nodes.new('ShaderNodeTexCoord'); prev = None
    for sc_, d, s, dt in ((scale, .010*amt, .8, 5), (scale*7, .0022*amt, .7, 4), (scale*40, .0006*amt, .5, 2)):
        n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = sc_; n.inputs['Detail'].default_value = dt; t.links.new(co.outputs['Object'], n.inputs[0]); q = t.nodes.new('ShaderNodeBump'); q.inputs['Distance'].default_value = d; q.inputs['Strength'].default_value = s; t.links.new(n.outputs[0], q.inputs['Height'])
        if prev: t.links.new(prev.outputs[0], q.inputs['Normal'])
        prev = q
    t.links.new(prev.outputs[0], b.inputs['Normal']); b.inputs['Coat Weight'].default_value = coat; b.inputs['Coat Roughness'].default_value = .3
    n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 5; n.inputs['Detail'].default_value = 6; t.links.new(co.outputs['Object'], n.inputs[0]); r = t.nodes.new('ShaderNodeMapRange'); r.inputs[1].default_value = .3; r.inputs[2].default_value = .7; r.inputs[3].default_value = rough-.12; r.inputs[4].default_value = rough+.12; t.links.new(n.outputs[0], r.inputs[0]); t.links.new(r.outputs[0], b.inputs['Roughness'])
    if b.inputs['Base Color'].links:                                       # grime and brush marks in the paint
        src = b.inputs['Base Color'].links[0].from_socket; n2 = t.nodes.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = 3.2; n2.inputs['Detail'].default_value = 9; n2.inputs['Roughness'].default_value = .68; t.links.new(co.outputs['Object'], n2.inputs[0]); r2 = t.nodes.new('ShaderNodeMapRange'); r2.inputs[1].default_value = .32; r2.inputs[2].default_value = .72; r2.inputs[3].default_value = .62; r2.inputs[4].default_value = 1.18; t.links.new(n2.outputs[0], r2.inputs[0]); mx = t.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1; t.links.new(src, mx.inputs[6]); t.links.new(r2.outputs[0], mx.inputs[7]); t.links.new(mx.outputs[2], b.inputs['Base Color'])
for o in objs:
    if o.type != 'MESH' or o.name.startswith(skip): continue
    link(o, dogc); o.parent = rig; n = o.name
    if n == 'Bun': foam(o, 6, 1., .62, .10)
    elif n == 'Frank': foam(o, 5, .5, .42, .25)
    elif n.startswith('Seat') and 'Mus' not in n: foam(o, 8, 1.2, .7)
    elif n == 'Sack': foam(o, 6, 1.5, .85)
    elif n.startswith('Lamp'): o.data.materials[0].node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value = 90
bpy.context.view_layer.update(); RM = Matrix.LocRotScale(rig.location, rig.rotation_euler, (1, 1, 1))
rc, _ = append('riders'); ROOT.children.link(rc['riders']); who = {o.name: o for o in rc['riders'].objects if not o.parent}; HAND = {}
for n, sx, dz in (('Fishman', 1.22, 0), ('Trey', .46, .01), ('Mike', -.30, .03), ('Page', -1.06, .02)):
    o = who[n]; M = RM@Matrix.Translation((sx+.02, 0, .80+dz-(o['J']['upperleg01_L'][2]-.095)))@Matrix.Rotation(-math.pi/2, 4, 'Z'); o.matrix_world = M; HAND[n] = {k: M@Vector(v[:]) for k, v in o['J'].items()}
def capsule(name, r, l, m, seg=20):
    v, f = [], []; ring = [(-l/2-r*math.cos(a), r*math.sin(a)) for a in np.linspace(.12, math.pi/2, 6)]+[(l/2+r*math.sin(a), r*math.cos(a)) for a in np.linspace(0, math.pi/2-.12, 6)]
    for x, q in ring: v += [(x, q*math.cos(2*math.pi*k/seg), q*math.sin(2*math.pi*k/seg)) for k in range(seg)]
    for i in range(len(ring)-1): f += [(i*seg+k, i*seg+(k+1) % seg, (i+1)*seg+(k+1) % seg, (i+1)*seg+k) for k in range(seg)]
    f += [tuple(range(seg))[::-1], tuple((len(ring)-1)*seg+k for k in range(seg))]; return mesh(name, v, f, m, True)
bunm, dogm = mat('minibun', (.62, .36, .13), .8), mat('minidog', (.45, .07, .03), .6)
def mini(p, d): Q = Vector(d).to_track_quat('X', 'Z'); [setattr(o, 'matrix_world', Matrix.LocRotScale(Vector(p)+Q@Vector((0, y, z)), Q, (1, 1, 1))) for o, y, z in ((capsule('mb', .026, .17, bunm), .023, 0), (capsule('mb', .026, .17, bunm), -.023, 0), (capsule('md', .019, .22, dogm), 0, .018))]
h = HAND['Trey']; mini((h['finger3-1_L']+h['finger3-1_R'])/2+Vector((.03, 0, .035)), h['finger3-1_L']-h['finger3-1_R']); h = HAND['Page']; k = 'L' if h['wrist_L'].z > h['wrist_R'].z else 'R'; mini(h['finger3-1_'+k]+Vector((.03, 0, .05)), (.5, .2, .85))
h = HAND['Mike']; c = (h['finger3-1_L']+h['finger3-1_R'])/2; bx = bpy.data.meshes.new('cam'); bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.scale = (.03, .11, .065); o.location = c+Vector((.02, 0, .03)); o.rotation_euler = (0, 0, -.12); o.data.materials.append(mat('camera', (.02, .02, .022), .3))
# ---------------------------------------------------------------- the far stand, full of people
cc, _ = append('crowd'); V = [next(o for o in c.objects if not o.parent) for n, c in sorted(cc.items())]
conc, chair, wall = mat('concrete', (.05, .05, .055), .8), mat('chair', (.035, .09, .10), .5), mat('wall', (.02, .02, .022), .7)
R0, ROWD, ROWH, Y0, Z0 = 44., .84, .43, 12.6, 1.3; NR = 24; cy = Y0+R0                                      # rows curve gently round the floor
def spot(r, x): R = R0-r*ROWD*0+0; a = x/(R0); return Vector((math.sin(a)*(R0-0)*(1+0*r), cy-math.cos(a)*(R0)+r*ROWD, Z0+r*ROWH))
nx = 72; xs = np.linspace(-24, 24, nx); v, f = [], []
for r in range(NR+1):
    for x in xs: p = spot(r, x); v += [p+Vector((0, -ROWD/2, -ROWH if r else -1.6)), p+Vector((0, -ROWD/2, 0)), p+Vector((0, ROWD/2, 0))]
for r in range(NR+1):
    for i in range(nx-1): a = (r*nx+i)*3; b = a+3; f += [(a, b, b+1, a+1), (a+1, b+1, b+2, a+2)]
mesh('steps', v, f, conc)
bpy.ops.mesh.primitive_cube_add(size=1); ch = bpy.context.object; ch.data.materials.append(chair); chm = ch.data; bpy.data.objects.remove(ch); cn = 0
for r in range(NR+1):
    for i in range(-46, 47):
        x = i*.53+.12*math.sin(r); 
        if (i+(r//30)) % 17 == 0 or abs(x) > 21: continue
        p = spot(r, x); a = x/R0; s = link(bpy.data.objects.new('seat', chm)); s.location = p+Vector((0, .22, .62)); s.scale = (.46, .05, .42); s.rotation_euler = (-.15, 0, a)
        if rng.random() < .965:
            q = V[int(rng.integers(len(V)))]; o = link(bpy.data.objects.new('p', q.data)); k = rng.uniform(.93, 1.05); face = math.pi+a+rng.normal(0, .16)-.10+(.35 if x < 2 else -.15); o.scale = (k*rng.choice([-1, 1]), k, k); o.location = p+Vector((rng.uniform(-.08, .08), rng.uniform(-.14, .06), -q['foot']*k)); o.rotation_euler = (0, 0, face); cn += 1
def fan(p, a, k=None):
    global cn
    q = V[int(rng.integers(len(V)))]; o = link(bpy.data.objects.new('p', q.data)); k = rng.uniform(.92, 1.07); o.scale = (k*rng.choice([-1, 1]), k, k); o.location = Vector(p)+Vector((0, 0, -q['foot']*k)); o.rotation_euler = (0, 0, a); cn += 1
gy = -9.
while gy < 11.4:                                                           # the floor on New Year's Eve: no room to put your arms down
    for gx in np.arange(-11.5, 11.6, .49): fan((gx+rng.normal(0, .09), gy+rng.normal(0, .09), 0), math.atan2(-(-gx), 1)*0+rng.normal(0, .35)+(-.9 if rng.random() < .35 else .0 if rng.random() < .5 else math.pi*rng.uniform(.6, 1.4)))
    gy += .52
print('people', cn)
v, f = [], []
for i, x in enumerate(xs): p = spot(0, x)+Vector((0, -ROWD/2-.12, 0)); v += [(p.x, p.y, 0), (p.x, p.y, Z0+.95), (p.x, p.y+.10, Z0+.95), (p.x, p.y+.10, 0)]; f += [(i*4+k, i*4+k+4, i*4+k+5, i*4+k+1) for k in range(3)] if i < nx-1 else []
mesh('barrier', v, f, mat('board', (.012, .013, .016), .35))
yb = spot(NR+1, 0).y; zb = spot(NR+1, 0).z; mesh('back', [(-40, yb, zb-1), (40, yb, zb-1), (40, yb, zb+9), (-40, yb, zb+9)], [(0, 1, 2, 3)], wall); mesh('floor', [(-60, -40, 0), (60, -40, 0), (60, 40, 0), (-60, 40, 0)], [(0, 1, 2, 3)], wall)
screen = mat('lcd', (0, 0, 0), .2, ((.35, .55, 1.), 14)); flash = mat('flash', (0, 0, 0), .2, ((.8, .9, 1.), 500))
for i in range(26):                                                       # little camera screens held up in the stand, and two flashes
    p = spot(int(rng.integers(0, NR)), rng.uniform(-14, 16))+Vector((0, -.25, 1.75+rng.uniform(-.2, .2))); w = .03 if i < 24 else .022; mesh('lcd', [p+Vector((-w, 0, -w*.7)), p+Vector((w, 0, -w*.7)), p+Vector((w, 0, w*.7)), p+Vector((-w, 0, w*.7))], [(0, 1, 2, 3)], screen if i < 24 else flash)
# ---------------------------------------------------------------- close to the lens: other fans, out of focus
fc, _ = append('fg'); cd = (LOOK-CAM).normalized(); side = cd.cross(Vector((0, 0, 1))).normalized(); T = math.tan(math.atan(FIELD/2/(LOOK-CAM).length))
def near(i, dist, sx, top, turn=0., s=1.):                                 # sx: -1..1 across the frame; top: height of the head joint in frame halves
    c = fc[f'fg_{i}']; ROOT.children.link(c); o = next(q for q in c.objects if not q.parent); p = CAM+cd*dist+side*(sx*T*dist)+Vector((0, 0, top*T*9/16*dist)); o.matrix_world = Matrix.Translation(p-Vector((0, 0, o['J']['head'][2]*s)))@Matrix.Rotation(turn, 4, 'Z')@Matrix.Scale(s, 4); return {k: o.matrix_world@Vector(v[:]) for k, v in o['J'].items()}
J = near(0, 6.4, -.70, -1.02, -.15); near(1, 5.6, .80, -1.22, .12); near(2, 7.4, -.20, -1.28, -.05); near(3, 8.2, .38, -1.20, .15)
k = 'L' if J['wrist_L'].x > J['wrist_R'].x else 'R'; p = J['finger3-1_'+k]+Vector((0, .02, .05)); w, hh = .046, .031
m = mesh('pocketcam', [(-w, 0, -hh), (w, 0, -hh), (w, 0, hh), (-w, 0, hh), (-w, .022, -hh), (w, .022, -hh), (w, .022, hh), (-w, .022, hh)], [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (3, 2, 6, 7), (0, 3, 7, 4), (1, 5, 6, 2)], mat('silver', (.4, .4, .42), .3, Metallic=.7)); s2 = mesh('pocketlcd', [(-w*.86, -.002, -hh*.8), (w*.5, -.002, -hh*.8), (w*.5, -.002, hh*.8), (-w*.86, -.002, hh*.8)], [(0, 1, 2, 3)], mat('lcdnear', (0, 0, 0), .1, ((.10, .13, .20), 5))); s3 = mesh('lcddog', [(-w*.5, -.003, -.004), (w*.2, -.003, -.002), (w*.2, -.003, .006), (-w*.5, -.003, .004)], [(0, 1, 2, 3)], mat('lcddog', (0, 0, 0), .1, ((1., .55, .30), 9)))
for q in (m, s2, s3): q.location = p; q.rotation_euler = (.12, .10, -.1)
# ---------------------------------------------------------------- balloons and paper in the air
red = mat('latex', (.42, .008, .010), .22, Subsurface_Weight=.5, Subsurface_Scale=.05, Transmission_Weight=.25, Coat_Weight=.4, Coat_Roughness=.1)
def balloon(p, l, r, e, vel):
    n, seg = 26, 18; b = rng.uniform(-.5, .5); v, f = [], []
    for i in range(n):
        t = i/(n-1)*2-1; q = r*max(1-abs(t)**5, .0)**.5*(1+.05*math.sin(t*3+b)); c = Vector((t*l/2, b*.25*t*t*l, 0)); v += [c+Vector((0, q*math.cos(2*math.pi*k/seg), q*math.sin(2*math.pi*k/seg))) for k in range(seg)]
    f = [(i*seg+k, i*seg+(k+1) % seg, (i+1)*seg+(k+1) % seg, (i+1)*seg+k) for i in range(n-1) for k in range(seg)]; o = mesh('balloon', v, f, red, True); move(o, p, e, vel, rng.normal(0, .8, 3)); return o
def move(o, p, e, vel, spin):                                              # it moves while the shutter is open
    for fr in (0, 2): o.location = Vector(p)+Vector(vel)*(fr-1)/24; o.rotation_euler = Euler(np.array(e)+np.array(spin)*(fr-1)/24); o.keyframe_insert('location', frame=fr); o.keyframe_insert('rotation_euler', frame=fr)
    a = o.animation_data.action
for i in range(40):
    y = rng.uniform(-13, 9); d = y-CAM.y; hw = FIELD/2*d/24.; x = rng.uniform(-1.05, 1.05)*hw+CAM.x*(1-d/24.)+.75*d/24.; z = CAM.z+(LOOK.z-CAM.z)*d/24.+rng.uniform(-.75, 1.05)*hw*9/16
    if abs(y) < 2.0 and abs(x) < 3.2 and abs(z-ZD-.8) < 1.6 or (y < 0 and abs(x-.2) < 2.9*d/24.+.6 and abs(z-(CAM.z+(ZD+.9-CAM.z)*d/24.)) < 1.5*d/24.+.5): continue
    balloon((x, y, z), rng.uniform(.9, 1.4), rng.uniform(.045, .065), rng.uniform(-3, 3, 3), (rng.normal(0, .5), rng.normal(0, .4), rng.uniform(-1.1, -.4)))
for i in range(95):                                                       # and batted about over the floor
    y = rng.uniform(-6, 11); d = y-CAM.y; balloon((rng.uniform(-.56, .56)*FIELD*d/24.+.3, y, rng.uniform(2.05, 3.3)), rng.uniform(.9, 1.4), rng.uniform(.045, .065), (rng.normal(0, .5), rng.normal(0, .9), rng.uniform(-3, 3)), (rng.normal(0, .7), rng.normal(0, .5), rng.normal(0, .8)))
papers = [mat('paper%d' % i, c, .5, Transmission_Weight=.0) for i, c in enumerate([(.6, .03, .03), (.65, .45, .04), (.7, .7, .7), (.05, .2, .5), (.08, .35, .10)])]
for i in range(420):
    y = rng.uniform(-17, 9); d = y-CAM.y; hw = FIELD/2*d/24.; p = (rng.uniform(-1.05, 1.05)*hw, y, CAM.z+(LOOK.z-CAM.z)*d/24.+rng.uniform(-1, 1.1)*hw*9/16); s = .021; o = mesh('paper', [(-s, -s*.7, 0), (s, -s*.7, .004), (s, s*.7, 0), (-s, s*.7, .005)], [(0, 1, 2, 3)], papers[int(rng.integers(5))]); move(o, p, rng.uniform(-3, 3, 3), (rng.normal(0, .4), rng.normal(0, .4), rng.uniform(-1.4, -.6)), rng.normal(0, 14, 3))
# ---------------------------------------------------------------- light, haze and vapour
dog = Vector((0, 0, ZD+.8))
lamp('SPOT', (-15, -27, 21), dog+Vector((.1, 0, 0)), 150000, (1., .965, .90), spot_size=math.radians(9.5), spot_blend=.10, shadow_soft_size=.16)      # the follow spot
lamp('SPOT', (-15, -27, 21), dog+Vector((.1, 0, 0)), 90000, (1., .965, .90), only=True, spot_size=math.radians(9.5), spot_blend=.10, shadow_soft_size=.16)
lamp('SPOT', (15, 13, 19), dog, 90000, (.62, .78, 1.), spot_size=math.radians(13), spot_blend=.25, shadow_soft_size=.18)                         # from behind, cool
lamp('AREA', (26, 4, 9), (0, 6, 5), 17000, (.50, .72, 1.), fog=False, size=9., size_y=5, shape='RECTANGLE')                                                     # the stage, off frame
lamp('AREA', (0, -30, 26), (0, 14, 6), 3000, (.50, .56, 1.), fog=False, size=20.)
lamp('AREA', (-24, 0, 12), (2, 14, 5), 6500, (1., .52, .26), fog=False, size=8.)
for s in (-1, 1): p = RM@Vector((2.02, s*.40, .62)); lamp('SPOT', p, RM@Vector((9, s*.55, .35)), 900, (1., .60, .28), spot_size=math.radians(22), spot_blend=.6, shadow_soft_size=.045)
lens = mat('par', (0, 0, 0), .3, ((.75, .87, 1.), 420))
for i in range(7):                                                        # edge of the stage rig, far right
    p = Vector((13.6+i*.9, 17+i*.55, 14.6-i*.28)); bpy.ops.mesh.primitive_uv_sphere_add(radius=.085, segments=16, ring_count=8, location=p); bpy.context.object.data.materials.append(lens); lamp('SPOT', p, p+Vector((-13+i*2.4, -13, -11)), 260000, [(.55, .8, 1.), (.35, .55, 1.)][i % 2], spot_size=math.radians(8), spot_blend=.4, shadow_soft_size=.08)
for i, (x, tx, c) in enumerate([(-14, -8.0, (.45, .65, 1.)), (-7.0, -9.5, (.80, .90, 1.)), (-9.5, -4.2, (.40, .55, 1.)), (6.5, 8.2, (.80, .90, 1.)), (12.5, 6.0, (.42, .60, 1.)), (16, 12.5, (.75, .88, 1.))]):      # beams from the rig over the far seats, reaching down to the floor
    lamp('SPOT', (x, 19, 23), (tx, 1.5, 0), 60000, c, fog=False, spot_size=math.radians(6.0), spot_blend=.35, shadow_soft_size=.12); lamp('SPOT', (x, 19, 23), (tx, 1.5, 0), 720000, c, only=True, spot_size=math.radians(3.8), spot_blend=.3, shadow_soft_size=.10)      # the second is seen by the haze alone: real haze is far thicker in the beam
def volume(name, lo, hi, build):
    lo, hi = Vector(lo), Vector(hi); bpy.ops.mesh.primitive_cube_add(size=1, location=(lo+hi)/2); o = bpy.context.object; o.name = name; o.scale = hi-lo; m = bpy.data.materials.new(name); t = m.node_tree; [t.nodes.remove(n) for n in list(t.nodes) if n.type != 'OUTPUT_MATERIAL']; build(t, next(n for n in t.nodes if n.type == 'OUTPUT_MATERIAL')); o.data.materials.append(m); return o
def haze(t, out): s = t.nodes.new('ShaderNodeVolumeScatter'); s.inputs['Density'].default_value = .013; s.inputs['Anisotropy'].default_value = .35; s.inputs['Color'].default_value = (.93, .96, 1, 1); t.links.new(s.outputs[0], out.inputs['Volume'])
volume('haze', (-34, -34, -.5), (34, 36, 26), haze)
tail = RM@Vector((-2.0, 0, .62))
def vapour(t, out):                                                       # CO2 leaving the tail: thick at the nozzles, torn apart behind
    N = t.nodes; L = t.links; g = N.new('ShaderNodeNewGeometry'); sx = N.new('ShaderNodeSeparateXYZ'); L.new(g.outputs['Position'], sx.inputs[0])
    def M(op, a, b=0., c=None):
        q = N.new('ShaderNodeMath'); q.operation = op
        for i, v in enumerate((a, b, c)):
            if v is None: continue
            L.new(v, q.inputs[i]) if hasattr(v, 'is_output') else setattr(q.inputs[i], 'default_value', v)
        return q.outputs[0]
    nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 1.5; nz.inputs['Detail'].default_value = 7; nz.inputs['Roughness'].default_value = .62; nz.inputs['Distortion'].default_value = .5; L.new(g.outputs['Position'], nz.inputs[0])
    d = M('SUBTRACT', tail.x, sx.outputs[0]); r = M('ADD', M('MULTIPLY', M('POWER', M('MAXIMUM', d, 0.), .75), .36), .07); y = M('SUBTRACT', sx.outputs[1], tail.y); z = M('SUBTRACT', M('SUBTRACT', sx.outputs[2], tail.z), M('MULTIPLY', M('POWER', M('MAXIMUM', d, 0.), 1.5), .05)); q = M('DIVIDE', M('SQRT', M('ADD', M('MULTIPLY', y, y), M('MULTIPLY', z, z))), r)
    body = M('SUBTRACT', M('ADD', M('SUBTRACT', 1., q), M('MULTIPLY', M('SUBTRACT', nz.outputs[0], .5), 2.6)), M('MULTIPLY', d, .13)); den = M('MULTIPLY', M('MINIMUM', M('MAXIMUM', body, 0.), 1.), M('MULTIPLY', M('GREATER_THAN', d, 0.), M('DIVIDE', 5.5, M('ADD', M('MULTIPLY', d, .9), .6))))
    s = N.new('ShaderNodeVolumeScatter'); s.inputs['Anisotropy'].default_value = .3; L.new(den, s.inputs['Density']); L.new(s.outputs[0], out.inputs['Volume'])
volume('vapour', (tail.x-5.2, tail.y-2, tail.z-1.8), (tail.x+.02, tail.y+2, tail.z+2.2), vapour)
w = bpy.data.worlds.new('w'); sc.world = w; w.node_tree.nodes['Background'].inputs[0].default_value = (.02, .03, .06, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .05
# ---------------------------------------------------------------- camera: a long lens from the opposite seats, wide open
cam = bpy.data.cameras.new('c'); co = link(bpy.data.objects.new('c', cam)); aim(co, CAM, LOOK); sc.camera = co; cam.sensor_width = 36; cam.lens = 36*(LOOK-CAM).length/FIELD; cam.dof.use_dof = True; cam.dof.focus_distance = (dog-CAM).length-.5; cam.dof.aperture_fstop = 3.0; cam.dof.aperture_blades = 9; print('lens', round(cam.lens))
co.rotation_euler.rotate_axis('Z', math.radians(1.3))                      # nobody holds a camera dead level
R = sc.render; R.engine = 'CYCLES'; cy_ = sc.cycles; cy_.device = 'CPU'; cy_.samples = SPP; cy_.use_adaptive_sampling = True; cy_.adaptive_threshold = .02; cy_.use_denoising = True; cy_.denoiser = 'OPENIMAGEDENOISE'; cy_.max_bounces = 6; cy_.diffuse_bounces = 3; cy_.glossy_bounces = 3; cy_.transmission_bounces = 4; cy_.volume_bounces = 1; cy_.transparent_max_bounces = 12; cy_.sample_clamp_indirect = 4; cy_.sample_clamp_direct = 0; cy_.caustics_reflective = cy_.caustics_refractive = False
R.use_simplify = True; cy_.texture_limit_render = '1024'; R.use_persistent_data = False; R.use_motion_blur = True; R.motion_blur_shutter = .32; sc.frame_set(1); R.resolution_x = PX; R.resolution_y = PX*9//16; R.image_settings.file_format = 'OPEN_EXR'; R.image_settings.color_depth = '16'; R.filepath = OUT
if len(sys.argv) > 5: q = [float(a) for a in sys.argv[5].split(',')]; R.use_border = True; R.use_crop_to_border = True; R.border_min_x, R.border_max_x, R.border_min_y, R.border_max_y = q
import os
for q in os.environ.get('DROP', '').split(','):                           # diagnosis: leave a part out
    for o in list(bpy.data.objects):
        if q and (o.name.startswith(q) or (q == 'hair' and o.type == 'CURVES')): o.hide_render = True
if 'blur' in os.environ.get('DROP', ''): R.use_motion_blur = False
bpy.ops.render.render(write_still=True); print('DONE')
