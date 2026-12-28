"""The four hot dog riders of December 31, 2010, seated, posed after stills of the ride (docs/REFERENCES.md). Faces: band.py.   python riders.py - MODELS_DIR"""
from kit import *
import gear as Gr
detail(.8); SK = (.86, .64, .52); DR = (.50, .54, .62); K = (.05, .05, .06); JN = (.12, .15, .22); hold = 'hold'
# Fishman: right hand in the mouth of the pale sack, left holding its neck; Trey: souvenir dog in both hands; Mike: camera up at his face; Page: dog in his left hand, right hand on the bun
fish = (((.33, .10, 1.20), (.13, .33, 1.19), (-.45, .80, -.15), (-.2, .1, 1), 'hold'), ((-.34, .10, 1.20), (-.11, .35, 1.23), (.35, .85, .10), (.1, 0, 1), 'hold'))
trey = (((.33, .06, 1.18), (.165, .27, 1.23), (-.45, .85, .15), (-.3, .1, 1), 'hold'), ((-.33, .06, 1.18), (-.165, .27, 1.23), (.45, .85, .15), (.3, .1, 1), 'hold'))
mike = (((.27, .13, 1.22), (.095, .235, 1.475), (-.30, .35, .85), (-.8, -.2, .3), 'hold'), ((-.27, .13, 1.22), (-.095, .235, 1.475), (.30, .35, .85), (.8, -.2, .3), 'hold'))
page = (((.40, .04, 1.20), (.40, .24, 1.05), (.10, .85, -.45), (-1, .1, 0), 'relax'), ((-.33, .06, 1.18), (-.17, .29, 1.20), (.45, .85, .15), (.3, .1, 1), 'hold'))
performer('riderFish', DR, DR, .09, DR, (K, .1), (.22, .15, .11), arms=fish, seated=1, head=9, locks='short02', shirt='tee', weight=.10, gear=[Gr.sack((.02, .43, 1.25), (.10, .58, 1.05), .175, (.60, .80, .80))])
performer('riderTrey', (.13, .14, .17), (.13, .14, .17), 9, JN, (K, .1), (.62, .33, .17), locks='short03', head=2, arms=trey, seated=1, gear=Gr.foamdog((0, .375, 1.285), (1, 0, .12), 1.45))
performer('riderMike', (.27, .22, .22), (.27, .22, .22), .22, JN, (K, .1), (.66, .65, .64), locks='short03', arms=mike, seated=1, gear=[*Gr.camera((0, .285, 1.585))])
performer('riderPage', (.10, .15, .32), (.10, .15, .32), .24, JN, (K, .1), (.24, .17, .13), longh=3, arms=page, seated=1, gear=Gr.foamdog((-.02, .395, 1.28), (.9, 0, .35), 1.45))
save('riders')
