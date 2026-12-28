"""Dec 31, 1997 (docs/GAGS.md #2): the projection sphere around the scoreboard, four floor projectors.   python y1997.py - MODELS_DIR"""
from kit import *
W, K = (.93, .92, .90), (.07, .07, .08); RR, CUT = 6.4, .20                # radius; top cut off CUT*R above the middle
N = 44; prof = [(max(RR*math.cos(b), .001), RR*math.sin(b)) for b in np.linspace(-math.pi/2, math.asin(CUT), 26)]
join('sphere', [lathe((0, 0, 0), prof, W, 72)]); join('hoop', [lathe((0, 0, RR*CUT), [(RR*math.cos(math.asin(CUT))-.05, -.05), (RR*math.cos(math.asin(CUT))+.05, -.05), (RR*math.cos(math.asin(CUT))+.05, .05), (RR*math.cos(math.asin(CUT))-.05, .05)], (.5, .5, .55), 72)])
join('projector', [box((0, 0, .45), (.7, .8, .9), K), box((0, 0, 1.12), (.62, .95, .36), (.16, .16, .18), rot=R('x', .75)), lathe((0, .34, 1.42), [(.0, 0), (.13, 0), (.15, .14), (.13, .16), (0, .10)], (.7, .75, .9), 20, R('x', -.82))])
join('orb', [solid(lambda p: np.linalg.norm(p, axis=-1)-.5, (-.6, -.6, -.6), (.6, .6, .6), .08, 500, W)]); save('y1997')
