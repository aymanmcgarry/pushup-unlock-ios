import sys;ONLY=len(sys.argv)>1;sys.path.insert(0,'/tmp/w/s')
import os;os.chdir('/tmp/w/s')
from fig import paint
from PIL import Image,ImageFilter,ImageOps,ImageDraw,ImageEnhance
import numpy as np
O='/tmp/w/d/img/'
SK=dict(a=('#D08F63','#97582F'),b=('#8C5133','#5A2E1B'),c=('#F0BE9B','#C98660'))
def P(n,k,skin,top,bot,shoe=('#FFFFFF','#CFCBDD'),hair=('#24141c','#120810'),**kw): ONLY or print(k,paint(n,[SK[skin],top,bot,shoe,hair],O+k+'.webp',**kw))
INK=('#2A1533','#160A1E');YEL=('#FFD400','#E0A200');RAS=('#FF3B5C','#C81E41');WH=('#FFFFFF','#D9D3E8')
# look 1
P('pu_s','a_pu','b',WH,INK);P('pd_s','a_pd','b',WH,INK);P('pu_q','a_puq','b',YEL,INK);P('puf_q','a_pufq','c',WH,INK)
for n in 'squat_s lungef_s situpf_s jack_f plank_s squat_q'.split():
    P(n,'a_'+n,'c' if n in('squat_s','jack_f') else 'a',WH,INK)
P('pu_f','a_puf','b',YEL,INK)
# look 2
OR=('#FF7A1A','#D4530A');TE=('#00B3A4','#008075');NV=('#1B2A6B','#0E1844');PK=('#FF9EB8','#E0708F')
P('pu_q','b_puq','b',OR,NV);P('puf_q','b_pufq','c',YEL,NV);P('pu_s','b_pu','b',OR,NV);P('pd_s','b_pd','b',OR,NV);P('pu_f','b_puf','b',OR,NV)
P('jack_f','b_jack','c',OR,NV);P('squat_q','b_squat','b',YEL,NV);P('lungef_s','b_lunge','a',PK,NV);P('situp_s','b_situp','a',OR,NV);P('plank_q','b_plank','c',YEL,NV)
# silhouettes
def S(n,k,c): ONLY or paint(n,[(c,c)]*5,O+k+'.webp',mode='flat')
for n in 'pu_f pd_f pu_s pd_s pu_q squat_s lunge_s situp_s jackm_f plank_s'.split(): S(n,'s_'+n,'#ffffff')
# photos
a=Image.open('/tmp/w/ph/bf700831e8337a90.jpg').convert('RGB')
d=ImageDraw.Draw(a);px=a.crop((410,498,446,510)).resize((36,16)).filter(ImageFilter.GaussianBlur(2));a.paste(px,(409,513))
def ext(im,W,H,x,y,s):
    w=int(im.width*s);im=im.resize((w,w*im.height//im.width),Image.LANCZOS);h=im.height
    c=Image.new('RGB',(w,H));c.paste(im,(0,y))
    if y>0: c.paste(ImageOps.flip(im.crop((0,0,w,min(y,h)))).filter(ImageFilter.GaussianBlur(14)),(0,y-min(y,h)))
    if y+h<H:
        n=H-y-h;b=ImageOps.flip(im.crop((0,h-n,w,h)));c.paste(b,(0,y+h))
    m=Image.new('L',c.size,0);ImageDraw.Draw(m).rectangle((0,y-14,w,y+14),fill=255)
    c=Image.composite(c.filter(ImageFilter.GaussianBlur(10)),c,m.filter(ImageFilter.GaussianBlur(9)))
    return c.crop((x,0,x+W,H))
p1=ext(a,780,1688,int(222/520*1210)-395,330,1210/1024);p1.save(O+'cam1.jpg',quality=88)
ImageOps.autocontrast(ImageOps.grayscale(p1),cutoff=1).point(lambda v:int(255*(.16+.84*(v/255)**.62))).save(O+'cam1g.jpg',quality=88)
b=Image.open('/tmp/w/ph/f8646068e50877f2.jpg').convert('RGB')
q=b.crop((0,150,520,1024));q=q.resize((q.width*2,q.height*2),Image.LANCZOS);q.save(O+'cam2.jpg',quality=86)
Z=Image.new('RGB',(1700,1000));Z.paste(p1.resize((450,974)),(0,0));Z.paste(q.resize((580,975)),(470,0));Z.save('/tmp/w/cams.jpg')
