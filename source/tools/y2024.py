"""Dec 31, 2024, "Conjurors of Thunder": the great carved face, in pieces, and the gold-robed performers (docs/GAGS.md #17).  python y2024.py - MODELS_DIR
Face built at unit size (chin -1, crown top about 1.42), facing +Y; scaled 2.7 on export."""
from kit import *
S = 2.7
brow = lambda x: .13+.26*np.sin(np.clip(np.abs(x)/.62, 0, 1)*np.pi*.80)-.10*np.clip(np.abs(x)/.62-.6, 0, 1)
seam = lambda z: .075+.05*np.clip(.05-z, 0, 9)+.40*np.clip(-.02-z, 0, 9)**1.55              # where cheek meets centre: from beside the nose out to the jaw
def face0(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; m = np.stack([np.abs(x), y, z], -1)
    d = smin(ell(p, (0, 0, .28), (.62, .50, .70)), ell(p, (0, .05, -.45), (.43, .45, .56)), .22); d = smin(d, ell(m, (.31, .34, -.14), (.17, .13, .13)), .13)
    d = sub(d, ell(m, (.265, .52, .075), (.185, .15, .090)), .07); d = smin(d, ell(m, (.262, .345, .070), (.140, .105, .080)), .012)
    lid = np.sqrt(((m[..., 0]-.262)/.155)**2+((z-.070)/.088)**2); d = smin(d, np.maximum(np.maximum(abs(lid-1)*.09-.016, y-.475-.0*x), .30-y), .012)
    d = smin(d, cap(p, (0, .47, .17), (0, .655, -.175), .040, .062), .05); d = smin(d, ell(m, (.062, .565, -.205), (.046, .065, .040)), .025); d = sub(d, ell(m, (.032, .600, -.245), (.020, .035, .016)), .01)
    d = sub(d, cap(p, (0, .53, -.27), (0, .52, -.37), .016, .022), .03)
    d = smin(d, ell(m, (.070, .488, -.448), (.105, .055, .034)), .015); d = smin(d, ell(p, (0, .490, -.525), (.135, .060, .040)), .015); d = sub(d, ell(m, (.06, .555, -.485), (.150, .040, .0075)), .006)
    return smin(d, ell(p, (0, .40, -.80), (.155, .115, .105)), .07)
def ribs(p):                                                               # cap: palm-leaf ribs sweeping up and out from the bridge of the nose
    x, z = p[..., 0], p[..., 2]; a = np.arctan2(x, z-.02+.55*x*x); return np.abs(np.sin(a*15.5))**.6*np.clip((np.hypot(x, z-.10)-.02)*3, 0, 1)
def whole(p): f = face0(p); return np.where(p[..., 2] > brow(p[..., 0]), f-.030-.022*ribs(p), f)
def col(v):
    x, y, z = v.T; ax = abs(x); up = np.clip((z+.75)/1.5, 0, 1)[:, None]; c = np.array([.58, .25, .11])*(1-up)+np.array([.80, .47, .17])*up
    c = c*(1+.10*np.sin(x*9+z*13)*np.sin(z*7-x*5))[:, None]; cheek = np.exp(-((ax-.33)**2+(z+.16)**2)/.022)[:, None]; c = c*(1-cheek*.6)+np.array([.78, .33, .13])*cheek*.6
    cp = z > brow(x); rb_ = ribs(v)[:, None]; c = np.where(cp[:, None], np.array([.34, .09, .04])*(1-rb_)+np.array([.96, .62, .16])*rb_, c)
    e = ((ax-.262)/.142)**2+((z-.070)/.076)**2; s = (e < 1.75) & ~cp & (y > .2); c[s] = c[s]*.35+np.array([.20, .05, .10]); s = (e < .72) & (y > .28); c[s] = (.86, .84, .80); i = np.hypot(ax-.258, z-.070); c[(i < .064) & s] = (.04, .13, .92); c[(i < .070) & (i > .055) & s] = (.02, .03, .20); c[(i < .026) & s] = (.01, .01, .02); c[(np.hypot(ax-.243, z-.092) < .013) & s] = (1, 1, 1)
    l = (y > .40) & (((ax-.05)/.165)**2+((z+.485)/.075)**2 < 1) & (face0(v+np.array([0, .012, 0])) > .004); c[l] = (.62, .11, .07); c[(abs(z+.485) < .010) & (ax < .17) & (y > .40)] = (.12, .02, .02)
    c[face0(v) < -.030] = (.10, .035, .02); c[y < -.05] = (.12, .05, .03); return c
cutb = lambda p: -.02-p[..., 1]                                             # a mask: open at the back
def part(n, reg, lo, hi, tris): join(n, [move(solid(lambda p: np.maximum(np.maximum(whole(p), cutb(p)), reg(p)), lo, hi, .0125, tris, col), s=S)])
gap = .005; X = lambda p: p[..., 0]; Z = lambda p: p[..., 2]
part('cap', lambda p: (brow(X(p))-Z(p)+gap)*.7, (-.72, -.05, .05), (.72, .62, 1.06), 9000)
part('mid', lambda p: np.maximum(np.abs(X(p))-seam(Z(p))+gap, Z(p)-brow(X(p))+gap)*.6, (-.55, -.05, -1.02), (.55, .78, .42), 7500)
for s, n in ((1, 'right'), (-1, 'left')): part(n, lambda p, s=s: np.maximum(seam(Z(p))-X(p)*s+gap, Z(p)-brow(X(p))+gap)*.6, (0 if s > 0 else -.72, -.05, -1.0), (.72 if s > 0 else 0, .62, .46), 6000)
# the long gold blades that lie along the seams and flick out past the jaw
def blade(s):
    P = []
    for i in range(26):
        t = i/25; z = .04-t*.80; x = seam(np.array(z))+.0+.10*np.clip(t-.72, 0, 1)**1.2*2.6; y = None
        q = np.array([[float(x), yy, z] for yy in np.linspace(.75, .0, 300)]); f = face0(q); k = np.argmax(f < 0) if (f < 0).any() else 299; y = q[k, 1] if (f < 0).any() else P[-1][1]-.004; P.append((float(x), max(y, P[-1][1]-.035) if P else y, z))
    P = np.array(P)*[s, 1, 1]; w = .034*np.sin(np.clip(np.linspace(.12, 1.0, 26), 0, 1)*np.pi)**.6+.002; Q = np.stack([P+np.c_[-w, 0*w, -w*.4], P+np.c_[-w*.3, w*.95+.012, 0*w], P+np.c_[w*.6, w*.8+.010, 0*w], P+np.c_[w, 0*w, w*.4]], 1); return move(grid(Q, (.98, .72, .30)), s=S)
for s, n in ((1, 'bladeR'), (-1, 'bladeL')): join(n, [blade(s)])
# --- fan crown behind the head: ribs in a dish, honeycomb inside, a beaded rim; stepped fans at the ears
def crown():
    L = []; G1, G2, G3 = np.array([.96, .60, .15]), np.array([.55, .20, .06]), np.array([.16, .05, .03]); n = 46
    for i in range(n):
        a0 = np.radians(-104+208*i/n); a1 = np.radians(-104+208*(i+1)/n); r = np.linspace(.60, 1.13, 7); Q = np.zeros((7, 5, 3)); C = np.zeros((7, 5, 3))
        for j, rr in enumerate(r):
            for q, (u, h) in enumerate(((0, 0), (.26, .034), (.5, .052), (.74, .034), (1, 0))):
                a = a0+(a1-a0)*(.03+.94*u); rr2 = rr+(.022*(1-abs(u-.5)*2) if j == 6 else 0); Q[j, q] = (rr2*np.sin(a), -.24+.30*(rr-.6)**1.4+h, .24+rr2*np.cos(a)); C[j, q] = G1*(.75+.35*j/6) if q == 2 else G2 if q in (1, 3) else G3
        L.append(grid(Q, C)); a = (a0+a1)/2; L.append(lathe((1.145*np.sin(a), -.12, .24+1.145*np.cos(a)), [(0, -.03), (.022, -.014), (.022, .014), (0, .03)], (.99, .70, .24), 6))
    th = np.radians(np.linspace(-104, 104, 90)); rr = np.linspace(.04, .62, 22); Q = np.array([[(r*np.sin(a), -.24-.10*(1-(r/.62)**2)+.012*np.cos(r*62)*np.cos(a*r*46), .24+r*np.cos(a)) for a in th] for r in rr]); t = (np.cos(rr*62)[:, None]*np.cos(th[None]*rr[:, None]*46) > 0)[..., None]; L.append(grid(Q, np.where(t, [[[.72, .27, .07]]], [[[.50, .13, .04]]])))
    for s in (-1, 1):                                                      # ear fans: three stepped blocks of flat blades
        for b, (z0, x1, nb) in enumerate(((.20, 1.02, 5), (-.02, .95, 5), (-.22, .84, 4))):
            for i in range(nb): z = z0-i*.042; a = .10-.16*i/nb-.10*b; L.append(box((s*(.56+x1)/2, -.10-.02*b, z-(x1-.56)*.5*np.sin(-a)*.6), (x1-.56, .05, .030), (.93, .56, .14) if i % 2 else (.60, .22, .07), rot=R('y', s*a)))
    return [move(q, s=S) for q in L]
join('crown', crown())
# --- performers: floor-length saffron robe, pleated shoulder points, cape hung from the arms, small gold half mask with a halo
GO = (.84, .53, .07)
def halo(p): q = p-np.array([0, .02, 1.60]); r = np.hypot(q[..., 0], q[..., 2]-.035); return np.minimum(np.maximum(np.maximum(abs(q[..., 1]+.045)-.012, r-.215-.008*np.cos(np.arctan2(q[..., 0], q[..., 2])*26)), .085-r-np.clip(-q[..., 2], 0, 1)*4), np.maximum(np.maximum(ell(q, (0, -.004, .020), (.090, .110, .112)), .012-q[..., 2]), -.02-q[..., 1]))
HATS['halo'] = halo; WIDE.append('halo')
def points(p, d): m = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); return smin(d, np.maximum(cap(m, (.13, -.01, 1.36), (.30, -.05, 1.63), .085, .010), abs(p[..., 1]+.02)-.045), .02)
detail(.8); extra(points); performer('robe', GO, GO, .34, GO, (GO, .06), (.10, .06, .04), 'halo', (.95, .66, .20), (.05, .33, .022), GO); extra()
P = []
for s in (-1, 1):                                                         # cape: top edge pinned along the arm, hem free
    n, m = 15, 9; Q = np.zeros((n, m, 3)); U = np.zeros((n, m, 2))
    for i in range(n):
        u = i/(n-1); x = .14+.54*u
        for j in range(m): v = j/(m-1); Q[i, j] = (s*(x-.10*v*u), -.035-.05*v+.030*v*np.sin(u*17), 1.375-v*(1.16-.50*u)); U[i, j] = (s*min(max((x-.18)/.10, 0), 1)*(1-.45*v), min(max((x-.42)/.10, 0), 1)*(1-.45*v))
    P.append((Q.reshape(-1, 3), grid(Q, (0, 0, 0))[1], tuple(np.array(GO)*.96), U.reshape(-1, 2)))
join('cape', P)
save('y2024')
