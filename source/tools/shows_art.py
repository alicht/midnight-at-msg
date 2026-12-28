"""Printed artwork for the later productions: milk cartons (2025), year digits (2022), the volleyball face (2002). All drawn here.   python3 shows_art.py FONT_DIR game/textures"""
import sys, math
from PIL import Image, ImageDraw, ImageFont
F, OUT = sys.argv[1:3]; Q = 2; A = Image.new('RGB', (2048*Q, 1024*Q), (0, 0, 0)); d = ImageDraw.Draw(A)
W, R, B, K = (238, 236, 230), (196, 24, 34), (28, 84, 176), (20, 20, 24)
def text(t, cx, cy, w, h, c, f='Anton-Regular.ttf', rot=0):
    ft = ImageFont.truetype(f'{F}/{f}', 200); x0, y0, x1, y1 = ft.getbbox(t); L = Image.new('L', (x1-x0, y1-y0)); ImageDraw.Draw(L).text((-x0, -y0), t, 255, ft); L = L.resize((int(w*Q), int(h*Q)), Image.LANCZOS); L = L.rotate(rot, expand=True, resample=Image.BICUBIC); A.paste(c, (int(cx*Q-L.width/2), int(cy*Q-L.height/2)), L)
rect = lambda x0, y0, x1, y1, c: d.rectangle((x0*Q, y0*Q, x1*Q-1, y1*Q-1), fill=c); ell = lambda x, y, rx, ry, c: d.ellipse(((x-rx)*Q, (y-ry)*Q, (x+rx)*Q, (y+ry)*Q), fill=c); poly = lambda P, c: d.polygon([(x*Q, y*Q) for x, y in P], fill=c)
bg = [W, R, W, B, (206, 172, 124), (232, 132, 160)]
for k in range(6): rect(k*256, 0, k*256+256, 384, bg[k]); rect(k*256, 26, k*256+256, 29, tuple(int(v*.7) for v in bg[k])); rect(k*256, 98, k*256+256, 100, tuple(int(v*.8) for v in bg[k]))
for a in range(8): ell(128+42*math.cos(a*math.pi/4), 178+42*math.sin(a*math.pi/4), 21, 21, R)      # 0: white, red flower
ell(128, 178, 22, 22, W); text('MILK', 128, 268, 168, 56, R); text('GRADE A', 128, 318, 110, 22, R); text('MILK', 128, 64, 90, 32, R)
poly([(256, 250), (512, 130), (512, 250), (256, 370)], W); text('MILK', 384, 250, 200, 78, R, rot=25); text('MILK', 384, 64, 100, 34, W)      # 1: red, white diagonal band
x = 512; rect(x+16, 112, x+240, 368, R); rect(x+28, 124, x+228, 356, W); ell(x+120, 215, 56, 32, B); ell(x+184, 190, 22, 18, B); poly([(x+172, 176), (x+166, 160), (x+182, 174)], B); poly([(x+190, 174), (x+204, 160), (x+200, 178)], B)      # 2: red frame, blue cow
for u in (78, 98, 142, 162): rect(x+u, 235, x+u+11, 276, B)
ell(x+104, 208, 14, 10, W); ell(x+142, 224, 11, 8, W); text('MILK', x+128, 316, 150, 48, R); text('MILK', x+128, 64, 100, 34, B)
x = 768; rect(x, 230, x+256, 384, W); ell(x+128, 218, 100, 56, W); ell(x+128, 218, 92, 49, R); text('MILK', x+128, 218, 140, 52, W); text('WHOLE', x+128, 326, 130, 34, B); text('MILK', x+128, 64, 100, 34, W)      # 3: blue and white, red oval
x = 1024; rect(x+20, 130, x+236, 134, K); text('CHOCOLATE', x+128, 176, 206, 46, (96, 52, 26)); text('MILK', x+128, 254, 180, 76, (96, 52, 26)); rect(x+20, 316, x+236, 320, K); text('MILK', x+128, 64, 100, 34, (96, 52, 26))      # 4: tan
x = 1280; ell(x+128, 200, 74, 74, W); ell(x+100, 206, 30, 32, (214, 40, 74)); ell(x+150, 206, 30, 32, (214, 40, 74)); poly([(x+72, 216), (x+178, 216), (x+126, 262)], (214, 40, 74)); text('MILK', x+128, 322, 160, 56, W); text('MILK', x+128, 64, 100, 34, W)      # 5: pink
for i in range(10): text(str(i), i*204.8+102.4, 512, 104 if i == 1 else 150, 216, (255, 255, 255), 'SairaExtraCondensed-Bold.ttf')
rect(0, 640, 384, 1024, W)                                                # volleyball with a red hand-print face
for a in range(3):
    for q in (-.35, 0, .35): t = a*2.094+.3; pts = [((192+(u*math.cos(t)-(q*150+u*u*.0011*(1 if q >= 0 else -1))*math.sin(t)))*Q, (832+(u*math.sin(t)+(q*150+u*u*.0011*(1 if q >= 0 else -1))*math.cos(t)))*Q) for u in range(0, 190, 8)]; d.line(pts, fill=(186, 184, 176), width=3*Q)
ell(192, 842, 84, 92, (178, 30, 26))
for i, (u, l) in enumerate(((-60, 40), (-32, 62), (0, 70), (32, 60), (62, 36))): poly([(192+u*.95-13, 790), (192+u*1.25-9, 760-l), (192+u*1.25+9, 760-l), (192+u*.95+13, 790)], (178, 30, 26))
ell(160, 818, 15, 19, W); ell(222, 818, 15, 19, W); poly([(188, 836), (197, 836), (200, 866), (182, 866)], W); d.arc((150*Q, 850*Q, 236*Q, 910*Q), 15, 165, fill=W, width=9*Q)
X0, Y0, CRM, BL = 420, 650, (232, 224, 198), (58, 128, 190); rect(X0, Y0, 1550, 1008, CRM)      # the freezer front, redrawn from the look of the photos: stripes, scallops, arched lettering, two cones, a checked band
for i, h in enumerate((7, 7, 9)): rect(X0+16, Y0+14+i*13, 1534, Y0+14+i*13+h, BL)
for i in range(45): ell(X0+16+15+i*24, Y0+50, 11, 9, BL)
for i in range(137):
    for j in range(7):
        if (i+j) % 2 == 0 or j in (0, 6): rect(X0+16+i*8, Y0+286+j*8, X0+16+i*8+8, Y0+294+j*8, BL)
def arched(t, cy, w, h, k):
    n = len(t); u = [.45 if c in " '" else .62 if c == 'I' else 1 for c in t]; x = 985-w/2; un = w/sum(u)
    for c, q in zip(t, u):
        m = x+q*un/2; v = (m-985)/(w/2); hh = h*(1+.16*v*v)
        if c == "'": poly([(m-6, cy-hh/2), (m+8, cy-hh/2), (m, cy-hh/2+26)], (206, 52, 34))
        elif c != ' ': text(c, m, cy+k*v*v, q*un*.90, hh, (206, 52, 34), 'Graduate-Regular.ttf', -v*4); text(c, m+3, cy+k*v*v, q*un*.90, hh, (206, 52, 34), 'Graduate-Regular.ttf', -v*4)
        x += q*un
arched("IT'S ICE", 758, 290, 84, 10); arched('CREAM', 862, 300, 92, 10)
for cx, cy in ((752, 770), (1222, 806)): poly([(cx-27, cy+12), (cx+27, cy+12), (cx, cy+112)], (190, 140, 84)); ell(cx, cy, 34, 28, (246, 244, 238)); ell(cx, cy-20, 25, 22, (246, 244, 238)); ell(cx, cy-44, 9, 9, (206, 40, 34))
A.resize((2048, 1024), Image.LANCZOS).save(OUT+'/shows.png')
