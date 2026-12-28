"""Builds the 2010 flying hot dog from reference frames (docs/REFERENCES.md).
+X = travel direction, Z up, metres. Usage: python hotdog.py OUT_DIR [draft|final]"""
import sys, os, math
import numpy as np, bpy
from skimage.measure import marching_cubes
OUT = sys.argv[1]; FINAL = len(sys.argv) > 2 and sys.argv[2] == 'final'
rng = np.random.default_rng(12)
BUN_L, FRANK_L = 3.95, 4.57          # frank 15 ft (Plain Dealer, 2000); bun from frame ratios
LOBE_Y, LOBE_RY, LOBE_RZ, LOBE_Z = .34, .335, .45, .45
FR, FZ = .215, .67

# ---------- helpers
_g = rng.random((32, 32, 32))
def noise(p, f):
    q = np.asarray(p) * f + 100; i = np.floor(q).astype(int); t = q - i; t = t*t*(3-2*t); r = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                w = (t[...,0] if a else 1-t[...,0])*(t[...,1] if b else 1-t[...,1])*(t[...,2] if c else 1-t[...,2])
                r = r + w*_g[(i[...,0]+a)%32, (i[...,1]+b)%32, (i[...,2]+c)%32]
    return r*2-1
def fbm(p, f, o=3): return sum(noise(p, f*2**k)/2**k for k in range(o))
def smin(a, b, k):
    h = np.clip(.5+.5*(b-a)/k, 0, 1); return b*(1-h)+a*h-k*h*(1-h)
def sstep(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def mix(a, b, t): return a*(1-t[...,None]) + np.asarray(b)*t[...,None]
def cap(p, a, b, r0, r1=None):
    a, b = np.array(a, float), np.array(b, float); r1 = r0 if r1 is None else r1
    d = b-a; h = np.clip(((p-a)@d)/(d@d), 0, 1); return np.linalg.norm(p-a-h[...,None]*d, axis=-1)-(r0+(r1-r0)*h)
def ell(p, c, r):
    q = (p-np.array(c))/np.array(r); k = np.linalg.norm(q, axis=-1); return (k-1)*min(r)
def lin(c): c = np.asarray(c, float); return np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4)
def mesh(name, v, f, col=None, rough=.7, smooth=True, coat=0, sss=0, metal=0, emit=None):
    me = bpy.data.meshes.new(name); me.from_pydata(np.asarray(v).tolist(), [], f.tolist() if isinstance(f, np.ndarray) else f); me.update()
    if smooth: me.polygons.foreach_set('use_smooth', np.ones(len(me.polygons), bool))
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Roughness'].default_value = rough; b.inputs['Coat Weight'].default_value = coat
    b.inputs['Metallic'].default_value = metal; b.inputs['Subsurface Weight'].default_value = sss
    if col is not None:
        col = np.asarray(col, float)
        if col.ndim == 1: b.inputs['Base Color'].default_value = (*lin(col), 1)
        else:
            a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
            a.data.foreach_set('color', np.c_[lin(np.clip(col, 0, 1)), np.ones(len(col))].astype(np.float32).ravel())
            n = m.node_tree.nodes.new('ShaderNodeVertexColor'); n.layer_name = 'Col'
            m.node_tree.links.new(n.outputs[0], b.inputs['Base Color'])
    if emit: b.inputs['Emission Color'].default_value = (*emit[0], 1); b.inputs['Emission Strength'].default_value = emit[1]
    me.materials.append(m); return ob
def solid(name, sdf, lo, hi, h, color, **k):
    ax = [np.arange(l, u+h, h) for l, u in zip(lo, hi)]
    P = np.stack(np.meshgrid(*ax, indexing='ij'), -1); d = sdf(P)
    v, f, *_ = marching_cubes(d.astype(np.float32), 0, spacing=(h,)*3); v = v+np.array(lo)
    f = f if np.einsum('ij,ij->i', v[f[:, 0]], np.cross(v[f[:, 1]], v[f[:, 2]])).sum() > 0 else f[:, ::-1]  # outward winding
    return mesh(name, v, f, color(v) if callable(color) else color, **k)
def tube(name, pts, r, col, n=10, **k):
    pts = np.asarray(pts, float); r = np.broadcast_to(r, len(pts)); t = np.gradient(pts, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]
    up = np.array([0, 0, 1.]) if abs(t[:, 2]).mean() < .8 else np.array([0, 1., 0])
    s = np.cross(t, up); s /= np.linalg.norm(s, axis=1)[:, None]; u = np.cross(s, t)
    a = np.arange(n)/n*2*np.pi
    v = (pts[:, None]+r[:, None, None]*(np.cos(a)[None, :, None]*s[:, None]+np.sin(a)[None, :, None]*u[:, None])).reshape(-1, 3)
    f = [(i*n+j, i*n+(j+1)%n, (i+1)*n+(j+1)%n, (i+1)*n+j) for i in range(len(pts)-1) for j in range(n)]
    f += [tuple(range(n))[::-1], tuple((len(pts)-1)*n+j for j in range(n))]
    return mesh(name, v, f, col, **k)

# ---------- bun: two lobes joined underneath, flat-ish belly, seam and hand-cut cracks
cracks = [(sd, x, rng.uniform(-.25, .25), rng.uniform(0, 9)) for sd in (-1, 1) for x in (-1.25, -.55, .1, .5, 1.15)]
def crack_d(p):
    d = np.full(p.shape[:-1], 9.)
    for sd, x, slant, ph in cracks:
        line = x + slant*(p[..., 2]-.45) + .05*np.sin(p[..., 2]*9+ph) + .03*np.sin(p[..., 2]*23+ph)
        d = np.where((p[..., 1]*sd > .12) & (p[..., 2] > .18), np.minimum(d, abs(p[..., 0]-line)), d)
    return d
def bun(p):
    ex = np.maximum(abs(p[..., 0])-(BUN_L/2-.33), 0)/.33
    def lobe(s):
        q = np.sqrt(((p[..., 1]-s*LOBE_Y)/LOBE_RY)**2+(abs(p[..., 2]-LOBE_Z)/LOBE_RZ)**2.3)
        return ((q**2.6+ex**2.6)**(1/2.6)-1)*.335
    d = smin(lobe(1), lobe(-1), .10)
    fill = np.sqrt((p[..., 1]/.40)**2+(abs(p[..., 2]-.27)/.20)**3)                # foam bridge: belly reads nearly flat from below
    d = smin(d, ((fill**2.6+(np.maximum(abs(p[..., 0])-(BUN_L/2-.62), 0)/.36)**2.6)**(1/2.6)-1)*.2, .05)
    d = np.maximum(d, -(np.hypot(p[..., 1], p[..., 2]-FZ)-FR-.015))
    d = d + .012*fbm(p, 3.1, 3) + .004*noise(p, 24)
    return d + .014*np.exp(-(crack_d(p)/.013)**2)
def bun_col(v):
    n, n2 = fbm(v, 2.3, 4), fbm(v+7, 9, 3)
    c = np.tile([.93, .85, .72], (len(v), 1))                                   # cream belly and ends
    top = sstep(.22, .62, v[:, 2]+.10*n)*(1-sstep(1.72, 1.97, abs(v[:, 0])+.08*n))
    c = mix(c, [.80, .50, .30], top*.92); c = mix(c, [.66, .36, .19], np.clip(top*sstep(.0, .9, n2+.35*n), 0, 1)*.55)
    inner = (abs(v[:, 1]) < .30) & (v[:, 2] > .55) & (np.hypot(v[:, 1], v[:, 2]-FZ) < FR+.10)
    c = mix(c, [.60, .37, .19], inner*(.8+.2*n2))                                # cut face, toasted brown
    c = mix(c, [.30, .16, .09], np.exp(-(crack_d(v)/.014)**2)*.85)
    return c*(1+.05*n2[:, None])
H = .013 if FINAL else .02
solid('Bun', bun, (-2.12, -.82, -.16), (2.12, .82, 1.06), H, bun_col, rough=.82)

# ---------- frank
def frank(p):
    x = p[..., 0]; r = FR*(1+.02*np.sin(x*5)); L = FRANK_L/2
    e = np.maximum(abs(x)-(L-.24), 0)/.24
    q = np.hypot(p[..., 1], p[..., 2]-FZ)/r
    d = ((q**2.3+e**2.3)**(1/2.3)-1)*r
    d = d+.004*fbm(p, 5, 2)
    pit = np.sqrt(((abs(x)-L)/.05)**2+(p[..., 1]/.045)**2+((p[..., 2]-FZ)/.045)**2)-1
    return np.maximum(d, -pit*.045)
def frank_col(v):
    c = np.tile([.80, .33, .26], (len(v), 1)); c = mix(c, [.66, .22, .17], sstep(-.1, .9, fbm(v, 4, 3)))
    pit = np.exp(-((abs(v[:, 0])-FRANK_L/2)**2+v[:, 1]**2+(v[:, 2]-FZ)**2)/.055**2)
    return mix(c, [.22, .05, .04], np.clip(pit*1.4, 0, 1))
solid('Frank', frank, (-2.36, -.27, .40), (2.36, .27, .94), .014, frank_col, rough=.62, coat=.06)

# ---------- mustard ribbon (museum frames: one lazy zig-zag, rough foam texture)
def mustard(name, path, r, seed):
    n = len(path); path = np.asarray(path)+rng.normal(0, .003, (n, 3))
    o = tube(name, path, r*(1+.28*noise(np.c_[path*9, ][:, :3]+seed, 2.2))*np.minimum(1, np.minimum(np.arange(n), n-1-np.arange(n))/3+.35), (.95, .74, .08), 12, rough=.45, coat=.3); return o
x = np.linspace(-2.08, 2.08, 420); a = .92*np.sin(x*2*np.pi/.62)
mustard('Mustard', np.c_[x, np.sin(a)*(FR+.012), FZ+np.cos(a)*(FR+.014)], .042, 1)

# ---------- lettuce: ruffled leaves stuffed in the seam and spilling over
def leaf(c, nrm, size, seed):
    n1, n2 = 9, 40; nrm = np.array(nrm, float); nrm /= np.linalg.norm(nrm)
    t = np.cross(nrm, [1, 0, .13]); t /= np.linalg.norm(t); b = np.cross(nrm, t); v = []; col = []
    for i in range(n1):
        r = i/(n1-1)
        for j in range(n2):
            th = j/n2*2*np.pi; ruf = r**2*(.30*math.sin(7*th+seed)+.20*math.sin(12*th+seed*2.1)+.1*math.sin(19*th+seed))
            R = size*r*(1+.16*math.sin(3*th+seed)); v.append(np.array(c)+R*(math.cos(th)*t+math.sin(th)*b)+nrm*size*(ruf+.25*r*r))
            k = .5+.5*math.sin(7*th+seed); col.append(np.array([.20, .42, .17])*(1-r)+np.array([.36+.22*k, .60+.12*k, .28+.1*k])*r)
    f = [(i*n2+j, i*n2+(j+1)%n2, (i+1)*n2+(j+1)%n2, (i+1)*n2+j) for i in range(n1-1) for j in range(n2)]
    return v, f, col
V, F, C = [], [], []
def add(c, nrm, s):
    v, f, col = leaf(c, nrm, s, rng.uniform(0, 9)); o = len(V); V.extend(v); C.extend(col); F.extend([tuple(i+o for i in q) for q in f])
for sx in (-1, 1):                                                              # end tufts either side of the frank
    for sy in (-1, 1):
        for k in range(9): add((sx*rng.uniform(1.70, 1.97), sy*rng.uniform(.20, .31), rng.uniform(.68, .92)), (sx*.7, sy*.5, rng.uniform(.3, 1)), rng.uniform(.07, .11))
for sy in (-1, 1):                                                              # tufts folded over the bun edge
    for cx in (-.95, .95):
        for k in range(12): u = rng.uniform(0, 1); add((cx+rng.uniform(-.20, .20)*(1-.5*u), sy*(.27+.27*u), .915-.13*u*u+.01), (rng.uniform(-.3, .3), sy*(.3+u), 1), rng.uniform(.06, .10))
mesh('Lettuce', V, F, np.array(C), rough=.6)

# ---------- end ports: lamps at the nose, CO2 nozzles at the tail
for sx in (-1, 1):
    for sy in (-1, 1):
        c = np.array([sx*1.865, sy*.40, .62])
        tube(f'Port{sx}{sy}', [c, c+[sx*.12, 0, 0]], .052, (.03, .03, .03), 20, rough=.5)
        if sx > 0:
            tube(f'Lamp{sy}', [c+[.121, 0, 0], c+[.126, 0, 0]], .044, (1, .9, .7), 20, emit=((1, .72, .36), 60))
# ---------- seats: bun-coloured backs with a mustard squiggle; riders face +X (order from two frames)
SEATS = {'Fishman': 1.22, 'Trey': .46, 'Mike': -.30, 'Page': -1.06}
def rot(p, c, a):
    q = p-np.array(c); return np.stack([q[..., 0]*np.cos(a)+q[..., 2]*np.sin(a), q[..., 1], -q[..., 0]*np.sin(a)+q[..., 2]*np.cos(a)], -1)
for nme, sx in SEATS.items():
    c = (sx-.27, 0, 1.0)
    def back(p, c=c):
        q = rot(p, c, -.14); d = np.stack([abs(q[..., 0])-.035, abs(q[..., 1])-.17, abs(q[..., 2])-.21], -1)
        return np.linalg.norm(np.maximum(d, 0), axis=-1)+np.minimum(d.max(-1), 0)-.055+.008*fbm(p, 6, 2)
    solid('Seat'+nme, back, (c[0]-.25, -.28, .68), (c[0]+.25, .28, 1.34), .016, lambda v: mix(np.tile([.72, .40, .24], (len(v), 1)), [.52, .25, .13], sstep(-.2, .8, fbm(v, 6, 3))), rough=.75)
    s = np.linspace(-1, 1, 60); mustard('SeatMustard'+nme, np.c_[c[0]-.095+.03*s, .11*np.sin(s*8), 1.0+.2*s], .02, sx)

# ---------- riders: sculpted stand-ins for scale/costume only, NOT likenesses
def rider(nme, sx, shirt, hair, sleeve, arm):
    skin = np.array([.86, .64, .52]); z0 = .86; hd = np.array([sx+.02, 0, z0+.70])
    Ls, Rs = np.array([sx, .19, z0+.46]), np.array([sx, -.19, z0+.46])
    (e1, h1), (e2, h2) = arm; o = np.array([sx, 0, z0])
    e1, h1, e2, h2 = (np.array(k)+o for k in (e1, h1, e2, h2))
    def arms(p): return np.minimum(np.minimum(cap(p, Ls, e1, .056, .045), cap(p, e1, h1, .043, .031)), np.minimum(cap(p, Rs, e2, .056, .045), cap(p, e2, h2, .043, .031)))
    def hands(p): return np.minimum(ell(p, h1, (.05, .035, .05)), ell(p, h2, (.05, .035, .05)))
    def torso(p):
        d = smin(ell(p, (sx-.01, 0, z0+.30), (.135, .205, .27)), cap(p, (sx, -.13, z0+.45), (sx, .13, z0+.45), .075), .07)
        d = smin(d, ell(p, (sx, 0, z0+.02), (.16, .20, .17)), .08); return d+.010*fbm(p, 9, 2)
    def head(p):
        d = smin(ell(p, hd+[0, 0, .02], (.098, .078, .112)), ell(p, hd+[.03, 0, -.06], (.066, .056, .066)), .04)
        d = smin(d, ell(p, hd+[.105, 0, -.012], (.022, .014, .026)), .016); d = smin(d, cap(p, (sx, 0, z0+.48), hd-[0, 0, .05], .054), .03)
        d = smin(d, np.minimum(ell(p, hd+[0, .082, -.01], (.02, .012, .03)), ell(p, hd+[0, -.082, -.01], (.02, .012, .03))), .008)
        return d + .012*np.exp(-(((p[..., 0]-hd[0]-.092)/.02)**2+((abs(p[..., 1])-.032)/.016)**2+((p[..., 2]-hd[2]-.018)/.012)**2))
    legs = lambda p: np.minimum(*[smin(cap(p, (sx, s*.09, z0-.02), (sx+.36, s*.13, z0-.05), .078, .06), cap(p, (sx+.36, s*.13, z0-.05), (sx+.38, s*.15, z0-.42), .058, .045), .03) for s in (-1, 1)])
    body = lambda p: smin(smin(torso(p), arms(p), .03), head(p), .02)
    def col(v):
        c = np.tile(shirt, (len(v), 1)).astype(float)
        if nme == 'Fishman':                                                    # grey-blue dress, red rings
            ang = np.arctan2(v[:, 1], v[:, 0]-sx)*.17; u, w = (ang/.15) % 1-.5, ((v[:, 2])/.15) % 1-.5; r = np.hypot(u, w)
            c = mix(c, [.78, .16, .14], (abs(r-.27) < .12).astype(float))
        if nme == 'Mike': c = mix(c, [.42, .36, .30], sstep(.1, .5, fbm(v, 26, 2)))
        c = c*(1+.10*fbm(v, 14, 2)[:, None])
        td, ad, hh = torso(v), arms(v), head(v); a = (ad < td-.006)
        reach = np.minimum(np.linalg.norm(v-Ls, axis=1), np.linalg.norm(v-Rs, axis=1)); c[a & (reach > sleeve)] = skin
        c[(hh < np.minimum(td, ad)) & (v[:, 2] > z0+.49)] = skin
        q = v-hd; face = (q[:, 0] > .06) & (abs(q[:, 1]) < .06)
        c[face & (((q[:, 2]-.018)/.010)**2+((abs(q[:, 1])-.032)/.014)**2 < 1)] = [.10, .07, .06]
        c[face & (((q[:, 2]-.045)/.007)**2+((abs(q[:, 1])-.032)/.022)**2 < 1)] = np.array(hair)*.7
        c[face & (((q[:, 2]+.062)/.008)**2+(q[:, 1]/.03)**2 < 1)] = [.62, .30, .27]
        return c
    h = .009 if FINAL else .013; lo, hi = (sx-.45, -.58, .62), (sx+.62, .58, 1.98)
    solid('Rider'+nme, body, lo, hi, h, col, rough=.8); solid('Hands'+nme, hands, lo, hi, .011, skin, rough=.6)
    solid('Legs'+nme, legs, (sx-.15, -.3, .3), (sx+.5, .3, 1.0), .018, (.12, .15, .22), rough=.85)
    style = {'Fishman': (.02, .3, .03), 'Trey': (.032, .75, .10), 'Mike': (.045, .9, .06), 'Page': (.004, .1, .0)}[nme]
    def hairf(p):
        q = p-hd; d = ell(p, hd+[-.012, 0, .028], (.104+style[0]*.6, .084+style[0]*.7, .114+style[0]))
        curl = .020*noise(p, 38 if nme == 'Mike' else 22)+.010*noise(p*[1, 1, .3], 60)
        front = q[..., 0]-np.where(q[..., 2] > .03, .055, .030+.5*(q[..., 2]-.03)); low = -(q[..., 2]+.07+style[2]*.5)
        d = np.maximum(np.maximum(d+curl, np.minimum(front, -(q[..., 2]-.082))), low)
        if nme == 'Page': d = np.maximum(d, q[..., 2]-.055+.25*np.maximum(q[..., 0], 0))                       # bald crown
        if nme == 'Fishman': d = np.maximum(d, q[..., 0]+q[..., 2]*.55-.055)      # receding
        return d
    solid('Hair'+nme, hairf, tuple(hd-.2), tuple(hd+.2), .007, lambda v: np.tile(hair, (len(v), 1))*(1+.25*noise(v, 50)[:, None]), rough=.7)
    return h1, h2
R = {}
R['Fishman'] = rider('Fishman', 1.22, [.50, .54, .62], [.22, .15, .11], .07, (((.10, .30, .28), (.32, .36, .24)), ((.14, -.28, .26), (.34, -.20, .20))))
R['Trey'] = rider('Trey', .46, [.13, .15, .22], [.62, .33, .17], 9, (((.10, .27, .22), (.30, .10, .24)), ((.10, -.30, .30), (.26, -.42, .50))))
R['Mike'] = rider('Mike', -.30, [.20, .17, .16], [.66, .65, .64], 9, (((.12, .26, .20), (.30, .08, .30)), ((.12, -.26, .20), (.30, -.07, .30))))
R['Page'] = rider('Page', -1.06, [.13, .20, .36], [.24, .17, .13], .22, (((.05, .31, .22), (.26, .22, .12)), ((.06, -.34, .24), (.28, -.46, .16))))
def mini(name, c, a):                                                            # souvenir foam hot dog
    d = np.array([math.cos(a), math.sin(a), .15]); s = np.array([-d[1], d[0], 0]); c = np.array(c)
    for k in (-1, 1): tube(f'{name}bun{k}', [c-d*.10+s*k*.02, c-d*.08+s*k*.022, c+d*.08+s*k*.022, c+d*.10+s*k*.02], [.008, .022, .022, .008], (.86, .62, .34), 12)
    tube(name+'dog', [c-d*.115+[0, 0, .012], c-d*.10+[0, 0, .012], c+d*.10+[0, 0, .012], c+d*.115+[0, 0, .012]], [.005, .016, .016, .005], (.72, .22, .14), 12)
mini('MiniA', R['Trey'][1]+[0, 0, .03], .4); mini('MiniB', R['Page'][0]+[.02, 0, .03], 1.2)
# mesh sack on Fishman's lap
solid('Sack', lambda p: ell(p, (1.62, .10, 1.02), (.20, .19, .20))+.03*fbm(p, 7, 3), (1.3, -.2, .7), (1.95, .4, 1.36), .016, (.62, .80, .80), rough=.9)

# ---------- flying rig: two bridles, each to one pick point, then a pair of lifting lines
steel = dict(rough=.35, metal=.9)
for sx in (-1.62, 1.62):
    top = np.array([sx, 0, 2.55])
    for sy in (-1, 1):
        for dx in (-.07, .07): tube(f'Bridle{sx}{sy}{dx}', [(sx+dx, sy*.50, .82), top], .008, (.55, .56, .58), 8, **steel)
        tube(f'Shackle{sx}{sy}', [(sx-.1, sy*.50, .85), (sx+.1, sy*.50, .85)], .02, (.3, .3, .32), 10, **steel)
    tube(f'Sling{sx}', [top-[0, 0, .10], top+[0, 0, .16]], .035, (.08, .22, .62), 12, rough=.8)
    for dy in (-.035, .035): tube(f'Lift{sx}{dy}', [top+[0, dy, .1], top+[0, dy, 9]], .009, (.45, .46, .48), 8, **steel)

os.makedirs(OUT, exist_ok=True)
bpy.data.objects.remove(bpy.data.objects.get('Cube')) if bpy.data.objects.get('Cube') else None
for n in ('Light', 'Camera'):
    if bpy.data.objects.get(n): bpy.data.objects.remove(bpy.data.objects[n])
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'hotdog.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'hotdog.glb'))
print('TRIS', sum(len(p.vertices)-2 for o in bpy.data.objects if o.type == 'MESH' for p in o.data.polygons))
import bmesh
for n in ('Bun', 'Frank'):
    bm = bmesh.new(); bm.from_mesh(bpy.data.objects[n].data); print(n, 'open edges', sum(e.is_boundary for e in bm.edges), 'z', min(v.co.z for v in bm.verts)); bm.free()
