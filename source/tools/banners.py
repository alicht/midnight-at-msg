"""Rafter banners, late 2026, drawn from stills (docs/REFERENCES.md).   python3 banners.py FONT_DIR game/textures
Team crests are redrawn by hand from photos of the real banners; they are the marks of the Knicks and Rangers, shown because the real banners carry them. Atlas 2048 x 4096: rows of 8 tall banners (256 x 448) in the order they hang, left to right as seen from the floor: Rangers row, then Knicks row; then 4 wide ones (512 x 256) at y 3584."""
import sys, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F, OUT = sys.argv[1:3]; A = Image.new('RGB', (2048, 4096), (20, 60, 140)); Q = 3
def font(n, s): return ImageFont.truetype(f'{F}/{n}', int(s*Q))
SA, GR, AN, NE = 'SairaExtraCondensed-Bold.ttf', 'Graduate-Regular.ttf', 'Anton-Regular.ttf', 'TiltNeon.ttf'
class B:
    def __init__(s, w, h, bg): s.im = Image.new('RGB', (w*Q, h*Q), bg); s.d = ImageDraw.Draw(s.im); s.w, s.h = w, h
    def text(s, t, cx, cy, wd, ht, col, f=SA, edge=None, ew=0, bold=0):   # fit text into a box, squeezing it the way block banner lettering is squeezed
        if f == GR and t.isdigit(): t = t.replace('0', 'O')      # its zero has a dot in the middle
        ft = font(f, 160); m = int((ew+bold)*Q*2)+4; x0, y0, x1, y1 = ft.getbbox(t); L = Image.new('L', (x1-x0+2*m, y1-y0+2*m)); k = (y1-y0)/(ht*Q); ImageDraw.Draw(L).text((m-x0, m-y0), t, 255, ft, stroke_width=int(bold*Q*k)); E = None
        if edge: E = Image.new('L', L.size); ImageDraw.Draw(E).text((m-x0, m-y0), t, 255, ft, stroke_width=int((ew+bold)*Q*k))
        sz = (int(wd*Q*L.width/(L.width-2*m)), int(ht*Q*L.height/(L.height-2*m))); at = (int(cx*Q-sz[0]/2), int(cy*Q-sz[1]/2))
        if edge: s.im.paste(edge, at, E.resize(sz, Image.LANCZOS))
        s.im.paste(col, at, L.resize(sz, Image.LANCZOS))
    def bar(s, y0, y1, col): s.d.rectangle((0, y0*Q, s.w*Q, y1*Q), fill=col)
    def poly(s, P, col): s.d.polygon([(x*Q, y*Q) for x, y in P], fill=col)
    def put(s, x, y): A.paste(s.im.resize((s.w, s.h), Image.LANCZOS), (x, y))
BL, RD, WH, NV, OR = (22, 74, 170), (206, 28, 48), (240, 240, 236), (18, 44, 112), (238, 108, 34); KB = (0, 92, 185); i = 0
def slot(b):
    global i
    b.put(i % 8*256, i//8*448); i += 1
def retired(name, n):                                                      # Rangers: white sweater banner, striped top and bottom, blue numeral edged in red
    b = B(256, 448, WH)
    for y0, y1, c in ((0, 34, BL), (40, 48, RD), (54, 60, BL), (372, 380, BL), (386, 408, RD), (414, 422, BL), (434, 448, BL)): b.bar(y0, y1, c)
    b.text(name, 128, 104, min(200, 27*len(name)+10), 42, NV, GR, bold=1.5); b.text(n, 128, 246, 86 if len(n) == 1 else 176, 176, BL, GR, RD, 6, 1.5); slot(b)
def shield(b, cx, y, w, h):                                                # Rangers: name running down across from the upper left, red above it, white below
    X = lambda P: [(cx+u*w/2, y+v*h) for u, v in P]; E = [(-1.0, .02), (-.52, .075), (0, .0), (.52, .075), (1.0, .02), (.93, .20), (.93, .70), (.86, .80), (.45, .90), (0, 1.0), (-.45, .90), (-.86, .80), (-.93, .70), (-.93, .20)]
    b.poly(X(E), WH); I = [(u*.945, .5+(v-.5)*.935) for u, v in E]; b.poly(X(I), BL); I = [(u*.90, .5+(v-.5)*.885) for u, v in E]; m = Image.new('L', b.im.size); ImageDraw.Draw(m).polygon([(px*Q, py*Q) for px, py in X(I)], fill=255); t = B(b.w, b.h, BL)
    t.poly(X([(-.2, .29), (1.2, .29), (1.2, .84)]), RD); t.poly(X([(-1.2, .47), (-1.2, 1.1), (.55, 1.1), (.36, .99)]), WH)
    for q in ([(-1.2, .27), (1.2, .27), (1.2, .30), (-1.2, .30)], [(-.27, .27), (-.20, .27), (1.2, .80), (1.2, .85)], [(-1.2, .43), (-1.2, .475), (.50, 1.1), (.58, 1.1)]): t.poly(X(q), WH)
    t.text('NEW YORK', cx, y+h*.175, w*.74, h*.105, WH, SA, bold=.8); ang = -math.degrees(math.atan2(.565*h, w)); L = B(b.w, b.h, (0, 0, 0)); L.text('RANGERS', b.w/2, b.h/2, math.hypot(w, .565*h)*.66, h*.150, (255, 255, 255), SA, bold=1.0)
    lm = L.im.convert('L').rotate(ang, resample=Image.BICUBIC, translate=(int((cx-w*.03-b.w/2)*Q), int((y+h*.560-b.h/2)*Q))); t.im.paste(WH, (0, 0), lm); b.im.paste(t.im, (0, 0), m)
def cup(yr, lines):
    b = B(256, 448, BL); b.d.rectangle((6*Q, 6*Q, 250*Q, 442*Q), outline=(14, 56, 140), width=2*Q); shield(b, 128, 32, 150, 146); b.text(yr, 128, 226, 196, 38, WH, AN)
    for k, l in enumerate(lines): b.text(l, 128, 280+k*44, min(206, 19*len(l)+16), 30, WH, SA, bold=.6)
    slot(b)
def kretired(name, n):                                                     # Knicks: white, name small at the top, orange numeral edged in blue, team name below
    b = B(256, 448, WH); b.bar(0, 16, KB); b.bar(20, 28, OR); b.bar(420, 428, OR); b.bar(432, 448, KB); b.text(name, 128, 66, min(206, 20*len(name)+16), 34, KB, SA, bold=1); b.text(n, 128, 206, 190 if len(n) > 2 else 170, 176, OR, GR, KB, 5, 1.5); b.text('KNICKS', 128, 360, 186, 52, KB, AN); slot(b)
KP, SV = (30, 38, 158), (190, 199, 202)
def knicks(b, cx, y, w):                                                   # traced by eye from a photo of the 2025-26 banner, on a 1000-unit grid
    N = 1000; T = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(T); O = [(78, 170), (190, 172), (210, 125), (270, 108), (275, 88), (320, 108), (332, 68), (395, 55), (458, 51), (525, 56), (590, 70), (604, 108), (622, 98), (710, 130), (725, 180), (842, 182), (775, 268), (810, 355), (716, 455), (655, 405), (628, 450), (622, 505), (590, 560), (548, 592), (505, 608), (458, 670), (412, 605), (368, 588), (330, 550), (302, 490), (295, 440), (262, 405), (202, 447), (107, 350), (150, 265)]
    M = Image.new('L', (N, N)); ImageDraw.Draw(M).polygon(O, fill=255); T.paste(WH+(255,), (0, 0), M); T.paste(KP+(255,), (0, 0), M.filter(ImageFilter.MinFilter(27))); g = lambda P, c: d.polygon(P, fill=c+(255,))
    for P in ([(133, 200), (190, 200), (165, 245)], [(724, 206), (788, 208), (750, 254)], [(280, 390), (326, 380), (314, 430)], [(604, 386), (642, 392), (612, 430)], [(438, 598), (478, 598), (458, 626)], [(158, 360), (184, 348), (226, 402), (208, 411)], [(218, 330), (260, 318), (286, 372), (254, 389)], [(280, 308), (318, 302), (340, 356), (306, 374)], [(345, 296), (376, 292), (384, 318), (360, 334)], [(400, 288), (436, 286), (436, 300), (404, 314)], [(458, 284), (526, 288), (530, 308), (458, 304)], [(540, 290), (576, 294), (572, 324), (546, 312)], [(602, 300), (641, 310), (614, 375), (582, 360)], [(660, 324), (770, 370), (716, 419), (633, 377)]): g(P, SV)
    r = 143; bx, by = 460, 447; d.ellipse([bx-r-7, by-r-7, bx+r+7, by+r+7], fill=KP+(255,)); d.ellipse([bx-r, by-r, bx+r, by+r], fill=OR+(255,)); Z = Image.new('RGBA', (N, N)); z = ImageDraw.Draw(Z)
    for P in ([(330, 392), (352, 374), (385, 372), (410, 392), (424, 430), (440, 490), (462, 545), (486, 586)], [(350, 535), (350, 470), (362, 410), (386, 362), (424, 326), (470, 306)], [(350, 346), (420, 344), (490, 372), (540, 418), (566, 470), (578, 534)], [(424, 312), (470, 332), (530, 336), (575, 362)]): z.line(P, fill=KP+(255,), width=9, joint='curve')
    c = Image.new('L', (N, N)); ImageDraw.Draw(c).ellipse([bx-r, by-r, bx+r, by+r], fill=255); T.paste(KP+(255,), (0, 0), Image.composite(Z.split()[3], Image.new('L', (N, N)), c))
    for P in ([(238, 137), (282, 131), (196, 330), (143, 362)], [(284, 129), (318, 128), (246, 226), (222, 224), (240, 196)], [(222, 214), (246, 200), (262, 311), (216, 326)], [(322, 133), (352, 133), (318, 298), (279, 306)], [(326, 133), (354, 133), (374, 291), (346, 296)], [(374, 133), (404, 133), (376, 291), (346, 296)], [(410, 133), (442, 133), (437, 284), (401, 287)],
              [(464, 133), (516, 133), (521, 184), (495, 184), (492, 158), (489, 158), (490, 258), (498, 258), (497, 232), (524, 232), (528, 286), (457, 282)], [(524, 133), (555, 133), (576, 292), (541, 288)], [(580, 133), (612, 133), (586, 212), (562, 214)], [(562, 205), (588, 196), (642, 308), (602, 298)], [(614, 138), (690, 138), (718, 204), (682, 206), (668, 171), (652, 171), (658, 188), (738, 252), (782, 352), (772, 366), (653, 318), (642, 262), (680, 262), (690, 292), (726, 306), (712, 274), (636, 214)]): d.polygon(P, fill=OR+(255,)); d.line(P+[P[0]], fill=OR+(255,), width=2)
    g([(329, 134), (345, 76), (400, 64), (458, 61), (520, 65), (577, 77), (592, 134), (530, 125), (468, 122), (460, 134), (452, 122), (395, 125)], WH); n = B(N//Q+1, N//Q+1, (0, 0, 0)); n.text('NEW YORK', 459/Q, 97/Q, 222/Q, 48/Q, (255, 255, 255), SA, bold=.6); l = n.im.convert('L').crop((0, 0, N, N)); a = Image.new('L', (N, N))
    for x in range(320, 600): a.paste(l.crop((x, 60, x+1, 140)), (x, 60+int(16*((x-459)/130)**2)))
    T.paste((26, 34, 100, 255), (0, 0), a); T = T.crop((70, 44, 850, 676)); T = T.resize((int(w*Q), int(w*Q*T.height/T.width)), Image.LANCZOS); b.im.paste(T.convert('RGB'), (int(cx*Q-T.width/2), int(y*Q)), T.split()[3])
def champs(yr, lines, gold=None):
    b = B(256, 448, KB); b.d.rectangle((5*Q, 5*Q, 251*Q, 443*Q), outline=(0, 70, 150), width=2*Q); knicks(b, 128, 22, 208); b.text(yr, 128, 240, 206, 44, gold or WH, AN)
    for k, l in enumerate(lines): b.text(l, 128, 298+k*44, min(204, 21*len(l)+16), 32, WH, SA, bold=.8)
    slot(b)
for n in (('GIACOMIN', '1'), ('LEETCH', '2'), ('HOWELL', '3'), ('GILBERT', '7'), ('BATHGATE', '9'), ('GRAVES', '9'), ('HADFIELD', '11'), ('MESSIER', '11'), ('RATELLE', '19'), ('LUNDQVIST', '30'), ('RICHTER', '35')): retired(*n)
for y in ('1927-28', '1932-33', '1939-40', '1993-94'): cup(y, ('STANLEY', 'CUP', 'CHAMPIONS'))
CH = 'CHAMPIONS'; RS = ('REGULAR', 'SEASON', CH)
for y, *l in (('1926-27', 'AMERICAN', 'DIVISION', CH), ('1931-32', 'AMERICAN', 'DIVISION', CH), ('1941-42', *RS), ('1989-90', 'PATRICK', 'DIVISION', CH), ('1991-92', 'PATRICK', 'DIVISION', CH), ('1991-92', *RS),        # read from a photo of October 20, 2026
              ('1993-94', 'ATLANTIC', 'DIVISION', CH), ('1993-94', *RS), ('2011-12', 'ATLANTIC', 'DIVISION', CH), ('2013-14', 'EASTERN', 'CONFERENCE', CH), ('2014-15', 'METROPOLITAN', 'DIVISION', CH), ('2014-15', *RS), ('2023-24', 'METROPOLITAN', 'DIVISION', CH), ('2023-24', *RS)): cup(y, l)   # not readable: filled from the team's record; the count (16 in January 2016) matches a photo
for n in (('FRAZIER', '10'), ('BARNETT', '12'), ('MCGUIRE', '15'), ('MONROE', '15'), ('REED', '19'), ('DEBUSSCHERE', '22'), ('BRADLEY', '24'), ('EWING', '33'), ('HOLZMAN', '613')): kretired(*n)
for y, *l in (('1969-70', 'WORLD', CH), ('1972-73', 'WORLD', CH), ('2025-26', 'WORLD', CH), ('1950-51', 'EASTERN', 'DIVISION', CH), ('1951-52', 'EASTERN', 'DIVISION', CH), ('1952-53', 'EASTERN', 'DIVISION', CH), ('1970-71', 'ATLANTIC', 'DIVISION', CH), ('1971-72', 'EASTERN', 'CONFERENCE', CH), ('1988-89', 'ATLANTIC', 'DIVISION', CH),
              ('1992-93', 'ATLANTIC', 'DIVISION', CH), ('1993-94', 'ATLANTIC', 'DIVISION', CH), ('1993-94', 'EASTERN', 'CONFERENCE', CH), ('1998-99', 'EASTERN', 'CONFERENCE', CH), ('2012-13', 'ATLANTIC', 'DIVISION', CH), ('2025', 'NBA CUP', CH)): champs(y, l)   # order from photos of June and November 2026; where 2025-26 went in is not seen
print('tall banners', i)
def wide(k, bg, ink, a, bb, n, foot):
    b = B(512, 256, bg); b.text(a, 146, 62, 226, 72, ink, SA, bold=2.4); b.text(bb, 146, 146, 238, 72, ink, SA, bold=2.4); b.text(n, 392, 104, 176, 158, ink, GR, bold=5); b.text(foot, 256, 220, 460, 34, ink, SA, bold=.6); b.put(k*512, 3584)
wide(0, (238, 236, 228), (36, 98, 176), 'HARRY', 'STYLES', '30', '30 CONSECUTIVE NIGHTS AT THE GARDEN'); wide(1, (238, 236, 228), (36, 98, 176), 'HARRY', 'STYLES', '15', '15 CONSECUTIVE NIGHTS AT THE GARDEN'); wide(2, (30, 96, 190), WH, 'BILLY', 'JOEL', '150', 'MOST LIFETIME PERFORMANCES BY ANY ARTIST')
b = B(512, 256, (20, 18, 24)); glow = Image.new('RGB', b.im.size)
def neon(t, cx, cy, w, h, c): g = B(512, 256, (0, 0, 0)); g.text(t, cx, cy, w, h, c, NE); b.im.paste(Image.composite(Image.new('RGB', b.im.size, tuple(v//3+14 for v in c)), b.im, g.im.convert('L').filter(ImageFilter.GaussianBlur(5*Q)).point(lambda v: v//2))); b.text(t, cx, cy, w, h, c, NE, bold=.6)
neon('PHISH', 144, 58, 212, 56, (236, 238, 246)); neon('The BAKER\'S', 144, 122, 210, 36, (222, 44, 58)); neon('D  ZEN', 144, 172, 140, 34, (222, 44, 58)); b.d.ellipse([104*Q, 152*Q, 144*Q, 192*Q], outline=(222, 44, 58), width=4*Q); b.d.ellipse([116*Q, 164*Q, 132*Q, 180*Q], outline=(222, 44, 58), width=3*Q); neon('13', 392, 104, 150, 146, (240, 242, 248)); b.text('13', 392, 104, 150, 146, (240, 242, 248), NE, bold=4); b.text('13 CONSECUTIVE NIGHTS AT THE GARDEN   SUMMER 2017', 262, 226, 446, 20, (226, 228, 232), SA); b.put(3*512, 3584)
A.save(OUT+'/banners.png'); R = Image.new('RGB', (2048, 96), (8, 12, 30)); d = ImageDraw.Draw(R); d.rectangle((0, 6, 2048, 10), fill=(240, 190, 30)); d.rectangle((0, 86, 2048, 90), fill=(240, 190, 30))
for k in range(2): b = B(1024, 96, (8, 12, 30)); b.text('MADISON SQUARE GARDEN', 512, 48, 560, 48, (250, 200, 30), SA, bold=1.2); R.paste(b.im.resize((1024, 96), Image.LANCZOS).crop((180, 14, 844, 82)), (k*1024+180, 14))
R.save(OUT+'/ring.png')
