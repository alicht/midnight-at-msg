"""Dec 31, 2013, JEMP truck (docs/GAGS.md #8): the old box truck with its roof torn off, hockey-stick mic stands, keyboard cake.   python y2013.py - MODELS_DIR"""
from kit import *
CR, K, CH, GY = (.80, .76, .62), (.05, .05, .055), (.64, .66, .70), (.40, .43, .45); TX = lambda a, b: a+(b-a)
# truck runs along X, cab at +X; bed top at z 2.05
rng = np.random.default_rng(3); L = []
def rnd_box(p, c, s, r): q = np.abs(p-np.array(c))-np.array(s)+r; return np.linalg.norm(np.maximum(q, 0), axis=-1)+np.minimum(q.max(-1), 0)-r
def cabf(p):
    d = smin(rnd_box(p, (4.05, 0, 1.62), (.72, .98, .82), .24), rnd_box(p, (5.0, 0, 1.12), (.80, .56, .42), .22), .16); m = np.stack([p[..., 0], np.abs(p[..., 1]), p[..., 2]], -1); d = smin(d, ell(m, (5.0, .82, .92), (.68, .27, .34)), .10); d = sub(d, np.maximum(np.hypot(p[..., 0]-5.0, p[..., 2]-.50)-.50, .58-m[..., 1]), .03)
    w = np.maximum(np.maximum(abs(m[..., 1]-.40)-.35, abs(p[..., 2]-2.02)-.24), 4.55-p[..., 0]); d = np.maximum(d, -np.maximum(w, d-.0-.0) if False else -(np.maximum(w, -d-.05))); s = np.maximum(np.maximum(abs(p[..., 0]-4.10)-.40, abs(p[..., 2]-2.02)-.23), .80-m[..., 1]); return np.maximum(d, -np.maximum(s, -d-.05))
def cabc(v):
    c = np.tile(CR, (len(v), 1)); x, y, z = v.T; ay = abs(y); g = (x > 4.5) & (ay < .76) & (ay > .045) & (abs(z-2.02) < .255) | (abs(x-4.10) < .41) & (abs(z-2.02) < .24) & (ay > .85); c[g] = (.10, .14, .18); c[(x > 5.62) & (abs(z-1.05) < .28) & (ay < .40)] = (.16, .16, .17); c[(x > 5.62) & (abs(z-1.05) < .28) & (ay < .40) & (np.sin(z*80) > .2)] = CH; c[(z < .72) & (ay < .5)] = K; r = np.sin(x*9)*np.sin(z*11+y*7); c[(r > .82) & ~g] = (.46, .28, .16); return c
L.append(solid(cabf, (3.2, -1.2, .4), (5.95, 1.2, 2.6), .035, 7500, cabc))
for s in (-1, 1): L += [lathe((5.74, s*.80, 1.06), [(0, .06), (.12, .03), (.14, -.05)], (1, .93, .72), 16, R('y', math.pi/2), (2.4, 0)), lathe((5.74, s*.80, 1.06), [(.14, .03), (.165, .0), (.14, -.1)], CH, 16, R('y', math.pi/2))]
L.append(box((5.95, 0, .66), (.10, 2.0, .16), CH))
for x in (5.0, -1.9, -2.9):
    for s in (-1, 1): L += [lathe((x, s*.98-.13, .48), [(.26, 0), (.44, 0), (.48, .05), (.48, .21), (.44, .26), (.26, .26)], K, 26, R('x', -math.pi/2)), lathe((x, s*.98+s*.12, .48), [(0, .03*1), (.10, .03), (.12, 0), (.27, 0)], CR, 18, R('x', -s*math.pi/2))]
L += [box((-.55, 0, .82), (8.0, .9, .22), K), box((-.55, 0, 2.02), (7.7, 2.36, .07), (.34, .25, .18))]
for s in (-1, 1):                                                          # body walls, torn along the top above the deck
    n = 64; xs = np.linspace(-4.4, 3.3, n); top = 2.10+.09*np.sin(xs*3)+.17*rng.random(n)*(1+np.sin(xs*2.1)); P = np.stack([np.stack([xs, np.full(n, s*1.2), np.full(n, .92)], 1), np.stack([xs, np.full(n, s*1.2), np.full(n, 1.95)], 1), np.stack([xs, np.full(n, s*1.2)+s*.07*rng.random(n), top], 1)], 1); C = np.ones((n, 3, 3))*GY; C[:, 0] = np.array(GY)*.6; C[:, 2] = (.62, .64, .64); C[::7] *= .72; L.append(grid(P, C))
    L += [box((x, s*1.215, 1.42), (.05, .03, 1.02), (.30, .32, .34)) for x in np.linspace(-4.35, 3.25, 12)]+[box((-.55, s*1.225, .94), (7.7, .05, .10), CH)]
n = 20; ys = np.linspace(-1.2, 1.2, n)
for x in (-4.4, 3.3): P = np.stack([np.stack([np.full(n, x), ys, np.full(n, .92)], 1), np.stack([np.full(n, x), ys, 2.05+.20*rng.random(n)], 1)], 1); L.append(grid(P, np.array(GY)*.85))
L += [rod((-4.1, 0, 2.05), (-4.1, 0, 5.2), .05, K), rod((3.0, 0, 2.05), (3.0, 0, 5.2), .05, K), rod((-4.1, 0, 5.2), (3.0, 0, 5.2), .05, K)]+[lathe((x, 0, 5.02), [(0, 0), (.10, .004), (.10, .16), (.04, .22)], K, 10, u=(0, 0)) for x in np.linspace(-3.6, 2.5, 8)]+[lathe((x, 0, 5.015), [(0, 0), (.09, .002)], (.35, .55, 1), 10, u=(2.8, 0)) for x in np.linspace(-3.6, 2.5, 8)]
join('truck', L)
join('stick', [box((0, 0, .85), (.045, .028, 1.55), (.80, .62, .38)), box((.10, .0, .05), (.30, .022, .085), (.80, .62, .38), rot=None), box((.17, 0, .05), (.16, .026, .09), K), box((0, 0, 1.45), (.05, .032, .30), W if False else (.9, .9, .9)), rod((0, .02, 1.55), (0, .13, 1.60), .02, K), lathe((0, 0, 0), [(.16, 0), (.16, .02), (0, .03)], K, 12)])
join('crate', [box((s*.17, 0, .15), (.02, .36, .30), (.08, .50, .20)) for s in (-1, 1)]+[box((0, s*.17, z), (.36, .02, .06), (.08, .50, .20)) for s in (-1, 1) for z in (.04, .16, .27)]+[box((0, 0, .31), (.36, .36, .03), (.15, .15, .16))])
join('cake', [box((0, 0, .08), (1.5, .46, .16), (.10, .08, .09)), box((0, .02, .165), (1.44, .40, .02), (.95, .94, .90))]+[box((-.68+i*.055, .10, .185), (.030, .20, .03), K) for i in range(26) if i % 7 not in (2, 6)]+[box((-.70+i*.0785, .02, .177), (.004, .40, .003), (.3, .3, .3)) for i in range(19)]+[q for i in range(6) for q in (rod((-.55+i*.22, -.10, .17), (-.55+i*.22, -.10, .33), .009, (.9, .5, .6), 5), lathe((-.55+i*.22, -.10, .33), [(0, 0), (.014, .02), (0, .06)], (1, .75, .3), 6, u=(3, 0)))])
save('y2013')
