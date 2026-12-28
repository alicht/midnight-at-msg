"""Dec 31, 2002 (docs/GAGS.md #4): pixies on tall pedestals, very large white balloons, the Cast Away volleyball.   python y2002.py - MODELS_DIR"""
from kit import *
W, K = (.93, .92, .90), (.05, .05, .06); PL, IC, SK = (.68, .76, .87), (.54, .69, .84), (.92, .76, .68)
def frost(p):                                                              # tall branching headdress
    q = p-np.array([0, -.01, 1.72]); m = np.stack([np.abs(q[..., 0]), q[..., 1], q[..., 2]], -1); d = np.maximum(ell(q, (0, 0, -.03), (.125, .13, .07)), -.03-q[..., 2])
    for a, b in (((0, 0, 0), (0, -.06, .52)), ((.05, 0, 0), (.20, -.05, .44)), ((.08, 0, -.01), (.34, -.04, .26)), ((.13, -.03, .25), (.24, -.05, .30)), ((0, -.04, .30), (.09, -.05, .46))): d = smin(d, cap(m, a, b, .020, .006), .02)
    return d
HATS['frost'] = frost; WIDE.append('frost')
performer.apron = False; detail(.9); performer('pixie0', PL, PL, 9, PL, (W, .08), (.90, .92, .96), 'frost', (.88, .94, 1.0), (.20, .40, .035), IC, 1, skin=SK); performer('pixie1', IC, IC, .20, PL, (W, .08), (.80, .84, .92), 'frost', (.80, .90, 1.0), (.55, .44, .05), PL, 1, skin=SK)
def veil(): return grid(np.array([[(s*(.10+.55*t), -.16-.35*t*t+.05*math.sin(s*9+t*5), 1.42-1.35*t+.10*abs(s)) for s in np.linspace(-1, 1, 13)] for t in np.linspace(0, 1, 12)]), (.72, .80, .90))
join('veil', [veil()])
def gown(drop, r):                                                         # skirt from the waist to the arena floor, hiding stilts or a ladder
    def ring(t, a): rr = .15+(r-.15)*t**.75; return rr*(1+.10*t*math.sin(a*11+t*2)+.04*t*math.sin(a*5+1))
    return grid(np.array([[(ring(t, a)*math.cos(a), ring(t, a)*math.sin(a), 1.04-(1.04+drop)*t) for a in np.linspace(0, 2*math.pi, 67)] for t in np.linspace(0, 1, 16)]), np.array([[(.70-.12*t+.10*math.sin(a*11+t*2), .77-.09*t+.09*math.sin(a*11+t*2), .86+.06*math.sin(a*11+t*2)) for a in np.linspace(0, 2*math.pi, 67)] for t in np.linspace(0, 1, 16)]))
join('gowns', [gown(1.05, .60)]); join('gownl', [gown(2.0, .92)])
AL = (.62, .64, .68); join('ladder', [rod((s*.30, f*.62, 0), (s*.17, f*.12, 2.0), .030, AL, 6) for s in (-1, 1) for f in (-1, 1)]+[box((0, f*(.62-.5*u), 2.0*u), (.60-.26*u, .09, .03), AL) for f in (-1, 1) for u in (.14, .28, .42, .56, .70, .84)]+[box((0, 0, 2.0), (.42, .34, .04), (.85, .30, .08))])
rg = np.random.RandomState(4)
def mirror(n=34, m=17):                                                    # mirror ball: separate flat tiles
    L = []
    for i in range(m):
        for j in range(n):
            P = [(math.cos(a)*math.cos(b), math.sin(a)*math.cos(b), math.sin(b)) for a, b in ((2*math.pi*(j+u)/n, -math.pi/2+math.pi*(i+w)/m) for u, w in ((.05, .05), (.95, .05), (.95, .95), (.05, .95)))]; g = .18+.80*rg.rand()**1.6; L.append((np.array(P)*.95, [(0, 1, 2), (0, 2, 3)], (g*.92, g*.96, g), np.full((4, 2), (.9 if g > .8 else 0, 0))))
    return L
join('mirror', mirror()+[lathe((0, 0, 0), [(.925*math.cos(b), .925*math.sin(b)) for b in np.linspace(-1.55, 1.55, 14)], (.05, .05, .06), 26), lathe((0, 0, .93), [(0, 0), (.12, 0), (.12, .14), (0, .14)], AL, 14)], True)
join('ray', [(np.array([(-.03*c, -.03*s, 1.1), (.03*c, .03*s, 1.1), (.20*c, .20*s, 13), (-.20*c, -.20*s, 13)]), [(0, 1, 2), (0, 2, 3)], np.array([(.34, .36, .40)]*2+[(0, 0, 0)]*2), np.zeros((4, 2))) for c, s in ((1, 0), (0, 1))])
S0 = [(math.cos(a)*math.cos(b), math.sin(a)*math.cos(b), math.sin(b)) for b in np.linspace(-math.pi/2, math.pi/2, 15) for a in np.linspace(-math.pi, math.pi, 29)]
def ballpart(uvf, col, r=1.0): v = np.array(S0)*r; f = [q for i in range(14) for j in range(28) for a in [i*29+j] for q in ((a, a+1, a+30), (a, a+30, a+29))]; return v, f, col, np.array([uvf(p) for p in S0])
def face(p): x, y, z = p; k = .5; return ((192+x*186)/2048, (832-z*186)/1024) if y > -.2 else ((20+abs(x)*4)/2048, (660+abs(z)*4)/1024)      # the face from textures/shows.png on the front half
join('wilson', [ballpart(face, (1, 1, 1))]); join('big', [ballpart(lambda p: (0, 0), W)]); join('flake', [(np.array([(0, 0, .5), (.45, 0, -.25), (-.45, 0, -.25), (0, 0, -.5), (.45, 0, .25), (-.45, 0, .25)])*.05, [(0, 1, 2), (3, 5, 4)], W, np.zeros((6, 2)))]); save('y2002')
