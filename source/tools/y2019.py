"""Dec 31, 2019, "Send in the Clones" (docs/GAGS.md #13): platforms, the four band looks and their clones.   python y2019.py - MODELS_DIR"""
from kit import *
import gear as Gr
W, K = (.93, .92, .90), (.06, .06, .07); SK = (.86, .64, .52); BL, GR, RE, YE = (.10, .27, .72), (.10, .62, .22), (.66, .07, .11), (.92, .70, .04)
def curls(p): q = p-np.array([0, -.012, 1.665]); return np.maximum(ell(q, (0, 0, 0), (.125, .13, .115))+.014*np.sin(q[..., 0]*75)*np.sin(q[..., 1]*70)*np.sin(q[..., 2]*72), np.minimum(q[..., 1]-.055, 9*(q[..., 2] < .035)))
HATS['curls'] = curls; H = {'P': (.34, .24, .16), 'T': (.60, .30, .13), 'F': (.20, .13, .09), 'M': (.74, .73, .71)}
detail(.8); performer('cloneP', BL, BL, 9, BL, (W, .10), H['P'], longh=1); performer('cloneT', GR, GR, 9, GR, (W, .10), H['T'], longh=1); performer('cloneF', RE, RE, .10, SK, (K, .12), H['F'], 'curls', H['F'], (.44, .33, 0), RE); performer('cloneM', YE, YE, 9, YE, (W, .10), H['M'], 'curls', H['M'])
performer('bandP', BL, BL, 9, BL, (W, .10), H['P'], longh=3, arms=keys); performer('bandT', GR, GR, 9, GR, (W, .10), H['T'], longh=3, arms=play); performer('bandF', RE, RE, .10, SK, (K, .12), H['F'], 'curls', H['F'], arms=sticks, seated=1); performer('bandM', YE, YE, 9, YE, (W, .10), H['M'], longh=0, arms=Gr.playB)
G = (.93, .95, 1.0); L = [box((0, 0, 0), (3.3, 2.7, .16), W), box((0, 0, .085), (3.1, 2.5, .012), (.30, .30, .32))]
L += [box((0, s*1.36, 0), (3.34, .03, .06), G, (2.2, 0)) for s in (-1, 1)]+[box((s*1.66, 0, 0), (.03, 2.72, .06), G, (2.2, 0)) for s in (-1, 1)]+[box((x, 0, -.18), (.08, 2.6, .14), K) for x in (-1.2, 0, 1.2)]
for x in (-1.2, -.4, .4, 1.2):
    for y in (-.9, .9): L += [lathe((x, y, -.52), [(.13, 0), (.15, .12), (.10, .28), (.03, .34)], K, 12), lathe((x, y, -.525), [(0, 0), (.115, .003)], W, 12, u=(2.6, 0))]
join('platform', L); save('y2019')
