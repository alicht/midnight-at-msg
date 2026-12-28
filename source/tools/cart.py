"""2012 golf cart, modelled from stills (docs/GAGS.md #7).  python cart.py MODELS_DIR
Nose at +Y, Z up, metres. COLOR = paint; UV.x = 1 front wheel, 2 rear wheel, 3 painted body, 4 hood, 5 roof, 6 lamp."""
import sys, numpy as np, bpy
from skimage.measure import marching_cubes
OUT = sys.argv[1]; V, F, C, U = [], [], [], []
def smin(a, b, k): h = np.clip(.5+.5*(b-a)/k, 0, 1); return b*(1-h)+a*h-k*h*(1-h)
def smax(a, b, k): return -smin(-a, -b, k)
def rb(p, c, h, r): q = np.abs(p-np.array(c))-np.array(h)+r; return np.linalg.norm(np.maximum(q, 0), axis=-1)+np.minimum(q.max(-1), 0)-r
def cap(p, a, b, r): a, b = np.array(a, float), np.array(b, float); d = b-a; t = np.clip(((p-a)@d)/(d@d), 0, 1); return np.linalg.norm(p-a-t[..., None]*d, axis=-1)-r
def cx(p, y, z, r, x0, x1): return np.maximum(np.hypot(p[..., 1]-y, p[..., 2]-z)-r, np.maximum(x0-np.abs(p[..., 0]), np.abs(p[..., 0])-x1))
def piece(f, lo, hi, h, tris, col, tag):
    G = np.stack(np.meshgrid(*[np.arange(a, b, h) for a, b in zip(lo, hi)], indexing='ij'), -1); v, fc, *_ = marching_cubes(f(G).astype(np.float32), 0, spacing=(h,)*3); v = v+np.array(lo)
    vol = np.einsum('ij,ij->i', v[fc[:, 0]], np.cross(v[fc[:, 1]], v[fc[:, 2]])).sum(); fc = fc if vol > 0 else fc[:, ::-1]
    me = bpy.data.meshes.new('t'); me.from_pydata(v.tolist(), [], fc.tolist()); ob = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(ob); m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = min(1, tris/len(fc))
    e = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); n = sum(len(q) for q in V); q = np.array([w.co for w in e.vertices]); e.calc_loop_triangles(); V.append(q); F.append(np.array([t.vertices for t in e.loop_triangles])+n); C.append(np.tile(col, (len(q), 1))); U.append(np.full(len(q), float(tag))); bpy.data.objects.remove(ob)
bpy.ops.wm.read_factory_settings(use_empty=True)
G, K, S, W, R = (.010, .175, .095), (.040, .044, .048), (.40, .365, .29), (.62, .605, .54), .235; FY, RY = .80, -.80
arch = lambda p: np.minimum(cx(p, FY, .24, .315, .33, 9), cx(p, RY, .24, .315, .33, 9))
def nose(p):
    d = smax(rb(p, (0, .79, .52), (.53, .36, .25), .17), (p[..., 2]-.80+.42*np.maximum(p[..., 1]-.50, 0)+.10*p[..., 0]**2)*.9, .06); return smax(d, -arch(p), .02)
hood = lambda p: np.maximum(nose(p)-.004, np.maximum(np.abs(p[..., 0])-.40, np.maximum(.53-p[..., 1], .56-p[..., 2]+.10*(p[..., 1]-.6))))
def tail(p): return smax(smax(rb(p, (0, -.66, .52), (.57, .50, .20), .12), (p[..., 2]-.71+.16*np.maximum(-.75-p[..., 1], 0))*.95, .05), -arch(p), .02)
piece(nose, (-.6, .36, .2), (.6, 1.22, .86), .014, 2600, G, 3); piece(hood, (-.45, .5, .5), (.45, 1.22, .86), .014, 1100, G, 4); piece(tail, (-.64, -1.22, .26), (.64, -.1, .78), .014, 2400, G, 3)
def trim(p):
    f = lambda y: np.maximum(np.maximum(np.hypot(p[..., 1]-y, p[..., 2]-.24)-.355, .310-np.hypot(p[..., 1]-y, p[..., 2]-.24)), np.maximum(np.abs(np.abs(p[..., 0])-.49)-.115, .24-p[..., 2]))
    d = np.minimum(smin(f(FY), rb(p, (0, 1.12, .40), (.50, .075, .075), .06), .05), smin(f(RY), rb(p, (0, -1.13, .40), (.50, .06, .06), .05), .05)); d = np.minimum(d, rb(p, (0, .18, .285), (.55, .56, .035), .02)); d = np.minimum(d, rb(p, (0, .47, .80), (.49, .06, .05), .04))
    return np.minimum(d, rb(p, (0, -.98, .73), (.42, .16, .03), .02))
piece(trim, (-.64, -1.24, .2), (.64, 1.24, .9), .015, 3400, K, 0)
def seat(p):
    q = p.copy(); q[..., 1] += .28*(q[..., 2]-1.0); g = .006*np.exp(-(np.sin(p[..., 0]*20)/.12)**2); return np.minimum(rb(p, (0, -.34, .765), (.52, .25, .065), .055), rb(q, (0, -.62, 1.05), (.52, .055, .19), .05))+g
piece(seat, (-.6, -.95, .66), (.6, 0, 1.3), .014, 2000, S, 0)
def roof(p):
    z = p[..., 2]+.055*(p[..., 0]/.6)**2+.05*((p[..., 1]+.12)/.85)**2; q = np.stack([p[..., 0], p[..., 1], z], -1); return np.minimum(rb(q, (0, -.12, 1.85), (.61, .86, .036), .034), np.maximum(rb(q, (0, -.12, 1.80), (.61, .86, .05), .03), -rb(q, (0, -.12, 1.76), (.575, .825, .08), .03)))
piece(roof, (-.66, -1.06, 1.64), (.66, .82, 1.92), .015, 2200, W, 5)
bars = lambda p: np.minimum.reduce([cap(p, (s*.52, .50, .80), (s*.52, .34, 1.79), .017) for s in (-1, 1)]+[cap(p, (s*.52, -.72, .66), (s*.52, -.80, 1.79), .017) for s in (-1, 1)]+[cap(p, (-.27, .47, .80), (-.27, .22, .99), .018), cap(p, (-.44, -1.10, .74), (-.44, -1.10, 1.10), .014), cap(p, (.44, -1.10, .74), (.44, -1.10, 1.10), .014), cap(p, (-.44, -1.10, 1.10), (.44, -1.10, 1.10), .014)])
piece(bars, (-.58, -1.16, .62), (.58, .56, 1.82), .0095, 2200, K, 0)
a = np.array([0, -.62, .78]); a /= np.linalg.norm(a)
def wheel(p): q = p-np.array([-.27, .215, 1.0]); n = q@a; rr = np.linalg.norm(q-n[..., None]*a, axis=-1); return np.minimum(np.hypot(rr-.165, n)-.015, np.maximum(np.minimum(np.abs(q[..., 0]), np.abs(q[..., 0]))-.018, np.maximum(rr-.165, np.abs(n)-.010)))
piece(wheel, (-.47, .03, .84), (-.07, .40, 1.16), .0085, 700, K, 0)
roll = lambda p: np.minimum.reduce([cap(p, (s*.53, -.96, 1.77), (s*.52, -1.10, 1.44), .038) for s in (-1, 1)]+[cap(p, (-.53, -.96, 1.76), (.53, -.96, 1.76), .036)]); piece(roll, (-.6, -1.18, 1.38), (.6, -.88, 1.84), .013, 700, W, 0)
for y, t in ((FY, 1), (RY, 2)):
    tire = lambda p: smax(np.hypot(p[..., 1]-y, p[..., 2]-R)-R, np.abs(np.abs(p[..., 0])-.49)-.085, .03)+.004*(np.sin(np.arctan2(p[..., 2]-R, p[..., 1]-y)*30) > .4)
    def hub(p): r = np.hypot(p[..., 1]-y, p[..., 2]-R); th = np.arctan2(p[..., 2]-R, p[..., 1]-y); return np.maximum(r-.145, np.abs(np.abs(p[..., 0])-.555)-.026+.018*np.exp(-((r-.095)/.026)**2)*(np.cos(th*7) > -.1))
    piece(tire, (-.62, y-.27, -.02), (.62, y+.27, .5), .0125, 1500, (.018, .018, .019), t); piece(hub, (-.62, y-.17, .06), (.62, y+.17, .41), .009, 1300, (.62, .63, .62), t)
lamp = lambda p: np.linalg.norm((np.stack([np.abs(p[..., 0])-.36, p[..., 1]-1.105, p[..., 2]-.565], -1))/np.array([.085, .05, .045]), axis=-1)*.045-.045; piece(lamp, (-.5, 1.0, .5), (.5, 1.2, .64), .011, 260, (.9, .9, .82), 6)
v, f, c, u = np.vstack(V), np.vstack(F), np.vstack(C), np.concatenate(U); me = bpy.data.meshes.new('cart'); me.from_pydata(v.tolist(), [], f.tolist()); me.polygons.foreach_set('use_smooth', np.ones(len(f), bool)); me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT').data.foreach_set('color', np.c_[c, np.ones(len(c))].astype(np.float32).ravel())
i = f.ravel(); me.uv_layers.new(name='UV').data.foreach_set('uv', np.c_[u[i], np.zeros(len(i))].astype(np.float32).ravel()); me.set_sharp_from_angle(angle=.7); ob = bpy.data.objects.new('cart', me); bpy.context.scene.collection.objects.link(ob); print('cart', len(f), v.min(0).round(2), v.max(0).round(2))
bpy.ops.export_scene.gltf(filepath=OUT+'/cart.glb', export_materials='NONE', export_vertex_color='ACTIVE')
