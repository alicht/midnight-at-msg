"""The four members of Phish as respectful likenesses: head shapes, painted beard and lines, hair grown lock by lock, glasses, headset.
Modelled by eye from the study stills listed in docs/REFERENCES.md (no photo is used or stored). Used by cast.py (faces -> band_*.png) and people.py (figures)."""
import numpy as np
P_, T_, M_, F_ = 16, 17, 18, 19                                            # head numbers: Page, Trey, Mike, Fishman
WHO = dict(bandPage=P_, bandTrey=T_, bandMike=M_, bandFish=F_, cloneP=P_, cloneT=T_, cloneM=M_, cloneF=F_, bandP=P_, bandT=T_, bandM=M_, bandF=F_, spaceT=T_, spaceM=M_, riderPage=P_, riderTrey=T_, riderMike=M_, riderFish=F_)
two = lambda n, k: [(n % 'l', k), (n % 'r', k)]
C = {'caucasian': 1.}; E = 'expression/units/caucasian/'
smile = lambda k, o=0.: [(E+'mouth-corner-puller', min(k*1.25+.12, 1)), (E+'mouth-open', o)]+[(E+'eyebrows-%s-%s' % (s, q), v) for s in ('left', 'right') for q, v in (('inner-up', .40), ('up', .22))]+[(E+'eye-%s-opened-up' % s, .32) for s in ('left', 'right')]
HEADS = [
    ('male', C, smile(.62)+[('head/head-oval', .35), ('head/head-scale-vert-incr', .12), ('forehead/forehead-scale-vert-incr', .22), ('forehead/forehead-temple-decr', .2), ('nose/nose-scale-vert-incr', .25), ('nose/nose-width2-incr', .25), ('nose/nose-point-width-incr', .3), ('chin/chin-width-incr', .15), ('chin/chin-height-incr', .2), ('mouth/mouth-upperlip-volume-decr', .6), ('mouth/mouth-laugh-lines-out', .5)]+two('eyes/%s-eye-bag-incr', .5), 'middleage_lightskinned_male_diffuse', 3, .50),
    ('male', C, smile(.60, .16)+[('head/head-rectangular', .30), ('head/head-oval', .35), ('head/head-scale-vert-incr', .22), ('head/head-fat-decr', .12), ('nose/nose-scale-vert-incr', .34), ('nose/nose-scale-depth-incr', .22), ('nose/nose-point-down', .25), ('nose/nose-point-width-incr', .30), ('nose/nose-hump-incr', .15), ('chin/chin-height-incr', .30), ('chin/chin-width-decr', .15), ('mouth/mouth-upperlip-volume-decr', .75), ('mouth/mouth-lowerlip-volume-decr', .3), ('mouth/mouth-laugh-lines-out', .4)]+two('eyes/%s-eye-scale-decr', .35)+two('eyes/%s-eye-bag-incr', .5)+two('cheek/%s-cheek-inner-decr', .4), 'middleage_lightskinned_male_diffuse2', 5, .42),
    ('male', C, smile(.58)+[('head/head-rectangular', .65), ('head/head-fat-decr', .32), ('head/head-scale-vert-incr', .30), ('nose/nose-scale-vert-incr', .32), ('nose/nose-scale-depth-incr', .38), ('nose/nose-hump-incr', .48), ('nose/nose-width2-incr', .30), ('nose/nose-point-down', .18), ('chin/chin-prominent-incr', .35), ('chin/chin-cleft-incr', .4), ('chin/chin-height-incr', .35), ('mouth/mouth-upperlip-volume-decr', .4), ('mouth/mouth-laugh-lines-out', .4), ('eyebrows/eyebrows-trans-down', .12)]+two('cheek/%s-cheek-volume-decr', .22)+two('cheek/%s-cheek-bones-incr', .25)+two('eyes/%s-eye-bag-incr', .4), 'middleage_lightskinned_male_diffuse2', 8, .38),
    ('male', C, smile(.72)+[('head/head-round', .65), ('head/head-fat-incr', .55), ('head/head-scale-horiz-incr', .20), ('neck/neck-double-incr', .35), ('nose/nose-scale-horiz-incr', .25), ('nose/nose-point-up', .30), ('nose/nose-point-width-incr', .55), ('chin/chin-width-incr', .45), ('mouth/mouth-upperlip-volume-decr', .6), ('mouth/mouth-laugh-lines-out', .5)]+two('eyes/%s-eye-scale-decr', .40)+two('cheek/%s-cheek-volume-incr', .35), 'middleage_lightskinned_male_diffuse', 9, .35)]
SKIN = {P_: (.86, .65, .56), T_: (.90, .68, .58), M_: (.83, .62, .50), F_: (.88, .66, .56)}
HAIRC = {P_: (.47, .37, .30), T_: (.62, .44, .30), M_: (.54, .535, .53), F_: (.38, .29, .23)}
GREY = {P_: .40, T_: .30, M_: .35, F_: .30}
# hairline height above the eyes' level (metres from head centre) against angle from straight ahead (radians)
AN = [0, .30, .55, .80, 1.00, 1.25, 1.45, 1.70, 2.10, 2.60, 3.15]
LINE = {P_: [.30, .30, .20, .085, .050, .012, .000, .026, -.022, -.050, -.056], T_: [.076, .074, .068, .052, .034, .000, -.010, .020, -.030, -.058, -.064], M_: [.078, .080, .079, .060, .038, -.002, -.016, .020, -.030, -.058, -.064], F_: [.084, .092, .104, .082, .044, .006, -.004, .026, -.024, -.050, -.056]}
def paint(i, ratio, X, Z, A, mean, marks, eye, zm, zn):                            # beard, wrinkles and freckles, on the unrolled picture.  ratio = skin color / its mean
    n = len(A); g = np.random.default_rng(i); a = abs(A)[None]; ax = abs(X); hair = lin(np.array(HAIRC[i])); from scipy import ndimage as ndi
    dots = ndi.gaussian_filter(g.random((n, n)), .55); dots = np.clip((dots-.5)*5+.5, 0, 1); fur = ndi.gaussian_filter(g.random((n, n)), (2.6, .5)); fur = np.clip((fur-.5)*9+.5, 0, 1); s = lambda lo, hi, v: (lambda t: t*t*(3-2*t))(np.clip((v-lo)/(hi-lo), 0, 1))
    lip = s(1.12, 1.30, ratio[..., 0]/np.maximum(ratio[..., 1], .02))*(ax < .032)*(abs(Z-zm) < .016); jaw = s(-.030, -.050, Z-.62*np.maximum(ax-.030, 0)-.010)*s(1.42, 1.18, a)*(1-lip)*(1-eye); jaw *= s(-.132, -.112, Z)
    chin = jaw*np.maximum(s(.033, .024, ax+.003*np.sin(Z*400))*s(zm+.004, zm-.006, Z), .0); mous = s(.034, .024, ax+(zn-Z)*.2)*s(zn+.001, zn-.004, Z-.18*ax)*s(zm-.012, zm-.004, Z)*(1-lip)
    full, stub, col = {P_: (np.maximum(chin, mous*.8)*.55, .30, (.62, .58, .55)), T_: (np.maximum(np.maximum(jaw*.66, chin*.86), mous*.74), .30, (.73, .62, .52)), M_: (0*jaw, .20, (.50, .48, .47)), F_: (np.maximum(np.maximum(chin, mous*.8)*.62, jaw*.22), .36, (.50, .46, .43))}[i]; col = lin(np.array(col)); col = col+((lin(np.array([.80, .77, .73]))-col)*(s(-.066, -.095, Z)*fur)[..., None]+(lin(np.array([.66, .42, .27]))-col)*(mous*.6)[..., None] if i == T_ else 0)     # ginger at the lip, white at the chin
    k = np.clip(np.maximum(jaw, mous)*stub*(.35+1.1*dots)+full*(.55+.75*fur), 0, .93)[..., None]; ratio = ratio*(1-k)+(col/mean)*(.65+.7*fur[..., None])*k
    flush = np.exp(-(((ax-.040)/.016)**2+((Z+.028)/.016)**2))+.8*np.exp(-((ax/.012)**2+((Z+.026)/.012)**2)); ratio = ratio*(1+flush[..., None]*np.array([.10, -.07, -.06])*(1.5 if i in (T_, F_) else 1.))
    if i == T_: fr = np.clip((ndi.gaussian_filter(g.random((n, n)), 1.3)-.60)*26, 0, 1)*(ax < .055)*(Z < .05)*(Z > -.055); ratio = ratio*(1-.16*fr[..., None]*np.array([.4, .9, 1.]))
    for z0, w in ((.040, .0011), (.052, .0012), (.063, .0011)): ratio = ratio*(1-({P_: .09, T_: .10, M_: .07, F_: .04}[i]*np.exp(-((Z-z0-.004*np.sin(A[None]*3.2+z0*90))/w)**2)*s(.62, .30, a)*(1-eye))[..., None])       # forehead lines
    r = (ax-.0480)-(Z-.004)*0; crow = sum(np.exp(-((Z-.006-(ax-.046)*t)/.0009)**2) for t in (-.55, 0., .5))*s(.047, .051, ax)*s(.064, .056, ax); ratio = ratio*(1-.09*crow[..., None])
    if i == P_: q_ = (s(.028, .055, Z)*s(.45, .75, a))[..., None]*.92; ratio = ratio*(1-q_)+np.median(ratio[(Z > .03) & (Z < .05) & (a < .3)], 0)*q_
    scalp = s(-.004, .010, Z-np.interp(abs(A), AN, LINE[i])[None])*s(.0, .02, Z+.03)*(s(.030, .010, Z)*s(1.1, 1.5, a)*.6 if i == P_ else 1.); ratio = ratio*(1-scalp[..., None]*.75)+(hair/mean*.55)*scalp[..., None]*.75
    if i == P_: marks[..., 0] *= .62                                       # light brows behind the glasses
    if i == T_: marks[..., 0] *= .45
    if i == F_: marks[..., 0] *= .8
    return ratio, marks
def lin(c): c = np.asarray(c, float); return np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4)
U = lambda v: v/(np.linalg.norm(v, axis=-1, keepdims=True)+1e-9)
def hair(i, V, F, bvh, colour=None, share=1.):                                       # cards combed over the skull. V, F: skin in the figure's space; returns vertices, triangles, normals, color, (strip+u, v)
    from mathutils import Vector; g = np.random.default_rng(100+i); hd = np.array([0, .02, 1.60]); q = V[F].mean(1)-hd; ok = (q[:, 2] > -.075) & (np.hypot(q[:, 0], q[:, 1]) < .125); f = F[ok]; B = bvh(V, f); base = np.array(colour if colour is not None else HAIRC[i])
    # roots: even points on a ball thrown at the skull, kept where hair grows
    n = int((1650 if i == T_ else 1250 if i == M_ else 1000)*share); W_ = share**-.42; k = np.arange(n*2)+.5; ph = np.arccos(1-k/n); th = np.pi*(1+5**.5)*k; D = np.stack([np.sin(th)*np.sin(ph), np.cos(th)*np.sin(ph), np.cos(ph)], 1); D = D[D[:, 2] > -.75]; cen = np.array([0, .0, .025]); Vs, Fs, Ns, Cs, Us = [], [], [], [], []; o = 0
    for d0 in D:
        c = hd+cen; hit = B.ray_cast(Vector(c+d0*.3), Vector(-d0), .3)
        if hit[0] is None: continue
        r = np.array(hit[0]); nr = np.array(hit[1]); nr = nr if nr@d0 > 0 else -nr; p = r-hd; an = abs(np.arctan2(p[0], p[1])); top = p[2]; x = p[0]; sx = np.sign(x) if abs(x) > 1e-4 else 1.; h = np.interp(an, AN, LINE[i])+g.normal(0, .0022); wisp = False
        bare = i == P_ and top > .072+.012*np.clip((an-1.2)/1.5, 0, 1)+g.normal(0, .004)
        if bare and g.random() < .72*np.clip((top-.060)/.03, .5, 1)*(1.25-.35*np.clip(an/1.5, 0, 1)): continue
        if bare: wisp = p[1] < .075                                        # thin hair still combed over the crown
        if (bare and not wisp) or (not bare and top < h): continue
        if 1.38 < an < 1.86 and top < .030: continue                      # ears stay clear at the root
        side = np.clip((an-.6)/.7, 0, 1); back = np.clip((an-1.7)/.8, 0, 1); front = 1-side; up = np.clip((top-.085)/.03, 0, 1)
        if i == T_:                                                        # shaggy: falls from the crown on every side, fringe swept over the brow, ends at mid-ear and collar
            t = np.array([x*7+.35*sx*front, p[1]*6+.55*front+.15, -.2-.7*side]); L = g.uniform(.084, .104)*(1-.26*front*(1-.55*up))+.020*back*(1-up); lift = .20; grav = .16; off = g.uniform(.003, .021); w = g.uniform(.013, .021); part = np.sign(x+.018) or 1; t[0] += .9*part*(.35+up)*front; tw = .006
        elif i == M_:                                                      # thick and swept up and back from the forehead, sides brushed back
            t = np.array([x*2.2, -1.0, .35*front-.35*side-.4*back]); L = g.uniform(.044, .062)*(1-.50*side-.30*back)+.018*front; lift = .62*front*(1-up)+.26*up+.08; grav = .06+.05*back; off = (g.uniform(.003, .012)+.024*front+.014*up)*(1-.65*side); w = g.uniform(.011, .016); tw = .012
        elif i == P_:
            t = np.array([.10*sx, -1., -.62]); L = g.uniform(.030, .050) if not wisp else g.uniform(.05, .08); lift = .10; grav = .07; off = g.uniform(.002, .011) if not wisp else .0015; w = g.uniform(.008, .013); tw = .004
            if wisp: t = np.array([.25*sx, -1., .05]); lift = .05
        else:                                                              # short, thinning at the temples, combed forward and down
            t = np.array([x*3, .75*front+.1-.25*back, -.35*side-.6*back-.1]); L = g.uniform(.022, .034); lift = .14; grav = .02; off = g.uniform(.0010, .0070); w = g.uniform(.013, .019); tw = .004
        t = t+g.normal(0, .10, 3); t = U(t-nr*(t@nr)); d = U(t+nr*lift); m = 4; pts, nn = [r+nr*.0005], [nr]; pp = r.copy(); 
        for s in range(m):
            z = (s+1)/m; d = U(d+np.array([0, 0, -1.])*grav*(1+z)+g.normal(0, tw*4, 3)*np.array([1, 1, .3])); pp = pp+d*L/m; loc, nl, _, dist = B.find_nearest(Vector(pp)); loc, nl = np.array(loc), np.array(nl); nl = nl if nl@(loc-c) > 0 else -nl; need = off*np.sin(np.pi*min(z*.9+.12, 1))**.6+.0012; hgt = (pp-loc)@nl
            if hgt < need and pp[2] > 1.50: pp = pp+nl*(need-hgt); d = U(d-nl*min(d@nl, 0))
            elif hgt > need+.004 and pp[2] > 1.555: pp = pp-nl*(hgt-need-.004)*(.45 if i == M_ else .7)
            elif hgt < .003: pp = pp+nl*(.003-hgt)
            pts.append(pp.copy()); nn.append(U(nl*.6+(pp-c)/np.linalg.norm(pp-c)*.4))
        w *= W_; P = np.array(pts); N = np.array(nn); T = U(np.gradient(P, axis=0)); S = U(np.cross(T, N)); v = np.linspace(0, 1, m+1); wd = (w*(.62 if wisp else 1)*np.interp(v, [0, .25, .7, 1], [.85, 1, .9, .55]))[:, None]; strip = int(g.integers(0, 60)); tone = g.uniform(.95, 1.05); cc = base*tone
        cc = cc*(1-GREY[i]*.5)+(np.array([.60, .58, .56]) if i != T_ else np.array([.68, .56, .44]))*GREY[i]*.5*g.uniform(.6, 1.4)
        root = np.interp(v, [0, .35, 1], [.72, .95, 1.06])[:, None]*np.interp(off, [0, .02], [.86, 1.05]); cc = lin(np.clip(cc, 0, 1))[None]*root
        for e in (-1, 0, 1): Vs.append(P+S*wd*e*.5+N*(.0016 if e == 0 else 0)); Ns.append(U(N+S*e*.12)); Cs.append(cc); Us.append(np.c_[np.full(m+1, strip+.5+e*.494), v])
        q = np.arange(m); Fs += [np.stack([a+o, b+o, b_+o], 1) for j in (0, 1) for a, b, b_ in ((j*(m+1)+q, (j+1)*(m+1)+q, (j+1)*(m+1)+q+1), (j*(m+1)+q, (j+1)*(m+1)+q+1, j*(m+1)+q+1))]; o += 3*(m+1)
    print('hair', i, 'triangles', sum(map(len, Fs)), flush=True); return np.concatenate(Vs), np.concatenate(Fs), np.concatenate(Ns), np.concatenate(Cs), np.concatenate(Us)
# half width, half height, squareness, wire, colour, height, how far out: Page round dark frames, Trey thin wire, Fishman thin dark
RIMS = {P_: (.0252, .0212, 2.7, .0019, (.035, .03, .03), .002, 0.), T_: (.0238, .0178, 2.9, .00105, (.72, .66, .56), .000, 0.), F_: (.0250, .0165, 3.6, .0012, (.05, .045, .045), .002, 0.)}
def wearables(i, V, tube):                                                 # glasses, Fishman's headset microphone. V: skin vertices
    hd = np.array([0, .02, 1.60]); q = V-hd; out = []; fr = lambda x, z: q[(abs(q[:, 0]-x) < .008) & (abs(q[:, 2]-z) < .008) & (q[:, 1] > 0)][:, 1].max()
    if i in RIMS:
        a, b, p, r, col, cz, dy = RIMS[i]; nose = fr(0, -.006); y = max(nose-.011, fr(.031, .008)+.010, fr(.031, .026)+.001)+dy; th = np.linspace(0, 2*np.pi, 29); sq = lambda t: np.sign(t)*abs(t)**(2/p); top = cz+b*.45
        for s in (-1, 1):
            cx = s*.0325; P = np.stack([cx+a*sq(np.cos(th)), y-.010*(abs(cx+a*sq(np.cos(th)))/.06)**2, cz+b*sq(np.sin(th))], 1); out.append((*tube(P+hd, r, col, 0, 7),))
            ear = q[(s*q[:, 0] > .066) & (abs(q[:, 1]) < .03) & (abs(q[:, 2]-.004) < .02)]; ex = abs(ear[:, 0]).max()-.004 if len(ear) else .078
            out.append((*tube(np.array([[s*(.0325+a), y-.010, top], [s*(.0415+a), y-.016, top], [s*max(ex, .074), .030, .012], [s*ex, -.012, .010], [s*ex, -.026, -.010]])+hd, r*.95, col, 0, 6),))
        g_ = .0325-a; out.append((*tube(np.array([[-g_, y-.0005, top], [0, y+.001, top+.002], [g_, y-.0005, top]])+hd, r*.95, col, 0, 6),))
    if i == F_:
        x = abs(q[(abs(q[:, 1]) < .03) & (abs(q[:, 2]) < .02)][:, 0]).max(); out.append((*tube(np.array([[-x+.002, -.018, .020], [-x+.004, .010, .004], [-x+.010, .045, -.030], [-.045, .078, -.052], [-.026, .094, -.056]])+hd, .0014, (.02, .02, .02), 0, 6),)); out.append((*tube(np.array([[-.030, .091, -.055], [-.020, .097, -.056]])+hd, .0052, (.02, .02, .02), 0, 8),))
    return out
