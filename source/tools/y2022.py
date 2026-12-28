"""Dec 31, 2022, the time machine (docs/GAGS.md #15): LED cage, booth, choir, marching band, barbershop four, cake, kickline.   python y2022.py - MODELS_DIR"""
from kit import *
W, K = (.93, .92, .90), (.05, .05, .06); SK = (.86, .64, .52); RD, PB, GR = (.72, .05, .07), (.46, .66, .86), (.08, .50, .20); D2 = (.42, .28, .20); NU = (.94, .76, .64)
def shako(p): q = p-np.array([0, .005, 1.70]); r = np.hypot(q[..., 0], q[..., 1]); return np.minimum(np.minimum(np.maximum(r-.104-.05*np.clip(q[..., 2], 0, .2), abs(q[..., 2]-.07)-.10), np.maximum(ell(q, (0, .10, -.02), (.09, .08, .016)), -q[..., 1])), smin(cap(q, (0, .07, .14), (0, .06, .32), .035, .05), ell(q, (0, .05, .33), (.055, .055, .06)), .03)+.008*np.sin(q[..., 2]*90))
def boater(p): q = p-np.array([0, .0, 1.70]); r = np.hypot(q[..., 0], q[..., 1]); return np.minimum(np.maximum(r-.185, abs(q[..., 2]+.005)-.012), np.maximum(r-.112, abs(q[..., 2]-.04)-.05))
def wig(p): q = p-np.array([0, -.02, 1.63]); return np.maximum(ell(q, (0, 0, 0), (.165, .155, .165))+.016*np.sin(q[..., 0]*62)*np.sin(q[..., 1]*58)*np.sin(q[..., 2]*60), np.minimum(q[..., 1]-.060, 9*(q[..., 2] < .075)))
HATS.update(shako=shako, boater=boater, wig=wig); WIDE += ['boater', 'shako', 'wig']; CL = ((.44, 0, 1.40), (.68, .02, 1.40))
performer.apron = False; detail(.6); performer('choirf', RD, RD, 9, RD, (K, .05), (.12, .08, .05), skirt=(.10, .27, .010), skirtc=RD, longh=1); performer('choirm', RD, RD, 9, RD, (K, .05), (.08, .06, .05), skirt=(.10, .27, .010), skirtc=RD, skin=D2); performer('choirfb', RD, RD, 9, RD, (K, .05), (.08, .06, .05), skirt=(.10, .27, .010), skirtc=RD, longh=1, skin=D2); performer('choirmb', RD, RD, 9, RD, (K, .05), (.30, .20, .12), skirt=(.10, .27, .010), skirtc=RD, head=6)
horn = (((.30, .10, 1.24), (.08, .34, 1.44)), ((-.30, .10, 1.24), (-.08, .30, 1.42))); performer('march', PB, PB, 9, W, (W, .08), (.24, .15, .09), 'shako', W, arms=horn); performer('drummer', PB, PB, 9, W, (W, .08), (.34, .22, .12), 'shako', W, arms=(((.30, .05, 1.16), (.16, .34, 1.10)), ((-.30, .05, 1.16), (-.16, .34, 1.10))))
performer('barber', W, W, 9, W, (K, .05), (.10, .07, .05), 'boater', (.88, .76, .46), skin=D2); performer('barberb', W, W, 9, W, (K, .05), (.62, .50, .34), 'boater', (.88, .76, .46), head=0); performer('barberc', W, W, 9, W, (K, .05), (.16, .10, .06), 'boater', (.88, .76, .46), head=9); performer('barberd', W, W, 9, W, (K, .05), (.34, .32, .30), 'boater', (.88, .76, .46), head=4); performer('kick', NU, NU, 9, NU, (NU, .16), (.10, .07, .05), 'wig', (.10, .07, .05)); performer('green', GR, GR, 9, GR, (W, .08), (.62, .32, .13), longh=3, arms=play)
performer('gown', (.86, .88, .96), (.86, .88, .96), .05, W, (W, .05), (.72, .55, .28), skirt=(.06, .46, .02), skirtc=(.86, .88, .96), longh=1); performer('angel', W, W, 9, W, (W, .1), (.66, .48, .22), longh=1)
def cage(w, d, h, n, m, t, col):                                          # bars standing off an LED box; z up from the bottom
    L = []
    for z in (0, h): L += [box((0, s*d/2, z), (w+t, t, t), col) for s in (-1, 1)]+[box((s*w/2, 0, z), (t, d+t, t), col) for s in (-1, 1)]
    for z in (h*.33, h*.67): L += [box((0, s*d/2, z), (w, t*.45, t*.45), col) for s in (-1, 1)]+[box((s*w/2, 0, z), (t*.45, d, t*.45), col) for s in (-1, 1)]
    for i in range(n+1): x = -w/2+w*i/n; L += [rod((x, s*d/2, 0), (x, s*d/2, h), t*.32, col, 5) for s in (-1, 1)]
    for i in range(1, m): y = -d/2+d*i/m; L += [rod((s*w/2, y, 0), (s*w/2, y, h), t*.32, col, 5) for s in (-1, 1)]
    return L
def screens(w, d, h):                                                      # four faces, UV u runs 0..1 across, v 0..1 down; UV.x > 1.5 marks blank ends
    L = []
    for a in range(4):
        W0, D0 = (w, d) if a % 2 == 0 else (d, w); P = np.array([(-W0/2, D0/2, h), (W0/2, D0/2, h), (W0/2, D0/2, 0), (-W0/2, D0/2, 0)]); L.append((P@R('z', a*math.pi/2).T, [(0, 1, 2), (0, 2, 3), (0, 2, 1), (0, 3, 2)], W, np.array([(1, 0), (0, 0), (0, 1), (1, 1)], float)))
    return L
BK = (.10, .10, .11); join('cage', cage(4.6, 3.4, 3.5, 11, 8, .10, BK)+[box((0, 0, z), (4.34, 3.14, .05), BK) for z in (.12, 3.40)]); join('cagescreen', screens(4.35, 3.15, 3.3), True); join('booth', cage(1.5, 1.5, 2.3, 6, 6, .07, BK)+[box((0, 0, 2.36), (1.75, 1.75, .10), BK), box((0, 0, -.02), (1.75, 1.75, .10), BK)]); join('boothscreen', [move(q, (0, 0, .25)) for q in screens(1.36, 1.36, .85)], True)
IC = (.95, .94, .92); tier = lambda r, z, h: [lathe((0, 0, z), [(0, 0), (r, 0), (r+.02, .04), (r, .08), (r, h-.06), (r-.03, h), (0, h)], IC, 36)]+[move(solid(lambda p: ell(p, (0, 0, 0), (.055, .045, .055)), (-.08, -.08, -.08), (.08, .08, .08), .02, 60, IC), (r*math.cos(a), r*math.sin(a), z+dz)) for a in np.linspace(0, 2*math.pi, int(r*24)+1)[:-1] for dz in (.03,)]+[grid(np.array([[((r+.012)*math.cos(a), (r+.012)*math.sin(a), z+h-.05-(q*.12+.10*abs(math.sin(a*r*5))*q)) for q in (0, 1)] for a in np.linspace(0, 2*math.pi, int(r*70))]), (.70, .84, .95))]
join('cake', tier(1.25, 0, .62)+tier(.92, .62, .56)+tier(.60, 1.18, .50))
BR, SI = (.86, .62, .18), (.80, .82, .86); T = lambda C, r, n=8: [rod(a, b, r, BR, n) for a, b in zip(C, C[1:])]
bell = lambda c, r, l, col, rot: lathe(c, [(r*.14, 0), (r*.18, l*.45), (r*.32, l*.75), (r*.62, l*.93), (r, l), (r*.95, l-.01), (r*.55, l*.88), (.0, l*.5)], col, 20, rot); F = R('x', -math.pi/2)
join('trumpet', T([(0, .30, 1.43), (0, .62, 1.43)], .011)+T([(0, .40, 1.43), (0, .40, 1.36), (0, .60, 1.36), (0, .60, 1.43)], .012)+[bell((0, .60, 1.43), .075, .24, BR, F)]+[rod((0, .46+.03*i, 1.34), (0, .46+.03*i, 1.47), .012, SI, 6) for i in range(3)])
join('trombone', T([(.03, .28, 1.43), (.03, .95, 1.40), (.03, .95, 1.34), (.03, .40, 1.36)], .010)+T([(-.03, .55, 1.43), (-.03, .10, 1.46), (-.03, .10, 1.54), (-.03, .55, 1.52)], .011)+[bell((-.03, .52, 1.52), .11, .34, BR, F)])
co = [(.30*math.cos(a)+.05, .02+.02*a, 1.20+.34*math.sin(a)) for a in np.linspace(-.6, 5.2, 16)]; join('sousa', T(co, .035, 7)+[bell((-.12, .10, 1.72), .34, .46, BR, R('x', -1.15))])
join('snare', [lathe((0, .36, .84), [(0, 0), (.17, 0), (.18, .02), (.18, .20), (.17, .22), (0, .22)], (.92, .92, .95), 20), lathe((0, .36, .84), [(.186, 0), (.186, .025)], PB, 20), lathe((0, .36, .84), [(.186, .195), (.186, .22)], PB, 20)]); join('bassdrum', [lathe((-.17, .44, 1.08), [(0, 0), (.34, 0), (.36, .02), (.36, .32), (.34, .34), (0, .34)], (.94, .94, .92), 26, R('y', math.pi/2))]+[lathe((x, .44, 1.08), [(.368, 0), (.368, .03)], PB, 26, R('y', math.pi/2)) for x in (-.17, .14)])
P2 = [box((0, 0, 0), (2.4, 1.7, .14), (.12, .62, .26)), box((0, 0, .075), (2.2, 1.5, .02), (.30, .80, .40))]+[rod((x, y, 0), (x, y, 4.2), .014, K, 5) for x in (-1.1, 1.1) for y in (-.75, .75)]; join('flyer', P2)
join('stairs', [box((0, -.30*i, .11+.22*i), (1.5-.0*i, .32, .22), W) for i in range(5)]+[box((0, -.9, .5), (1.3, 1.2, 1.0), W)]); join('ball', [move(solid(lambda p: ell(p, (0, 0, 0), (.24, .24, .27)), (-.3, -.3, -.3), (.3, .3, .3), .05, 380, W), (0, 0, 0))])
save('y2022')
