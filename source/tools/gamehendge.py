"""2023 Gamehendge cast, puppets and bed (docs/GAGS.md #16).  python gamehendge.py unused MODELS_DIR
Reuses the figure builder in people.py, with a foam lizard head and feet for seated figures patched in."""
import ast, os, sys
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'people.py')).read()
T0 = ast.parse(src); T0.body = [n for n in T0.body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef, ast.Assign))]; import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); exec(compile(T0, 'people.py', 'exec'))
def lizard(p):                                                         # worn like a hat: broad flat snout over the performer's brow, bulging eyes on top
    d = smin(ell(p, (0, -.02, 1.755), (.150, .175, .115)), ell(p, (0, .155, 1.725), (.135, .175, .058)), .05); d = smin(d, np.minimum(*[ell(p, (s*.098, .045, 1.845), (.050, .056, .052)) for s in (-1, 1)]), .012)
    d = np.maximum(d, -ell(p, (0, .02, 1.615), (.105, .150, .095))); d = np.maximum(d, -(np.maximum(abs(p[..., 2]-1.712-.10*p[..., 0]**2)-.004, .06-p[..., 1])))
    return smin(d, cap(p, (0, -.12, 1.72), (0, -.115, 1.50), .070, .050), .04)
def crown(p): rr = np.hypot(p[..., 0], p[..., 1]+.004); return np.maximum(np.maximum(rr-.108-.10*np.clip(p[..., 2]-1.66, 0, 1), .094-rr-np.clip(1.70-p[..., 2], 0, 1)*3), abs(p[..., 2]-1.700)-.036)                       # low flat dark crown
def hood(p):                                                           # fleecy hood open at the face, standing crest on top
    d = smin(ell(p, (0, -.02, 1.615), (.128, .140, .158)), cap(p, (0, .05, 1.75), (0, -.10, 1.73), .045, .040), .05); return np.maximum(d, -ell(p, (0, .135, 1.585), (.074, .11, .090)))+.004*np.sin(p[..., 0]*95)*np.sin(p[..., 2]*88+p[..., 1]*70)
HATS.update(lizard=lizard, crown=crown, hood=hood); WIDE.append('lizard')
G1 = (.22, .42, .08)
performer('lizard', G1, G1, 9, G1, (G1, .06), G1, 'lizard', (.30, .50, .10), skin=(.40, .46, .22))
performer('forbin', (.34, .24, .20), (.34, .24, .20), 9, (.40, .37, .30), ((.12, .08, .06), .26), (.62, .61, .60))
performer('rutherford', (.86, .85, .80), (.36, .37, .40), 9, (.30, .29, .28), ((.10, .07, .05), .30), (.36, .37, .40), None, None, (.62, .27, .0), (.86, .85, .80))
JN = (.13, .18, .30)
performer('jimmy', (.36, .05, .08), (.36, .05, .08), 9, JN, (K, .08), (.24, .13, .07), arms=(((.34, .10, 1.16), (.30, .34, 1.02)), ((-.36, .06, 1.16), (-.38, .26, .98))), seated=1)
performer('grandma', (.78, .10, .16), (.78, .10, .16), 9, JN, ((.07, .05, .05), .30), (.80, .66, .46), arms=(((.31, .12, 1.14), (.17, .40, 1.15)), ((-.31, .12, 1.14), (-.17, .40, 1.15))), seated=1, longh=1)
performer('maroon', (.36, .05, .08), (.36, .05, .08), 9, JN, (K, .08), (.10, .07, .05))
performer('wilson', (.40, .05, .13), (.40, .05, .13), 9, K, (K, .30), (.07, .05, .05), 'crown', (.04, .035, .04), (.10, .40, .014), (.05, .05, .09))
performer('sloth', (.90, .88, .84), (.90, .88, .84), 9, (.90, .88, .84), ((.80, .78, .74), .08), (.88, .86, .82), 'hood', (.90, .88, .84), skin=(.42, .28, .20))
performer('tela', (.10, .52, .66), (.86, .64, .52), 0, (.86, .64, .52), ((.86, .64, .52), .04), (.24, .13, .07), None, None, (.70, .27, .022), (.12, .58, .74), 1)
performer('handler', (.10, .09, .11), (.10, .09, .11), 9, (.10, .09, .11), (K, .08), (.08, .06, .05), 'band', (.10, .09, .11))
performer('wolfe', (.88, .80, .72), (.88, .80, .72), 9, (.88, .80, .72), ((.42, .30, .20), .34), (.72, .56, .36), longh=1)
def solid(name, f, lo, hi, h, tris, paint, uv=lambda v: np.zeros((len(v), 2))):
    G = np.stack(np.meshgrid(*[np.arange(a, b, h) for a, b in zip(lo, hi)], indexing='ij'), -1); v, fc, *_ = marching_cubes(f(G).astype(np.float32), 0, spacing=(h,)*3); v = v+np.array(lo)
    if np.einsum('ij,ij->i', v[fc[:, 0]], np.cross(v[fc[:, 1]], v[fc[:, 2]])).sum() < 0: fc = fc[:, ::-1]
    me = bpy.data.meshes.new('t'); me.from_pydata(v.tolist(), [], fc.tolist()); ob = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(ob); m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = min(tris/len(fc), 1); e = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(ob)
    v = np.array([q.co for q in e.vertices]); e.calc_loop_triangles(); F = np.array([t.vertices for t in e.loop_triangles]); return v, F, paint(v), uv(v)
def join(name, L):
    V, F, C, U, n = [], [], [], [], 0
    for v, f, c, u in L: V.append(v); F.append(np.array(f)+n); C.append(np.broadcast_to(np.array(c, float), (len(v), 3)) if np.ndim(c) == 1 else c); U.append(u); n += len(v)
    V = np.vstack(V); mesh(name, V, np.vstack(F), np.vstack(C), np.vstack(U), np.zeros((len(V), 2)))
def box(c, s, col, u=(0, 0)):
    c, s = np.array(c, float), np.array(s, float)/2; v, f = [], []
    for ax in range(3):
        for sg in (-1, 1):
            o = np.zeros(3); o[ax] = sg*s[ax]; a = np.zeros(3); a[(ax+1) % 3] = s[(ax+1) % 3]; b = np.zeros(3); b[(ax+2) % 3] = s[(ax+2) % 3]; n = len(v); v += [c+o-a-b, c+o+a-b, c+o+a+b, c+o-a+b]; f += [(n, n+1, n+2), (n, n+2, n+3)] if sg > 0 else [(n, n+2, n+1), (n, n+3, n+2)]
    return np.array(v), f, col, np.tile(np.array(u, float), (len(v), 1))
# --- Famous Mockingbird: flies along +Y. UV.x = distance out along the wing, signed; UV.y = 1 for things that hang
def feather(o, d, n, ln, w, col, u, droop=.0, m=6):                      # curved blade with a raised quill; two faces
    o, d, n = (np.array(x, float) for x in (o, d, n)); d = d/np.linalg.norm(d); sd = np.cross(d, n); sd /= np.linalg.norm(sd); v, f = [], []
    for i in range(m+1):
        t = i/m; r = w*(.55+.45*min(t*4, 1))*(1-max(t-.72, 0)/.28*.80)**.8; p = o+d*ln*t-n*droop*t*t
        for k in (-1, 0, 1): v.append(p+sd*r*k+n*(.018 if k == 0 else 0)*(1-t))
        if i: a = (i-1)*3; f += [(a, a+3, a+1), (a+1, a+3, a+4), (a+1, a+4, a+2), (a+2, a+4, a+5)]
    v = np.array(v); return v, f, col, np.c_[np.full(len(v), 0.) if u is None else np.sign(u)*np.maximum(np.abs(v[:, 0]), .0), np.zeros(len(v))]
body = lambda p: smin(smin(smin(ell(p, (0, .05, 0), (.36, .72, .37)), ell(p, (0, -.55, .05), (.20, .62, .16)), .22), ell(p, (0, .66, .24), (.27, .31, .27)), .16), cap(p, (0, .92, .22), (0, 1.13, .15), .060, .008), .03)
def bpaint(v):
    c = np.tile(np.array([.92, .90, .88]), (len(v), 1)); c[(v[:, 1] > .955) & (abs(v[:, 0]) < .1)] = (.04, .035, .04); return c
P = [solid('b', body, (-.5, -1.35, -.5), (.5, 1.25, .65), .022, 2600, bpaint)]; WH, SH = (.95, .93, .91), (.70, .67, .68)
for s in (-1, 1):
    P.append(solid('w', lambda p: np.minimum(cap(p, (s*.20, .30, .14), (s*1.0, .46, .20), .125, .075), cap(p, (s*1.0, .46, .20), (s*1.75, .34, .20), .075, .03)), (min(s*.1, s*2), .05, -.1), (max(s*.1, s*2), .75, .45), .025, 420, lambda v: np.tile(np.array(WH), (len(v), 1)), lambda v: np.c_[v[:, 0], v[:, 0]*0]))
    for lay, (n, l0, l1, wd, z) in enumerate(((17, .72, 1.02, .085, .13), (15, .42, .56, .078, .185), (13, .24, .30, .070, .225))):
        for i in range(n):
            t = i/(n-1); x = .26+t*(1.46 if lay == 0 else 1.36); y = .30+.16*np.sin(min(x, 1.0)*1.57)-max(x-1, 0)*.10; a = max(t-.35, 0)/.65; a = a*a*1.22*(1 if lay == 0 else .85); P.append(feather((s*x, y, z), (s*np.sin(a), -np.cos(a), -.05), (0, 0, 1), l0+(l1-l0)*np.sin(t*2.6), wd, WH if (i+lay) % 2 else tuple(.92*c for c in WH), s, .05))
for i in range(11): a = (i-5)*.125; P.append(feather((a*.18, -.85, .06+.006*abs(i-5)), (np.sin(a), -np.cos(a), -.10), (0, 0, 1), .92-.02*abs(i-5), .080, WH if i % 2 else SH, None, .04))
def lathe(c, prof, col, n=20):
    v = [(c[0]+r*np.cos(2*np.pi*k/n), c[1]+r*np.sin(2*np.pi*k/n), c[2]+z) for r, z in prof for k in range(n)]; f = []
    for i in range(len(prof)-1):
        for k in range(n): a, b = i*n+k, i*n+(k+1) % n; f += [(a, b, b+n), (a, b+n, a+n)]
    return np.array(v), f, col, np.zeros((len(v), 2))
P += [lathe((0, .60, .47), [(0, -.012), (.33, -.012), (.33, .012), (.20, .014)], (.035, .03, .035)), lathe((0, .60, .47), [(.202, .0), (.204, .10)], (.78, .05, .04)), lathe((0, .60, .47), [(.20, .10), (.19, .28), (.225, .46), (0, .46)], (.035, .03, .035))]
for s in (-1, 1): P.append(solid('l', lambda p: cap(p, (s*.12, -.12, -.25), (s*.12, -.10, -.56), .030, .024), (s*.12-.08, -.25, -.62), (s*.12+.08, .02, -.18), .018, 90, lambda v: np.tile(np.array([.25, .20, .18]), (len(v), 1))))
P += [box((0, -.10, -.76), (.62, .13, .46), (.03, .035, .045), (0, 1)), box((0, -.10, -.76), (.60, .10, .47), (.80, .74, .58), (0, 1)), box((0, -.03, -.76), (.30, .012, .20), (.70, .52, .16), (0, 1))]
join('bird', P)
# --- multibeast: a shaggy long-necked body carried at shoulder height. UV.x = neck/leg/tail tag for the shader, UV.y = weight
tuft = lambda p: .022*np.sin(p[..., 0]*31+p[..., 2]*8)*np.sin(p[..., 1]*27+p[..., 2]*7)
def beast(p):                                                          # the big one: carried level, neck low then up, tail curling up behind, several people's legs under the fringe
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; b = smin(ell(p, (0, 0, 1.52), (.42, 1.12, .40)), ell(p, (0, -.55, 1.66), (.32, .55, .30)), .14); b = smin(b, np.maximum(ell(p, (0, -.05, 1.25), (.45, 1.10, .66)), -(z-.80-.10*np.sin(y*17)*np.cos(x*9)-.05*np.sin(x*23+y*5))), .06)
    nk = smin(smin(cap(p, (0, .85, 1.60), (0, 1.45, 1.42), .25, .19), cap(p, (0, 1.45, 1.42), (0, 1.88, 1.86), .19, .15), .10), cap(p, (0, 1.88, 1.86), (0, 2.02, 2.42), .15, .13), .08); hd = smin(ell(p, (0, 2.12, 2.56), (.19, .25, .19)), smin(ell(p, (0, 2.38, 2.50), (.125, .20, .075)), ell(p, (0, 2.34, 2.40), (.105, .17, .050)), .02), .06)
    e = np.minimum(*[smin(cap(p, (s*.12, 2.02, 2.68), (s*.34, 1.92, 2.70), .055, .015), cap(p, (s*.07, 2.06, 2.72), (s*.16, 1.94, 2.98), .026, .016), .01) for s in (-1, 1)]); l = np.minimum.reduce([cap(p, (s*.22, y0, 1.0), (s*.23, y0+.03, .06), .085, .060) for s in (-1, 1) for y0 in (-.70, 0, .66)])
    ey = np.minimum(*[ell(p, (s*.135, 2.22, 2.66), (.055, .055, .055)) for s in (-1, 1)]); t = smin(smin(cap(p, (0, -1.0, 1.62), (0, -1.62, 1.55), .13, .085), cap(p, (0, -1.62, 1.55), (0, -2.02, 1.98), .085, .06), .08), ell(p, (0, -2.12, 2.16), (.09, .16, .22)), .05)
    return np.minimum(smin(smin(smin(b, nk, .14), smin(hd, e, .02), .05), np.minimum(l, t), .04)+tuft(p)*np.where(y > 1.95, .35, 1.), ey)
def fur(v):
    x, y, z = v.T; st = np.sin(y*5.3+np.sin(z*3.1+y*2)*1.7+x*3)+.6*np.sin(y*17+z*13)*np.sin(x*15+z*5); c = np.array([.62, .46, .36])+np.clip(st, -1.2, 1.2)[:, None]*np.array([.09, .10, .10]); hd = y > 1.92; c[hd & (z > 2.2)] = (.82, .70, .60)
    c[(y > 2.2) & (abs(z-2.445) < .030)] = (.10, .03, .04); c[(y > 2.2) & (z < 2.43) & (z > 2.3)] = (.62, .26, .28); c[(z > 2.74)] = (.22, .14, .10); e = np.minimum(np.linalg.norm(v-[.135, 2.22, 2.66], axis=1), np.linalg.norm(v-[-.135, 2.22, 2.66], axis=1)); c[e < .062] = (.92, .84, .30); c[(e < .070) & (y > 2.255) & (z < 2.685)] = (.02, .02, .02)
    s = (abs(y+.30) < .42) & (z > 1.62) & (z < 2.1) & (abs(x) < .40); c[s] = (.62, .10, .07); c[s & (np.sin(y*40) > .3)] = (.86, .50, .12); c[(z < .74) & (abs(x) > .12)] = (.09, .07, .08); c[z < .14] = (.03, .03, .03); c[(y < -2.0)] = (.16, .11, .12); return c
buv = lambda v: np.c_[np.where((v[:, 2] < .82) & (abs(v[:, 0]) > .12), 1., np.where(v[:, 1] < -1.15, 2., 0.)), np.where(v[:, 2] < .82, np.clip((.95-v[:, 2])/.8, 0, 1), np.where(v[:, 1] < -1.15, np.clip((-1.15-v[:, 1])/1., 0, 1), np.where(v[:, 1] > 1.1, np.clip((v[:, 1]-1.1)/1.1, 0, 1), 0)))]
join('beast', [solid('b', beast, (-.62, -2.4, -.02), (.62, 2.65, 3.1), .027, 7000, fur, buv)])
# --- the small herd: a woolly head on a long bare neck, held up by the person inside. Yellow eyes, feather crest
def calf(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; b = np.maximum(smin(ell(p, (0, -.10, 1.42), (.34, .52, .26)), ell(p, (0, -.08, 1.20), (.36, .55, .40)), .08), -(z-.95-.07*np.sin(y*21)*np.cos(x*15))); nk = smin(cap(p, (0, .22, 1.45), (0, .40, 2.20), .12, .085), cap(p, (0, .40, 2.20), (0, .42, 2.95), .085, .075), .06)
    wool = .016*np.sin(x*48)*np.sin(z*52+y*12)*np.sin(y*46); hd = smin(ell(p, (0, .46, 3.08), (.17, .19, .17))+wool, ell(p, (0, .66, 3.02), (.095, .13, .070)), .03); ey = np.minimum(*[ell(p, (s*.105, .575, 3.14), (.045, .045, .045)) for s in (-1, 1)])
    f = np.minimum.reduce([cap(p, (s*.05, .40, 3.22), (s*(.10+.09*k), .30-.10*k, 3.46-.06*k), .013, .030) for s in (-1, 1) for k in (0, 1)]); t = smin(cap(p, (0, -.52, 1.40), (0, -.86, 1.62), .05, .04), ell(p, (0, -.95, 1.72), (.07, .13, .15)), .04); return np.minimum(smin(smin(smin(b+tuft(p), nk, .08), hd, .03), np.minimum(f, t), .015), ey)
def wool(v):
    x, y, z = v.T; c = np.tile(np.array([.84, .80, .74]), (len(v), 1)); c[(z > 1.75) & (z < 2.90)] = (.60, .46, .32); c[(z > 1.75) & (z < 2.90) & (np.sin(z*34+np.sin(y*20)) > .5)] = (.46, .33, .22); c[(y > .62) & (abs(z-2.995) < .020)] = (.03, .02, .02); c[(z > 3.27)] = (.24, .17, .14)
    e = np.minimum(np.linalg.norm(v-[.105, .575, 3.14], axis=1), np.linalg.norm(v-[-.105, .575, 3.14], axis=1)); c[e < .053] = (.96, .84, .08); c[(e < .060) & (y > .605) & (abs(z-3.14) < .020)] = (.02, .02, .02); return c
join('calf', [solid('c', calf, (-.5, -1.2, .8), (.5, .95, 3.6), .023, 3600, wool, lambda v: np.c_[np.where(v[:, 1] < -.55, 2., 0.), np.clip((v[:, 2]-1.6)/1.5, 0, 1)])])
# --- Jimmy's bed: long side to the house, head at -X. UV.y = 1 marks the ringed cushion
WD, TL = (.50, .20, .07), (.10, .30, .29); rb = lambda p, c, s, r: np.linalg.norm(np.maximum(np.abs(p-np.array(c))-(np.array(s)-r), 0), axis=-1)-r; flat = lambda c: (lambda v: np.tile(np.array(c), (len(v), 1)))
B = [box((-.42, -.02, .025), (3.30, 1.34, .05), (.10, .30, .10)), box((-.42, -.02, .053), (3.06, 1.10, .01), (.16, .40, .14)), box((0, 0, .28), (2.05, .98, .14), WD), box((1.05, .46, .30), (.08, .08, .60), WD), box((1.05, -.46, .30), (.08, .08, .60), WD), box((1.05, 0, .46), (.05, .90, .16), WD), box((-1.05, .46, .56), (.08, .08, 1.12), WD), box((-1.05, -.46, .56), (.08, .08, 1.12), WD)]
B += [box((-1.05, 0, z), (.05, .88, .17), TL) for z in (.62, .82, 1.02)]+[box((-1.10, -.22, .80), (.05, .30, .62), (.09, .11, .17)), box((-1.13, -.22, .84), (.012, .06, .56), (.42, .12, .10))]
B += [solid('m', lambda p: rb(p, (0, 0, .44), (1.0, .47, .12), .05), (-1.1, -.6, .2), (1.1, .6, .65), .03, 400, flat((.86, .56, .36))), solid('p', lambda p: ell(p, (-.78, -.06, .66), (.22, .36, .12))+.012*np.sin(p[..., 1]*14), (-1.05, -.5, .4), (-.45, .4, .9), .025, 420, flat((.88, .86, .82))),
     solid('q', lambda p: rb(p-np.stack([0*p[..., 0], 0*p[..., 0], .030*np.sin(p[..., 0]*9+p[..., 1]*5)+.018*np.sin(p[..., 0]*19-p[..., 1]*13)], -1), (.36, .05, .47), (.68, .53, .14), .06), (-.45, -.65, .2), (1.15, .72, .78), .024, 1900, lambda v: np.where((np.sin(v[:, 0]*24+v[:, 1]*9) > .3)[:, None], [[.06, .08, .22]], [[.10, .12, .32]])),
     solid('d', lambda p: ell(p, (.80, -.16, .74), (.24, .34, .13)), (.5, -.6, .55), (1.1, .25, .95), .022, 700, flat((.12, .20, .34)), lambda v: np.c_[v[:, 0]*0, v[:, 0]*0+1]),
     box((-1.60, 0, .33), (.58, .52, .62), (.36, .20, .09)), box((-1.60, .265, .47), (.48, .012, .18), (.24, .12, .05)), box((-1.60, .265, .24), (.48, .012, .18), (.24, .12, .05)),
     box((-1.60, 0, .69), (.50, .42, .09), (.50, .50, .52)), lathe((-1.64, 0, .735), [(0, .022), (.055, .022), (.055, .021)], (.70, .10, .06)), lathe((-1.64, 0, .735), [(.055, .020), (.10, .021), (.12, .018), (.155, .021), (.165, .012), (.165, 0)], (.02, .02, .022)), lathe((-1.40, .13, .735), [(0, .05), (.022, .05), (.022, 0)], (.6, .6, .62)), box((-1.47, .08, .785), (.17, .012, .012), (.75, .75, .78))]
join('bed', B)
join('book', [box((s*.115, 0, .012), (.225, .30, .022), (.62, .56, .42)) for s in (-1, 1)]+[box((0, 0, -.004), (.48, .32, .010), (.14, .22, .10))])
bpy.ops.export_scene.gltf(filepath=OUT+'/gamehendge.glb', export_materials='NONE', export_vertex_color='ACTIVE'); print('ok', [(o.name, len(o.data.polygons)) for o in bpy.data.objects])
