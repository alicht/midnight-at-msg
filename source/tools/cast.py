"""The people you meet: clothed, posed figures and the shared face pictures.   python cast.py MH_DATA_DIR OUT_DIR [faces|cloth|kinds]
Source: MakeHuman base mesh, targets, rig, clothes, hair, brows, lashes and skin maps (CC0 since September 2020; see docs/ASSETS.md). No MakeHuman code is used.
faces -> faces_skin/relief/marks.png (4x4 heads, unrolled round the head)   cloth -> cloth_*.png, hair_*.png   kinds -> cache/cast.npz (read by people.py)"""
import sys, os, json, math, numpy as np, bpy
from multiprocessing import Pool
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); D = os.environ.get('MH_DATA', HERE+'/cache/mh')                       # imported by people.py: only the functions are used
if __name__ == '__main__': D, OUT = sys.argv[1:3]
WHAT = sys.argv[3].split(',') if __name__ == '__main__' and len(sys.argv) > 3 else ['faces', 'cloth', 'kinds']
V0, UV0, FC, FU, g = [], [], {}, {}, ''
for l in open(D+'/3dobjs/base.obj'):
    w = l.split()
    if not w: continue
    if w[0] == 'v': V0.append([float(q) for q in w[1:4]])
    elif w[0] == 'vt': UV0.append([float(q) for q in w[1:3]])
    elif w[0] == 'g': g = w[1]
    elif w[0] == 'f': a = [q.split('/') for q in w[1:]]; [(FC.setdefault(g, []).append([int(a[i][0])-1 for i in t]), FU.setdefault(g, []).append([int(a[i][1])-1 for i in t])) for t in ((0, 1, 2), (0, 2, 3))[:len(a)-2]]
V0 = np.array(V0); UV0 = np.array(UV0); FC = {k: np.array(q) for k, q in FC.items()}; FU = {k: np.array(q) for k, q in FU.items()}; EYE = {s: np.unique(FC[f'helper-{s}-eye']) for s in 'lr'}
_T = {}
def target(n):
    if n not in _T:
        d = np.zeros_like(V0)
        for l in open(f'{D}/targets/{n}.target'):
            w = l.split()
            if len(w) == 4 and w[0][0] != '#': d[int(w[0])] = [float(q) for q in w[1:]]
        _T[n] = d
    return _T[n]
def shape(sex, race, age=0., weight=0., muscle=0., extra=()):               # MakeHuman space: decimetres, Y up, facing +Z
    v = V0.copy()
    for a, ka in (('young', 1-age), ('old', age)):
        if ka <= 0: continue
        for r, k in race.items(): v += ka*k*target(f'macrodetails/{r}-{sex}-{a}')
        wn = 'maxweight' if weight > 0 else 'minweight'; mn = 'maxmuscle' if muscle > 0 else 'minmuscle'; kw, km = abs(weight), abs(muscle)
        for m, k1 in (('averagemuscle', 1-km), (mn, km)):
            for w, k2 in (('averageweight', 1-kw), (wn, kw)):
                if ka*k1*k2 > 0: v += ka*k1*k2*target(f'macrodetails/universal-{sex}-{a}-{m}-{w}')
    for n, k in extra: v += k*target(n)
    return v
met = lambda v: v[..., [0, 2, 1]]*[-.1, .1, .1]                              # metres, Z up, facing +Y
E1 = 'expression/units/caucasian/mouth-'; SM = lambda k, o=0.: [(E1+'corner-puller', min(k*1.15+.12, 1.)), (E1+'open', o), (E1[:-6]+'eyebrows-left-inner-up', .35), (E1[:-6]+'eyebrows-right-inner-up', .35), (E1[:-6]+'eyebrows-left-up', .25), (E1[:-6]+'eyebrows-right-up', .25), (E1[:-6]+'eye-left-opened-up', .30), (E1[:-6]+'eye-right-opened-up', .30)]; M_ = dict
# sex, race, extras, skin map, brow, age.  The first eight must keep the shape that human.py gives them: performers were sculpted on those.
HEADS = [('male', M_(caucasian=1.), SM(.7, .30)+[('nose/nose-hump-incr', .5), ('chin/chin-width-incr', .5), ('head/head-rectangular', .5)], 'young_lightskinned_male_diffuse3', 8, 0), ('female', M_(caucasian=1.), SM(.6)+[('head/head-oval', .6), ('nose/nose-point-up', .5)], 'young_lightskinned_female_diffuse', 2, 0),
    ('male', M_(african=.8, caucasian=.2), SM(.6)+[('head/head-round', .4)], 'young_darkskinned_male_diffuse', 12, 0), ('female', M_(african=.7, caucasian=.3), SM(.75, .25)+[('head/head-oval', .4)], 'young_darkskinned_female_diffuse', 10, 0), ('male', M_(asian=.75, caucasian=.25), SM(.45)+[('head/head-square', .4)], 'young_lightskinned_male_diffuse2', 4, 0), ('female', M_(asian=.65, caucasian=.35), SM(.7, .3)+[('head/head-round', .3)], 'young_lightskinned_female_diffuse3', 11, 0),
    ('male', M_(caucasian=.8, african=.2), SM(.25)+[('head/head-oval', .5)], 'middleage_lightskinned_male_diffuse2', 1, 0), ('female', M_(caucasian=.7, asian=.3), SM(.35)+[('head/head-oval', .5)], 'young_lightskinned_female_diffuse2', 5, 0),
    ('male', M_(caucasian=1.), SM(.5)+[('head/head-square', .5), ('nose/nose-hump-incr', .3)], 'middleage_lightskinned_male_diffuse', 9, .45), ('male', M_(caucasian=.9, asian=.1), SM(.8, .35)+[('head/head-oval', .7)], 'young_lightskinned_male_diffuse', 12, 0), ('female', M_(caucasian=1.), SM(.6, .2)+[('head/head-square', .3)], 'middleage_lightskinned_female_diffuse', 4, .4), ('male', M_(african=.4, caucasian=.6), SM(.55)+[('head/head-rectangular', .5)], 'middleage_darkskinned_male_diffuse', 8, .15),
    ('female', M_(african=.9, caucasian=.1), SM(.5)+[('head/head-round', .4)], 'middleage_darkskinned_female_diffuse', 10, .2), ('male', M_(caucasian=1.), SM(.4)+[('head/head-round', .6)], 'old_lightskinned_male_diffuse', 9, .7), ('female', M_(caucasian=.5, asian=.5), SM(.7, .2)+[('head/head-oval', .4)], 'young_lightskinned_female_diffuse3', 11, 0), ('male', M_(asian=1.), SM(.7, .3)+[('head/head-oval', .3)], 'young_lightskinned_male_diffuse2', 4, .1)]
sys.path.insert(0, HERE); import band as Bd; HEADS += Bd.HEADS          # 16-19: the four band members
FEM = [h[0] == 'female' for h in HEADS]
def headfix(m):                                                            # scale and shift taking a body (metres) to the shared head frame, origin = people.py head centre
    a, b = m[EYE['l']].mean(0), m[EYE['r']].mean(0); c = (a+b)/2; k = .0315/(abs(a[0]-b[0])/2); front = max(m[EYE['l']][:, 1].max(), m[EYE['r']][:, 1].max()); return k, -np.array([c[0], front, c[2]])*k+[0, .080, .007]
def lin(c): return np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4)
def srgb(c): c = np.clip(c, 0, 1); return np.where(c <= .0031308, c*12.92, 1.055*c**(1/2.4)-.055)
def img(p, mode='RGB'): return np.asarray(Image.open(p).convert(mode), np.float32)/255
def sample(im, uv): h, w = im.shape[:2]; x = np.clip(uv[:, 0] % 1*w-.5, 0, w-1); y = np.clip((1-uv[:, 1] % 1)*h-.5, 0, h-1); return np.stack([ndi.map_coordinates(im[..., k], [y, x], order=1) for k in range(im.shape[2])], -1)
class Garment:                                                             # an .mhclo item that follows the body
    def __init__(s, path):
        z = np.load(path+'.npz'); s.uv = z['texco']; q = z['fvert'].astype(int); u = z['fuvs'].astype(int); tri = q[:, 3] == q[:, 0]; s.f = np.concatenate([q[:, :3], q[~tri][:, [0, 2, 3]]]); s.fu = np.concatenate([u[:, :3], u[~tri][:, [0, 2, 3]]])
        s.ref, s.w, s.off, s.sc, s.hide = [], [], [], {}, set(); mode = ''
        for l in open(path+'.mhclo', errors='ignore'):
            w = l.split()
            if not w or w[0][0] == '#': continue
            if w[0] in ('x_scale', 'y_scale', 'z_scale'): s.sc['xyz'.index(w[0][0])] = (int(w[1]), int(w[2]), float(w[3])); continue
            if w[0] in ('verts', 'delete_verts'): mode = w[0]; continue
            if mode == 'verts' and (w[0].isdigit()):
                if len(w) == 1: s.ref.append([int(w[0])]*3); s.w.append([1, 0, 0]); s.off.append([0, 0, 0])
                else: s.ref.append([int(q) for q in w[:3]]); s.w.append([float(q) for q in w[3:6]]); s.off.append([float(q) for q in w[6:9]] if len(w) > 8 else [0, 0, 0])
            elif mode == 'delete_verts':
                i = 0
                while i < len(w):
                    if not w[i].isdigit(): break
                    if i+2 < len(w) and w[i+1] == '-': s.hide.update(range(int(w[i]), int(w[i+2])+1)); i += 3
                    else: s.hide.add(int(w[i])); i += 1
        s.ref = np.array(s.ref); s.w = np.array(s.w); s.off = np.array(s.off); assert len(s.ref) == len(z['coord']), (path, len(s.ref), len(z['coord']))
    def fit(s, v): k = np.array([abs(v[s.sc[a][0], a]-v[s.sc[a][1], a])/s.sc[a][2] if a in s.sc else 1. for a in range(3)]); return (v[s.ref]*s.w[..., None]).sum(1)+s.off*k
def bvh(v, f): from mathutils.bvhtree import BVHTree; return BVHTree.FromPolygons(v.tolist(), f.tolist())
def normals(v, f): n = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); N = np.zeros_like(v); [np.add.at(N, f[:, k], n) for k in range(3)]; return N/(np.linalg.norm(N, axis=1)[:, None]+1e-12)
SPAN, Z0, ZH, CY = 2.05, -.150, .270, -.005                                # radians either side, bottom, height, axis depth of the unrolled picture
def bary(P, v, t): a, b, c = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]; e0, e1, e2 = b-a, c-a, P-a; d00, d01, d11, d20, d21 = [(x*y).sum(1) for x, y in ((e0, e0), (e0, e1), (e1, e1), (e2, e0), (e2, e1))]; den = d00*d11-d01*d01+1e-18; u = (d11*d20-d01*d21)/den; w = (d00*d21-d01*d20)/den; return np.stack([1-u-w, u, w], 1)
def face_atlas(i, n=512):
    sex, race, ex, skin, brow, age = HEADS[i]; v = shape(sex, race, age, extra=ex); m = met(v); k, t = headfix(m); fix = lambda q: met(q)*k+t; H = fix(v)
    A = ((np.arange(n)+.5)/n*2-1)*SPAN; Z = Z0+(n-np.arange(n)-.5)/n*ZH; dirs = np.stack([np.sin(A), np.cos(A), 0*A], 1)
    def cast(vv, ff):
        B = bvh(vv, ff); P = np.zeros((n, n, 3)); K = np.full((n, n), -1)
        for r in range(n):
            for c in range(n):
                p, _, j, _ = B.ray_cast((dirs[c, 0]*.4, CY+dirs[c, 1]*.4, Z[r]), (-dirs[c, 0], -dirs[c, 1], 0), .42)
                if p is not None: P[r, c] = p; K[r, c] = j
        return P, K
    names = ('body', 'helper-l-eye', 'helper-r-eye', 'helper-upper-teeth', 'helper-lower-teeth'); f = np.concatenate([FC[q] for q in names]); fu = np.concatenate([FU[q] for q in names]); kind = np.concatenate([np.full(len(FC[q]), j) for j, q in enumerate(names)]); keep = H[f].min(1)[:, 2] > -.26; f, fu, kind = f[keep], fu[keep], kind[keep]
    N = normals(H, f); P, K = cast(H, f); ok = K >= 0; j = K[ok]; b = bary(P[ok], H, f[j]); nr = np.zeros((n, n, 3)); q = (N[f[j]]*b[..., None]).sum(1); nr[ok] = q/np.linalg.norm(q, axis=1)[:, None]; kd = np.full((n, n), -1); kd[ok] = kind[j]; uv = (UV0[fu[j]]*b[..., None]).sum(1); im = lin(img(f'{D}/skins/textures/{skin}.png')); C = np.zeros((n, n, 3)); C[ok] = sample(im, uv)
    R = np.where(ok, np.hypot(P[..., 0], P[..., 1]-CY), .02); px = .33/n; cav = ndi.gaussian_filter(R, .0055/px)-R; ao = np.clip(1-np.clip(cav, 0, 1)*100, .15, 1)*np.clip(1-np.clip(ndi.gaussian_filter(R, .016/px)-R, 0, 1)*20, .5, 1); eye = (kd == 1) | (kd == 2); teeth = kd >= 3; ao[eye] = np.maximum(ao[eye], .72); ao[teeth] = np.maximum(ao[teeth], .5)
    X = P[..., 0]; zz = P[..., 2]; skinm = kd == 0; cheek = skinm & (abs(abs(A)[None]-.55) < .2) & (abs(zz+.035) < .02); mean = np.median(C[cheek], 0)
    gap = ndi.binary_closing((ndi.maximum_filter(R, size=(35, 1))-R > .010) & (abs(X) < .032) & (zz > -.082) & (zz < -.054), iterations=1)      # open smile: upper teeth in the top of the gap
    if i > 15: cr = lin(np.zeros(3)); mid = abs(X) < .004; prof = np.array([P[r, mid[r] & (kd[r] == 0), 1].mean() if (mid[r] & (kd[r] == 0)).any() else 0 for r in range(n)]); zc = Z; tip = np.where((zc < .0) & (zc > -.05), prof, 0).argmax(); zn = zc[tip]-.0085; red = np.where((zc < zn-.004) & (zc > zn-.036), [np.median(C[r, abs(X[r]) < .010, 0]/np.maximum(C[r, abs(X[r]) < .010, 1], .02)) if (abs(X[r]) < .010).any() else 0 for r in range(n)], 0); zm = (zc*(red > np.percentile(red[red > 0], 72))).sum()/(red > np.percentile(red[red > 0], 72)).sum(); print('nose base', round(zn, 4), 'mouth', round(zm, 4)); gap &= abs(zz-zm) < .0055
    for c in range(n):
        r = np.flatnonzero(gap[:, c])
        if len(r) > 5: t1 = r[0]+max(3, int(len(r)*.55)); teeth[r[0]:t1, c] = True; ao[r[0]:t1, c] = .78 if abs((X[r[0], c]/.0078) % 1-.5) < .44 else .50; ao[t1:r[-1]+1, c] = .12
    skinm &= ~teeth; C[~skinm] = mean; ratio = C/mean; low = ndi.gaussian_filter(np.where(skinm, ratio.mean(-1), 1.), 14); print('head', i, 'mean', np.round(mean, 3), 'ratio', np.round(np.percentile(ratio[skinm], (2, 50, 98)), 2), flush=True)
    marks = np.zeros((n, n, 3)); marks[..., 2] = ndi.gaussian_filter((eye | teeth).astype(float), .5)
    for ch, path in ((0, f'eyebrows/eyebrow{brow:03d}/eyebrow{brow:03d}'), (1, f'eyelashes/eyelashes0{1 if FEM[i] else 3}/eyelashes0{1 if FEM[i] else 3}')):
        G = Garment(D+'/'+path); W = fix(G.fit(v)); a = img(D+'/'+path+'.png', 'RGBA'); Q, J = cast(W, G.f); o = (J >= 0) & (np.hypot(Q[..., 0], Q[..., 1]-CY) > R-.004)
        if o.any(): jj = J[o]; bb = bary(Q[o], W, G.f[jj]); marks[..., ch][o] = sample(a[..., 3:], (G.uv[G.fu[jj]]*bb[..., None]).sum(1))[:, 0]
    if i > 15: ratio = Bd.paint(i, ratio, P[..., 0], P[..., 2], A, mean, marks, eye | teeth, zm, zn)[0]
    return srgb(ratio*.5), np.stack([nr[..., 0]*.5+.5, nr[..., 2]*.5+.5, ao], -1), marks, mean
if __name__ == '__main__' and 'faces' in WHAT:
    with Pool(4) as p: R = p.map(face_atlas, range(16), 1)
    for k, nm in enumerate(('skin', 'relief', 'marks')): Image.fromarray((np.clip(np.concatenate([np.concatenate([R[r*4+c][k] for c in range(4)], 1) for r in range(4)], 0), 0, 1)*255+.5).astype(np.uint8)).save(f'{OUT}/faces_{nm}.png')
    os.makedirs(HERE+'/cache', exist_ok=True); json.dump([np.round(r[3], 4).tolist() for r in R], open(HERE+'/cache/tones.json', 'w'))

if __name__ == '__main__' and 'band' in WHAT:                                 # 2x2, finer
    from functools import partial
    with Pool(4) as p: R = p.map(partial(face_atlas, n=640), range(16, 20), 1)
    for k, nm in enumerate(('skin', 'relief', 'marks')): Image.fromarray((np.clip(np.concatenate([np.concatenate([R[r*2+c][k] for c in range(2)], 1) for r in range(2)], 0), 0, 1)*255+.5).astype(np.uint8)).save(f'{OUT}/band_{nm}.png')
# ---------------------------------------------------------------- clothes and hair pictures
SUIT = {'tee': 'male_casualsuit06', 'girl': 'female_casualsuit01', 'shirt': 'male_casualsuit03', 'jacket': 'male_casualsuit05', 'long': 'male_casualsuit02'}
HAIR = ['short02', 'long01', 'afro01', 'bob02', 'short01', 'ponytail01', 'short04', 'short03']
def comps(n, f): from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components; e = np.concatenate([f[:, :2], f[:, 1:]]); return connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), False)[1]
def suit(key): G = Garment(f'{D}/clothes/{SUIT[key]}/{SUIT[key]}'); l = comps(len(G.ref), G.f); z = G.fit(V0)[:, 1]; s = np.bincount(l); top = [k for k in range(len(s)) if z[l == k].min() > -5]; return G, np.isin(l, top), l, s
if __name__ == '__main__' and 'cloth' in WHAT:
    from PIL import ImageDraw
    for key, nm in SUIT.items():
        G, up, l, s = suit(key); p = f'{D}/clothes/{nm}/{nm}_'; a, n, o = img(p+'diffuse.png'), img(p+'normal.png'), img(p+'ao.png')[..., :1]; h = a.shape[0]; m = Image.new('L', (h, h)); d = ImageDraw.Draw(m); big = l == np.argmax(np.where(np.isin(np.arange(len(s)), np.unique(l[up])), s, 0))
        for f, u in zip(G.f, G.fu):
            if up[f[0]] and (key != 'jacket'): d.polygon([(G.uv[k, 0]*h, (1-G.uv[k, 1])*h) for k in u], fill=255, outline=255)
        m = ndi.binary_dilation(np.asarray(m) > 0, iterations=6)[..., None]; L = a.mean(-1, keepdims=True)
        if key == 'shirt': top = np.clip(L/np.percentile(L[m], 90), 0, 1)*.86                             # keep the woven stripe, in the wearer's colour
        elif key == 'tee': sat = ndi.maximum_filter(np.ptp(a, axis=-1), 25)[..., None] > .06; top = np.where(sat, np.median(L[m]), L); top = np.clip(top/np.median(L[m])*.80, 0, 1); top = np.where(sat, ndi.gaussian_filter(top, (9, 9, 0)), top)       # without the maker's emblem
        else: top = np.full_like(L, .80)
        a = np.where(m, top, a); o = np.asarray(Image.fromarray(o[..., 0]).resize(n.shape[1::-1], Image.BILINEAR))[..., None]; n2 = np.concatenate([n[..., :2], o], -1); n2 = np.where(abs(n.sum(-1, keepdims=True)-2.0) > .55, np.concatenate([np.full_like(o, .5), np.full_like(o, .5), o], -1), n2) if key == 'shirt' else n2
        for q, t in ((a, 'cloth_'+key), (n2, 'cloth_'+key+'_n')): Image.fromarray((np.clip(q, 0, 1)*255+.5).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS).save(f'{OUT}/{t}.png')
    for hn in HAIR:
        p = [q for q in os.listdir(f'{D}/hair/{hn}') if q.endswith('_diffuse.png')][0]; a = img(f'{D}/hair/{hn}/{p}', 'RGBA'); A = a[..., 3]; L = a[..., :3].max(-1); base = ndi.gaussian_filter(L*A, 60)/(ndi.gaussian_filter(A, 60)+1e-3); q = np.clip(.5*L/(base*.7+.3*np.median(L[A > .6])+.02), 0, 1); w = ndi.gaussian_filter(A, 5); q = np.where(A > .05, q, ndi.gaussian_filter(q*A, 5)/(w+1e-3)); print(hn, 'alpha', round(float(A.mean()), 2), flush=True)
        sz = 512; q, A = [np.asarray(Image.fromarray((np.clip(z, 0, 1)*255).astype(np.uint8)).resize((sz, sz), Image.LANCZOS)) for z in (q, A)]; Image.fromarray(np.stack([q, A, q*0], -1)).save(f'{OUT}/hair_{hn}.png')      # R = strands, G = coverage
# ---------------------------------------------------------------- posed figures
RIG = json.load(open(D+'/rigs/default.mhskel')); BN = list(RIG['bones']); JV = RIG['joints']; BI = {b: i for i, b in enumerate(BN)}; PAR = {b: RIG['bones'][b]['parent'] for b in BN}
def weights():
    W = np.zeros((len(V0), len(BN)), np.float32); d = json.load(open(D+'/rigs/default_weights.mhw'))['weights']
    for b, L in d.items():
        if len(L): L = np.array(L, float); W[L[:, 0].astype(int), BI[b]] = L[:, 1]
    t = W.sum(1); ok = t > .01; W[ok] /= t[ok, None]; i = np.flatnonzero(ok); W[~ok] = W[i[cKDTree(V0[i]).query(V0[~ok])[1]]] if (~ok).any() else 0; return W
U = lambda a: np.array(a, float)/np.linalg.norm(a)
def frame(d, t): d = U(d); t = np.array(t, float); t = U(t-d*(t@d)); return np.stack([d, t, np.cross(d, t)], 1)
def align(a, b): a, b = U(a), U(b); c = a@b; x = np.cross(a, b); K = np.array([[0, -x[2], x[1]], [x[2], 0, -x[0]], [-x[1], x[0], 0]]); return np.eye(3)+K+K@K/max(1+c, .02)
def rot(ax, a): ax = U(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3)+math.sin(a)*K+(1-math.cos(a))*K@K
def half(A, B, k): R = B@A.T; an = math.acos(np.clip((np.trace(R)-1)/2, -1, 1)); return A if an < 1e-4 else rot([R[2, 1]-R[1, 2], R[0, 2]-R[2, 0], R[1, 0]-R[0, 1]], an*k)@A
STY = dict(open=(.10, .10, .06, .08, .14), flat=(.02, .03, .03, .03, .03), point=(1.0, .04, 1.35, 1.4, 1.4), fist=(1.0, 1.35, 1.4, 1.4, 1.35), relax=(.35, .38, .46, .54, .62), cup=(.7, .75, .8, .85, .9), grip=(.55, .95, 1.0, 1.05, 1.1), hold=(.9, .95, 1.0, 1.05, 1.1))
def pose(m, arms, spine=(0, 0, 0), legs=0.):                               # arms: per side (upper, fore, hand, thumb directions, finger style) for x>0 and x<0
    head = {b: m[JV[RIG['bones'][b]['head']]].mean(0) for b in BN}; G = {}
    for b, k in (('spine04', .3), ('spine03', .3), ('spine02', .2), ('spine01', .2)):
        if b in BI: G[b] = k
    tot = np.eye(3); full = rot([0, 0, 1], spine[0]) if spine[0] else np.eye(3); full = (rot([1, 0, 0], -spine[1]) if spine[1] else np.eye(3))@full
    Gm = {}; acc = 0
    for b in ('spine05', 'spine04', 'spine03', 'spine02', 'spine01'):
        if b in BI: acc += .2; Gm[b] = half(np.eye(3), full, acc)
    if 'neck01' in BI: Gm['neck01'] = half(np.eye(3), full, .5)
    Gm['head'] = np.eye(3); J2 = {}
    for sd in 'LR':
        s = 1. if head['upperarm01.'+sd][0] > 0 else -1.; u, f, h, th, st = arms[0 if s > 0 else 1]; sh, el, wr, mid = [head[q+sd] for q in ('upperarm01.', 'lowerarm01.', 'wrist.', 'finger3-1.')]; t0 = head['finger2-1.'+sd]-head['finger5-1.'+sd]; u, f, h = U(u), U(f), U(h)
        lift = np.clip((u[2]+.2)*.38, 0, .42); C = rot([0, -s, 0], lift)@full
        for b in ('clavicle.', 'shoulder01.'):
            if b+sd in BI: Gm[b+sd] = half(full, C, .5 if b[0] == 'c' else 1.)
        A = align(C@(el-sh), u)@C; Gm['upperarm01.'+sd] = half(C, A, .75); Gm['upperarm02.'+sd] = A; F = align(A@(wr-el), f)@A; H = frame(h, th)@frame(mid-wr, t0).T; FT = align(H@(wr-el), f)@H; Gm['lowerarm01.'+sd] = half(F, FT, .25); Gm['lowerarm02.'+sd] = half(F, FT, .75); Gm['wrist.'+sd] = H; cu = STY[st]; pn = np.cross(h, U(np.array(th)-h*(np.array(th)@h)))*(1 if s > 0 else -1); ax = np.cross(h, pn)
        for q in range(2, 6):
            for j in range(1, 4): Gm[f'finger{q}-{j}.{sd}'] = rot(ax, cu[q-1]*(.9 if j == 3 else 1)*j)@H
        for j in range(1, 4): Gm[f'finger1-{j}.{sd}'] = rot(ax, cu[0]*.35*j)@rot(pn, -s*cu[0]*.22*j*(1 if s > 0 else 1))@H
    for sd in 'LR':
        if legs and head['upperleg01.'+sd][0]*legs > 0: Gm['upperleg01.'+sd] = Gm['upperleg02.'+sd] = rot([1, 0, 0], .20); Gm['lowerleg01.'+sd] = Gm['lowerleg02.'+sd] = rot([1, 0, 0], -.16); Gm['foot.'+sd] = np.eye(3)
    M = {}
    def solve(b):
        if b in M: return M[b]
        p = PAR[b]; R0, t0 = solve(p) if p else (np.eye(3), np.zeros(3)); r = Gm.get(b, R0); h = head[b]; M[b] = (r, R0@h+t0-r@h); return M[b]
    R = np.stack([solve(b)[0] for b in BN]); T = np.stack([solve(b)[1] for b in BN]); return (lambda p, W: np.einsum('vb,bij,vj->vi', W, R, p)+W@T), {b: solve(b)[0]@head[b]+solve(b)[1] for b in BN}, Gm
dn = lambda s, a=.30, fw=.30: ((s*a, -.05, -1), (s*.10, fw, -1), (0, fw+.05, -1), (-s*.35, 1, 0), 'relax')
up = lambda s, a=.45, st='open': ((s*a, .18, .85), (-s*.02, .20, 1), (0, .10, 1), (-s, -.1, 0), st)
hip = lambda s: ((s*.72, -.28, -.70), (-s*.74, .42, -.42), (-s*.80, .35, -.35), (0, -.6, .8), 'relax')
cl = lambda s: ((s*.26, .55, -.78), (-s*.92, .62, .42), (-s*.06, .60, .80), (0, -.80, .60), 'flat')
hold = lambda s, st='cup': ((s*.30, .06, -1), (-s*.30, .88, .42), (-s*.45, .85, .25), (0, -.1, 1), st)
cam = lambda s: ((s*.30, .75, -.10), (-s*.12, .62, .78), (-s*.05, .30, 1), (-s, 0, .1), 'cup')
fist = lambda s: ((s*.40, .30, .85), (s*.02, .10, 1), (0, .05, 1), (-s*.6, -.8, 0), 'fist')
pt = lambda s: ((s*.42, .55, .62), (-s*.02, .62, .80), (0, .65, .78), (-s, 0, .3), 'point')
# head, suit, hair, hat (0 none, 1 cap, 2 knit), pose for (x>0, x<0), spine (turn, lean), stepping leg, age, weight, muscle, prop, beard
KIND = [dict(h=0, c='tee', hair='short02', hat=1, a=(up(1), up(-1, .6)), sp=(.10, .0), leg=1), dict(h=1, c='girl', hair='long01', a=(dn(1), pt(-1)), sp=(-.22, 0), leg=-1), dict(h=2, c='tee', hair='afro01', a=(cl(1), cl(-1)), sp=(.08, .05), leg=1, clap=1), dict(h=3, c='girl', hair='ponytail01', a=(cam(1), dn(-1)), sp=(.12, 0), leg=1, prop='phone'),
    dict(h=4, c='shirt', hair='short01', a=(hip(1), dn(-1)), sp=(-.10, 0), leg=-1), dict(h=5, c='girl', hair='bob02', a=(up(1, .55), up(-1, .35)), sp=(-.10, 0), leg=1), dict(h=6, c='jacket', hair='short02', hat=1, a=(hold(1), dn(-1)), sp=(.10, 0), leg=1, w=.45, prop='cup'), dict(h=7, c='long', hair='ponytail01', a=(cl(1), cl(-1)), sp=(-.06, .04), leg=-1, clap=1),
    dict(h=8, c='tee', hair='short04', a=(dn(1), fist(-1)), sp=(-.18, 0), leg=-1, w=.60), dict(h=9, c='tee', hair='long01', a=(up(1, .35), dn(-1, .30, .55)), sp=(.18, 0), leg=1, w=-.35), dict(h=10, c='shirt', hair='short03', a=(dn(1, .2, .5), hold(-1)), sp=(.06, 0), leg=1, prop='cup'), dict(h=11, c='long', hair='short01', hat=2, a=(pt(1), dn(-1)), sp=(.16, 0), leg=-1, m=.4)]
HAIRSET = ['long01', 'afro01', 'bob02', 'short01', 'short02', 'short03', 'short04', 'ponytail01']
def cap(skull, kind):                                                      # hat patterned over this head: rows from the rim to the button, then the peak.  Returned in the shared head frame
    n, rows = 32, 9; c = np.array([0, -.012, .030]); B = skull; V, UVh = [], []
    for r in range(rows):
        t = r/(rows-1)
        for k in range(n+1):
            a = k/n*2*np.pi; fr = np.cos(a); el = np.interp(t, [0, 1], [np.arctan2(.036 if kind == 1 else .020, .10)-.02*fr*0+(.06*fr if kind == 1 else -.05+.10*fr), np.pi/2]); d = np.array([np.sin(a)*np.cos(el), fr*np.cos(el), np.sin(el)]); p, _, _, _ = B.ray_cast(tuple(c+d*.4), tuple(-d), .39); rr = np.linalg.norm(np.array(p)-c) if p is not None else .10
            V.append((rr, d)); UVh.append((k/n, t))
    R = np.array([q[0] for q in V]).reshape(rows, n+1); R[:, -1] = R[:, 0]; R = ndi.gaussian_filter(R, (1.2, 2.2), mode=('nearest', 'wrap')); dd = np.array([q[1] for q in V]).reshape(rows, n+1, 3); T = np.linspace(0, 1, rows)[:, None]
    ang = np.linspace(0, 2*np.pi, n+1)[None]; R = R+(.0105+.012*np.sin(np.pi*T**.8)*(1+.9*np.cos(ang))+.020*T**1.5 if kind == 1 else .013+.006*(T < .28)+.012*T); R[-1] = R[-1].mean(); P = c+dd*R[..., None]; P = P.reshape(-1, 3); F = [(r*(n+1)+k, r*(n+1)+k+1, (r+1)*(n+1)+k+1, (r+1)*(n+1)+k) for r in range(rows-1) for k in range(n)]; UVh = [(u, .5*t) for u, t in UVh]
    if kind == 1:                                                          # curved peak
        o = len(P); m, q = 14, 5; Q = []
        for j in range(q):
            for i in range(m+1):
                a = (i/m*2-1)*1.05; e = np.array([np.interp((a/(2*np.pi)*n) % n, np.arange(n+1), P[:n+1, k]) for k in range(3)]); t = j/(q-1); w = max(np.cos(a*1.42), 0)**.55; Q.append(e+np.array([np.sin(a)*.012*t, (.082*t*w), -.004*t-.024*t*w*(.25+abs(np.sin(a))**2*1.7)])); UVh.append((i/m, .6+.4*t))
        P = np.concatenate([P, np.array(Q)]); F += [(o+j*(m+1)+i, o+(j+1)*(m+1)+i, o+(j+1)*(m+1)+i+1, o+j*(m+1)+i+1) for j in range(q-1) for i in range(m)]
    F = np.array(F); F = np.concatenate([F[:, :3], F[:, [0, 2, 3]]]); return P, F, np.array(UVh)
def decim(v, f, uv, fu, tris):                                             # collapse to a triangle budget, keeping the picture coordinates; returns unshared corners
    me = bpy.data.meshes.new('p'); me.from_pydata(v.tolist(), [], f.tolist()); me.uv_layers.new(name='UV').data.foreach_set('uv', uv[fu].astype(np.float32).ravel()); ob = bpy.data.objects.new('p', me); bpy.context.scene.collection.objects.link(ob)
    if tris < len(f): q = ob.modifiers.new('d', 'DECIMATE'); q.ratio = tris/len(f)
    m = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); m.calc_loop_triangles(); V = np.array([q.co for q in m.vertices]); L = np.array([t.loops[:] for t in m.loop_triangles]); vi = np.zeros(len(m.loops), int); m.loops.foreach_get('vertex_index', vi); q = np.zeros(len(m.loops)*2, np.float32); m.uv_layers[0].data.foreach_get('uv', q); q = q.reshape(-1, 2); bpy.data.objects.remove(ob); return V, vi[L], q[L]
LEV = dict(near=dict(skin=2500, up=1500, low=900, shoe=320, hair=1500, hat=999), mid=dict(skin=520, up=300, low=170, shoe=60, hair=330, hat=150), far=dict(skin=74, up=40, low=30, shoe=10, hair=26, hat=20), tiny=dict(skin=20, up=14, low=10, shoe=0, hair=8, hat=0))
def figure(k, W=None, tp=None):
    K = KIND[k]; W = weights() if W is None else W; sex, race, ex, _, _, age = HEADS[K['h']]; v = shape(sex, race, max(age, K.get('age', 0)), K.get('w', 0), K.get('m', 0), ex); m = met(v); arms = list(K['a']); S, J, Gm = pose(m, arms, (*K['sp'], 0), K['leg'])
    if K.get('clap'):                                                      # each hand must stop at its own side of x = 0, because crowd_move.gdshaderinc opens the hands by that sign
        hb = {sd: [BI[b] for b in BN if b.endswith('.'+sd) and b.startswith(('wrist', 'finger', 'metacarpal'))] for sd in 'LR'}; body = np.unique(FC['body'])
        for _ in range(12):
            P0 = S(m, W); mid = P0[EYE['l']].mean(0)[0]*.5+P0[EYE['r']].mean(0)[0]*.5
            for sd in 'LR':
                i = 0 if J['upperarm01.'+sd][0] > J['upperarm01.'+('R' if sd == 'L' else 'L')][0] else 1; g = 1 if i == 0 else -1; q = body[W[body][:, hb[sd]].sum(1) > .5]; gap = (g*(P0[q, 0]-mid)).min()-.004; u, f, h, t, st = arms[i]; f = U(f); arms[i] = (u, (f[0]-g*gap*2.2, f[1], f[2]), h, t, st)
            S, J, Gm = pose(m, arms, (*K['sp'], 0), K['leg'])
        print('clap', k, 'gap', round(float(gap), 4), flush=True)
    G, isup, lab, _ = suit(K['c']); SH = Garment(D+'/clothes/shoes06/shoes06'); GW = lambda g: (lambda w: w/w.sum(1, keepdims=True))(np.clip((W[g.ref]*g.w[..., None]).sum(1), 0, None))
    P = S(m, W); Hd = Garment(f"{D}/hair/{K['hair']}/{K['hair']}"); cv, sv, hv = S(met(G.fit(v)), GW(G)), S(met(SH.fit(v)), GW(SH)), S(met(Hd.fit(v)), GW(Hd))
    kb = 1.; sole = sv[:, 2].min(); ez = np.mean([P[EYE[s]].mean(0)[2] for s in 'lr']); kb = 1.607/(ez-sole); kh, th = headfix(P); hc = -th/kh; off = np.array([hc[0], hc[1]-.02/kb, sole])
    def seat(q): a = (q-off)*kb; b = q*kh+th+[0, .02, 1.60]; w = np.clip((a[:, 2]-1.455)/.075, 0, 1); w = (w*w*(3-2*w))[:, None]; return a*(1-w)+b*w
    J = {b: seat(q[None])[0] for b, q in J.items()}; P, cv, sv, hv = seat(P), seat(cv), seat(sv), seat(hv); hide = np.zeros(len(P), bool); hide[list(G.hide | SH.hide)] = True
    f = FC['body']; keep = ~hide[f].all(1); f, fu = f[keep], FU['body'][keep]; inner = np.zeros(len(P), bool)
    for s in 'lr': f = np.concatenate([f, FC[f'helper-{s}-eye']]); fu = np.concatenate([fu, FU[f'helper-{s}-eye']])
    parts = [('skin', 1, P, f, UV0, fu)]
    for up_, nm, code in ((True, 'up', 2), (False, 'low', 3)): q = isup[G.f[:, 0]] == up_; parts.append((nm, 7 if K['c'] == 'jacket' and up_ else code, cv, G.f[q], G.uv, G.fu[q]))
    parts.append(('shoe', 5, sv, SH.f, SH.uv, SH.fu)); hat = K.get('hat', 0); hf, hfu = Hd.f, Hd.fu
    if hat: hp, hF, huv = cap(bvh(P-[0, .02, 1.60], FC['body']), hat); parts.append(('hat', 4, hp+[0, .02, 1.60], hF, huv, hF)); q = hv[hf].max(1)[:, 2] < 1.60+(.050 if hat == 1 else .030); hf, hfu = hf[q], hfu[q]
    parts.append(('hair', 0, hv, hf, Hd.uv, hfu)); out = {}
    if K.get('prop'):
        s = 'L' if (J['wrist.L'][0] > 0) == (K['prop'] == 'phone' or k == 6) else 'R'; w, mid = J['wrist.'+s], J['finger3-1.'+s]; d = U(mid-w); tdir = U(J['finger2-1.'+s]-J['finger5-1.'+s]); pn = np.cross(d, tdir)*(1 if J['wrist.'+s][0] > 0 else -1); o = mid+pn*.035
        if K['prop'] == 'phone': o = mid+pn*.022+d*.035; ax = [tdir*.076, d*.037, pn*.004]; bv = np.array([o+a*ax[0]+b*ax[1]+c*ax[2] for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)]); bf = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]]); bu = np.array([[a, b] for a in (0, 1) for b in (0, 1) for c in (0, 1)], float)
        else: n = 14; a = np.arange(n)/n*2*np.pi; ring = lambda r, z: np.stack([np.cos(a)*r, np.sin(a)*r, 0*a+z], 1); bv = o+np.concatenate([ring(.030, -.055), ring(.042, .060), ring(.037, .052), [[0, 0, .052]]]); i = np.arange(n); j = (i+1) % n; bf = np.concatenate([np.stack(q, 1) for q in ((i, j, j+n), (i, j+n, i+n), (i+n, j+n, j+2*n), (i+n, j+2*n, i+2*n), (i+2*n, j+2*n, 0*i+3*n))]); bu = np.concatenate([np.stack([i/n, 0*a+z], 1) for z in (0, .8, .9)]+[[[.5, 1]]])
        parts.append(('prop', 6, bv, bf, bu, bf))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for lev, B in LEV.items():
        Vs, Us, Ns, As, Cs = [], [], [], [], []
        for nm, code, pv, pf, uv, pfu in parts:
            t = B.get(nm, 99 if lev in ('near', 'mid') else 0)
            if not t or not len(pf): continue
            if nm == 'hair' and lev != 'near': l = comps(len(pv), pf); c = np.bincount(l[pf[:, 0]]); q = np.isin(l[pf[:, 0]], np.argsort(-c)[:{'mid': 6, 'far': 1, 'tiny': 1}[lev]]); pf, pfu = pf[q], pfu[q]
            if K['hair'] == 'afro01' and nm == 'hair': q = comps(len(pv), pf); c = np.bincount(q); big = c[q[pf[:, 0]]] > 100; pf0, pfu0 = pf[~big], pfu[~big]; pf, pfu = pf[big], pfu[big]; t = int(t*.55) if len(pf0) else t
            a, i, u = decim(pv, pf, uv, pfu, t)
            if K['hair'] == 'afro01' and nm == 'hair' and lev == 'near' and len(pf0): i = np.concatenate([i, pf0+len(a)]); a = np.concatenate([a, pv]); u = np.concatenate([u, uv[pfu0]])
            # shade from the full-detail surface so few triangles still look round
            N = normals(pv, pf if nm != 'skin' else FC['body']); tr = cKDTree(pv[np.unique(pf)]); ii = np.unique(pf)[tr.query(a)[1]]; Nn = N[ii] if lev in ('near', 'mid') else normals(a, i); V = a[i].reshape(-1, 3); n = Nn[i].reshape(-1, 3); down = np.zeros(len(V)); sw = np.zeros(len(V))
            if nm in ('skin', 'up', 'prop'):
                for sd in 'LR':
                    s0, e, w = J['upperarm01.'+sd], J['lowerarm01.'+sd], J['wrist.'+sd]; ta = np.clip(((V-s0)@(e-s0))/((e-s0)@(e-s0)), 0, 1); tb = np.clip(((V-e)@(w-e))/((w-e)@(w-e)), 0, 1); q1 = np.linalg.norm(V-s0-ta[:, None]*(e-s0), axis=1); q2 = np.linalg.norm(V-e-tb[:, None]*(w-e), axis=1); hd = np.linalg.norm(V-J['finger3-1.'+sd], axis=1) < .115; q = (((q1 < .085) & (ta > .12)) | (q2 < .075) | hd) & (V[:, 2] < 9) & ~((V[:, 2] > 1.47) & (abs(V[:, 0]) < .11) & (V[:, 1] < .13) & ~hd); down[q] = np.where(q1 < q2, ta*.5, .5+tb*.5)[q]; down[q & (tb > .999) & hd] = 1.2; sw = np.where(q, np.clip(np.linalg.norm(V-s0, axis=1)/.5, 0, 1), sw)
                if nm == 'prop': down[:] = 1.2; sw[:] = np.median(sw[sw > 0]) if (sw > 0).any() else 0
            Vs.append(V); Ns.append(n); Us.append(u.reshape(-1, 2)); As.append(np.stack([sw, down], 1)); Cs.append(np.full(len(V), code))
        A = np.concatenate([np.concatenate(Vs), np.concatenate(Ns), np.concatenate(Us), np.concatenate(As), np.concatenate(Cs)[:, None]], 1).astype(np.float32); _, i, inv = np.unique(np.round(A, 5), axis=0, return_index=True, return_inverse=True); out[f'{lev}{k}_v'] = A[i]; out[f'{lev}{k}_f'] = inv.reshape(-1, 3).astype(np.int32)
    print('kind', k, {l: len(out[f'{l}{k}_f']) for l in LEV}, flush=True); return out
# ---------------------------------------------------------------- costumed performers: the same bodies in a T pose, on the joints that dancer.gdshader turns
_C = {}
def once(k, f):
    if k not in _C: _C[k] = f()
    return _C[k]
def wear(h, top, hair, arms=None, seated=False, shoes=True, bare=False, weight=0., style='relax'):
    W = once('W', weights); sex, race, ex, _, _, age = HEADS[h]; v = once(('s', h, round(weight, 2)), lambda: shape(sex, race, age, weight, 0, ex)); m = met(v); G, isup, lab, _ = once(('g', top), lambda: suit(top)); SH = once('sh', lambda: Garment(D+'/clothes/shoes06/shoes06')); Hd = once(('h', hair), lambda: Garment(f'{D}/hair/{hair}/{hair}')) if hair else None; GW = lambda n, g: once(('w', n), lambda: (lambda w: w/w.sum(1, keepdims=True))(np.clip((W[g.ref]*g.w[..., None]).sum(1), 0, None)))
    soft = {'relax': 'open'}.get(style, style); spec = [((s, 0, 0), (s, 0, 0), (s, 0, -.02), (0, 1, .15), soft) for s in (1, -1)]; L = [(m, W), (met(G.fit(v)), GW(top, G)), (met(SH.fit(v)), GW('sh', SH))]+([(met(Hd.fit(v)), GW(hair, Hd))] if Hd else [])
    S, J, _ = pose(m, spec); P, sv = S(*L[0]), S(*L[2]); sole = sv[:, 2].min(); kb = 1.607/(np.mean([P[EYE[s]].mean(0)[2] for s in 'lr'])-sole); kh, th = headfix(P); hc = -th/kh; off = np.array([hc[0], hc[1]-.02/kb, sole]); J = {b: (q-off)*kb for b, q in J.items()}; jx = lambda b, a: abs(J[b+'.L'][a])
    if not arms:
        zs = [0, J['foot.L'][2], J['lowerleg01.L'][2], J['upperleg01.L'][2], J['upperarm01.L'][2], 1.607]; ya, yh = J['upperarm01.L'][1], J['upperleg01.L'][1]
        def seat(q):
            a = (q-off)*kb; z = np.interp(a[:, 2], zs, [0, .085, .50, .92, 1.40, 1.607]); z = np.where(a[:, 2] < 0, a[:, 2], np.where(a[:, 2] > 1.607, a[:, 2], z)); x = np.abs(a[:, 0]); far = np.interp(x, [0, jx('upperarm01', 0), jx('lowerarm01', 0), jx('wrist', 0), jx('wrist', 0)+1], [0, .185, .44, .68, 1.68]); arm = np.clip((z-1.08)/.15, 0, 1)*np.clip((x-.05)/.10, 0, 1)
            z = z+arm*np.clip((x-.16)/.06, 0, 1)*0; y = a[:, 1]-ya*arm-yh*np.clip((1.05-z)/.1, 0, 1); x = x*(1-arm)+far*arm; x = x-np.interp(z, [0, .5, .92, 1.0], [max(jx('foot', 0)-.115, 0), max(jx('lowerleg01', 0)-.105, 0), max(jx('upperleg01', 0)-.092, 0), 0])*np.clip((x-.012)/.04, 0, 1); a = np.stack([np.sign(a[:, 0])*x, y, z], 1); b = q*kh+th+[0, .02, 1.60]; w = np.clip((a[:, 2]-1.455)/.075, 0, 1)*np.clip((.20-x)/.04, 0, 1); w = (w*w*(3-2*w))[:, None]; return a*(1-w)+b*w
    else:                                                                  # fixed pose: bend the arms until the wrists arrive where the instrument is
        tgt = [np.array(q[1], float) for q in arms]; el = [np.array(q[0], float) for q in arms]; hx = [tuple(q[2:]) if len(q) > 2 else None for q in arms]; sp = [(el[i]-[s*.185, 0, 1.40], tgt[i]-el[i], *(hx[i] or (tgt[i]-el[i], (-s, .2, .3), style))) for i, s in enumerate((1, -1))]
        for _ in range(9 if any(hx) else 4): S, J, _g = pose(m, sp); J = {b: (q-off)*kb for b, q in J.items()}; sd = ['L' if (J['wrist.L'][0]-J['wrist.R'][0]+J['upperarm01.L'][0]-J['upperarm01.R'][0] > 0) == (i == 0) else 'R' for i in range(2)]; sp = [(U(sp[i][0])+.6*(tgt[i]-J['wrist.'+sd[i]]), tgt[i]-J['lowerarm01.'+sd[i]], *(hx[i] or (tgt[i]-J['lowerarm01.'+sd[i]], sp[i][3], style))) for i in range(2)]
        if seated: S = sit(m, sp, S)
        def seat(q): a = (q-off)*kb; b = q*kh+th+[0, .02, 1.60]; w = np.clip((a[:, 2]-1.455)/.075, 0, 1); w = (w*w*(3-2*w)*(np.hypot(a[:, 0], a[:, 1]-.02) < .17))[:, None]; return a*(1-w)+b*w
    Q = [seat(S(*q)) for q in L]; P, cv, sv = Q[:3]; hide = np.zeros(len(P), bool); up_ = isup[G.f[:, 0]]; hl = once(('hl', top), lambda: G.hide); hide[list(hl | (SH.hide if shoes else set()))] = True
    if bare: hide[(m[:, 2] < J0(m)) & ~np.isin(np.arange(len(m)), list(SH.hide) if shoes else [])] = False
    f = FC['body']; keep = ~hide[f].all(1); f = np.concatenate([f[keep], FC['helper-l-eye'], FC['helper-r-eye']]); eye = np.zeros(len(f), bool); eye[keep.sum():] = True; out = {'skin': (P, f, normals(P, FC['body'])), 'top': (cv, G.f[up_], normals(cv, G.f))}
    N = out['skin'][2]; ne = normals(P, f[eye]); q = np.unique(f[eye]); N[q] = ne[q]
    if not bare: out['low'] = (cv, G.f[~up_], out['top'][2])
    if shoes: out['shoe'] = (sv, SH.f, normals(sv, SH.f))
    if arms:                                                               # skeleton weights of the posed arms, so the band can move them: signed arm, then forearm + hand
        def armw(w): g = lambda s, *k: w[:, [i for i, b in enumerate(BN) if b.endswith('.'+s) and b.startswith(k)]].sum(1); H_ = ('wrist', 'metacarpal', 'finger'); a = [g(s, 'upperarm', 'lowerarm', *H_) for s in sd]; q = np.where(a[0] > a[1], 0, 1); f, h = [np.where(q == 0, g(sd[0], *k), g(sd[1], *k)) for k in (('lowerarm', *H_), H_)]; r = np.c_[np.where(q == 0, a[0], -a[1]), f+h]; fg = np.stack([sum(np.where(q == 0, g(sd[0], f'finger{n_}-{j}'), g(sd[1], f'finger{n_}-{j}'))*c for j, c in ((1, .35), (2, .72), (3, 1.))) for n_ in range(1, 6)], 1); m_ = fg.max(1); r[:, 1] = np.where(m_ > .06, 2+fg.argmax(1)+.02+.96*np.clip(m_, 0, 1), r[:, 1]); return r       # past 2: finger number + how far along it
        out['armw'] = {'skin': armw(L[0][1]), 'top': armw(L[1][1])}; out['joints'] = [[J[b+sd[i]].round(3).tolist() for b in ('upperarm01.', 'lowerarm01.', 'wrist.')] for i in range(2)]
    if Hd: out['hair'] = (Q[3], Hd.f, normals(Q[3], Hd.f), Hd.uv, Hd.fu)
    return out
def J0(m): return m[JV[RIG['bones']['upperleg01.L']['head']]].mean(0)[2]+.03
def sit(m, sp, S0):                                                        # thighs level, shins hanging
    global rot
    keep = pose; head = {b: m[JV[RIG['bones'][b]['head']]].mean(0) for b in BN}; S, J, Gm = pose(m, sp); g = {}
    for sd in 'LR':
        s = 1. if head['upperleg01.'+sd][0] > 0 else -1.; h, k, a = [head[q+sd] for q in ('upperleg01.', 'lowerleg01.', 'foot.')]; T = align(k-h, (s*.20, 1, -.04)); T2 = align(a-k, (s*.03, .02, -1)); g.update({'upperleg01.'+sd: half(np.eye(3), T, .7), 'upperleg02.'+sd: T, 'lowerleg01.'+sd: half(T, T2, .8), 'lowerleg02.'+sd: T2, 'foot.'+sd: np.eye(3)})
    Gm = {**Gm, **g}; M = {}
    def solve(b):
        if b in M: return M[b]
        p = PAR[b]; R0, t0 = solve(p) if p else (np.eye(3), np.zeros(3)); r = Gm.get(b, R0); h = head[b]; M[b] = (r, R0@h+t0-r@h); return M[b]
    R = np.stack([solve(b)[0] for b in BN]); T = np.stack([solve(b)[1] for b in BN]); return lambda p, W: np.einsum('vb,bij,vj->vi', W, R, p)+W@T
if __name__ == '__main__' and 'kinds' in WHAT:
    with Pool(4) as p: R = p.map(figure, range(len(KIND)), 1)
    d = {}; [d.update(r) for r in R]; np.savez_compressed(HERE+'/cache/cast.npz', **d)
