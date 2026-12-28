"""Things the band holds: guitar, bass, drumsticks, and what the hot dog riders carried.  Drawn by us after study stills listed in docs/REFERENCES.md; no maker's marks.
Every part is (vertices, triangles, colour 0..1, material): 0 plain, 1 wood along the neck, 2 wood along x, 3 chrome.  Space: a figure facing +Y, Z up, metres."""
import numpy as np
from scipy.interpolate import CubicSpline
from scipy.spatial import Delaunay, ConvexHull, cKDTree
U = lambda v: np.array(v, float)/np.linalg.norm(v)
ANG = np.radians(27); u_ = U((-np.cos(ANG), .12, np.sin(ANG))); n_ = np.array([.05, 1., .10]); n_ = U(n_-u_*(n_@u_)); w_ = np.cross(n_, u_)                # along the neck, out of the face, up across the body
O6, O4 = np.array([.075, .185, 1.045]), np.array([.105, .180, 1.030])
def bx(c, s, col, m=0):
    c, s = np.array(c, float), np.array(s, float)/2; v, f = [], []
    for ax in range(3):
        for sg in (-1, 1):
            o = np.zeros(3); o[ax] = sg*s[ax]; a = np.zeros(3); a[(ax+1) % 3] = s[(ax+1) % 3]; b = np.zeros(3); b[(ax+2) % 3] = s[(ax+2) % 3]; k = len(v); v += [o-a-b, o+a-b, o+a+b, o-a+b]; f += [(k, k+1, k+2), (k, k+2, k+3)] if sg > 0 else [(k, k+2, k+1), (k, k+3, k+2)]
    return np.array(v)+c, np.array(f), col, m
def tube(P, r, col, m=0, k=10):                                            # rounded rod through points, radius per point
    P = np.array(P, float); r = np.broadcast_to(np.array(r, float), len(P)); T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1)[:, None]; a = np.cross(T, U((.31, .22, .92))); a /= np.linalg.norm(a, axis=1)[:, None]; b = np.cross(T, a); th = np.arange(k)/k*2*np.pi
    V = (P[:, None]+r[:, None, None]*(np.cos(th)[None, :, None]*a[:, None]+np.sin(th)[None, :, None]*b[:, None])).reshape(-1, 3); n = len(P); F = [q for i in range(n-1) for j in range(k) for q in ((i*k+j, i*k+(j+1) % k, (i+1)*k+(j+1) % k), (i*k+j, (i+1)*k+(j+1) % k, (i+1)*k+j))]
    V = np.r_[V, P[[0, -1]]]; F += [(n*k, (j+1) % k, j) for j in range(k)]+[(n*k+1, (n-1)*k+j, (n-1)*k+(j+1) % k) for j in range(k)]; return V, np.array(F), col, m
def curve(P, n):
    P = np.array(P, float); P = np.r_[P, P[:1]]; t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1)**.6)]; return CubicSpline(t, P, bc_type='periodic')(np.linspace(0, t[-1], n, endpoint=False))
def inside(q, C): x, y = q[:, 0, None], q[:, 1, None]; a, b = C, np.roll(C, -1, 0); c = (a[:, 1] > y) != (b[:, 1] > y); X = (b[:, 0]-a[:, 0])*(y-a[:, 1])/np.where(b[:, 1] == a[:, 1], 1e-9, b[:, 1]-a[:, 1])+a[:, 0]; return (c & (x < X)).sum(1) % 2 == 1
def plate(C, z0, z1, bev, arch, col, m, cell=.022):                        # solid cut to an outline, rounded edge, gently arched top
    n = len(C); T = np.roll(C, -1, 0)-np.roll(C, 1, 0); T /= np.linalg.norm(T, axis=1)[:, None]; N = np.c_[T[:, 1], -T[:, 0]]; N *= -1 if inside(C[:1]+N[:1]*.002, C)[0] else 1; L = lambda o, z: np.c_[C-N*o, np.full(n, z)]
    R = [L(bev, z0), L(bev*.3, z0+bev*.3), L(0, z0+bev), L(0, z1-bev), L(bev*.3, z1-bev*.3), L(bev, z1)]; V = np.concatenate(R); F = [q for i in range(5) for j in range(n) for a, b in [(i*n+j, i*n+(j+1) % n)] for q in ((a, b, b+n), (a, b+n, a+n))]
    I = C-N*bev; g = np.stack(np.meshgrid(np.arange(C[:, 0].min(), C[:, 0].max(), cell), np.arange(C[:, 1].min(), C[:, 1].max(), cell)), -1).reshape(-1, 2); tr = cKDTree(I); g = g[inside(g, I) & (tr.query(g)[0] > cell*.5)]; Q = np.r_[I, g]; D = Delaunay(Q).simplices; D = D[inside(Q[D].mean(1), I)]
    a = Q[D]; x, y = a[:, 1]-a[:, 0], a[:, 2]-a[:, 0]; s = x[:, 0]*y[:, 1]-x[:, 1]*y[:, 0]; D = np.where(s[:, None] > 0, D, D[:, ::-1]); hz = arch*(1-np.exp(-tr.query(Q)[0]/.03)); o = len(V); V = np.r_[V, np.c_[Q, z1+hz], np.c_[Q, np.full(len(Q), z0)]]; F = np.r_[np.array(F), D+o, D[:, ::-1]+o+len(Q)]
    vol = np.einsum('ij,ij->i', V[F[:5*2*n, 0]]-V.mean(0), np.cross(V[F[:5*2*n, 1]]-V.mean(0), V[F[:5*2*n, 2]]-V.mean(0))).sum()
    if vol < 0: F[:5*2*n] = F[:5*2*n, ::-1]
    return (V, F, col, m), lambda q: z1+np.where(inside(np.atleast_2d(q), I), arch*(1-np.exp(-tr.query(np.atleast_2d(q))[0]/.03)), 0)
SIX = [(-.250, 0), (-.236, .090), (-.175, .158), (-.095, .160), (-.020, .128), (.045, .124), (.110, .142), (.165, .142), (.212, .108), (.190, .092), (.145, .075), (.118, .042), (.112, 0), (.118, -.040), (.138, -.066), (.172, -.088), (.180, -.112), (.130, -.140), (.055, -.128), (-.015, -.124), (-.090, -.160), (-.180, -.162), (-.238, -.092)]
FOUR = [(-.265, .010), (-.250, .080), (-.190, .128), (-.110, .124), (-.030, .098), (.050, .102), (.130, .128), (.200, .136), (.262, .112), (.230, .092), (.170, .070), (.125, .040), (.118, 0), (.124, -.040), (.150, -.070), (.186, -.096), (.180, -.122), (.120, -.128), (.040, -.104), (-.030, -.106), (-.110, -.146), (-.190, -.150), (-.248, -.080)]
def instrument(kind, wood, tinted=False):
    six = kind == 'guitar'; L = []; dark, pale, CH, BK, pearl = (.12, .08, .06), (.80, .64, .42), (.80, .81, .84), (.03, .03, .032), (.86, .84, .78); C = curve(SIX if six else FOUR, 84); br, sc = (-.100, .648) if six else (-.175, .820); nut = br+sc
    P, top = plate(C, -.024, .020, .007, .010 if six else .005, wood, 0 if tinted else 1); L.append(P); at = lambda s, t: float(top((s, t))[0]); z = at(0, 0); fb = z+.012
    wd = lambda s: np.interp(s, [.05, nut], [.057, .043] if six else [.070, .046]); s0 = .075 if six else .06
    ss = np.linspace(s0+.02, nut, 9); V = []; F = []                        # neck: flat fingerboard over a rounded back
    prof = [(-.5, 1.), (.5, 1.), (.5, .35), (.36, -.25), (0, -.55), (-.36, -.25), (-.5, .35)]; k = len(prof)
    V = np.array([(s, a*wd(s), fb-.012+b*.012) for s in ss for a, b in prof]); F = [q for i in range(8) for j in range(k) for a, b in [(i*k+j, i*k+(j+1) % k)] for q in ((a, a+k, b+k), (a, b+k, b))]; L.append((V, np.array(F), (.40, .24, .13), 1))
    V = np.array([(s, a*wd(s), fb+b) for s in (s0, nut) for a, b in ((-.5, .0045), (.5, .0045), (.5, -.003), (-.5, -.003))]); L.append((V[[0, 1, 5, 4, 1, 2, 6, 5, 3, 0, 4, 7]], np.array([q for i in (0, 4, 8) for q in ((i, i+2, i+1), (i, i+3, i+2))]), dark, 0))
    for i in range(1, 23):
        s = nut-sc*(1-2**(-i/12))
        if s > s0+.004: L.append(bx((s, 0, fb+.0052), (.0022, wd(s)*.98, .0014), CH, 3))
        if i in (3, 5, 7, 9, 12, 15) and s > s0: L.append(bx((s+sc*2**(-i/12)*.029, 0, fb+.0048), (.007, .009, .0008), pearl))
    n = 6 if six else 5; H = [(0, -.022), (.030, -.030), (.075, -.036), (.150, -.030), (.178, -.004), (.165, .022), (.080, .034), (.022, .034), (0, .022)]; hd, _ = plate(curve(np.array(H)*(1 if six else 1.12), 26), -.008, .007, .003, 0, pale if not tinted and six else wood, 1 if not tinted else 0, .03); v = hd[0].copy(); v[:, 2] -= v[:, 0]*.12; L.append((v+[nut, 0, fb-.004], *hd[1:])); L.append(bx((nut, 0, fb+.005), (.005, wd(nut), .007), pearl))
    for i in range(n):                                                     # tuners along one edge, strings to them
        a = .030+i*(.024 if six else .030); side = 1 if six or i < 3 else -1; a = a if six or i < 3 else .045+(i-3)*.032; p = np.array([nut+a, side*.018, fb+.004-a*.12]); L += [tube([p-[0, 0, .006], p+[0, 0, .010]], .0042, CH, 3, 6), bx(p+[0, side*.026, -.008], (.010, .020 if six else .026, .007 if six else .016), CH, 3)]
        e = (i/(n-1)-.5); hb = at(br, 0)+.014; A, B = np.array([br, -e*(.052 if six else .064), hb]), np.array([nut, -e*wd(nut)*.82, fb+.0085]); r = .0010 if six else .0014; T = np.array([(-.185 if six else br-.02), A[1]*.9, hb-.006])
        for q0, q1 in ((T, A), (A, B), (B, p+[0, 0, .008])): L.append(tube([q0, q1], r, (.86, .84, .78), 3, 3))
    if six:
        for s in (.052, -.045): L += [bx((s, 0, at(s, 0)+.004), (.042, .076, .012), CH, 3), bx((s, 0, at(s, 0)+.001), (.048, .090, .006), BK)]
        L += [bx((br, 0, at(br, 0)+.006), (.013, .086, .014), CH, 3)]; q = np.array([(-.246, -.018), (-.246, .018), (-.178, .038), (-.170, 0), (-.178, -.038)]); tp, _ = plate(curve(q, 22), 0, .010, .003, 0, dark, 0, .03); L.append((tp[0]+[0, 0, at(-.21, 0)-.002], *tp[1:]))
        for sg in (1, -1):                                                 # f-holes: an S with a round eye at each end
            t = np.linspace(-1, 1, 23); a, b = -.040+.058*t, sg*(.092+.013*np.sin(t*2.6)); wi = .0018+.0050*(1-t**2)+0*t; N = np.c_[-np.gradient(b), np.gradient(a)]; N /= np.linalg.norm(N, axis=1)[:, None]; Q = np.concatenate([np.c_[a, b]+N*wi[:, None], np.c_[a, b]-N*wi[:, None]]); m = len(t); L.append((np.c_[Q, top(Q)+.0016], np.array([q for i in range(m-1) for q in ((i, i+m, i+m+1), (i, i+m+1, i+1))]), BK, 0))
            for e, o in ((0, sg*.004), (-1, -sg*.004)): th = np.arange(12)/12*2*np.pi; c = np.array([a[e], b[e]+o]); Q = np.r_[[c], c+.0068*np.c_[np.cos(th), np.sin(th)]]; L.append((np.c_[Q, top(Q)+.0018], np.array([(0, i+1, (i+1) % 12+1) for i in range(12)]), BK, 0))
        for s, t in ((-.150, -.105), (-.110, -.118), (-.190, -.085), (.135, .112)): L.append(tube([(s, t, at(s, t)-.002), (s, t, at(s, t)+.010), (s, t, at(s, t)+.013)], [.0085, .0085, .006], BK, 0, 10))
    else:
        for s in (.035, -.090): L.append(bx((s, 0, at(s, 0)+.004), (.034, .100, .013), BK))
        L.append(bx((br, 0, at(br, 0)+.007), (.040, .084, .014), (.10, .10, .11), 3)); L += [tube([(s, t, at(s, t)-.002), (s, t, at(s, t)+.012)], .008, BK, 0, 10) for s, t in ((-.130, -.100), (-.165, -.112), (-.200, -.100), (-.095, -.092))]
    M = np.stack([u_, w_, n_]); O = O6 if six else O4; return [(v@M+O, f, c, m) for v, f, c, m in L]
def strap(kind, body, col=(.05, .05, .055)):                               # from the upper horn over the left shoulder and down the back to the end pin, pulled tight over the shirt
    O = O6 if kind == 'guitar' else O4; P = lambda s, t, h: O+u_*s+w_*t+n_*h; a, b = P(.195 if kind == 'guitar' else .245, .112, .024), P(-.258, .01, -.004); top = np.array([-.095, -.01, 1.47]); N = U(np.cross(a-top, b-top)); e1 = U(b-a); e2 = np.cross(N, e1); q = body[(abs((body-top)@N) < .020) & (abs(body[:, 0]) < .20) & (body[:, 2] > 1.0) & (body[:, 2] < 1.50)]
    Q = np.c_[(q-a)@e1, (q-a)@e2]; Q = np.r_[[[0, 0], [(b-a)@e1, (b-a)@e2]], Q]; h = ConvexHull(Q).vertices; i = list(h).index(0); h = np.roll(h, -i); j = list(h).index(1); one, two = Q[h[:j+1]], Q[np.r_[h[j:], h[0]]][::-1]; over = max((one, two), key=lambda c: (a+c@np.stack([e1, e2]))[:, 2].max()); W3 = a+over@np.stack([e1, e2])
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(W3, axis=0), axis=1))]; t = np.linspace(0, d[-1], 40); W3 = np.stack([np.interp(t, d, W3[:, k]) for k in range(3)], 1); T = np.gradient(W3, axis=0); T /= np.linalg.norm(T, axis=1)[:, None]; out = np.cross(T, N); c = np.array([-.03, 0, 1.25]); out *= np.sign(((W3-c)*out).sum(1).mean()); wd = np.interp(np.arange(40), [0, 5, 34, 39], [.012, .026, .026, .012])[:, None]
    A = [W3+N*wd+out*.006, W3-N*wd+out*.006, W3-N*wd+out*.002, W3+N*wd+out*.002]; V = np.concatenate(A); F = np.array([q for x, y in ((0, 1), (1, 2), (2, 3), (3, 0)) for i in range(39) for q in ((x*40+i, y*40+i, y*40+i+1), (x*40+i, y*40+i+1, x*40+i+1))]); return V, F, col, 0
# elbow, wrist, hand direction, thumb direction, fingers; the first arm is the right one (x > 0)
def grip(kind): O, s = (O6, .345) if kind == 'guitar' else (O4, .45); c = O+u_*s+n_*.030; return ((-.32, -.05, 1.17), tuple(c-w_*.082-n_*.050), tuple(w_*.55+n_*.75-u_*.10), tuple(u_), 'grip')
def pick(kind): O = O6 if kind == 'guitar' else O4; c = O-u_*.005+n_*.052; return ((.42, .19, 1.20), tuple(c-U(u_*.80-w_*.42)*.085+w_*.012+n_*.040), tuple(u_*.80-w_*.42-n_*.36), tuple(w_+u_*.4), 'cup')
play, playB = (pick('guitar'), grip('guitar')), (pick('bass'), grip('bass'))
keys = (((.27, .02, 1.17), (.17, .34, 1.09), (-.10, 1, -.22), (-1, 0, 0), 'relax'), ((-.27, .02, 1.17), (-.17, .34, 1.09), (.10, 1, -.22), (1, 0, 0), 'relax')); sticks = (((.32, .04, 1.16), (.20, .32, 1.20), (-.20, .95, -.10), (-.9, .1, .5), 'hold'), ((-.32, .04, 1.18), (-.16, .32, 1.32), (.20, .95, -.05), (.9, .1, .5), 'hold'))
PLAYING = (play, playB, sticks, keys)                                      # poses the game moves (dancer.gdshader, play = 1 guitar, 2 bass, 3 drums, 4 keys)
def sticks_(arms): return [(*tube([np.array(w)+U(h)*.070+[0, 0, -.018]-U(d)*.09, np.array(w)+U(h)*.070+[0, 0, -.018]+U(d)*.26, np.array(w)+U(h)*.070+[0, 0, -.018]+U(d)*.30, np.array(w)+U(h)*.070+[0, 0, -.018]+U(d)*.315], [.0075, .0060, .0065, .003], (.78, .60, .38), 0, 8), s) for s, (e, w, h, *_), d in zip((1, -1), arms, ((-.25, .95, -.18), (.20, .95, -.25)))]
def foamdog(c, d, k0=1.):                                                         # souvenir foam hot dog
    c, d = np.array(c, float), U(d); s = U(np.cross(d, (0, 0, 1))); up = np.cross(s, d); r = np.array([-1, -.92, -.7, 0, .7, .92, 1]); f = np.sqrt(np.clip(1-abs(r)**5, 0, 1)); L = [tube([c+d*.085*q+s*k*.019 for q in r], .022*f+.002, (.93, .70, .20), 0, 12) for k in (-1, 1)]+[tube([c+d*.108*q+up*.013 for q in r], .015*f+.002, (.80, .30, .12), 0, 12)]+[tube([c+d*q+up*.029+s*.006*np.sin(q*95) for q in np.linspace(-.085, .085, 22)], .0035, (.96, .80, .10), 0, 5)]; return [(c+(v-c)*k0, f, q, m) for v, f, q, m in L]
def camera(c): c = np.array(c, float); return [bx(c, (.108, .034, .068), (.05, .05, .055)), bx(c+[0, .019, 0], (.100, .006, .058), (.42, .43, .45), 3), tube([c+[0, .02, -.002], c+[0, .048, -.002]], .023, (.06, .06, .065), 0, 16), tube([c+[0, .0485, -.002], c+[0, .050, -.002]], .017, (.20, .24, .34), 3, 14)]
def sack(neck, belly, r, col, seed=3):                                     # crumpled cloth bag hanging from a fist
    a, b = np.array(neck, float), np.array(belly, float); n, m = 34, 26; V = []; g = np.random.default_rng(seed); ph = g.uniform(0, 6.28, 12)
    for i in range(m):
        t = i/(m-1); R = r*(.10+.90*np.sin(np.pi*min(t*1.02, 1)**1.25)**.75) if t < .98 else r*.06
        for j in range(n): th = j/n*2*np.pi; cr = 1+.13*np.sin(5*th+ph[0]+3*t)*np.exp(-((t-.25)/.35)**2)+.07*np.sin(9*th+ph[1]-6*t)+.05*np.sin(14*th+ph[2]+9*t)+.05*np.sin(17*t+3*th+ph[3]); V.append(a+(b-a)*t*1.55+R*cr*np.array([np.cos(th)*1.08, np.sin(th)*.86, .10*np.sin(3*th+ph[4]+4*t)]))
    F = [q for i in range(m-1) for j in range(n) for x, y in [(i*n+j, i*n+(j+1) % n)] for q in ((x, y+n, y), (x, x+n, y+n))]; V = np.array(V); F = np.array(F); c = V.mean(0); vol = np.einsum('ij,ij->i', V[F[:, 0]]-c, np.cross(V[F[:, 1]]-c, V[F[:, 2]]-c)).sum(); return V, F if vol > 0 else F[:, ::-1], col, 0
