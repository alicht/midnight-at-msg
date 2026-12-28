"""Puts the pictures and the download size into docs/hosted_index.html -> OUT/index.html.   front_page.py OUT pic.png ..."""
import sys,io,os,base64; from PIL import Image
out,*pics=sys.argv[1:]; s=open(os.path.join(os.path.dirname(__file__),'../docs/hosted_index.html')).read(); n=len(pics); h=''
for i,p in enumerate(pics):
    b=io.BytesIO(); Image.open(p).convert('RGB').resize((1280,720),Image.LANCZOS).save(b,'JPEG',quality=68,optimize=True,progressive=True)
    h+='<img alt="" style="animation-duration:%ds;animation-delay:%ds" src="data:image/jpeg;base64,%s">'%(n*5,i*5-(1 if i==0 else 0),base64.b64encode(b.getvalue()).decode())
from fontTools import subset; from fontTools.ttLib import TTFont
F=TTFont(os.path.join(os.path.dirname(__file__),'../docs/Anton-Regular.ttf')); o=subset.Options(); o.flavor='woff2'; q=subset.Subsetter(o); q.populate(text='PHISH – MIDNIGHT AT THE GARDEN\u00a0'); q.subset(F); F.flavor='woff2'; fb=io.BytesIO(); F.save(fb)   # Anton, SIL Open Font License
t=sum(os.path.getsize(f'{out}/{f}') for f in ('core.bin','wasm.bin'))
open(out+'/index.html','w').write(s.replace('__SLIDES__',h).replace('__FONT__',base64.b64encode(fb.getvalue()).decode()).replace('__TOTAL__',str(t))); print('index.html',os.path.getsize(out+'/index.html')//1000,'KB')
