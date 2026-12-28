"""Dec 31, 2025, "It's Ice Cream" (docs/GAGS.md #18).   python y2025.py - MODELS_DIR"""
from kit import *
W, K = (.93, .92, .90), (.05, .05, .06); SK = (.86, .64, .52)
def cap_(p): q = p-np.array([0, .005, 1.70]); return np.minimum(np.maximum(ell(q, (0, -.01, .015), (.125, .135, .075)), -.02-q[..., 2]), np.maximum(ell(q, (0, .07, -.02), (.10, .10, .016)), -q[..., 1]))
HATS['captain'] = cap_
detail(.75); performer('icecream', W, W, 9, W, (W, .10), (.45, .30, .18), 'captain', W); performer('milk', W, W, 9, W, (W, .08), (.30, .18, .10), longh=1); performer('milkm', W, W, 9, W, (W, .08), (.12, .08, .05))
def helm(p): return np.maximum(ell(p, (0, .012, 1.640), (.150, .168, .168)), 1.485-p[..., 2])      # full-face astronaut helmet
HATS['helmet'] = helm; NV, RD = (.13, .16, .34), (.90, .10, .20); lnv = lin(NV)
def donuts(name, V, C):                                                    # dark visor; the red ring print itself is drawn in dancer.gdshader, role 20 (photos BLACKSTEIN-1442, -1613)
    x, y, z = V.T
    if name == 'fish': C[(z > 1.565) & (z < 1.715) & (y > .055) & (abs(x) < .125)] = (.012, .014, .018)
    return C
printed(donuts); detail(1.6, .8); performer('fish', NV, NV, .05, SK, (K, .10), (.30, .20, .13), 'helmet', NV, (.52, .30, 0), NV)
performer('standin', NV, NV, .05, SK, (K, .10), (.30, .20, .13), 'cowboy', NV, arms=(((.30, .16, 1.22), (.12, .36, 1.30)), ((-.30, .16, 1.22), (-.12, .36, 1.30))), seated=1); printed()
def carton(n, k):                                                          # gable-top carton worn over the body; art from textures/shows.png, tile k of 8 across the top row
    w, d, z0, z1, z2, z3 = .31, .27, .62, 1.86, 2.20, 2.32; u0, u1 = k/8+.002, (k+1)/8-.002; T = lambda f: .375*(1-f)
    fr = lambda s, za, zb, ya, yb, a, b: (np.array([(-w*s, ya*s, za), (w*s, ya*s, za), (w*s, yb*s, zb), (-w*s, yb*s, zb)], float), [(0, 2, 1), (0, 3, 2)], (1, 1, 1), np.array([(u1, T(a)), (u0, T(a)), (u0, T(b)), (u1, T(b))]))
    L = []
    for s in (1, -1): L += [fr(s, z0, z1, d, d, 0, .74), fr(s, z1, z2, d, .012, .74, .93), fr(s, z2, z3, .012, .012, .93, 1)]
    c = ((k+.04)/8, .36)                                                   # sides: plain colour from the art's lower corner
    for s in (1, -1): L += [(np.array([(s*w, -d, z0), (s*w, d, z0), (s*w, d, z1), (s*w, -d, z1), (s*w, 0, z2), (s*w*.9, 0, z1+.02)], float), [(0, 1, 2), (0, 2, 3), (3, 2, 5), (3, 5, 4), (5, 2, 4)], (.82, .82, .82), np.tile(c, (6, 1)))]
    join(n, L, True)
for k in range(6): carton('carton%d' % k, k)
ST = lambda n, r, h, z: [(np.array([(0, 0, z+h)]+[(r*math.cos(a), r*math.sin(a), z) for a in np.linspace(2*math.pi*i/n, 2*math.pi*(i+1)/n, 4)]+[(r*math.cos(a), r*math.sin(a), z-.09) for a in np.linspace(2*math.pi*i/n, 2*math.pi*(i+1)/n, 4)]), [(0, 1, 2), (0, 2, 3), (0, 3, 4), (1, 5, 6), (1, 6, 2), (2, 6, 7), (2, 7, 3), (3, 7, 8), (3, 8, 4)], (.80, .05, .06) if i % 2 else W, np.zeros((9, 2))) for i in range(n)]
WH = lambda x, y, r: [lathe((x-.03, y, r), [(r-.035, 0), (r, 0), (r, .06), (r-.035, .06), (r-.035, 0)], K, 22, R('y', math.pi/2))]+[rod((x, y, r), (x, y+math.cos(a)*(r-.02), r+math.sin(a)*(r-.02)), .008, (.7, .7, .7), 4) for a in np.linspace(0, 2*math.pi, 9)[:-1]]
join('pushcart', [box((0, 0, .72), (1.25, .72, .66), W), box((0, 0, 1.07), (1.30, .77, .05), (.80, .05, .06)), box((0, .37, .72), (.80, .01, .30), (.80, .05, .06)), box((0, .376, .72), (.70, .01, .20), W), rod((-.70, 0, .95), (-1.0, 0, 1.02), .02, K), rod((-1.0, -.3, 1.02), (-1.0, .3, 1.02), .02, K), rod((.1, 0, 1.05), (.1, 0, 2.30), .022, W)]+[move(q, (.1, 0, 0)) for q in ST(12, .92, .34, 2.02)]+[lathe((x, .30, 1.10), [(.07, 0), (.07, .02), (0, .03)], (.6, .6, .62), 12) for x in (-.4, 0, .4)]+WH(.38, -.41, .30)+WH(.38, .41, .30)+[rod((-.5, 0, 0), (-.5, 0, .4), .03, K)])
CR = (.92, .89, .80); FW, FD, FH = 1.5, .66, 1.02                          # chest freezer from photos BLACKSTEIN-1361, -1442: cream, open top, two lids that fold out into slatted ramps
join('freezer', [box((0, s*FD, .56), (2*FW, .09, .92), CR) for s in (-1, 1)]+[box((s*(FW-.045), 0, .56), (.09, 2*FD-.09, .92), CR) for s in (-1, 1)]+[box((0, 0, .06), (2*FW-.08, 2*FD-.06, .12), (.10, .13, .18)), box((0, 0, .16), (2*FW-.18, 2*FD-.18, .03), (.75, .92, 1.0), (.55, 0))]+[lathe((sx*(FW-.04), sy*(FD-.0), .10), [(.09, 0), (.09, .92), (0, .92)], CR, 14) for sx in (-1, 1) for sy in (-1, 1)])
pu = lambda x, y: (x/2048, y/1024); join('sign', [(np.array([(-1.36, FD+.048, .14), (1.36, FD+.048, .14), (1.36, FD+.048, 1.0), (-1.36, FD+.048, 1.0)]), [(0, 2, 1), (0, 3, 2)], (1, 1, 1), np.array([pu(1549, 1007), pu(421, 1007), pu(421, 651), pu(1549, 651)]))], True)
join('lid', [box((-.74, 0, .035), (1.46, 2*FD, .07), CR), box((-.74, 0, -.012), (1.26, 2*FD-.22, .02), (.80, .78, .68))]+[box((-x, 0, -.035), (.07, 2*FD-.30, .035), (.70, .62, .46)) for x in (.28, .62, .96, 1.26)]+[rod((0, -FD+.1, 0), (0, FD-.1, 0), .022, (.6, .6, .62))])
def cow(p):                                                                # life-size-plus prop cow, seated upright on four legs
    m = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); d = smin(ell(p, (0, -.10, .98), (.34, .70, .36)), ell(p, (0, .42, 1.10), (.27, .30, .33)), .15)
    for y in (.38, -.55): d = smin(d, cap(m, (.19, y, .85), (.20, y+.02, .12), .12, .085), .08)
    d = smin(d, cap(p, (0, .55, 1.25), (0, .82, 1.62), .20, .16), .12); d = smin(d, ell(p, (0, .92, 1.70), (.17, .22, .18)), .06); d = smin(d, ell(p, (0, 1.12, 1.60), (.135, .13, .115)), .05); d = smin(d, ell(m, (.27, .82, 1.76), (.13, .035, .06)), .03)
    d = np.minimum(d, cap(m, (.10, .84, 1.84), (.17, .84, 2.02), .035, .012)); d = smin(d, ell(p, (0, -.10, .62), (.15, .18, .12)), .05); return np.minimum(d, cap(p, (0, -.80, 1.15), (.06, -.93, .55), .025, .035))
def cowc(v):
    x, y, z = v.T; n = np.sin(x*7+1.3)*np.sin(y*6.2+.4)+np.sin(z*7.7+x*4)*np.sin(y*3.9-z*3+1.1); c = np.where((n > .22)[:, None], np.array([[.035, .035, .04]]), np.array([[.90, .90, .88]])); c[(y > 1.06)] = (.90, .42, .50); c[(z > 1.86) & (abs(x) > .06)] = (.88, .70, .18); c[(z < .16)] = (.08, .07, .07); c[(z < .66) & (abs(x) < .14) & (abs(y+.1) < .18)] = (.92, .55, .60)
    q = np.linalg.norm(v-np.array([0, .62, 1.36]), axis=1); ax = (y-.62)*.59+(z-1.36)*.81; c[(abs(ax) < .055) & (q < .32) & (y > .3)] = (.34, .08, .55); e = np.hypot(y-1.02, z-1.76); c[(e < .035) & (abs(x) > .10)] = (.02, .02, .02); c[(np.hypot(abs(x)-.055, z-1.62) < .022) & (y > 1.2)] = (.45, .12, .18); return c
join('cow', [solid(cow, (-.5, -1.05, 0), (.5, 1.35, 2.1), .018, 9000, cowc)])
def pop(n=54, m=64):                                                       # bomb pop as photographed: round red knob, neck, red shoulders fading into fluted white, blue below
    K_ = [(0, .0), (.004, .10), (.02, .175), (.055, .225), (.09, .235), (.13, .215), (.155, .205), (.19, .225), (.26, .30), (.34, .355), (.42, .375), (.60, .385), (.97, .385), (1, .33)]; P = np.zeros((m, n+1, 3)); C = np.zeros((m, n+1, 3))
    for i, t in enumerate(np.linspace(0, 1, m)**1.25):
        r = np.interp(t, *zip(*K_)); fl = np.clip((t-.34)/.12, 0, 1); w = np.clip((t-.36)/.06, 0, 1); b = np.clip((t-.70)/.04, 0, 1); c = (np.array((.88, .05, .06))*(1-w)+np.array((.95, .95, .96))*w)*(1-b)+np.array((.08, .20, .78))*b
        for j in range(n+1): a = 2*math.pi*j/n; q = r*(1-.09*fl*(1-abs(math.sin(4.5*a))**.6)); P[i, j] = (q*math.cos(a), q*math.sin(a), 2.7*(1-t)); C[i, j] = c*(1-.10*fl*(1-abs(math.sin(4.5*a))**.6))
    return grid(P, C)
join('rocket', [pop(), box((0, 0, -.3), (.17, .05, .7), (.80, .64, .42))])
join('sandwich', [box((0, .11, .55), (.62, .07, 1.10), (.36, .19, .11)), box((0, 0, .55), (.60, .16, 1.08), W), box((0, -.11, .55), (.62, .07, 1.10), (.36, .19, .11))]+[lathe((x, .147, z), [(.02, 0), (0, .004)], (.06, .03, .02), 6, R('x', -math.pi/2)) for x in (-.18, 0, .18) for z in np.linspace(.12, .98, 6)])
join('cone', [lathe((0, 0, 0), [(0, 0), (.30, .85)], (.78, .52, .24), 18), solid(lambda p: smin(ell(p, (0, 0, .98), (.36, .36, .30)), ell(p, (.04, 0, 1.28), (.28, .28, .26)), .03)+.012*np.sin(p[..., 0]*22)*np.sin(p[..., 1]*19)*np.sin(p[..., 2]*20), (-.45, -.45, .6), (.45, .45, 1.65), .025, 1500, lambda v: np.where((v[:, 2] > 1.12)[:, None], [[.95, .60, .70]], [[.95, .90, .76]])), lathe((.04, 0, 1.52), [(0, 0), (.07, .05), (0, .13)], (.75, .03, .06), 12)])
join('bar', [solid(lambda p: np.maximum(np.hypot(np.maximum(abs(p[..., 0])-.18, 0), np.maximum(abs(p[..., 2]-.85)-.42, 0))-.14, abs(p[..., 1])-.11), (-.4, -.2, .2), (.4, .2, 1.5), .02, 900, lambda v: np.where((v[:, 2] > 1.22)[:, None], [[.95, .90, .78]], [[.26, .13, .07]])), box((0, 0, .15), (.13, .04, .45), (.80, .64, .42))])
save('y2025')
