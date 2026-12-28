"""Original art for the public version, in place of pictures and marks that belong to others.   python3 public_art.py FONT_DIR OUT_DIR SHOWS_PNG
Same sizes and layouts as the private pictures of the same names (banners.py, shows_art.py). Everything here is drawn by this file; nothing is traced or copied."""
import sys, math, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F, OUT, SHOWS = sys.argv[1:4]; Q = 2; SA, GR, AN = 'SairaExtraCondensed-Bold.ttf', 'Graduate-Regular.ttf', 'Anton-Regular.ttf'
def words(im, t, cx, cy, w, h, col, f=SA):                                # one line, as big as fits the box
    s = int(h*1.35); ft = ImageFont.truetype(f'{F}/{f}', s); b = ft.getbbox(t); k = min(w/(b[2]-b[0]), h/(b[3]-b[1])); ft = ImageFont.truetype(f'{F}/{f}', max(int(s*k), 4)); b = ft.getbbox(t); ImageDraw.Draw(im).text((cx-(b[0]+b[2])/2, cy-(b[1]+b[3])/2), t, font=ft, fill=col)
SH = [('1995', 'TIME', 'FACTORY'), ('1997', 'THE GLOWING', 'BALL'), ('1998', 'THE', 'CREATURES'), ('2002', 'THE', 'SNOW'), ('2010', 'THE FLYING', 'HOT DOG'), ('2011', 'THE STEAM', 'KETTLE'), ('2012', 'THE', 'GOLF CARTS'), ('2013', 'THE', 'TRUCK'), ('2015', 'THE', 'HOURGLASS'), ('2016', 'THE', 'UMBRELLAS'), ('2017', 'THE', 'SHIP'), ('2018', 'THE SILVER', 'SUITS'), ('2019', 'THE', 'CLONES'), ('2022', 'THE', 'OCEAN'), ('2022', 'THE TIME', 'MACHINE'), ('2023', 'THE', 'LIZARDS'), ('2024', 'THE GIANT', 'FACE'), ('2025', 'THE MILK', 'CARTON')]
CO = [((22, 58, 128), (250, 236, 205), (246, 178, 50)), ((236, 232, 220), (30, 52, 110), (200, 60, 52)), ((112, 28, 52), (250, 236, 205), (246, 178, 50)), ((20, 92, 96), (250, 240, 220), (250, 200, 80))]
A = Image.new('RGB', (2048, 4096), CO[0][0])
def star(d, cx, cy, r, c, n=5): d.polygon([(cx+(r if i % 2 == 0 else r*.45)*math.sin(i*math.pi/n), cy-(r if i % 2 == 0 else r*.45)*math.cos(i*math.pi/n)) for i in range(2*n)], fill=c)
for i in range(64):
    y, a, b = SH[i % 18]; bg, ink, ac = CO[(i//8+i) % 4]; im = Image.new('RGB', (256*Q, 448*Q), bg); d = ImageDraw.Draw(im); W, H = im.size
    for u, v in ((0, 22), (30, 38), (410, 418), (426, 448)): d.rectangle((0, u*Q, W, v*Q), fill=ac)
    for k in range(3): star(d, W/2+(k-1)*56*Q, 78*Q, (17 if k == 1 else 12)*Q, ac)
    words(im, y, W/2, 186*Q, 212*Q, 118*Q, ink, AN); d.rectangle((40*Q, 268*Q, 216*Q, 272*Q), fill=ac); words(im, a, W/2, 310*Q, 200*Q, 38*Q, ink); words(im, b, W/2, 362*Q, 208*Q, 46*Q, ink); A.paste(im.resize((256, 448), Image.LANCZOS), (i % 8*256, i//8*448))
for k, (a, b) in enumerate((('HAPPY', 'NEW YEAR'), ('MIDNIGHT', 'AT THE GARDEN'), ('TEN, NINE,', 'EIGHT, SEVEN'), ('18 SHOWS', 'ONE ROOM'))):
    bg, ink, ac = CO[k]; im = Image.new('RGB', (512*Q, 256*Q), bg); d = ImageDraw.Draw(im); d.rectangle((8*Q, 8*Q, 504*Q, 248*Q), outline=ac, width=5*Q); words(im, a, 256*Q, 88*Q, 400*Q, 84*Q, ink, AN); words(im, b, 256*Q, 180*Q, 430*Q, 62*Q, ac); A.paste(im.resize((512, 256), Image.LANCZOS), (k*512, 3584))
A.save(OUT+'/banners.png')
R = Image.new('RGB', (2048, 96), (8, 12, 30)); d = ImageDraw.Draw(R); d.rectangle((0, 6, 2048, 10), fill=(240, 190, 30)); d.rectangle((0, 86, 2048, 90), fill=(240, 190, 30))
for k in range(2): words(R, 'MIDNIGHT AT THE GARDEN', 512+k*1024, 48, 560, 46, (250, 200, 30))
R.save(OUT+'/ring.png')
# flag: a plain skull over crossed bones
f = Image.new('L', (1470*Q, 1024*Q), 0); d = ImageDraw.Draw(f); c = lambda x, y, r, v, ry=None: d.ellipse([(x-r)*Q, (y-(ry or r))*Q, (x+r)*Q, (y+(ry or r))*Q], fill=v)
for s in (-1, 1):
    d.line([((735-s*400)*Q, 790*Q), ((735+s*400)*Q, 300*Q)], fill=255, width=66*Q)
    for e in (-1, 1):
        x, y = 735+e*s*400, 545-e*245; c(x+18*s, y-30*1, 52, 255); c(x+26*e*s*0+-18*s, y+34, 52, 255)
c(735, 420, 262, 0); c(735, 640, 190, 0); c(735, 420, 236, 255, 224); d.rounded_rectangle([605*Q, 540*Q, 865*Q, 760*Q], 60*Q, fill=255)
for s in (-1, 1): c(735+s*96, 440, 66, 0, 74)
d.polygon([(735*Q, 520*Q), (700*Q, 592*Q), (770*Q, 592*Q)], fill=0)
for k in range(5): d.rectangle([(655+k*40-5)*Q, 660*Q, (655+k*40+5)*Q, 760*Q], fill=0)
f.resize((1470, 1024), Image.LANCZOS).save(OUT+'/flag_2017.png')
# hanging carton: a lost brain
bl = (30, 32, 140); C = Image.new('RGB', (2048, 1822), (238, 238, 240)); d = ImageDraw.Draw(C); d.rectangle((62, 40, 962, 1790), outline=bl, width=16); d.rectangle((62, 262, 962, 272), fill=bl); words(C, 'MISSING', 512, 152, 760, 130, bl, GR); d.rectangle((262, 330, 762, 960), fill=bl)
g = Image.new('L', (1000, 1260), 0); e = ImageDraw.Draw(g); random.seed(4); L = [(500+300*math.cos(t)*(.96+.05*math.sin(9*t)), 560+250*math.sin(t)*(.96+.05*math.cos(7*t)), 92) for t in [k*math.pi/9 for k in range(18)]]
for x, y, r in L: e.ellipse([x-r, y-r, x+r, y+r], fill=255)
e.ellipse([210, 330, 790, 800], fill=255); e.rounded_rectangle([540, 780, 640, 1040], 45, fill=255)
for k in range(9):                                                       # folds
    x0 = 200+k*62; P = [(x0+40*math.sin(j*.55+k*1.7), 330+j*17) for j in range(28)]; P = [p for p in P if (p[0]-500)**2/330**2+(p[1]-560)**2/270**2 < 1]
    if len(P) > 2: e.line(P, fill=0, width=17, joint='curve')
e.line([(500+j*9, 760-30*math.sin(j*.12)) for j in range(34)], fill=0, width=20); g = g.resize((500, 630), Image.LANCZOS); C.paste((238, 238, 240), (262, 330), g)
words(C, 'ONE BRAIN', 512, 1035, 560, 84, bl)
for k, t in enumerate(('LAST SEEN: NEW YEAR\'S EVE', 'ANSWERS TO: NOTHING, IT HAS NO EARS', 'REWARD: A SONG')): words(C, t, 512, 1190+k*110, 780, 58, bl)
d.rectangle((180, 1530, 844, 1536), fill=bl); words(C, 'IF FOUND, KEEP IT COLD', 512, 1640, 700, 72, bl)
rd = (206, 30, 28); d.rectangle((1024, 0, 2048, 1822), fill=rd); d.ellipse((760+264, -760, 2048, 760), fill=(238, 238, 236)); d.rectangle((1016, 0, 1023, 1822), fill=(200, 200, 206)); d.ellipse((1120, 60, 1952, 560), fill=rd); words(C, 'MILK', 1536, 310, 640, 230, (238, 238, 236), GR); words(C, 'BEST BEFORE MIDNIGHT', 1536, 1680, 780, 84, (238, 238, 236))
C.save(OUT+'/spock_2025.png')
# volleyball face: swapped inside the sheet it shares with our own drawings
S = Image.open(SHOWS).convert('RGB'); v = Image.new('RGB', (380*Q, 380*Q), (238, 236, 230)); d = ImageDraw.Draw(v); k = (40, 66, 150)
for x in (-60, 70, 200, 330): d.arc([x*Q, -120*Q, (x+260)*Q, 500*Q], 120, 240, fill=(196, 194, 188), width=3*Q)
for s in (-1, 1): d.ellipse([(190+s*62-20)*Q, 120*Q, (190+s*62+20)*Q, 176*Q], fill=k)
d.arc([92*Q, 120*Q, 288*Q, 290*Q], 20, 160, fill=k, width=16*Q); S.paste(v.resize((380, 380), Image.LANCZOS), (2, 642)); S.save(OUT+'/shows.png')
