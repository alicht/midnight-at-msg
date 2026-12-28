"""Dec 31, 2018, Mercury (docs/GAGS.md #12): net-hammock aerialists, silver space suits, inflatables, mirrored and clear balls.   python y2018.py - MODELS_DIR"""
from kit import *
import gear as Gr
W, K, GO = (.93, .92, .90), (.05, .05, .06), (.86, .60, .20); SV = (.74, .77, .82)
def lifepack(p, d): return np.minimum(d, np.maximum(np.maximum(abs(p[..., 0])-.16, abs(p[..., 1]+.23)-.09), abs(p[..., 2]-1.22)-.24)-.01)
detail(.9); extra(lifepack); performer('spaceT', SV, SV, 9, SV, (W, .16), (.60, .32, .15), longh=3, arms=play); performer('spaceM', SV, SV, 9, SV, (W, .16), (.76, .75, .73), arms=Gr.playB); extra()
detail(.75); performer('aerial', GO, W, 9, W, (GO, .10), (.16, .10, .06), longh=1); performer('aerialsit', GO, W, 9, W, (GO, .10), (.30, .18, .10), longh=1, arms=(((.36, .06, 1.62), (.16, .12, 1.84)), ((-.36, .06, 1.62), (-.16, .12, 1.84))), seated=1)
def net():                                                                 # teardrop of knotted cord: gathered at the top (z 0), widest low down, closed underneath
    prof = lambda t: .72*np.sin(np.pi*np.clip(t, 0, 1)**1.7)**.8; z = lambda t: -3.4*t; L = []; n, m = 14, 15; P = [[np.array([prof(i/n)*np.cos(2*np.pi*(j+.5*(i % 2))/m), prof(i/n)*np.sin(2*np.pi*(j+.5*(i % 2))/m)*.75, z(i/n)]) for j in range(m)] for i in range(n+1)]
    for i in range(n):
        for j in range(m):
            for q in ((j, (j-1) % m) if i % 2 == 0 else (j, (j+1) % m)):
                a, b = P[i][j], P[i+1][q]
                if np.linalg.norm(a-b) > .01: L.append(rod(a, b, .009, (.95, .82, .52) if i % 3 else W, 3))
    Q = np.array([[(prof(t)*.98*np.cos(a), prof(t)*.74*np.sin(a), z(t)) for a in np.linspace(.4, np.pi-.4, 9)] for t in np.linspace(0, 1, 16)]); L.append(grid(Q-np.array([0, 0.0, 0]), (.80, .52, .16))); return L
join('net', net())
def tor(R0, r0, c, n=30, m=14, f=lambda a, b: 1): P = np.array([[((R0+r0*np.cos(b))*np.cos(a), (R0+r0*np.cos(b))*np.sin(a), r0*np.sin(b)) for b in np.linspace(0, 2*np.pi, m+1)] for a in np.linspace(0, 2*np.pi, n+1)]); return P
P = tor(.55, .30, None); C = np.where((P[..., 2:3] > .03+.05*np.sin(np.arctan2(P[..., 1:2], P[..., 0:1])*7)), np.array([.95, .42, .62]), np.array([.84, .60, .32])); join('donut', [grid(P, C)]+[box((math.cos(a)*q, math.sin(a)*q, .285), (.09, .03, .03), c, rot=None) for a, q, c in ((.3, .5, W), (1.2, .62, (.2, .5, .9)), (2.1, .5, (.95, .85, .2)), (3.2, .6, W), (4, .48, (.2, .75, .4)), (5.1, .6, (.95, .85, .2)), (5.8, .52, (.2, .5, .9)))])
piz = lambda p: np.maximum(np.maximum(abs(p[..., 0])-.42*(p[..., 2]+.05)/1.5-.02, abs(p[..., 1])-.10), np.maximum(-p[..., 2], p[..., 2]-1.5)); cr = lambda p: cap(p, (-.42, 0, 1.5), (.42, 0, 1.5), .14, .14)
def pizc(v):
    c = np.tile([.95, .76, .28], (len(v), 1)); c[v[:, 2] > 1.42] = (.72, .44, .18)
    for x, z in ((0, .55), (-.16, 1.0), (.17, 1.08), (0, 1.28)): c[np.hypot(v[:, 0]-x, v[:, 2]-z) < .115] = (.75, .10, .07)
    return c
join('pizza', [solid(lambda p: smin(piz(p), cr(p), .05)-.02, (-.7, -.25, -.1), (.7, .25, 1.75), .022, 2600, pizc)])
def dino(p):
    m = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); d = smin(ell(p, (0, 0, .95), (.36, .48, .46)), cap(p, (0, .30, 1.25), (0, .50, 1.75), .22, .16), .15); d = smin(d, ell(p, (0, .72, 1.90), (.19, .34, .18)), .08); d = smin(d, cap(p, (0, -.35, .85), (0, -1.25, .55), .27, .05), .12); d = smin(d, cap(m, (.24, -.02, .75), (.26, .10, .10), .18, .13), .06); d = smin(d, cap(m, (.26, .32, 1.20), (.30, .58, 1.12), .07, .05), .04)
    return np.minimum(d, np.maximum(np.abs(p[..., 0])-.03, np.abs(np.hypot(p[..., 1]+.10, p[..., 2]-1.0)-.56)-.10*np.abs(np.sin(np.arctan2(p[..., 1]+.1, p[..., 2]-1.0)*7))+9*(p[..., 1] > .15)))
def dinoc(v): c = np.tile([.16, .66, .24], (len(v), 1)); c[(abs(v[:, 0]) < .20) & (v[:, 1] > .22) & (v[:, 2] < 1.5)] = (.80, .84, .36); c[(abs(v[:, 0]) < .045) & (v[:, 1] < .1) & (np.hypot(v[:, 1]+.1, v[:, 2]-1) > .52)] = (.95, .50, .12); c[np.linalg.norm(np.stack([abs(v[:, 0])-.16, v[:, 1]-.72, v[:, 2]-1.98], 1), axis=1) < .06] = (.02, .02, .02); return c
join('dino', [solid(dino, (-.6, -1.4, -.1), (.6, 1.2, 2.2), .026, 4200, dinoc)])
join('ribbon', [grid(np.array([[(s*.028+.10*math.sin(t*5), .05*math.cos(t*4), -t*3.2) for s in (-1, 1)] for t in np.linspace(0, 1, 9)]), (.86, .88, .94))]); save('y2018')
