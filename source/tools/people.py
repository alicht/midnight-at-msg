"""Crowd figures (original, generic) + game-weight hot dog.  python people.py HOTDOG_BLEND MODELS_DIR
Crowd vertex colour = mask: R skin, G shirt, B trousers, none = hair.  UV.x = arm sway weight.
Heads, torsos, legs, arms and hands come from the sculpted parts written by human.py (tools/cache/parts.npz).
Levels: near (6400 tris), mid (1000), far (130), tiny (44)."""
import sys, math, numpy as np, bpy
from skimage.measure import marching_cubes
SRC, OUT = sys.argv[1:3]
def smin(a, b, k): h = np.clip(.5+.5*(b-a)/k, 0, 1); return b*(1-h)+a*h-k*h*(1-h)
def cap(p, a, b, r0, r1):
    a, b = np.array(a, float), np.array(b, float); d = b-a; h = np.clip(((p-a)@d)/(d@d), 0, 1); return np.linalg.norm(p-a-h[..., None]*d, axis=-1)-(r0+(r1-r0)*h)
def ell(p, c, r): q = (p-np.array(c))/np.array(r); return (np.linalg.norm(q, axis=-1)-1)*min(r)
import os; from scipy.ndimage import map_coordinates, gaussian_filter
_B = {'head': ((-.108, -.150, -.205), .004), 'hand': ((-.090, -.110, -.050), .004), 'torso': ((-.25, -.20, .76), .008), 'legs': ((-.25, -.20, .02), .008), 'upper': ((.10, -.10, 1.27), .006), 'fore': ((.38, -.09, 1.31), .006)}; _G = {}
_Z = np.load(next(d+'/cache/parts.npz' for d in (os.path.dirname(os.path.abspath(sys.argv[0])), 'tools') if os.path.exists(d+'/cache/parts.npz')))
def G_(n, soft=0):                                                 # a sculpted part, optionally relaxed into cloth
    if (n, soft) not in _G: g = _Z[n].astype(np.float32); _G[n, soft] = gaussian_filter(g, soft) if soft else g
    return _G[n, soft]
def part_at(n, q, soft=0):                                         # its distance field at points q
    g = G_(n, soft); lo, h = _B[n.rstrip('0123456789').split('_')[0]]; i = (q-np.array(lo))/h; m = np.array(g.shape)-1.; c = np.clip(i, 0, m); return map_coordinates(g, np.moveaxis(c, -1, 0), order=1)+np.linalg.norm((i-c)*h, axis=-1)
def turn(s, d):                                                    # rotation taking the T-pose arm onto direction d, as in the shader
    a = np.array([s, 0., 0.]); b = np.array(d, float); b /= np.linalg.norm(b); x = np.cross(a, b); c = a@b; Kx = np.array([[0, -x[2], x[1]], [x[2], 0, -x[0]], [-x[1], x[0], 0]]); return np.eye(3)+Kx+Kx@Kx/max(1+c, .02)
def limb(p, a, b, s, n, x0, x1, grow=.004, soft=.8):               # upper arm or forearm between two joints
    a, b = np.array(a, float), np.array(b, float); L = np.linalg.norm(b-a); q = (p-a)@turn(s, b-a); u = q[..., 0]*s; q = np.stack([x0+u*(x1-x0)/L, q[..., 1], q[..., 2]+1.40], -1); e = np.clip(np.maximum(-.05-u, u-L-.03), 0, None); q[..., 0] = np.clip(q[..., 0], x0-.05, x1+.03); return part_at(n, q, soft)-grow+e
def armS(p, S0, e, w, s, sx='m', sleeve=0., k=.02):                # whole arm; sleeve = extra looseness of a short sleeve
    up = limb(p, S0, e, s, 'upper_'+sx, .185, .44)
    if sleeve: a, d = np.array(S0, float), np.array(e, float)-np.array(S0, float); t = ((p-a)@d)/(d@d); up = np.minimum(up, np.maximum(up-sleeve*np.clip(.15+t*1.3, 0, 1), (t-.52)*.25))
    return smin(up, limb(p, e, w, s, 'fore_'+sx, .44, .68), k)
def torsoS(p, sx='m', grow=.012, soft=1.6):                        # shirt over the sculpted torso, open at the neck
    f = .0040*np.sin(p[..., 2]*41+p[..., 0]*19)*np.sin(p[..., 0]*27+p[..., 1]*17)+.003*np.sin(p[..., 2]*88-p[..., 0]*35)*np.clip((1.15-p[..., 2])*4, 0, 1)
    side = abs(p[..., 0])-.168-.35*np.clip(1.30-p[..., 2], 0, 1); return np.maximum(-smin(-(part_at('torso_'+sx, p, soft)-grow+f), -side, .02), (p[..., 2]-1.462+.16*(p[..., 1]+.01))*.8)
def legsS(p, sx='m', grow=.012, soft=1.2):                         # trousers: loose below the knee, creased at knee and ankle
    z = p[..., 2]; f = .0035*np.sin(z*52+p[..., 0]*30)*np.clip(1.2-abs(z-.50)*4, .15, 1)+.004*np.sin(z*85+p[..., 1]*20)*np.clip((.24-z)*8, 0, 1); return np.maximum(part_at('legs_'+sx, p, soft)-grow-.010*np.clip((.55-z)*3, 0, 1)+f, .055-z)
def scalp(q, n, t=.014, cut=None):                                # hair thickness over the real skull, thinning to nothing at the hairline
    z = q[..., 2]; k = 1. if cut is None else np.clip(.30-cut/.034, 0, 1); return part_at(n, q, 1.2)-.0015-(t+.008*np.clip(z*9, 0, 1))*k
HEADN = 'head6'; FAR = np.full
def sub(a, b, k): return -smin(-a, b, k)                           # carve b out of a
def face(p, hd, n=None): return part_at(n or HEADN, p-hd)
def finger_hand(p, w, d, side, style):
    # w wrist, d direction of the hand, side = across the palm toward the thumb; the palm is mirrored for right hands (x > 0)
    d = np.array(d, float); d /= np.linalg.norm(d); side = np.array(side, float); side -= d*(side@d); side /= np.linalg.norm(side); w = np.array(w, float); palm = np.cross(d, side)*(-1 if w[0] > 0 else 1); q = p-w; return part_at('hand_'+style, np.stack([q@side, q@palm, q@d], -1))-.001
def piece(f, lo, hi, h, tris):
    ax = [np.arange(a, b+h, h) for a, b in zip(lo, hi)]; G = np.stack(np.meshgrid(*ax, indexing='ij'), -1); D = np.pad(f(G).astype(np.float32), 1, constant_values=.05)
    v, fc, *_ = marching_cubes(D, 0, spacing=(h,)*3); v = v+np.array(lo)-h
    fc = fc if np.einsum('ij,ij->i', v[fc[:, 0]], np.cross(v[fc[:, 1]]-v[fc[:, 0]], v[fc[:, 2]]-v[fc[:, 0]])).sum() > 0 or True else fc
    c = v.mean(0); vol = np.einsum('ij,ij->i', v[fc[:, 0]]-c, np.cross(v[fc[:, 1]]-c, v[fc[:, 2]]-c)).sum(); fc = fc if vol > 0 else fc[:, ::-1]
    me = bpy.data.meshes.new('p'); me.from_pydata(v.tolist(), [], fc.tolist()); ob = bpy.data.objects.new('p', me); bpy.context.scene.collection.objects.link(ob)
    if tris < len(fc): m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = tris/len(fc)
    me2 = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); me2.calc_loop_triangles(); v = np.array([q.co for q in me2.vertices]); fc = np.array([t.vertices[:] for t in me2.loop_triangles]); bpy.data.objects.remove(ob); return v, fc
def mesh(name, V, F, col, uv1, uv2=None):
    me = bpy.data.meshes.new(name); me.from_pydata(V.tolist(), [], F.tolist()); ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT').data.foreach_set('color', np.c_[col, np.ones(len(V))].astype(np.float32).ravel()); idx = np.zeros(len(me.loops), int); me.loops.foreach_get('vertex_index', idx)
    for n, u in (('UV', uv1), ('UV2', uv2)):
        if u is not None: u = np.c_[u[:, 0], 1-u[:, 1]]; me.uv_layers.new(name=n).data.foreach_set('uv', u[idx].astype(np.float32).ravel())   # the exporter flips V
    me.polygons.foreach_set('use_smooth', np.ones(len(me.polygons), bool)); print(name, len(F), flush=True); return ob
def merge(parts): V, F, T, o = [], [], [], 0; [(V.append(v), F.append(f+o), T.append(np.full(len(v), t)), o := o+len(v)) for t, v, f in parts]; return np.concatenate(V), np.concatenate(F), np.concatenate(T)
bpy.ops.wm.read_factory_settings(use_empty=True)
def cast_():                                                       # the audience, prepared by cast.py: detailed levels carry picture coordinates, distant ones a part mask
    Z = np.load(os.path.dirname(os.path.abspath(sys.argv[0]))+'/cache/cast.npz'); n = len([q for q in Z.files if q.startswith('near') and q.endswith('_v')]); M = np.array([(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), (0, 1, 1), (1, 0, 1), (0, 0, 0), (0, 1, 0)], float)
    for lev in ('near', 'mid', 'far', 'tiny'):
        for k in range(n):
            A, F = Z[f'{lev}{k}_v'], Z[f'{lev}{k}_f']; c = A[:, 10].astype(int); det = lev in ('near', 'mid'); C = np.stack([c/8, c*0, c*0], 1) if det else M[c]
            if not det: C[c == 1, 0] = .5+(k+1)/26
            ob = mesh(f'{lev}{k}', A[:, :3].astype(float), F, C, np.c_[A[:, 6], 1-A[:, 7]] if det else A[:, 8:10], A[:, 8:10] if det else None); ob.data.normals_split_custom_set_from_vertices((A[:, 3:6]/(np.linalg.norm(A[:, 3:6], axis=1)[:, None]+1e-9)).tolist())
cast_()
def lin(c): c = np.asarray(c, float); return np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4)
def cut(V, I, N, g):                                               # split triangles where g crosses zero, so a colour edge is a clean line
    V, N, I = list(map(tuple, V)), list(map(tuple, N)), I.tolist(); d = np.array(g(np.array(V)), float); d[abs(d) < .004] = 0; mid, out = {}, []
    def at(a, b):
        k = (min(a, b), max(a, b))
        if k not in mid: t = d[a]/(d[a]-d[b]); mid[k] = len(V); V.append(tuple(np.array(V[a])*(1-t)+np.array(V[b])*t)); N.append(tuple(np.array(N[a])*(1-t)+np.array(N[b])*t))
        return mid[k]
    for t in I:
        q = [d[i] for i in t]
        if min(q) >= 0 or max(q) <= 0: out.append(t); continue
        for r in range(3):
            a, b, c = t[r], t[(r+1) % 3], t[(r+2) % 3]
            if d[a]*d[b] < 0 and d[a]*d[c] < 0: x, y = at(a, b), at(a, c); out += [[a, x, y], [x, b, c], [x, c, y]]; break
            if d[a] == 0 and d[b]*d[c] < 0: x = at(b, c); out += [[a, b, x], [a, x, c]]; break
    return np.array(V), np.array(out), np.array(N)
HATS = {}; WIDE = ['sombrero']; TR = 1.0; FINE = 1.0; EXTRA = lambda p, d: d; PAINT = None          # hooks for the show scripts: hats, budget, additions to the torso, repainting
LOCKS = {'short02': 0, 'long01': 1, 'afro01': 2, 'ponytail01': 3, 'short01': 4, 'bob02': 5, 'short04': 6, 'short03': 7}                # order of hair_atlas.png
def performer(name, top, sleeve, slen, legs, boot, hair, hat=None, hatc=None, skirt=None, skirtc=None, longh=0, sash=None, skin=(.86, .64, .52), arms=None, seated=0, head=None, locks=None, shirt=None, weight=None, gear=None):
    # costume figure from a clothed MakeHuman body: T-pose rigged in the shader (UV.x signed arm weight, UV.y forearm weight), or a fixed playing pose
    import cast as Cz; near = lambda a, b: max(abs(np.array(a, float)-np.array(b, float))) < .03; seed = sum(ord(c)*(i*7+3) for i, c in enumerate(name)); band = name.startswith('band') or name in ('cloneT', 'cloneP', 'grandma', 'wolfe', 'green'); import band as Bd; who = Bd.WHO.get(name, 0); skin = Bd.SKIN.get(who, skin); hair = Bd.HAIRC[who] if who and (hair is None or not name.startswith('clone')) else hair; rich = 2.5 if who and TR == 1.0 else 1.5 if who and not name.startswith('clone') else 1.; fem = longh in (1, 2) and not band; dark = skin[0] < .60; own = hat in HATS
    hi = who if who else head if head is not None else (([3, 12] if dark else [7] if own else [1, 7, 10, 14, 5]) if fem else ([2, 11] if dark else [6] if own else [0, 6, 9, 4, 8, 15])); hi = hi if isinstance(hi, int) else hi[seed % len(hi)]
    lk = locks or (('ponytail01', 'long01') if longh == 2 else (('long01', 'ponytail01') if hat else ('bob02', 'long01', 'ponytail01')) if longh == 1 and fem else ('short03',) if longh == 1 and name.startswith(('band', 'clone', 'green')) else ('long01',) if longh == 1 else ('short04',) if longh == 3 else ('afro01',) if dark else ('short02', 'short04') if hat else ('short02', 'short03', 'short01')); lk = lk if isinstance(lk, str) else lk[(seed//3) % len(lk)]
    gar = shirt or ('girl' if fem and slen < .3 else 'tee' if slen < .3 else 'long'); bare = near(legs, skin) or bool(skirt); shoes = not near(boot[0], skin); bodyp = Cz.wear(hi, gar, lk, arms, bool(seated), shoes, bare, ((seed % 7)/7-.35)*.7 if weight is None else weight, 'cup' if arms else 'relax')
    import gear as Gr; moves = any(arms is p for p in Gr.PLAYING)
    if moves: print('joints', name, bodyp['joints'])
    hd = np.array([0, .02, 1.60]); hn = 'head6'
    def hatf(p):
        rr = np.hypot(p[..., 0], p[..., 1]+.005); z = p[..., 2]
        disc = lambda R, z0, h, up=0: np.maximum(rr-R, abs(z-z0-up*np.maximum(rr-.11, 0)**1.5)-h)
        if hat == 'sombrero': return smin(disc(.34, 1.67, .014, .9), ell(p, (0, -.005, 1.70), (.105, .115, .17)), .02)
        if hat == 'cowboy': return smin(np.maximum(np.sqrt((p[..., 0]/.19)**2+(p[..., 1]/.24)**2)-1, (abs(z-1.68-1.6*p[..., 0]**2)-.012)/.2)*.2, np.maximum(ell(p, (0, -.005, 1.73), (.10, .12, .13)), z-1.82), .02)
        if hat == 'alpine': return smin(disc(.15, 1.675, .012), np.maximum(ell(p, (0, -.005, 1.70), (.105, .12, .15)), z-1.82), .02)
        if hat in HATS: return HATS[hat](p)
        if hat == 'band': return np.maximum(ell(p, hd+[0, -.012, .028], (.106, .118, .13)), abs(z-1.655)-.026)
        if hat == 'flowers': return np.maximum(ell(p, hd+[0, -.012, .028], (.116, .128, .14)), abs(z-1.675)-.024)+.010*np.sin(np.arctan2(p[..., 1], p[..., 0])*13)
        return np.full(p.shape[:-1], 9.)
    Vs, Fs, Ns, Cs, A1, A2, Ks, o = [], [], [], [], [], [], [], 0; lsk, HF = lin(skin), (lambda v: 1.655-v[:, 2]) if hat in ('ballcap', 'knit') else (lambda v: hatf(v[:, None, None])[:, 0, 0])
    def add(kind, V, F, N, C, a1, a2):
        nonlocal o; Vs.append(V); Fs.append(F+o); Ns.append(N); Cs.append(np.broadcast_to(np.array(C, float), (len(V), 3)).copy()); A1.append(a1); A2.append(a2); Ks.append(np.full(len(V), kind)); o += len(V)
    def crisp(kind, V, I, N, C, a1, a2):                           # one colour to a triangle, so hems, cuffs and boot tops stay sharp
        _, code = np.unique(np.round(C, 4), axis=0, return_inverse=True); code = np.reshape(code, -1); fcode = near_(V, I, code); k = np.stack([I.reshape(-1), np.repeat(fcode, 3)], 1); _, i, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); vi = k[i, 0]; pal = np.array([C[code == q][0] for q in range(code.max()+1)]); add(kind, V[vi], np.reshape(inv, (-1, 3)), N[vi], pal[k[i, 1]], a1[vi], a2[vi])
    def near_(V, I, code):                                         # corners sitting on a cut belong to both sides: go with the corner furthest from any cut
        e = np.stack([abs(V[:, 2]-boot[1]-.05), abs(abs(V[:, 0])-.195), abs(np.minimum(np.linalg.norm(V-[.185, 0, 1.4], axis=1), np.linalg.norm(V-[-.185, 0, 1.4], axis=1))-slen)]).min(0); return code[I[np.arange(len(I)), e[I].argmax(1)]]
    def rig(V, leg):                                               # signed arm weight, forearm weight, leg weight
        x = np.abs(V[:, 0]); sh = np.minimum(np.linalg.norm(V-[.185, 0, 1.4], axis=1), np.linalg.norm(V-[-.185, 0, 1.4], axis=1)); on = (x > .15) & (V[:, 2] > 1.12) & (not arms); a = np.where(on, np.clip((sh-.01)/.10, 0, 1)*np.clip((x-.155)/.05, 0, 1), 0)*np.sign(V[:, 0]); return np.c_[a, np.where(on & (x > .3), np.clip((sh-.215)/.09, 0, 1), 0)], np.where(leg, np.clip((.96-V[:, 2])/.10, 0, 1), 0)*(not arms), sh
    from scipy.spatial import cKDTree
    for part, tris in (('skin', 1950+(500 if bare else 0)), ('top', 1250), ('low', 820), ('shoe', 260), ('hair', 1000)):
        if part not in bodyp: continue
        if part == 'hair' and who and not hat:
            hv = Bd.hair(who, bodyp['skin'][0], bodyp['skin'][1], Cz.bvh, hair if name.startswith('clone') or TR != 1.0 and name in ('bandP', 'bandT', 'bandF', 'bandM') and False else None, 1. if rich > 2 else .5 if rich > 1 else .28); add('hair', hv[0], hv[1], hv[2], hv[3], hv[4], np.c_[np.zeros(len(hv[0])), np.full(len(hv[0]), 10.)]); continue
        v, f, n = bodyp[part][:3]; uv, fu = bodyp[part][3:] if part == 'hair' else (np.zeros((len(v), 2)), np.zeros_like(f))
        if part == 'hair':
            if hat: q = HF(v) > .005 if hat not in ('ballcap', 'knit') else v[:, 2] < 1.655; f, fu = f[q[f].all(1)], fu[q[f].all(1)]
            if hat and own and len(f) and v[f].mean(1)[:, 2].max() < 1.60: f = f[:0]
            if lk == 'short04' and longh == 3: q = v[f].mean(1)[:, 2] < 1.655; f, fu = f[q], fu[q]
        if part == 'skin' and own: q = ~((HF(v)[f] < -.004).all(1)); f, fu = f[q], fu[q]
        if part == 'skin' and who: v = v-n*(.015*np.clip((1.452+.045*np.clip((abs(v[:, 0])-.070)/.015, 0, 1)-v[:, 2])/.012, 0, 1)*np.clip((v[:, 2]-.96)/.05, 0, 1)*np.clip((.195-abs(v[:, 0]))/.02, 0, 1))[:, None]     # keep skin under the shirt
        if len(f) < 8: continue
        V, I, U_ = Cz.decim(v, f, uv, fu, int(min(tris*TR**.7*rich, len(f)))); used = np.unique(f); N = n[used[cKDTree(v[used]).query(V)[1]]]
        if part == 'hair': k = np.concatenate([I.reshape(-1, 1), np.round(U_.reshape(-1, 2)*4096)], 1).astype(int); _, i, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); vi = I.reshape(-1)[i]; u = U_.reshape(-1, 2)[i]; add('hair', V[vi], inv.reshape(-1, 3), N[vi], lin(hair), np.c_[u[:, 0], 1-u[:, 1]], np.c_[np.zeros(len(vi)), np.full(len(vi), 2.+LOCKS[lk])]); continue
        reach = lambda v: np.minimum(np.linalg.norm(v-[.185, 0, 1.4], axis=1), np.linalg.norm(v-[-.185, 0, 1.4], axis=1))
        if part == 'low' and not near(boot[0], legs): V, I, N = cut(V, I, N, lambda v: v[:, 2]-boot[1]-.05)
        if part == 'top' and not near(sleeve, top): V, I, N = cut(V, I, N, lambda v: np.where(v[:, 2] > 1.10, abs(v[:, 0]), 0)-.195)
        if part == 'top' and slen < .5: V, I, N = cut(V, I, N, lambda v: np.where((abs(v[:, 0]) > .15) & (v[:, 2] > 1.10), reach(v)-slen, -1.))
        a, lw, sh = rig(V, part in ('low', 'shoe') or part == 'skin'); a = bodyp['armw'][part][used[cKDTree(v[used]).query(V)[1]]] if moves and part in ('skin', 'top') else a; z, x = V[:, 2], np.abs(V[:, 0])
        if part == 'top' and moves and slen > .3: q_ = (a[I][:, :, 1] < 1.18).any(1); I = I[q_]     # a cuff ends at the wrist
        if part == 'skin':
            hv = (z > 1.40) & (np.hypot(V[:, 0], V[:, 1]-.02) < .155) & (np.where(arms is not None, np.hypot(V[:, 0], V[:, 1]) < .14, x < .17)); lw = np.where(z < .97, lw, 0); C = np.tile(lsk, (len(V), 1)); C[(z < .95) & ~hv & (abs(a[:, 0]) < .05) & (x < .5) & (not near(legs, skin)) & (not arms or z < .8)] = lin(legs); crisp('skin', V, I, N, C, np.where(hv[:, None], 0, a), np.c_[np.where(hv, -(hi+1.), lw), hv*1.])
        elif part == 'top':
            C = np.tile(lin(top), (len(V), 1)); arm = (x > .195) & (z > 1.10); q = z[(x < .1)].min(); C[arm] = lin(sleeve); C[(sh > slen) & arm] = lsk
            if arms: d = np.minimum(*[np.linalg.norm(V-np.array(a_[0]), axis=1) for a_ in arms]); C[(d < .19) & (sh > .12)] = lin(sleeve) if slen > .3 else C[(d < .19) & (sh > .12)]
            if sash: C[(x < .2) & (abs(V[:, 0]*.9+(z-1.2)*.6) < .055)] = lin(sash)
            if skirt: s_ = np.clip((1.02-z)/.06, 0, 1)*.030; V = V-np.c_[V[:, :2]*0, 0*z]; r = np.hypot(V[:, 0], V[:, 1])+1e-6; V[:, :2] *= np.where(z < 1.05, np.minimum(1, (.150)/r), 1)[:, None]
            crisp('top', V, I, N, C, a, np.c_[lw*0, lw*0])
        elif part == 'low':
            b = z < boot[1]+.05
            if boot[1] > .12 and not arms: c = np.where(V[:, 0] > 0, 1, -1)*np.interp(z, [0, .5, .92], [.117, .108, .09]); k = np.interp(z, [boot[1]-.02, boot[1]+.05], [.80, 1.]); V[:, 0] = c+(V[:, 0]-c)*k; V[:, 1] = V[:, 1]*k
            C = np.where(b[:, None], lin(boot[0]), lin(legs)); crisp('low', V, I, N, C, a*0, np.c_[lw, lw*0])
        else: C = np.tile(lin(boot[0]), (len(V), 1)); C[z < .022] *= .5; add('shoe', V, I, N, C, a*0, np.c_[lw, lw*0])
    def extra_(kind, fn, lo, hi_, h, tris, col): V, F = piece(fn, lo, hi_, h, tris); N = Cz.normals(V, F); a, lw, sh = rig(V, False); add(kind, V, F, N, lin(col), a*(kind == 'extra'), np.c_[lw*0, lw*0])
    if hat in ('ballcap', 'knit'): V, F, _u = Cz.cap(Cz.bvh(bodyp['skin'][0]-hd, Cz.FC['body']), 1 if hat == 'ballcap' else 2); V = V+hd; lw = np.zeros(len(V)); add('hat', V, F, Cz.normals(V, F), lin(hatc), np.c_[lw, lw], np.c_[lw, lw+.5])
    elif hat: w = .37 if hat in WIDE else .27 if hat == 'cowboy' else .17; extra_('hat', lambda p: hatf(p), (-w, -w, 1.20 if own else 1.50), (w, w, 2.30 if own else 1.98), (.0105 if w > .2 else .0070)*min(FINE*1.2, 1), int((900 if own else 620)*TR), hatc or hair)
    if skirt:                                                      # cloth hung from the waist in soft pleats
        z0, R, ruf = skirt; n, m = 56, 10; th = np.arange(n)/n*2*np.pi; t = (np.arange(m)/(m-1))[:, None]; r = .160+(R-.160)*t**.8+(ruf*t+.005*t)*np.sin(th*11)+.007*t*np.sin(th*5+1); z = 1.02-(1.02-z0)*t+.006*t*np.sin(th*7); V = np.stack([r*np.cos(th), r*np.sin(th)/1.12, z+0*r], -1).reshape(-1, 3)
        F = np.array([q for i in range(m-1) for j in range(n) for a, b in [(i*n+j, i*n+(j+1) % n)] for q in ((a, a+n, b+n), (a, b+n, b))]); lw = np.zeros(len(V)); add('skirt', V, F, Cz.normals(V, F), lin(skirtc or legs), np.c_[lw, lw], np.c_[lw, lw+.25])
    t0 = lambda p: torsoS(p, 'm'); probe = np.stack(np.meshgrid(np.linspace(-.5, .5, 26), np.linspace(-.4, .4, 21), np.linspace(.5, 1.7, 31), indexing='ij'), -1); d0 = t0(probe); d1 = EXTRA(probe, d0)
    if (d1 < d0-.02).any(): extra_('extra', lambda p: (lambda a, b: np.maximum(b, b-a+.004))(t0(p), EXTRA(p, t0(p))), (-.70, -.46, .50), (.70, .40, 1.80), .013, int(900*TR), top)
    if who:
        for v, f, c, m_ in Bd.wearables(who, bodyp['skin'][0], Gr.tube): add('gear', v, f, Cz.normals(v, f), lin(c), np.zeros((len(v), 2)), np.tile([0., .85 if who in (Bd.P_, Bd.T_) else .70], (len(v), 1)))
    if gear:                                                       # things in the hands move with the body: UV2.y .70 plain, .75 / .80 wood, .85 chrome
        for v, f, c, m_, *sd_ in (gear(bodyp['top'][0]) if callable(gear) else gear): add('gear', v, f, Cz.normals(v, f), lin(c), np.tile([float(sd_[0]), 2.] if sd_ else [0., 0.], (len(v), 1)), np.tile([0., .70+.05*m_], (len(v), 1)))
    V, F, N, C, a1, a2, T = [np.concatenate(q) for q in (Vs, Fs, Ns, Cs, A1, A2, Ks)]
    if skirt and skirt[2] > 0 and skirtc and getattr(performer, 'apron', True): C[(T == 'skirt') & (V[:, 1] > .10) & (abs(V[:, 0]) < .09)] = lin(np.minimum(np.array(skirtc)*.3+.68, 1))   # apron
    if PAINT: C = PAINT(name, V, C)
    ob = mesh(name, V, F, C, a1, a2); ob.data.normals_split_custom_set_from_vertices((N/(np.linalg.norm(N, axis=1)[:, None]+1e-9)).tolist()); return ob
W, K, SK = (.93, .92, .88), (.06, .06, .07), (.52, .34, .24); Y = (.86, .70, .34)
performer('cos0', (.07, .36, .16), W, .22, (.85, .82, .78), ((.80, .74, .62), .10), Y, 'flowers', (.85, .45, .50), (.62, .34, .025), (.92, .48, .06), 2)            # dirndl
performer('cos1', (.06, .42, .18), W, 9, (.06, .40, .17), (K, .42), (.35, .22, .12), 'alpine', (.42, .46, .44), sash=(.75, .06, .07))                         # green lederhosen, red tie
performer('cos2', K, K, 9, K, (K, .15), (.05, .04, .04), 'sombrero', (.10, .09, .09), sash=(.78, .08, .08))                                               # mariachi
performer('cos3', (.72, .07, .10), (.72, .07, .10), .04, SK, (SK, .10), (.04, .03, .03), None, None, (.55, .30, 0), (.70, .06, .09), skin=SK)                # red wrap
performer('cos4', (.80, .80, .84), (.80, .80, .84), 9, (.05, .66, .66), (W, .36), Y, 'band', (.85, .45, .70), longh=1)                                       # ski jacket, teal tights
performer('cos5', (.45, .26, .14), (.86, .64, .52), 0, (.80, .58, .45), ((.80, .58, .45), .06), (.10, .06, .04), 'flowers', (.85, .25, .30), (.42, .30, .03), (.72, .60, .32), 1)  # grass skirt
performer('cos6', (.78, .10, .06), W, 9, (.14, .20, .38), ((.30, .16, .08), .34), (.25, .15, .08), 'cowboy', W)                                            # cowboy
performer('cos7', (.05, .33, .17), (.05, .33, .17), 9, (.05, .33, .17), (K, .06), (.07, .04, .03), None, None, (.05, .42, .02), (.04, .30, .15), 1)           # green gown
performer('cos8', (.92, .20, .52), (.92, .20, .52), 9, (.92, .20, .52), (Y, .06), (.05, .03, .03), None, None, (.08, .25, 0), (.90, .24, .55), 1, sash=(.92, .74, .25), skin=(.62, .40, .28))  # pink and gold
performer('cos9', W, W, 9, K, (W, .42), (.28, .18, .10), 'alpine', K, sash=(.70, .06, .07))                                                                # black lederhosen
GO = (.80, .80, .78)
performer('golfer', GO, GO, .20, GO, (GO, .06), (.16, .10, .06), 'ballcap', GO, weight=.15)                                                           # 2010s golf cart riders: polo, plaid and socks are drawn in dancer.gdshader
performer('sailor', (.50, .10, .14), (.50, .10, .14), 9, K, (K, .20), (.10, .07, .05), 'knit', K, weight=.1)                                            # deckhands
import gear as Gr; play, playB, sticks, keys = Gr.PLAYING
Bk = (.07, .07, .08)
performer('bandPage', (.15, .16, .20), (.15, .16, .20), .26, (.06, .06, .07), (K, .1), None, arms=keys, shirt='shirt', weight=-.05)
performer('bandTrey', (.25, .29, .40), (.25, .29, .40), 9, (.17, .22, .34), (Bk, .1), None, arms=play, shirt='long', weight=-.05, gear=lambda b: Gr.instrument('guitar', (.74, .43, .16))+[Gr.strap('guitar', b)])
performer('bandMike', (.40, .41, .44), (.40, .41, .44), .26, (.16, .16, .19), (Bk, .1), None, arms=playB, shirt='tee', weight=-.30, gear=lambda b: Gr.instrument('bass', (.13, .13, .15))+[Gr.strap('bass', b)])
performer('bandFish', (.50, .54, .62), (.50, .54, .62), .05, (.5, .54, .62), (K, .1), None, arms=sticks, seated=1, shirt='tee', weight=.32, gear=Gr.sticks_(sticks))
bpy.ops.export_scene.gltf(filepath=OUT+'/crowd.glb', export_materials='NONE', export_vertex_color='ACTIVE')
if SRC == '-': sys.exit(0)                                         # figures only
bpy.ops.wm.open_mainfile(filepath=SRC); tot = 0
for o in [o for o in bpy.data.objects if o.name.startswith(('Rider', 'Hands', 'Legs', 'Hair', 'Mini', 'Sack'))]: bpy.data.objects.remove(o)      # the riders are made by riders.py now
R = {'Bun': .13, 'Frank': .2, 'Lettuce': .3, 'Mustard': .5}
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    r = R.get(o.name, .5 if o.name.startswith('Mini') else .16 if len(o.data.polygons) > 3000 else 1)
    if r < 1:
        m = o.modifiers.new('d', 'DECIMATE'); m.ratio = r; me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); o.modifiers.clear(); o.data = me
    tot += sum(len(p.vertices)-2 for p in o.data.polygons)
print('hotdog tris', tot); bpy.ops.export_scene.gltf(filepath=OUT+'/hotdog.glb', export_vertex_color='MATERIAL')
