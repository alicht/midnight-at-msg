"""Repeats the sums of game/shaders/play.gdshaderinc for 64 beats: do the arms reach, do the sticks meet the drums, does anything jump?   python tools/play_check.py"""
import re, os, numpy as np
s = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../game/shaders/play.gdshaderinc')).read(); num = lambda t: [float(x) for x in re.findall(r'-?\d+\.\d+|-?\d+(?=[,)])', t)]
arr = lambda n, k: np.array(num(re.search(r'const \w+ '+n+r'\b[^=]*= (.*?);', s).group(1).split('(', 1)[1])).reshape(-1, k).squeeze()
PS, PE, PW, NECK, ACROSS, PAD = [arr(n, 3) for n in ('PS', 'PE', 'PW', 'NECK', 'ACROSS', 'PAD')]; STRUM, FRET, CHORD, SLOPE, FR, FL = [arr(n, 1) for n in ('BAR_STRUM', 'FRET', 'CHORD', 'SLOPE', 'FILLR', 'FILLL')]
ss = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1)); mix = lambda a, b, t: a+(b-a)*t; hop = lambda a, b, f, l: mix(a, b, ss(1-l, 1, f)); U = lambda v: v/np.linalg.norm(v)
def pad(k, r): e = int(k % 8); fill = (k//8) % 4 > 2.5; return int((FR if r else FL)[e]) if fill else (6 if r else 0)
def lift(k, r): e = k % 4; fill = (k//8) % 4 > 2.5 and k % 8 > 3.5; return .17 if fill else ((.10 if k % 2 < .5 else .07) if r else (.22 if .5 < e < 1.5 else .05))
def target(mode, r, b):                                                    # wrist, and for drums the stick tip
    W = PW[(mode-1)*2+(0 if r else 1)].copy(); slot = b*.5 if mode == 2 else b; k = int(slot//1); f = slot % 1
    if mode <= 2:
        if r: bar = int(b//4); A = .009 if mode == 2 else hop(STRUM[bar % 8], STRUM[(bar+1) % 8], (b/4) % 1, .10); return W+ACROSS*np.sin(6.2832*b*(2 if A < .02 else 1))*A-NECK*.010*np.sin(b*.39), None
        return W+NECK*(hop(FRET[k % 16], FRET[(k+1) % 16], f, .14 if mode == 2 else .25)+.0035*np.sin(b*19)*ss(.2, .5, f)), None
    if mode == 4: h = 0 if r else 5; o = hop(CHORD[(k+h) % 16], CHORD[(k+h+1) % 16], f, .30); run = np.sin(b*1.5708)*ss(.3, .9, np.sin(b*.3927))*.05 if r else 0; e = (b*(2 if r else 1)) % 1; return W+[o+run, .026*np.sin(e*np.pi)*(.7 if r else 1)-.004, 0], None
    j = b*2//1; f = (b*2) % 1; p, q = pad(j, r), pad(j+1, r); m = ss(.05, .9, f); up = lift(j+1, r)*np.sin(np.pi*f**1.25); S = PS*[1 if r else -1, 1, 1]; T = mix(PAD[p], PAD[q], m); rest = np.array([-.101, -.079, -.391] if r else [.096, -.079, -.399])
    d = T-S; d[1] = 0; d = U(U(d)-[0, mix(SLOPE[p], SLOPE[q], m), 0]); W = T-d*np.linalg.norm(rest)+[0, up*.4, 0]; return W, W+U(T+[0, up, 0]-W)*np.linalg.norm(rest)
ok = True; dt = 1.72/60
for mode, name in ((1, 'guitar'), (2, 'bass'), (3, 'drums'), (4, 'keys')):
    for r in (True, False):
        i = (mode-1)*2+(0 if r else 1); S = PS*[1 if r else -1, 1, 1]; reach = np.linalg.norm(PE[i]-S)+np.linalg.norm(PW[i]-PE[i])-.004; w = [target(mode, r, b) for b in np.arange(0, 64, dt)]; P = np.array([q[0] for q in w]); d = np.linalg.norm(P-S, axis=1); v = np.linalg.norm(np.diff(P, axis=0), axis=1)*60; miss = 0.
        if mode == 3: miss = max(np.linalg.norm(target(3, r, k/2+1e-6)[1]-PAD[pad(k, r)]) for k in range(128))
        good = d.max() <= reach and miss < .01 and v.max() < 6; ok &= good; print(f'{name:6} {"right" if r else "left ":5} furthest {d.max():.2f} of {reach:.2f} m, fastest {v.max():.1f} m/s, stick misses by {miss*1000:.1f} mm  {"ok" if good else "BAD"}')
print('PLAY', 'ok' if ok else 'FAILED'); raise SystemExit(not ok)
