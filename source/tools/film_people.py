"""Full-detail people for the pre-rendered film: real skin and cloth pictures, eyes, strand hair.   MH_DATA=... python film_people.py OUT.blend [quick]
Same CC0 MakeHuman source as the game (cast.py), but nothing is cut down. Collections: riders (4), crowd_* (variants for instancing), fg_* (heads and hands near the lens)."""
import sys, os, math, numpy as np, bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import cast as Ca
from cast import *
from scipy.spatial import cKDTree
D = Ca.D; OUTF = sys.argv[1]; bpy.ops.wm.read_factory_settings(use_empty=True); W = weights(); rng = np.random.default_rng(5)
SC = bpy.context.scene
def image(p, data=False):
    i = bpy.data.images.load(p, check_existing=True); i.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; return i
class Mat:                                                                 # tiny node builder
    def __init__(s, name): s.m = bpy.data.materials.new(name); s.t = s.m.node_tree; s.b = s.t.nodes['Principled BSDF']
    def n(s, k, **a):
        q = s.t.nodes.new('ShaderNode'+k)
        for x, v in a.items():
            if x[0] == '_': q.inputs[int(x[1:])].default_value = v
            else: setattr(q, x, v)
        return q
    def l(s, a, b): s.t.links.new(a, b)
    def set(s, **a):
        for k, v in a.items(): s.b.inputs[k.replace('_', ' ')].default_value = v
    def tex(s, p, data=False): return s.n('TexImage', image=image(p, data))
    def math(s, op, a, b=0.): q = s.n('Math', operation=op); [s.l(v, q.inputs[i]) if hasattr(v, 'is_output') else setattr(q.inputs[i], 'default_value', v) for i, v in enumerate((a, b))]; return q.outputs[0]
    def mix(s, f, a, b, mode='MIX'):
        q = s.n('Mix', data_type='RGBA', blend_type=mode)
        for i, v in ((0, f), (6, a), (7, b)): s.l(v, q.inputs[i]) if hasattr(v, 'is_output') else setattr(q.inputs[i], 'default_value', v if i == 0 else (*v, 1))
        return q.outputs[2]
_M = {}
def skin_mat(tex, tint=(1, 1, 1)):
    k = ('skin', tex, tint)
    if k in _M: return _M[k]
    m = Mat('skin'); t = m.tex(f'{D}/skins/textures/{tex}.png'); c = m.mix(1., t.outputs[0], tint, 'MULTIPLY'); m.l(c, m.b.inputs['Base Color'])
    m.set(Subsurface_Weight=.22, Subsurface_Scale=.012, Roughness=.46, Specular_IOR_Level=.45, Coat_Weight=.08, Coat_Roughness=.28); m.b.inputs['Subsurface Radius'].default_value = (1., .36, .18)
    co = m.n('TexCoord'); nz = m.n('TexNoise'); nz.inputs['Scale'].default_value = 520; nz.inputs['Detail'].default_value = 3; m.l(co.outputs['Object'], nz.inputs['Vector']); bp = m.n('Bump'); bp.inputs['Strength'].default_value = .18; bp.inputs['Distance'].default_value = .0006; m.l(nz.outputs[0], bp.inputs['Height']); m.l(bp.outputs[0], m.b.inputs['Normal'])
    n2 = m.n('TexNoise'); n2.inputs['Scale'].default_value = 60; m.l(co.outputs['Object'], n2.inputs['Vector']); m.l(m.math('ADD', m.math('MULTIPLY', n2.outputs[0], .22), .33), m.b.inputs['Roughness']); _M[k] = m.m; return m.m
def cloth_mat(suit_, part, col=None, pat=None, rough=.86):
    k = ('cloth', suit_, part, col, pat)
    if k in _M: return _M[k]
    nm = SUIT.get(suit_, suit_); p = f'{D}/clothes/{nm}/{nm}_'; m = Mat('cloth'); co = m.n('TexCoord'); t = m.tex(p+'diffuse.png'); base = t.outputs[0]
    oi = m.n('ObjectInfo')
    if col is not None:
        h = m.n('HueSaturation'); h.inputs['Color'].default_value = (*lin(np.array(col)), 1); base = h.outputs[0]
        if pat == 'any': wn = m.n('TexWhiteNoise', noise_dimensions='1D'); m.l(oi.outputs['Random'], wn.inputs['W']); cr = m.n('ValToRGB'); cr.color_ramp.interpolation = 'CONSTANT'; E = cr.color_ramp.elements; P = [(.02, .02, .025), (.05, .06, .10), (.30, .30, .30), (.02, .02, .02), (.22, .03, .03), (.04, .10, .20), (.5, .48, .44), (.03, .09, .05), (.42, .40, .38), (.03, .03, .05), (.35, .20, .06), (.10, .22, .24), (.04, .04, .04), (.40, .07, .05), (.10, .04, .14)]; E[0].color = (*P[0], 1); [setattr(E.new(i/len(P)), 'color', (*c, 1)) for i, c in enumerate(P[1:], 1) if i < len(P)]; m.l(wn.outputs[0], cr.inputs[0]); base = cr.outputs[0]
        if pat == 'ring':
            sx = m.n('SeparateXYZ'); m.l(co.outputs['Object'], sx.inputs[0]); an = m.math('MULTIPLY', m.math('ARCTAN2', sx.outputs[0], sx.outputs[1]), .16/.105); u = m.math('SUBTRACT', m.math('FRACT', an), .5); v = m.math('SUBTRACT', m.math('FRACT', m.math('DIVIDE', sx.outputs[2], .105)), .5); r = m.math('SQRT', m.math('ADD', m.math('MULTIPLY', u, u), m.math('MULTIPLY', v, v))); f = m.math('LESS_THAN', m.math('ABSOLUTE', m.math('SUBTRACT', r, .29)), .085); base = m.mix(f, base, tuple(lin(np.array([.72, .13, .12]))))
        if pat == 'dye':
            wv = m.n('TexWave', wave_type='RINGS', rings_direction='SPHERICAL'); wv.inputs['Scale'].default_value = 2.2; wv.inputs['Distortion'].default_value = 7; mp = m.n('Mapping'); mp.inputs['Location'].default_value = (0, .1, -.30); m.l(co.outputs['Object'], mp.inputs[0]); m.l(mp.outputs[0], wv.inputs[0]); cr = m.n('ValToRGB'); E = cr.color_ramp.elements; Q = [(.45, .04, .03), (.55, .25, .02), (.05, .22, .07), (.03, .07, .35), (.16, .03, .25)]; E[0].color = (*Q[0], 1); E[1].color = (*Q[4], 1); [setattr(E.new(i/4), 'color', (*Q[i], 1)) for i in (1, 2, 3)]; m.l(wv.outputs[1], cr.inputs[0]); hv = m.n('HueSaturation'); hv.inputs['Saturation'].default_value = .85; m.l(oi.outputs['Random'], hv.inputs['Hue']); m.l(cr.outputs[0], hv.inputs['Color']); base = hv.outputs[0]
        if pat == 'plaid':
            sx = m.n('SeparateXYZ'); m.l(co.outputs['Object'], sx.inputs[0]); g = lambda o, s: m.math('LESS_THAN', m.math('FRACT', m.math('MULTIPLY', o, s)), .42); base = m.mix(m.math('MULTIPLY', m.math('ADD', g(sx.outputs[0], 14.), g(sx.outputs[2], 14.)), .42), base, (.012, .012, .014))
    ao = m.tex(p+'ao.png'); base = m.mix(.75, base, ao.outputs[0], 'MULTIPLY')
    nz = m.n('TexNoise'); nz.inputs['Scale'].default_value = 9; nz.inputs['Detail'].default_value = 4; m.l(co.outputs['Object'], nz.inputs[0]); base = m.mix(.35, base, nz.outputs[1], 'OVERLAY') if part != 'low' else base; m.l(base, m.b.inputs['Base Color'])
    nt = m.tex(p+'normal.png', True); nn = m.n('NormalMap'); nn.inputs['Strength'].default_value = 1.; m.l(nt.outputs[0], nn.inputs['Color'])
    fold = m.n('TexNoise'); fold.inputs['Scale'].default_value = 7; fold.inputs['Detail'].default_value = 2.5; fold.inputs['Distortion'].default_value = 1.4; mp = m.n('Mapping'); mp.inputs['Scale'].default_value = (1.8, 1.8, .55); m.l(co.outputs['Object'], mp.inputs[0]); m.l(mp.outputs[0], fold.inputs[0]); b1 = m.n('Bump'); b1.inputs['Strength'].default_value = .55; b1.inputs['Distance'].default_value = .022; m.l(fold.outputs[0], b1.inputs['Height']); m.l(nn.outputs[0], b1.inputs['Normal'])
    wv = m.n('TexNoise'); wv.inputs['Scale'].default_value = 900; m.l(co.outputs['Object'], wv.inputs[0]); b2 = m.n('Bump'); b2.inputs['Strength'].default_value = .25; b2.inputs['Distance'].default_value = .0008; m.l(wv.outputs[0], b2.inputs['Height']); m.l(b1.outputs[0], b2.inputs['Normal']); m.l(b2.outputs[0], m.b.inputs['Normal'])
    m.set(Roughness=rough, Sheen_Weight=.25, Sheen_Roughness=.5, Specular_IOR_Level=.3); _M[k] = m.m; return m.m
def card_mat(hair, col):
    k = ('card', hair, col)
    if k in _M: return _M[k]
    p = [q for q in os.listdir(f'{D}/hair/{hair}') if q.endswith('_diffuse.png')][0]; m = Mat('card'); t = m.tex(f'{D}/hair/{hair}/{p}'); g = m.n('RGBToBW'); m.l(t.outputs[0], g.inputs[0]); r = m.n('MapRange'); r.inputs[2].default_value = .35; m.l(g.outputs[0], r.inputs[0]); r.inputs[4].default_value = 1.6; c = m.n('Mix', data_type='RGBA', blend_type='MULTIPLY'); c.inputs[0].default_value = 1; c.inputs[6].default_value = (*lin(np.array(col)), 1); m.l(r.outputs[0], c.inputs[7]); m.l(c.outputs[2], m.b.inputs['Base Color']); m.l(t.outputs[1], m.b.inputs['Alpha']); m.set(Roughness=.42, Specular_IOR_Level=.4); _M[k] = m.m; return m.m
def flat_mat(name, col, rough=.6, **a): k = ('flat', name); _M[k] = _M.get(k) or (lambda m: (m.set(Base_Color=(*lin(np.array(col)), 1), Roughness=rough, **a), m.m)[1])(Mat(name)); return _M[k]
def tex_mat(name, p, rough=.5, **a):
    k = ('tex', p)
    if k not in _M: m = Mat(name); t = m.tex(p); m.l(t.outputs[0], m.b.inputs['Base Color']); m.set(Roughness=rough, **a); _M[k] = m.m; name == 'eye' and m.l(t.outputs[1], m.b.inputs['Alpha'])
    return _M[k]
def hair_mat(col, grey=0.):
    k = ('hair', col, grey)
    if k not in _M:
        m = Mat('hair'); m.t.nodes.remove(m.b); h = m.t.nodes.new('ShaderNodeBsdfHairPrincipled'); h.parametrization = 'COLOR'; inf = m.n('HairInfo'); cc = m.n('ValToRGB'); E = cc.color_ramp.elements; c = lin(np.array(col)); E[0].color = (*(c*.55), 1); E[1].color = (*np.minimum(c*1.3, .9), 1); E[1].position = max(1-grey-.02, .05)
        if grey: e = E.new(min(1-grey+.02, .99)); e.color = (.55, .54, .52, 1)
        m.l(inf.outputs['Random'], cc.inputs[0]); m.l(cc.outputs[0], h.inputs['Color']); h.inputs['Roughness'].default_value = .32; h.inputs['Radial Roughness'].default_value = .4; m.l(h.outputs[0], m.t.nodes['Material Output'].inputs[0]); _M[k] = m.m
    return _M[k]
def build(name, parts, coll, sub=0):                                       # parts: (verts, faces, uv, uvfaces, material)
    V, F, U, MI, mats, n = [], [], [], [], [], 0
    for v, f, uv, fu, mt in parts:
        if mt not in mats: mats.append(mt)
        q, inv = np.unique(f, return_inverse=True); V.append(v[q]); F.append(inv.reshape(-1, 3)+n); U.append(uv[fu].reshape(-1, 2)); MI.append(np.full(len(f), mats.index(mt))); n += len(q)
    V, F, U, MI = map(np.concatenate, (V, F, U, MI)); me = bpy.data.meshes.new(name); me.from_pydata(V.tolist(), [], F.tolist()); me.uv_layers.new(name='UV').data.foreach_set('uv', U.astype(np.float32).ravel()); [me.materials.append(m) for m in mats]; me.polygons.foreach_set('material_index', MI.astype(np.int32)); me.polygons.foreach_set('use_smooth', np.ones(len(F), bool)); me.update()
    ob = bpy.data.objects.new(name, me); coll.objects.link(ob)
    if sub:                                                                # smooth once and keep the result: left to the renderer this fills the memory
        s = ob.modifiers.new('s', 'SUBSURF'); s.levels = s.render_levels = sub; e = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); ob.modifiers.clear(); ob.data = e
    return ob
def strands(name, P, kh, th, coll, col, grey=0., n=14000, length=.08, line=None, bald=None, comb=(0, -.5, -1.), wave=.0, clump=.6, r=.00006, lift=.012, seed=0, steps=11, spread=.35, wavef=60.):
    g = np.random.default_rng(seed); f = FC['body']; H = P*kh+th; c = H[f].mean(1); N = normals(H, FC['body']); a = np.arctan2(c[:, 0], c[:, 1]); a = abs(a); ln = np.interp(a, [0, .3, .55, .8, 1., 1.25, 1.45, 1.7, 2.1, 2.6, 3.15], line); ear = (abs(c[:, 0]) > .074) & (c[:, 1] < .01) & (c[:, 1] > -.045) & (c[:, 2] < .022)
    ok = (c[:, 2] > ln) & (c[:, 2] > -.12) & (c[:, 1] > -.2) & ~ear & (np.linalg.norm(c, axis=1) < .24); ok &= ~bald(c) if bald else True; ff = f[ok]; ar = np.linalg.norm(np.cross(H[ff[:, 1]]-H[ff[:, 0]], H[ff[:, 2]]-H[ff[:, 0]]), axis=1); i = g.choice(len(ff), n, p=ar/ar.sum()); b = g.dirichlet((1, 1, 1), n); R0 = (H[ff[i]]*b[..., None]).sum(1); n0 = (N[ff[i]]*b[..., None]).sum(1); n0 /= np.linalg.norm(n0, axis=1)[:, None]
    ks = np.unique(f[(H[f][..., 2] > -.16).all(1)]); T = cKDTree(H[ks]); Hk, Nk = H[ks], N[ks]; L = length(R0) if callable(length) else np.full(n, length); L = L*g.uniform(.72, 1.12, n); gi = g.choice(n, max(n//45, 8)); cl = cKDTree(R0[gi]).query(R0)[1]
    cd = comb(R0) if callable(comb) else np.tile(np.array(comb, float), (n, 1)); cd = cd+g.normal(0, spread, (len(gi), 3))[cl]*.6+g.normal(0, spread*.35, (n, 3)); cd /= np.linalg.norm(cd, axis=1)[:, None]; off = lift*g.uniform(.15, 1, n); p = R0-n0*.002; d = n0*.9+cd*.6; d /= np.linalg.norm(d, axis=1)[:, None]; X = [p]; st = L/(steps-1); ph = g.uniform(0, 7, len(gi))[cl]
    for s in range(1, steps):
        t = s/(steps-1); d = d*(.62)+cd*.38; d[:, 2] -= .10*t; d /= np.linalg.norm(d, axis=1)[:, None]; p = p+d*st[:, None]; dd, j = T.query(p); h = ((p-Hk[j])*Nk[j]).sum(1); need = off*min(1, s/2.5); push = np.maximum(need-h, 0); p = p+Nk[j]*np.minimum(push, .02)[:, None]; X.append(p)
    X = np.stack(X, 1); t = np.linspace(0, 1, steps)[None, :, None]; G = X[gi][cl]; X = X*(1-clump*t**1.5)+(G+(R0-R0[gi][cl])[:, None]*.45)*(clump*t**1.5)
    if wave: ax = np.cross(cd, n0); X = X+wave*t*(np.sin(t*L[:, None, None]*wavef*1.6+ph[:, None, None])*ax[:, None]+np.cos(t*L[:, None, None]*wavef*1.6+ph[:, None, None])*n0[:, None]*.7)
    X = (X-th)/kh; cu = bpy.data.hair_curves.new(name); cu.add_curves([steps]*n); cu.attributes['position'].data.foreach_set('vector', X.astype(np.float32).ravel()); ra = cu.attributes.new('radius', 'FLOAT', 'POINT'); ra.data.foreach_set('value', (np.tile(np.linspace(1, .25, steps), n)*r).astype(np.float32)); cu.materials.append(hair_mat(col, grey)); ob = bpy.data.objects.new(name, cu); coll.objects.link(ob); return ob
def person(name, coll, h, top, arms, spine=(0, 0, 0), leg=0, hair=None, hcol=(.2, .14, .1), age=None, weight=0., muscle=0., topcol=None, pat=None, low=None, seated=False, sub=0, skin=None, tint=(1, 1, 1), curls=None, sleeveless=False, eye='brown', headturn=(0, 0), legs=True):
    sex, race, ex, sk, _, ag = HEADS[h]; v = shape(sex, race, ag if age is None else age, weight, muscle, ex); m = met(v)
    S, J, Gm = pose(m, arms, spine, leg)
    if seated: S = sit(m, arms, S)
    if headturn != (0, 0):                                                 # turn the head after the body: blend by the head's own weight
        hw = sum(W[:, BI[b]] for b in BN if b == 'head' or b in HEADKIDS); piv = J['head']; Rh = rot([0, 0, 1], headturn[0])@rot([1, 0, 0], headturn[1]); S0 = S
        nk = W[:, [BI[b] for b in ('neck01', 'neck02', 'neck03') if b in BI]].sum(1); fw = np.clip(hw+nk*.5, 0, 1)
        def S(p, w): q = S0(p, w); k = np.clip(w[:, HI].sum(1)+w[:, NI].sum(1)*.5, 0, 1)[:, None]; return q*(1-k)+((q-piv)@Rh.T+piv)*k
    GW = lambda g: (lambda w: w/np.maximum(w.sum(1, keepdims=True), 1e-6))(np.clip((W[g.ref]*g.w[..., None]).sum(1), 0, None)); key = top; G, isup, lab, _ = suit(key) if key in SUIT else suit_(key); SH = Garment(D+'/clothes/shoes06/shoes06'); Ey = Garment(D+'/eyes/high-poly/high-poly'); P = S(m, W); cv = S(met(G.fit(v)), GW(G)); sv = S(met(SH.fit(v)), GW(SH)); ev = S(met(Ey.fit(v)), GW(Ey))
    hide = np.zeros(len(P), bool); hide[list(G.hide | SH.hide)] = True; up_ = isup[G.f[:, 0]]
    if sleeveless: rest = met(G.fit(v)); shx = abs(m[JV[RIG['bones']['upperarm01.L']['head']]].mean(0)[0]); cutv = np.abs(rest[:, 0]) > shx*1.02; dropf = up_ & cutv[G.f].any(1); hb = (np.abs(m[:, 0]) > shx*.80) & (m[:, 2] > J['upperarm01.L'][2]-.30); hide[hb] = False
    else: dropf = np.zeros(len(G.f), bool)
    f = FC['body']; keep = ~hide[f].all(1); parts = [(P, f[keep], UV0, FU['body'][keep], skin_mat(skin or sk, tint))]; nm = key
    q = up_ & ~dropf; parts.append((cv, G.f[q], G.uv, G.fu[q], cloth_mat(nm, 'up', topcol, pat))); q = ~up_
    if legs: parts.append((cv, G.f[q], G.uv, G.fu[q], cloth_mat(nm, 'low', low))); parts.append((sv, SH.f, SH.uv, SH.fu, tex_mat('shoe', D+'/clothes/shoes06/shoes06_diffuse.png')))
    parts.append((ev, Ey.f, Ey.uv, Ey.fu, tex_mat('eye', f'{D}/eyes/materials/{eye}_eye.png', .06)))
    kh, th = headfix(P)
    if hair: Hd = Garment(f'{D}/hair/{hair}/{hair}'); parts.append((S(met(Hd.fit(v)), GW(Hd)), Hd.f, Hd.uv, Hd.fu, card_mat(hair, hcol)))
    o = build(name, parts, coll, sub); o['J'] = {k.replace('.', '_'): list(map(float, q)) for k, q in J.items() if k.startswith(('wrist', 'head', 'upperleg01', 'finger3-1', 'finger2-1', 'finger5-1'))}; o['foot'] = float(sv[:, 2].min()); o['seat'] = float(P[(abs(P[:, 0]) < .2)][:, 2].min())
    # headfix assumes an upright, unturned head: undo the turn for the hair
    hs = []
    if curls:
        if headturn != (0, 0): Rh_ = rot([0, 0, 1], headturn[0])@rot([1, 0, 0], headturn[1]); piv = J['head']; P1 = (P-piv)@Rh_+piv
        else: P1 = P
        kh, th = headfix(P1)
        for q in curls:
            c = strands(name+'_hair', P1, kh, th, coll, **q)
            if headturn != (0, 0): a = c.data.attributes['position'].data; X = np.zeros(len(a)*3, np.float32); a.foreach_get('vector', X); X = ((X.reshape(-1, 3)-piv)@Rh_.T+piv).astype(np.float32); a.foreach_set('vector', X.ravel())
            c.parent = o; hs.append(c)
    return o
def kids(b): return [c for c in BN if PAR[c] == b]+[d for c in BN if PAR[c] == b for d in kids(c)]
HEADKIDS = kids('head'); HI = [BI[b] for b in ['head']+HEADKIDS]; NI = [BI[b] for b in ('neck02', 'neck03') if b in BI]
def suit_(nm): G = Garment(f'{D}/clothes/{nm}/{nm}'); l = comps(len(G.ref), G.f); z = G.fit(V0)[:, 1]; s = np.bincount(l); top = [k for k in range(len(s)) if z[l == k].min() > -5]; return G, np.isin(l, top), l, s
def C(n): c = bpy.data.collections.new(n); SC.collection.children.link(c); return c
FULL = [.076, .074, .068, .052, .034, .000, -.010, .020, -.030, -.058, -.064]
A = lambda s, u, f, h, t, st: ((s*u[0], u[1], u[2]), (s*f[0], f[1], f[2]), (s*h[0], h[1], h[2]), (s*t[0], t[1], t[2]), st)
if __name__ == '__main__':
    WHAT = sys.argv[2].split(',') if len(sys.argv) > 2 else ['riders', 'crowd', 'fg']
    if 'riders' in WHAT:
        c = C('riders'); L = Bd.LINE; back = lambda R: np.c_[R[:, 0]*3, -1-0*R[:, 0], .35-R[:, 2]*4]
        # Fishman, sleeveless ring dress, holding the mouth of a pale sack; Trey, dark jacket, souvenir dog; Mike, camera at his face; Page, dark blue shirt
        person('Fishman', c, 19, 'tee', (A(1, (.25, .55, -.8), (-.35, .9, .10), (-.4, .9, 0), (0, .1, 1), 'hold'), A(-1, (.25, .50, -.85), (-.42, .95, .15), (-.35, .9, .1), (0, .1, 1), 'hold')), (0, .28, 0), seated=True, sub=1, topcol=(.50, .55, .64), pat='ring', sleeveless=True, headturn=(-.35, -.25), curls=[dict(col=(.20, .13, .09), grey=.12, n=42000, length=.034, line=L[19], comb=back, lift=.007, clump=.35, r=.00005, seed=3)])
        person('Trey', c, 17, 'jacket', (A(1, (.35, .35, -.9), (-.55, .85, .25), (-.6, .8, .2), (0, .1, 1), 'hold'), A(-1, (.35, .35, -.9), (-.58, .82, .30), (-.6, .8, .2), (0, .1, 1), 'hold')), (.12, .10, 0), seated=True, sub=1, topcol=(.13, .14, .17), eye='bluegreen', headturn=(-.55, -.12), curls=[dict(col=(.60, .30, .13), grey=.10, n=42000, length=lambda R: np.where(R[:, 2] < .0, .075, .12), line=L[17], comb=lambda R: np.c_[R[:, 0]*3.5, np.where(R[:, 1] > .03, .35, -.45), -1.5+0*R[:, 0]], lift=.020, clump=.55, wave=.003, spread=.25, seed=1)])
        person('Mike', c, 18, 'male_casualsuit01', (A(1, (.55, .72, -.25), (-.62, .20, .85), (-.35, .4, .85), (-.4, -.2, .8), 'hold'), A(-1, (.55, .72, -.25), (-.66, .20, .85), (-.35, .4, .85), (-.4, -.2, .8), 'hold')), (-.05, .06, 0), seated=True, sub=1, topcol=(.17, .13, .13), headturn=(-.15, -.05), curls=[dict(col=(.42, .40, .38), grey=.55, n=40000, length=.055, line=L[18], comb=lambda R: np.c_[R[:, 0]*10, -.6+0*R[:, 0], -.25+R[:, 2]*6], lift=.026, clump=.72, wave=.0075, wavef=95., spread=.8, seed=2)])
        person('Page', c, 16, 'male_casualsuit01', (A(1, (.65, .30, -.75), (.10, .85, -.35), (.05, .95, -.3), (-1, .1, 0), 'relax'), A(-1, (.40, .40, -.8), (-.45, .85, .25), (-.4, .85, .2), (0, .1, 1), 'hold')), (-.05, .05, 0), seated=True, sub=1, topcol=(.10, .16, .33), headturn=(-.45, -.15), curls=[dict(col=(.24, .16, .11), grey=.15, n=24000, length=.036, line=L[16], comb=back, lift=.008, clump=.35, bald=lambda q: (q[:, 2] > .062) & (q[:, 1] > -.075), seed=4)])
    if 'crowd' in WHAT:
        poses = [(up(1), up(-1, .6)), (cl(1), cl(-1)), (up(1, .3), up(-1, .3)), (dn(1), fist(-1)), (up(1, .55), dn(-1)), (cam(1), cam(-1)), (hold(1), up(-1, .4)), (dn(1), dn(-1)), (pt(1), dn(-1)), (up(1, .2, 'fist'), up(-1, .7)), (hip(1), up(-1, .5)), (cam(1), up(-1, .8)), (dn(1), hold(-1)), (fist(1), fist(-1))]
        tops = [('tee', 'any'), ('tee', 'dye'), ('girl', 'any'), ('shirt', 'plaid'), ('jacket', 'any'), ('long', 'any'), ('male_casualsuit01', 'any'), ('male_casualsuit04', 'dye')]; n = int(os.environ.get('N', 28))
        for i in range(n):
            h = i % 16; fem = FEM[h]; t, p = tops[int(rng.integers(8))]; t = 'girl' if fem else 'tee' if t == 'girl' else t; hr = ['long01', 'bob02', 'ponytail01', 'bob01'][i % 4] if fem else ['short02', 'short03', 'short04', 'short01', 'afro01'][i % 5]; a, b = poses[i % len(poses)]
            person(f'crowd{i:02d}', C(f'crowd_{i:02d}'), h, t, (a, b), (float(rng.uniform(-.3, .3)), float(rng.uniform(-.08, .12)), 0), int(rng.choice([-1, 0, 1])), hair=hr, hcol=[(.10, .07, .05), (.22, .14, .09), (.36, .25, .15), (.06, .05, .05), (.50, .36, .20), (.42, .40, .39)][int(rng.integers(6))], weight=float(rng.uniform(-.3, .6)) if not fem else float(rng.uniform(-.4, .3)), topcol=(.2, .2, .2), pat=p, headturn=(float(rng.uniform(-.25, .25)), float(rng.uniform(0, .3))))
    if 'fg' in WHAT:
        lg = lambda R: np.c_[R[:, 0]*5, -.5+0*R[:, 0], -1.2+0*R[:, 0]]
        F = [(9, 'tee', (up(1, .25), cam(-1)), dict(col=(.22, .13, .08), n=45000, length=.10, line=FULL, comb=lg, lift=.03, clump=.6, wave=.006, spread=.6, seed=11)),
             (1, 'girl', (up(1, .35), up(-1, .45)), dict(col=(.42, .26, .13), n=70000, length=.36, line=FULL, comb=lg, lift=.022, clump=.6, wave=.004, steps=20, seed=12)),
             (8, 'shirt', (dn(1), up(-1, .3, 'fist')), dict(col=(.12, .09, .07), grey=.2, n=36000, length=.035, line=FULL, comb=lambda R: np.c_[R[:, 0]*6, .1+0*R[:, 0], -.4+0*R[:, 0]], lift=.012, clump=.4, seed=13)),
             (2, 'tee', (up(1, .3), dn(-1)), dict(col=(.05, .04, .035), n=52000, length=.045, line=FULL, comb=lambda R: R*9, lift=.04, clump=.75, wave=.008, wavef=160., spread=.8, seed=14))]
        for i, (h, t, a, cu) in enumerate(F): person(f'fg{i}', C(f'fg_{i}'), h, t, a, (.05*i, 0, 0), 0, topcol=[(.12, .12, .14), (.3, .1, .12), (.14, .2, .3), (.2, .2, .2)][i], pat=[None, None, 'plaid', 'dye'][i], curls=[cu], sub=1, headturn=(.0, .18))
    bpy.ops.wm.save_as_mainfile(filepath=OUTF); print('saved', OUTF, len(bpy.data.objects))
