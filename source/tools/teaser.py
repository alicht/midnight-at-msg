"""Puts the words on the teaser frames and joins them.   teaser.py FRAMES_FOLDER OUT.mp4 FONT.ttf [--sheet out.png]   (frames: TEASER= in main.gd, shots: teaser.json)"""
import sys,os,glob,json,subprocess
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageEnhance
d,out,font=sys.argv[1:4]; sheet=sys.argv[5] if len(sys.argv)>5 else None
J=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'teaser.json')))['shots']
W,H=Image.open(sorted(glob.glob(d+'/*.jpg'))[0]).size; tall=H>W; U=W/1080 if tall else H/1080
GOLD=(255,204,64); BIG=(255,204,65); WHITE=(255,250,238)
def f(z,c=0): return ImageFont.truetype(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../docs/Anton-Regular.ttf') if c==BIG else font,int(z*U*(.84 if c==BIG else 1)))
def text(lines,cy):                                                   # [(words,size,colour)] centred, with a soft shadow, on a clear layer
    im=Image.new('RGBA',(W,H)); dr=ImageDraw.Draw(im); hs=[int(z*U*1.22) for _,z,_ in lines]; y=cy-sum(hs)//2
    for (t,z,c),h in zip(lines,hs):
        F=f(z,c)
        while dr.textlength(t,font=F)>W*.88: z-=2; F=f(z,c)
        dr.text((W/2,y+h/2),t,font=F,fill=c,anchor='mm'); y+=h
    a=im.split()[3]; sh=Image.new('RGBA',(W,H),(0,0,0,0)); g=a.filter(ImageFilter.GaussianBlur(14*U)).point(lambda v:min(255,int(v*2.2))); sh.putalpha(g); sh.alpha_composite(im); return sh
low=int(H*(.73 if tall else .84))                                     # clear of the buttons that phones draw over the bottom
W1=[[("Phish really did this",92,WHITE),("at Madison Square Garden",74,WHITE)],[("And this",110,WHITE)]]+[[(y,130,GOLD),(n,62,WHITE)] for y,n in (("2017","The pirate ship"),("2019","The clones"),("2023","Gamehendge"),("2024","The giant face"),("2025","Spock's Brain"))]
words={i:text(w,low) for i,w in enumerate(W1)}
eve=text([("18 New Year's Eve shows",92,WHITE),("One room",92,GOLD)],low)
end=text([("“Please Play Demand at MSG”",56,WHITE),("Productions presents:",56,WHITE),("",26,WHITE),("PHISH –",250,BIG),("MIDNIGHT",250,BIG),("AT THE GARDEN",250,BIG),("",26,WHITE),("18 Phish New Year's Eve shows,",54,WHITE),("rebuilt in 3D",54,WHITE)] if tall else [("“Please Play Demand at MSG” Productions presents:",50,WHITE),("",14,WHITE),("PHISH – MIDNIGHT AT THE GARDEN",230,BIG),("",14,WHITE),("18 Phish New Year's Eve shows, rebuilt in 3D",50,WHITE)],H//2 if not tall else int(H*.45))
tiny=text([("Not created or endorsed by Phish or Madison Square Garden",28,(200,206,216))],int(H*(.87 if tall else .92)))
def fade(l,k): 
    if k>=1: return l
    m=l.copy(); m.putalpha(m.split()[3].point(lambda v:int(v*max(k,0)))); return m
FR=[]                                                                 # (shot, frame, how far in)
for i,s in enumerate(J): n=round(s['len']*30); FR+=[(i,k,k/30,n/30) for k in range(n)]
HOLD=60; FR+=[(8,round(J[8]['len']*30)-1,J[8]['len']+k/30,0) for k in range(HOLD)]
def frame(i,k,t,n):
    im=Image.open(f'{d}/{i:02d}_{k:04d}.jpg').convert('RGB')
    if i==8:
        u=min(max((t-1.6)/1.0,0),1); im=ImageEnhance.Brightness(im.filter(ImageFilter.GaussianBlur(10*U*u)) if u else im).enhance(1-.62*u); im=im.convert('RGBA'); im.alpha_composite(fade(end,(t-1.9)/.5)); im.alpha_composite(fade(tiny,(t-2.6)/.5)); return im.convert('RGB')
    l=words.get(i); a=min(t/.12,1)
    if i==7: l=eve; a=min((t-.9)/.4,1,(n-t)/.3)
    im=im.convert('RGBA'); 
    if a>0: im.alpha_composite(fade(l,a))
    return im.convert('RGB')
if sheet:
    P=[20,120,200,250,310,360,420,470,560,640,700,len(FR)-1]; w=1920//6; h=w*H//W; o=Image.new('RGB',(w*6,h*2))
    for j,p in enumerate(P): o.paste(frame(*FR[min(p,len(FR)-1)]).resize((w,h),Image.LANCZOS),(j%6*w,j//6*h))
    o.save(sheet); sys.exit()
pr=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','30','-i','-','-f','lavfi','-i','anullsrc=r=44100:cl=stereo','-shortest','-c:v','libx264','-preset','slow','-crf','19','-maxrate','14M','-bufsize','28M','-pix_fmt','yuv420p','-c:a','aac','-movflags','+faststart',out],stdin=subprocess.PIPE)
for q in FR: pr.stdin.write(frame(*q).tobytes())
pr.stdin.close(); sys.exit(pr.wait())
