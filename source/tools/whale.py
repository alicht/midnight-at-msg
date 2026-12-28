"""April 2022 whale and dolphin, modelled from preview stills (docs/GAGS.md #14).  python whale.py MODELS_DIR
Nose at +Y, Z up, metres. COLOR = (flipper, fluke or fin, outline 0 edge..1 middle). UV = (flap weight signed by side, 0)."""
import sys, numpy as np, bpy
from skimage.measure import marching_cubes
OUT = sys.argv[1]
def smin(a, b, k): h = np.clip(.5+.5*(b-a)/k, 0, 1); return b*(1-h)+a*h-k*h*(1-h)
def curve(x, P):                                                      # smooth interpolation through profile points
    X, Y = np.array(P, float).T; m = np.gradient(Y, X); i = np.clip(np.searchsorted(X, x)-1, 0, len(X)-2); h = X[i+1]-X[i]; t = np.clip((x-X[i])/h, 0, 1)
    return (2*t**3-3*t**2+1)*Y[i]+(t**3-2*t**2+t)*h*m[i]+(-2*t**3+3*t**2)*Y[i+1]+(t**3-t**2)*h*m[i+1]
def tube(p, L, W, T, B, flat=2.0):
    s = np.clip(.5-p[..., 1]/L, 0, 1); w = np.maximum(curve(s, W), .01); t, b = curve(s, T), curve(s, B); c, h = (t+b)/2, np.maximum((t-b)/2, .01)
    r = (np.abs(p[..., 0]/w)**flat+np.abs((p[..., 2]-c)/h)**flat)**(1/flat); d = (r-1)*np.minimum(w, h); over = np.maximum(np.abs(p[..., 1])-L/2, 0); return np.where(over > 0, np.hypot(np.maximum(d, 0), over), d)
def plate(p, o, u, v, ln, lead, trail, th):                           # tapered blade: u along, v across the chord; returns distance and outline distance
    u = np.array(u, float); u /= np.linalg.norm(u); v = np.array(v, float); v -= u*(u@v); v /= np.linalg.norm(v); n = np.cross(u, v); q = p-np.array(o); a, b, c = q@u, q@v, q@n; s = np.clip(a/ln, 0, 1)
    le, tr = lead(s), trail(s); e = np.minimum(np.minimum(le-b, b-tr), np.minimum(ln-a, a+.25*ln)); k = th*(1-.55*s)*np.sqrt(np.clip(e/(.55*np.maximum(le-tr, .02)), .02, 1)); return np.maximum(np.abs(c)-k, -e)*.8, np.clip(e, 0, None), a/ln
def build(name, body, blades, lo, hi, h, tris, span):
    ax = [np.arange(a, b, h) for a, b in zip(lo, hi)]; G = np.stack(np.meshgrid(*ax, indexing='ij'), -1); d = body(G); side = np.stack([np.abs(G[..., 0]), G[..., 1], G[..., 2]], -1)
    for f, k, mir in blades: d = smin(d, f(side if mir else G)[0], k)
    v, fc, *_ = marching_cubes(d.astype(np.float32), 0, spacing=(h,)*3); v = v+np.array(lo); vol = np.einsum('ij,ij->i', v[fc[:, 0]], np.cross(v[fc[:, 1]], v[fc[:, 2]])).sum(); fc = fc if vol > 0 else fc[:, ::-1]
    me = bpy.data.meshes.new(name); me.from_pydata(v.tolist(), [], fc.tolist()); ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = min(1, tris/len(fc))
    me2 = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); ob.modifiers.clear(); ob.data = me2; v = np.array([q.co for q in me2.vertices]); db = body(v); vs = np.c_[np.abs(v[:, 0]), v[:, 1:]]; C = np.ones((len(v), 4)); C[:, :2] = 0; uv = np.zeros((len(v), 2))
    for i, (f, k, mir) in enumerate(blades):
        dd, e, s = f(vs if mir else v); on = (db > .012) & (dd < k*.8); C[on, :2] = 0; C[on, 0 if i == 0 else 1] = 1; C[on, 2] = np.clip(e[on]/span[i], 0, 1)
        if i == 0: uv[on, 0] = np.clip(s[on], 0, 1)*np.sign(v[on, 0])
    me2.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT').data.foreach_set('color', C.astype(np.float32).ravel()); idx = np.zeros(len(me2.loops), int); me2.loops.foreach_get('vertex_index', idx); uv[:, 1] = 1
    me2.uv_layers.new(name='UV').data.foreach_set('uv', uv[idx].astype(np.float32).ravel()); me2.polygons.foreach_set('use_smooth', np.ones(len(me2.polygons), bool)); print(name, len(me2.polygons), v.min(0).round(2), v.max(0).round(2))
bpy.ops.wm.read_factory_settings(use_empty=True)
L = 10.0; rng = np.random.default_rng(422)
W = [(0, .05), (.03, .36), (.08, .58), (.15, .78), (.25, .98), (.36, 1.08), (.48, 1.0), (.60, .76), (.72, .47), (.84, .23), (.93, .13), (1, .07)]
T = [(0, -.06), (.03, .08), (.08, .18), (.15, .30), (.22, .46), (.34, .72), (.46, .78), (.58, .68), (.70, .48), (.82, .29), (.93, .15), (1, .07)]
B = [(0, -.16), (.03, -.40), (.08, -.60), (.15, -.82), (.25, -1.02), (.36, -1.06), (.48, -.92), (.60, -.66), (.72, -.40), (.84, -.20), (.93, -.11), (1, -.06)]
bumps = [(x, L/2-y, None) for y in (.35, .62, .92, 1.25, 1.6) for x in (0, .16+.05*y, -.16-.05*y)]+[(sx*(.20+.17*y), L/2-y, 'low') for y in (.3, .5, .75, 1.05, 1.4) for sx in (1, -1)]
def wbody(p):
    d = tube(p, L, W, T, B, 2.15); s = .5-p[..., 1]/L
    d = smin(d, plate(p, (0, -1.35, .62), (0, -.75, 1), (0, 1, .3), .62, lambda s: .52*(1-s)**.8, lambda s: -.20*(1-s), .11)[0], .16)    # small dorsal fin on its hump
    for x, y, low in bumps:
        i = .5-y/L; z = curve(np.array(i), B if low else T); z = z*.55 if low else z; d = smin(d, np.linalg.norm(p-np.array([x, y, z-(.015 if not low else 0)]), axis=-1)-.055, .04)
    m = np.abs(p[..., 2]-(-.17-1.3*np.clip(s-.03, 0, .3)**1.35)); on = (s < .215) & (s > .004); return d+np.where(on, .035*np.exp(-(m/.035)**2), 0)                          # mouth line
scal = lambda s: .30*(1-s**2.6)+.045*np.abs(np.sin(s*24))*(1-s*.5)+.02
flip = lambda p: plate(p, (.80, 2.15, -.62), (1, -.62, -.42), (.62, 1, 0), 3.15, scal, lambda s: -.36*(1-s**3)**.6+.02*np.sin(s*17), .10)
fluke = lambda p: plate(p, (.0, -4.55, 0), (1, -.42, 0), (.42, 1, 0), 1.95, lambda s: .34*(1-s**1.7)+.01, lambda s: -.62*(1-s)**.75*(1-.55*np.exp(-(s/.09)**2))-.02+.02*np.sin(s*30), .085)
build('whale', wbody, [(flip, .12, 1), (fluke, .12, 1)], (-3.6, -5.7, -2.3), (3.6, 5.2, 1.6), .036, 30000, (.13, .16))
L2 = 2.4; W2 = [(0, .015), (.05, .035), (.11, .045), (.15, .11), (.22, .165), (.34, .205), (.46, .20), (.60, .15), (.74, .085), (.88, .035), (1, .02)]
T2 = [(0, -.035), (.05, -.015), (.11, -.005), (.145, .085), (.20, .14), (.32, .19), (.46, .195), (.60, .15), (.74, .09), (.88, .045), (1, .02)]; B2 = [(0, -.065), (.05, -.085), (.11, -.10), (.16, -.145), (.24, -.19), (.36, -.225), (.48, -.205), (.60, -.15), (.74, -.08), (.88, -.038), (1, -.02)]
def dbody(p):
    s = .5-p[..., 1]/L2; d = tube(p, L2, W2, T2, B2); m = np.abs(p[..., 2]+.05+.05*s); return d+np.where((s < .17), .008*np.exp(-(m/.008)**2), 0)
dflip = lambda p: plate(p, (.15, .45, -.13), (1, -.85, -.55), (.6, 1, 0), .40, lambda s: .085*(1-s)**.7, lambda s: -.075*(1-s**2)**.7, .020)
dfl = lambda p: plate(p, (0, -1.10, 0), (1, -.5, 0), (.4, 1, 0), .34, lambda s: .09*(1-s**1.6), lambda s: -.14*(1-s)**.75*(1-.6*np.exp(-(s/.1)**2)), .020)
dors = lambda p: plate(p, (0, .02, .15), (0, -.72, 1), (0, 1, .4), .34, lambda s: .15*(1-s)**.9, lambda s: -.12*(1-s)**1.6+.03*s*(1-s), .022)
build('dolphin', dbody, [(dflip, .03, 1), (dfl, .03, 1), (dors, .03, 0)], (-.6, -1.55, -.5), (.6, 1.3, .62), .0125, 5200, (.02, .02, .02))
bpy.ops.export_scene.gltf(filepath=OUT+'/whale.glb', export_materials='NONE', export_vertex_color='ACTIVE')
