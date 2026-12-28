"""Dec 31, 1998 (docs/GAGS.md #3): costumed performers with glowrings. No central prop existed, so none is made.   python y1998.py - MODELS_DIR"""
from kit import *
W, K = (.70, .69, .68), (.05, .05, .06); SK = (.88, .68, .56); YE, GR, PK, OR = (.92, .70, .06), (.10, .46, .16), (.92, .52, .74), (.98, .56, .12)
def uni(p):                                                                # a person under a long white mane with a spiral horn (stills Bcy63RJxqrw, dcwSVQHd7RM)
    q = p-np.array([0, 0, 1.62]); m = np.stack([np.abs(q[..., 0]), q[..., 1], q[..., 2]], -1); w = .010*np.sin(np.arctan2(q[..., 0], q[..., 1])*16+q[..., 2]*9)
    d = np.maximum(ell(q, (0, -.025, .035), (.135, .14, .15)), np.minimum(q[..., 1]-.055, .045-q[..., 2]))+w; d = smin(d, cap(m, (.10, -.03, .0), (.13, .02, -.36), .055, .030)+w, .03); d = smin(d, cap(q, (0, -.11, 0), (0, -.13, -.38), .09, .05)+w, .03); d = smin(d, cap(m, (.075, -.01, .15), (.12, -.02, .25), .030, .008), .015)
    return np.minimum(d, cap(q, (0, .085, .125), (0, .15, .325), .024, .004)+.003*np.sin(q[..., 2]*120+np.arctan2(q[..., 0], q[..., 1]-.1)))
def orb(p):                                                                # big round furry white hood with a face opening
    q = p-np.array([0, 0, 1.64]); f = .011*np.sin(q[..., 0]*75)*np.sin(q[..., 2]*70+q[..., 1]*50); return np.maximum(ell(q, (0, -.01, .03), (.215, .205, .225))+f, -ell(q, (0, .19, -.045), (.088, .20, .095)))
def horns(p): m = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); d = np.maximum(ell(p, (0, -.005, 1.655), (.108, .122, .125)), np.minimum(p[..., 1]-.05, 1.665-p[..., 2])); d = smin(d, cap(m, (.06, .0, 1.74), (.20, .0, 1.80), .036, .028), .02); return smin(d, cap(m, (.20, .0, 1.80), (.23, .01, 1.935), .028, .006), .015)
def wig(p): q = p-np.array([0, -.02, 1.67]); return np.maximum(ell(q, (0, 0, .01), (.215, .19, .19))+.018*np.sin(q[..., 0]*48)*np.sin(q[..., 2]*46)*np.sin(q[..., 1]*44+1), -ell(q, (0, .20, -.08), (.082, .20, .105)))
def brim(p): r = np.hypot(p[..., 0], p[..., 1]+.005); return smin(np.maximum(r-.235, abs(p[..., 2]-1.685-.35*np.maximum(r-.12, 0)**1.2*np.sign(abs(p[..., 0])-.0)*abs(p[..., 0])/.2)-.009), np.maximum(ell(p, (0, -.005, 1.71), (.108, .122, .15)), 1.68-p[..., 2]), .015)
HATS.update(horns=horns, wig=wig, brim=brim); WIDE += ['horns', 'wig', 'brim']
def feel(p): m = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); q = p-np.array([0, 0, 1.69]); d = np.maximum(ell(q, (0, -.005, -.01), (.122, .13, .085)), -.015-q[..., 2]); d = np.minimum(d, cap(m, (.045, .02, 1.74), (.10, .06, 1.92), .009, .009)); return np.minimum(d, ell(m, (.10, .06, 1.93), (.028, .028, .028)))
def elf(p): q = p-np.array([0, -.005, 1.70]); r = np.hypot(q[..., 0], q[..., 1]+.25*np.clip(q[..., 2], 0, 1)**1.4); return np.maximum(r-.125*(1-np.clip(q[..., 2], 0, .5)/.44), np.maximum(-.01-q[..., 2], q[..., 2]-.42))
HATS.update(uni=uni, orb=orb, feel=feel, elf=elf); WIDE += ['uni', 'orb', 'elf', 'feel']
def eightlegs(p, d):
    m = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1)
    for i, (z, u) in enumerate(((1.30, 1.62), (1.16, 1.22), (1.04, .86))): d = np.minimum(d, np.minimum(cap(m, (.12, -.10, z), (.42, -.22, u+.08), .030, .024), cap(m, (.42, -.22, u+.08), (.62, -.10, u-.30), .024, .012)))
    return d
fur = lambda p, d: d+.0075*np.sin(p[..., 0]*62)*np.sin(p[..., 2]*52+p[..., 1]*40)
performer.apron = False; detail(.9); extra(fur); performer('unicorn', W, W, 9, W, (W, .10), W, 'uni', (.95, .93, .92)); performer('orb', W, W, 9, W, (W, .10), W, 'orb', (.95, .90, .84)); extra(); performer('elf', GR, GR, 9, (.60, .10, .10), (GR, .10), (.50, .28, .12), 'elf', (.72, .08, .09), (.72, .25, .03), GR)
performer('bee', YE, K, 9, K, (K, .12), K, 'feel', K, longh=1); performer('fairy', PK, PK, .06, (.96, .80, .88), (PK, .08), (.86, .70, .36), skirt=(.70, .36, .05), skirtc=PK, longh=1); performer('fly', (.26, .20, .62), (.26, .20, .62), 9, (.16, .12, .40), (K, .10), (.20, .12, .08), 'feel', K, longh=1); extra(eightlegs); performer('spider', K, K, 9, K, (K, .1), K, 'feel', (.12, .05, .06)); extra()
RE, PU = (.78, .03, .04), (.40, .08, .52)
def tail(p, d): return np.minimum(d, np.minimum(cap(p, (0, -.10, .92), (.10, -.34, .62), .020, .014), np.minimum(cap(p, (.10, -.34, .62), (.02, -.33, 1.02), .014, .010), ell(p, (.01, -.33, 1.07), (.055, .016, .06)))))
extra(tail); performer('devil', RE, RE, 9, RE, (K, .12), RE, 'horns', RE); extra(); performer('suit', PU, PU, 9, PU, ((.92, .90, .86), .06), K, 'brim', (.88, .84, .74), (.62, .25, 0), PU, sash=(.95, .55, .08), skin=(.42, .27, .19)); performer('glam', (.90, .88, .90), SK, 9, (.10, .07, .14), (K, .36), K, 'wig', (.86, .74, .90), (.78, .21, .01), (.34, .08, .42), 1)
join('boa', [solid(lambda p: np.minimum(np.hypot(np.hypot(p[..., 0]/1.25, p[..., 1]+.02)-.165, (p[..., 2]-1.43+.12*np.clip(p[..., 1]*5, -1, 1)))-.062, np.minimum(*[cap(p, (s*.17, .13, 1.30), (s*.20, .15, .86), .058, .045) for s in (-1, 1)]))+.016*np.sin(p[..., 0]*80)*np.sin(p[..., 1]*76)*np.sin(p[..., 2]*78), (-.36, -.32, .75), (.36, .32, 1.60), .012, 2600, lambda v: np.where((np.sin(v[:, 0]*60)*np.sin(v[:, 2]*55) > 0)[:, None], [[.55, .10, .66]], [[.80, .36, .84]]))])
join('shades', [solid(lambda p: np.minimum(*[ell(p, (s*.045, .112, 1.612), (.046, .022, .030)) for s in (-1, 1)]), (-.11, .07, 1.56), (.11, .15, 1.66), .006, 420, (.02, .02, .03)), box((0, .125, 1.618), (.05, .012, .012), K)])
join('fringe', [lathe((0, 0, 1.40), [(.178+.012*(i % 2), 0), (.172+.012*(i % 2), .13)], OR, 40) for i in range(2)])
def wing(P, col, edge):                                                    # pair of flat wings behind the shoulders from an outline of (x, z)
    L = []
    for s in (-1, 1):
        c = np.mean(P, 0); v = np.array([(s*c[0], -.17-.18*c[0], c[1])]+[(s*x, -.17-.30*x, z) for x, z in P]+[(s*(c[0]+(x-c[0])*.86), -.168-.30*x, c[1]+(z-c[1])*.86) for x, z in P]); n = len(P); f = [(0, 1+n+i, 1+n+(i+1) % n) for i in range(n)]+[q for i in range(n) for q in ((1+i, 1+(i+1) % n, 1+n+(i+1) % n), (1+i, 1+n+(i+1) % n, 1+n+i))]
        C = np.vstack([np.tile(col, (1, 1)), np.tile(edge, (n, 1)), np.tile(col, (n, 1))]); L.append((v, f, C, np.zeros((len(v), 2))))
    return L
arc = lambda cx, cz, rx, rz, r, n=14: [(cx+rx*math.cos(a)*math.cos(r)-rz*math.sin(a)*math.sin(r), cz+rx*math.cos(a)*math.sin(r)+rz*math.sin(a)*math.cos(r)) for a in np.linspace(0, 2*math.pi, n+1)[:-1]]
join('beewing', wing(arc(.34, 1.46, .30, .13, .35), (.86, .90, .94), (.55, .58, .62))+wing(arc(.26, 1.18, .21, .10, -.25), (.86, .90, .94), (.55, .58, .62))); join('fairywing', wing(arc(.36, 1.62, .36, .17, .75), (.96, .84, .94), (.88, .50, .78))+wing(arc(.30, 1.12, .27, .13, -.45), (.96, .84, .94), (.88, .50, .78)))
join('flywing', wing(arc(.46, 1.62, .46, .30, .55), (.95, .52, .08), (.06, .05, .06))+wing(arc(.36, 1.00, .34, .25, -.45), (.93, .62, .12), (.06, .05, .06))+[box((s*x, -.165-.30*x, z), (.07, .012, .07), (.98, .92, .82)) for s in (-1, 1) for x, z in ((.72, 1.86), (.80, 1.66), (.56, .84))])
join('ring', [grid(np.array([[((.10+.012*math.cos(b))*math.cos(a), .012*math.sin(b), (.10+.012*math.cos(b))*math.sin(a)) for b in np.linspace(0, 2*math.pi, 6)] for a in np.linspace(0, 2*math.pi, 19)]), W, np.full((19*6, 2), .9))])
save('y1998')
