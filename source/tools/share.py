"""The picture shown when the link is posted.   share.py FRAME.jpg OUT.jpg SMALL_FONT.otf"""
import sys,os; from PIL import Image,ImageDraw,ImageFont,ImageFilter
src,out,small=sys.argv[1:4]; big=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../docs/Anton-Regular.ttf')
im=Image.open(src).convert('RGB'); im=im.resize((1200,round(im.height*1200/im.width)),Image.LANCZOS); t=(im.height-630)//2; im=im.crop((0,t,1200,t+630)).convert('RGBA')
g=Image.new('L',(1,630)); [g.putpixel((0,y),int(min(max(0,(y-190)/250),1)*225)) for y in range(630)]; b=Image.new('RGBA',(1200,630),(4,6,12,255)); b.putalpha(g.resize((1200,630))); im.alpha_composite(b)
for t,s,y,c,f in (('“Please Play Demand at MSG” Productions presents:',36,384,(255,250,238),small),('PHISH – MIDNIGHT AT THE GARDEN',96,474,(255,204,65),big),("18 Phish New Year's Eve shows, rebuilt in 3D",36,568,(255,250,238),small)):
    F=ImageFont.truetype(f,s)
    while F.getlength(t)>1120: s-=1; F=ImageFont.truetype(f,s)
    l=Image.new('RGBA',(1200,630)); ImageDraw.Draw(l).text((600,y),t,font=F,fill=c,anchor='mm'); q=Image.new('RGBA',(1200,630)); q.putalpha(l.split()[3].filter(ImageFilter.GaussianBlur(9)).point(lambda v:min(255,v*2))); im.alpha_composite(q); im.alpha_composite(l)
im.convert('RGB').save(out,quality=90)
