"""Lookdev stills of the prop alone. python render_check.py BLEND OUT_DIR SAMPLES VIEW..."""
import bpy, sys, math
from mathutils import Vector
bpy.ops.wm.open_mainfile(filepath=sys.argv[1]); sc = bpy.context.scene
def light(kind, loc, tgt, e, col, size=.5, ang=40):
    l = bpy.data.lights.new('L', kind); l.energy = e; l.color = col
    if kind == 'SPOT': l.spot_size = math.radians(ang); l.spot_blend = .4; l.shadow_soft_size = size
    else: l.size = size
    o = bpy.data.objects.new('L', l); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler = (Vector(tgt)-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
V = {'side': ((1.6, -9.5, 1.5), (0, 0, 1.0), 58), 'nose': ((8.0, -3.0, .0), (.6, 0, .95), 62), 'under': ((3.6, -1.3, -4.6), (.1, 0, .5), 29), 'top': ((-4.2, -5.6, 4.6), (0, 0, .8), 46)}
light('SPOT', (7, -9, 5), (0, 0, .8), 2600, (1, .95, .88)); light('SPOT', (-9, 6, 7), (0, 0, .9), 3000, (.55, .75, 1)); light('SPOT', (-6, -8, 1), (0, 0, .6), 900, (1, .85, .75))
light('AREA', (0, 0, -7), (0, 0, 0), 120, (.75, .6, .75), 5)
w = sc.world or bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.010, .014, .022, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 1
sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = int(sys.argv[3]); sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = 1280, 720; sc.view_settings.view_transform = 'AgX'; sc.view_settings.exposure = .3
cam = bpy.data.objects.new('C', bpy.data.cameras.new('C')); sc.collection.objects.link(cam); sc.camera = cam
for v in sys.argv[4:]:
    loc, tgt, lens = V[v]; cam.location = loc; cam.data.lens = lens; cam.rotation_euler = (Vector(tgt)-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = f'{sys.argv[2]}/{v}.png'; bpy.ops.render.render(write_still=True)
