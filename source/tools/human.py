"""Sculpted human parts for every figure.   python human.py MPFB_DATA_DIR CACHE_DIR FACES_DIR
Source: the MakeHuman base mesh, targets and rig from makehumancommunity/mpfb2 (bundled assets are CC0). No add-on code is used.
Writes parts.npz (distance fields for heads, torso, legs, arms and hands, read by people.py) and two face atlases drawn from the full-detail heads."""
import sys, os, json, gzip, math, bpy, numpy as np
from multiprocessing import Pool
from scipy import ndimage as ndi
D, OUT, FACES = sys.argv[1:4]; os.makedirs(OUT, exist_ok=True)
VG = json.load(open(D+'/mesh_metadata/basemesh_vertex_groups.json')); V0, UV, FC = [], [], {}; g = ''
for l in open(D+'/3dobjs/base.obj'):
    w = l.split()
    if not w: continue
    if w[0] == 'v': V0.append([float(q) for q in w[1:4]])
    elif w[0] == 'vt': UV.append([float(q) for q in w[1:3]])
    elif w[0] == 'g': g = w[1]
    elif w[0] == 'f': a = [q.split('/') for q in w[1:]]; [FC.setdefault(g, []).append(([int(a[i][0])-1 for i in t], [int(a[i][1])-1 for i in t])) for t in ((0, 1, 2), (0, 2, 3))[:len(a)-2]]
V0 = np.array(V0); UV = np.array(UV)
def target(n):
    d = np.zeros_like(V0)
    for l in gzip.open(f'{D}/targets/{n}.target.gz', 'rt'):
        w = l.split()
        if len(w) == 4 and w[0] != '#': d[int(w[0])] = [float(q) for q in w[1:]]
    return d
def body(sex, race, muscle='averagemuscle', weight='averageweight', extra=()):
    v = V0+target(f'macrodetails/universal-{sex}-young-{muscle}-{weight}')
    for r, k in race.items(): v = v+k*target(f'macrodetails/{r}-{sex}-young')
    for n, k in extra: v = v+k*target(n)
    return v[:, [0, 2, 1]]*[-.1, .1, .1]                                    # to metres, Z up, facing +Y (a rotation, so winding is kept)
RIG = json.load(open(D+'/rigs/standard/rig.default.json')); RIG = RIG.get('bones', RIG); WT = json.load(open(D+'/rigs/standard/weights.default.json'))['weights']
grp = lambda n: np.concatenate([np.arange(a, b+1) for a, b in VG[n]])
def place(v, h): return v[grp(h['cube_name'])].mean(0) if h['strategy'] == 'CUBE' else v[h['vertex_indices']].mean(0) if 'vertex_indices' in h else v[h['vertex_index']]
def align(a, b):
    a, b = np.array(a)/np.linalg.norm(a), np.array(b)/np.linalg.norm(b); c = a@b; x = np.cross(a, b); K = np.array([[0, -x[2], x[1]], [x[2], 0, -x[0]], [-x[1], x[0], 0]]); return np.eye(3)+K+K@K/(1+c)
def rot(ax, a): ax = np.array(ax)/np.linalg.norm(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3)+math.sin(a)*K+(1-math.cos(a))*K@K
def tpose(v, curl=None):
    head = {b: place(v, RIG[b]['head']) for b in RIG}; G = {}; P = {}; info = {}
    for sd in 'LR':
        s = np.sign(head['upperarm01.'+sd][0]); X = np.array([s, 0, 0]); sh, el, wr = head['upperarm01.'+sd], head['lowerarm01.'+sd], head['wrist.'+sd]; mid = head['finger3-1.'+sd]; ix, pk = head['finger2-1.'+sd], head['finger5-1.'+sd]
        d = mid-wr; d /= np.linalg.norm(d); th = ix-pk; th -= d*(th@d); th /= np.linalg.norm(th); Y = np.array([0, 1., 0]); info[sd] = s
        hand = np.stack([X, Y, np.cross(X, Y)], 1)@np.stack([d, th, np.cross(d, th)], 1).T; fore = align(el*0+wr-el, X); G['upperarm01.'+sd] = align(el-sh, X); G['lowerarm01.'+sd] = fore; G['lowerarm02.'+sd] = None; G['wrist.'+sd] = hand
        if curl:                                                            # fingers bend toward the palm, which now faces down
            ax = np.cross(X, [0, 0, -1.])
            for f in range(2, 6):
                for j in range(1, 4): G[f'finger{f}-{j}.{sd}'] = rot(ax, curl[f-1]*(.9 if j == 3 else 1)*j)@hand
            for j in range(1, 4): G[f'finger1-{j}.{sd}'] = rot([s, .9, 0], -s*0+curl[0]*.5*j*s)@rot([0, 0, 1], -s*curl[0]*.35*j)@hand
    M = {}
    def solve(b):
        if b in M: return M[b]
        p = RIG[b]['parent']; R0, t0 = solve(p) if p else (np.eye(3), np.zeros(3)); r = G.get(b); r = R0 if r is None else r; h = head[b]; M[b] = (r, R0@h+t0-r@h); return M[b]
    o = np.zeros_like(v); tot = np.zeros(len(v))
    for b, L in WT.items():
        if b not in RIG or not len(L): continue
        L = np.array(L, float); i = L[:, 0].astype(int); r, t = solve(b); o[i] += L[:, 1:2]*(v[i]@r.T+t); tot[i] += L[:, 1]
    ok = tot > .01; o[ok] /= tot[ok, None]; o[~ok] = v[~ok]; J = {b: solve(b)[0]@head[b]+solve(b)[1] for b in RIG}; return o, J
def tris(*names): return np.array([t[0] for n in names for t in FC[n]])
SKIN = ('body', 'helper-l-eye', 'helper-r-eye')
def field(v, f, lo, hi, h, fill=True):                                     # signed distance on a grid
    from mathutils.bvhtree import BVHTree
    lo, hi = np.array(lo), np.array(hi); used = np.unique(f); c = v[f]; m = ((c.max(1) > lo-.05) & (c.min(1) < hi+.05)).all(1); f = f[m]; n = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); N = np.zeros_like(v); [np.add.at(N, f[:, i], n) for i in range(3)]; N /= np.linalg.norm(N, axis=1)[:, None]+1e-12
    B = BVHTree.FromPolygons(v.tolist(), f.tolist()); ax = [np.arange(a, b+h/2, h) for a, b in zip(lo, hi)]; G = np.stack(np.meshgrid(*ax, indexing='ij'), -1); q = G.reshape(-1, 3); r = np.zeros(len(q))
    for i, p in enumerate(q.tolist()):
        l, nn, k, dd = B.find_nearest(p)
        if dd < 1e-6: continue
        t = f[k]; a, b, cc = v[t]; l = np.array(l); e0, e1, e2 = b-a, cc-a, l-a; d00, d01, d11, d20, d21 = e0@e0, e0@e1, e1@e1, e2@e0, e2@e1; den = d00*d11-d01*d01+1e-18; u = (d11*d20-d01*d21)/den; w = (d00*d21-d01*d20)/den
        r[i] = dd if (np.array(p)-l)@(N[t[0]]*(1-u-w)+N[t[1]]*u+N[t[2]]*w) > 0 else -dd
    r = r.reshape(G.shape[:3])
    if fill: L, n = ndi.label(r > 0); s = np.bincount(L.ravel()); s[0] = 0; r = np.where((r > 0) & (L != s.argmax()), -.002, r)
    return r.astype(np.float32)
E1 = 'expression/units/caucasian/mouth-'; SM = lambda k, o=0.: [(E1+'corner-puller', k), (E1+'open', o)]
MIX = lambda **k: k
HEADS = [('male', MIX(caucasian=1.), SM(.7, .30)+[('nose/nose-hump-incr', .5), ('chin/chin-width-incr', .5), ('head/head-rectangular', .5)]), ('female', MIX(caucasian=1.), SM(.6)+[('head/head-oval', .6), ('nose/nose-point-up', .5)]),
    ('male', MIX(african=.8, caucasian=.2), SM(.6)+[('head/head-round', .4)]), ('female', MIX(african=.7, caucasian=.3), SM(.75, .25)+[('head/head-oval', .4)]), ('male', MIX(asian=.75, caucasian=.25), SM(.45)+[('head/head-square', .4)]), ('female', MIX(asian=.65, caucasian=.35), SM(.7, .3)+[('head/head-round', .3)]),
    ('male', MIX(caucasian=.8, african=.2), SM(.25)+[('head/head-oval', .5)]), ('female', MIX(caucasian=.7, asian=.3), SM(.35)+[('head/head-oval', .5)])]
def eyes(v): return [v[grp('helper-'+s+'-eye')].mean(0) for s in 'lr']
def headverts(i):
    sex, race, ex = HEADS[i]; v = body(sex, race, extra=ex); a, b = eyes(v); c = (a+b)/2; k = .0315/(abs(a[0]-b[0])/2); front = max(v[grp('helper-l-eye')][:, 1].max(), v[grp('helper-r-eye')][:, 1].max()); return (v-[c[0], front, c[2]])*k+[0, .080, .007]     # origin = people.py head centre
LO, HI, HH = (-.108, -.150, -.205), (.108, .150, .160), .004
def dohead(i): return field(headverts(i), tris(*SKIN), LO, HI, HH)
def atlas(i, n=256, w=.200, z0=-.135):                                     # look straight at the face and record relief and features
    from mathutils.bvhtree import BVHTree
    from PIL import Image
    v = headverts(i); names = SKIN+('helper-upper-teeth', 'helper-lower-teeth'); f = tris(*names); kind = np.concatenate([np.full(len(FC[q]), k) for k, q in enumerate(names)]); uv = np.array([t[1] for q in names for t in FC[q]])
    lips = np.asarray(Image.open(D+'/textures/mpfb_lips.jpg').convert('L'), float)/255; m = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); N = np.zeros_like(v); [np.add.at(N, f[:, k], m) for k in range(3)]; N /= np.linalg.norm(N, axis=1)[:, None]+1e-12
    B = BVHTree.FromPolygons(v.tolist(), f.tolist()); nr = np.zeros((n, n, 3)); y = np.full((n, n), -.12); K = np.full((n, n), -1); lp = np.zeros((n, n))
    for r in range(n):
        for c in range(n):
            p, _, k, _ = B.ray_cast(((c+.5)/n*w-w/2, .4, z0+(n-r-.5)/n*w), (0, -1, 0))
            if p is None: nr[r, c] = (0, 1, 0); continue
            t = f[k]; a, b, cc = v[t]; e = np.linalg.lstsq(np.stack([b-a, cc-a], 1), np.array(p)-a, rcond=None)[0]; q = N[t[0]]*(1-e.sum())+N[t[1]]*e[0]+N[t[2]]*e[1]; nr[r, c] = q/np.linalg.norm(q); y[r, c] = p[1]; K[r, c] = kind[k]; tx = UV[uv[k]]; tx = tx[0]*(1-e.sum())+tx[1]*e[0]+tx[2]*e[1]; H, W = lips.shape; lp[r, c] = lips[int((1-tx[1])*H) % H, int(tx[0]*W) % W] if kind[k] == 0 else 0
    px = w/n; cav = ndi.gaussian_filter(y, .0055/px)-y; ao = np.clip(1-np.clip(cav, 0, 1)*110, .12, 1)*np.clip(1-np.clip(ndi.gaussian_filter(y, .016/px)-y, 0, 1)*22, .45, 1); ao = np.where(y < -.02, .25, ao)
    X = (np.arange(n)+.5)/n*w-w/2; Z = z0+(n-np.arange(n)-.5)/n*w; X, Z = np.meshgrid(X, Z); ex = np.abs(X)-.0315; eye = (K == 1) | (K == 2); teeth = K >= 3; ao[teeth] = np.maximum(ao[teeth], .55); ao[eye] = np.maximum(ao[eye], .8)
    fr = ndi.maximum_filter(y, size=(1, 41)); gap = ndi.binary_fill_holes(ndi.binary_closing(lp > .3, iterations=8)) & (ao < .30) & (np.abs(X) < .035) & (Z < -.03)      # open smile: upper teeth in the top of the gap
    for c in range(n):
        r = np.flatnonzero(gap[:, c])
        if len(r) > 3: t0 = r[0]; t1 = r[0]+max(2, int(len(r)*.62)); teeth[t0:t1, c] = True; ao[t0:t1, c] = .80 if abs((X[0, c]/.0078) % 1-.5) < .42 else .5
    ao[(ao < .3) & gap & ~teeth] = .12; skin = (K == 0) & ~teeth; up = np.zeros((n, n)); edge = ndi.binary_dilation(eye, iterations=max(1, int(.0011/px+.5))) & skin; up[edge & (Z > .005)] = 1; up[edge & (Z <= .005)] = .35; rng = np.random.default_rng(i); fem = HEADS[i][0] == 'female'
    lid = np.array([Z[eye & (np.abs(X-x) < px)].max() if (eye & (np.abs(X-x) < px)).any() else np.nan for x in X[0]]); arch = np.nanmax(lid)+(.0125 if fem else .0105); t = (ex+.018)/.041; cen = arch+(.0050 if fem else .0030)*np.sin(np.clip(t*1.25, 0, 1.15)*2.4)-.0035*np.clip(t-.68, 0, 1)/.32; wd = (.0024 if fem else .0036)*np.clip(np.minimum(t*6, (1-t)*2.6), 0, 1)**.7
    ln = ndi.gaussian_filter(rng.random((n, n)), (.35, 1.1)); ln = (ln-ln.min())/np.ptp(ln); brow = np.clip(1.6-np.abs(Z-cen)/np.maximum(wd, 1e-5), 0, 1)*(t > 0)*(t < 1)*(.55+.6*ln)
    dark = np.clip(np.maximum(up, brow), 0, 1); lipm = np.clip(ndi.gaussian_filter(lp, .8), 0, 1)
    A = np.stack([nr[..., 0]*.5+.5, nr[..., 2]*.5+.5, ao], -1); C = np.stack([ndi.gaussian_filter(dark, .5), lipm, ndi.gaussian_filter((eye | teeth).astype(float), .5)], -1); return A, C
STY = dict(open=(.10, .10, .06, .08, .14), flat=(.02, .03, .03, .03, .03), point=(1.0, .04, 1.35, 1.4, 1.4), fist=(1.0, 1.35, 1.4, 1.4, 1.35), relax=(.35, .38, .46, .54, .62))
def dohand(k):                                                             # frame: x toward the thumb, y out of the palm, z along the fingers, origin at the wrist
    v, J = tpose(body('male', MIX(caucasian=1.)), STY[k]); w = J['wrist.L']; s = np.sign(w[0]); q = np.stack([v[:, 1]-w[1], -(v[:, 2]-w[2]), (v[:, 0]-w[0])*s], 1)*1.03; f = tris('body'); f = f if np.linalg.det(np.array([[0, 1, 0], [0, 0, -1], [s, 0, 0]])) > 0 else f[:, ::-1]
    return field(q, f, (-.090, -.110, -.050), (.120, .075, .215), .004, False)
def dobody(sex):
    v, J = tpose(body(sex, MIX(caucasian=1.), 'averagemuscle', 'averageweight')); g = v[grp('body')][:, 2].min(); v = v-[0, 0, g]; J = {b: q-[0, 0, g] for b, q in J.items()}; ez = np.mean([e[2] for e in eyes(v)]); z = [0, J['foot.L'][2], J['lowerleg01.L'][2], J['upperleg01.L'][2], J['upperarm01.L'][2], ez]; k = 1.607/ez; print(sex, 'joint heights', np.round(np.array(z)*k, 3), 'shoulder x', round(abs(J['upperarm01.L'][0])*k, 3), 'hip x', round(abs(J['upperleg01.L'][0])*k, 3), 'foot x', round(abs(J['foot.L'][0])*k, 3), flush=True)
    v = v*k; sx, ex, wx = [abs(J[b+'.L'][0])*k for b in ('upperarm01', 'lowerarm01', 'wrist')]; v[:, 2] = np.interp(v[:, 2], np.array(z)*k, [0, .085, .50, .92, 1.40, 1.607]); a = np.abs(v[:, 0]); far = np.interp(a, [0, sx, ex, wx, wx+1], [0, .185, .44, .68, 1.68]); arm = np.clip((v[:, 2]-1.10)/.15, 0, 1); v[:, 0] = np.sign(v[:, 0])*(a*(1-arm)+far*arm); ya = J['upperarm01.L'][1]*k
    v[:, 1] -= ya*np.clip((a-.05)/.10, 0, 1)*arm+J['upperleg01.L'][1]*k*(1-arm); a = np.abs(v[:, 0]); v[:, 0] = np.sign(v[:, 0])*(a-np.interp(v[:, 2], [0, .5, .92, 1.0], [.072, .046, .012, 0])*np.clip((a-.012)/.04, 0, 1)); f = tris(*SKIN); o = {}      # stand with the feet under the hips
    o['torso'] = field(v, f, (-.25, -.20, .76), (.25, .22, 1.56), .008); o['legs'] = field(v, f, (-.25, -.20, .02), (.25, .22, 1.04), .008); s = 1
    o['upper'] = field(v, f, (.10, -.10, 1.27), (.50, .10, 1.53), .006, False); o['fore'] = field(v, f, (.38, -.09, 1.31), (.72, .09, 1.49), .006, False); return o
def job(a): return globals()[a[0]](a[1])
if __name__ == '__main__':
    jobs = [('dohead', i) for i in range(8)]+[('atlas', i) for i in range(8)]+[('dohand', k) for k in STY]+[('dobody', s) for s in ('male', 'female')]
    only = sys.argv[4].split(',') if len(sys.argv) > 4 else None      # rebuild just these, keep the rest
    old = dict(np.load(OUT+'/parts.npz')) if only else {}
    if only: jobs = [j for j in jobs if j[0] in only]
    with Pool(4) as p: R = dict(zip(jobs, p.map(job, jobs, 1)))
    d = {k: q.astype(np.float32) for k, q in old.items()}; from PIL import Image
    for (j, a), r in R.items(): d.update({f'head{a}': r} if j == 'dohead' else {'hand_'+a: r} if j == 'dohand' else {f'{k}_{a[0]}': q for k, q in r.items()} if j == 'dobody' else {})
    np.savez_compressed(OUT+'/parts.npz', **{k: q.astype(np.float16) for k, q in d.items()})
    if ('atlas', 0) in R:
        for k, n in enumerate(('faces_relief', 'faces_paint')): im = np.concatenate([np.concatenate([R['atlas', r*4+c][k] for c in range(4)], 1) for r in range(2)], 0); Image.fromarray((np.clip(im, 0, 1)*255+.5).astype(np.uint8)).save(f'{FACES}/{n}.png')
    print('saved', sorted(d))
