import sys,numpy as np,body as B,rend as R
from PIL import Image
from scipy import ndimage as nd
def m(**k):
    o={}
    for a,b in k.items():
        if isinstance(b,list): o[a]={'r':b}
        elif isinstance(b[0],tuple): o[a]={'d':b[0],'t':b[1]}
        else: o[a]={'d':b}
    return o
import math
def body(inc,up,el,fore,wide=1.0,hd=0,legs=None):
    """push-up family, head toward +z, belly down; inc = body slope in degrees"""
    a=math.radians(90-inc);s=math.sin(math.radians(inc));c=math.cos(math.radians(inc))
    P=m(pelvis=[('x',90-inc)],neck_01=[('x',-8)],head=[('x',-32+hd)],
      thigh_l=(.06,-s,-c),thigh_r=(-.06,-s,-c),calf_l=(.0,-s,-c),calf_r=(0,-s,-c),foot_l=(0,-.97,.22),foot_r=(0,-.97,.22),ball_l=(0,-.25,.97),ball_r=(0,-.25,.97),
      upperarm_l=(up[0]*wide,up[1],up[2]),upperarm_r=(-up[0]*wide,up[1],up[2]),lowerarm_l=fore,lowerarm_r=(-fore[0],fore[1],fore[2]),hand_l=(.12,-.25,.97),hand_r=(-.12,-.25,.97))
    return P
P={}
P['pu']=body(19,(.16,-1,.02),0,(.02,-1,-.02))
P['pd']=body(5,(.62,.28,-.74),0,(-.10,-1,.22))
P['pm']=body(12,(.42,-.55,-.6),0,(-.06,-1,.25))
P['plank']=body(8,(.08,-1,-.02),0,(-.05,-.06,1))
P['squat']=m(pelvis=[('x',34)],spine_01=[('x',4)],neck_01=[('x',-14)],head=[('x',-14)],
  upperarm_l=(.12,-.12,1),upperarm_r=(-.12,-.12,1),lowerarm_l=(-.1,.05,1),lowerarm_r=(.1,.05,1),hand_l=(-.1,.0,1),hand_r=(.1,0,1),
  thigh_l=(.36,-.10,.95),thigh_r=(-.36,-.10,.95),calf_l=(-.02,-.93,-.40),calf_r=(.02,-.93,-.40),foot_l=(.2,-.3,.93),foot_r=(-.2,-.3,.93))
P['lunge']=m(pelvis=[('x',4)],upperarm_l=(.35,-.9,-.15),upperarm_r=(-.35,-.9,-.15),lowerarm_l=(-.72,-.42,.35),lowerarm_r=(.72,-.42,.35),hand_l=(-.9,-.2,.2),hand_r=(.9,-.2,.2),
  thigh_l=(.05,-.16,1),calf_l=(0,-1,-.05),foot_l=(0,-.3,.95),thigh_r=(-.05,-1,-.12),calf_r=(0,-.18,-1),foot_r=(0,-.93,.1),ball_r=(0,-.2,.97))
P['situp']=m(pelvis=[('x',-42)],spine_01=[('x',20)],spine_02=[('x',18)],spine_03=[('x',14)],head=[('x',4)],
  upperarm_l=(.85,.42,.35),upperarm_r=(-.85,.42,.35),lowerarm_l=(-.75,.55,-.35),lowerarm_r=(.75,.55,-.35),hand_l=(-.9,.2,-.2),hand_r=(.9,.2,-.2),
  thigh_l=(.12,.66,.75),thigh_r=(-.12,.66,.75),calf_l=(0,-.86,.5),calf_r=(0,-.86,.5),foot_l=(0,-.28,.96),foot_r=(0,-.28,.96))
P['jack']=m(head=[('x',-6)],clavicle_l=[('z',14)],clavicle_r=[('z',-14)],upperarm_l=(.72,.70,0),upperarm_r=(-.72,.70,0),lowerarm_l=(.38,.92,.05),lowerarm_r=(-.38,.92,.05),
  thigh_l=(.42,-.91,.05),thigh_r=(-.42,-.91,.05),calf_l=(.36,-.93,-.08),calf_r=(-.36,-.93,-.08),foot_l=(.3,-.75,.6),foot_r=(-.3,-.75,.6))
P['stand']=m(pelvis=[('y',0)],head=[('x',-4)],upperarm_l=(.4,-.9,-.05),upperarm_r=(-.4,-.9,-.05),lowerarm_l=(-.55,-.78,.25),lowerarm_r=(.55,-.78,.25),hand_l=(-.8,-.5,.1),hand_r=(.8,-.5,.1),thigh_l=(.13,-1,0),thigh_r=(-.13,-1,0),calf_l=(.08,-1,-.04),calf_r=(-.08,-1,-.04))
HANDS={}
def solve(sex,name):
    '''palms flat on the floor, hands level with the toes'''
    P0=P[name];wm=[B.names[i] for i in B.WM.argmax(1)[:13380]]
    hv={s:np.array([w.endswith('_'+s) and w.split('_')[0] in('hand','thumb','index','middle','ring','pinky') for w in wm]) for s in 'lr'}
    ft=np.array([w.startswith(('foot','ball')) for w in wm])
    for s in 'lr':
        best=None
        for t in range(0,360,10):
            P0['hand_'+s]={'d':(0,0,1),'t':t};v,O=B.pose(sex,P0);u=v[:13380][hv[s]];sg=1 if s=='l' else -1
            th=(O['thumb_02_'+s]-O['hand_'+s])[0]*sg
            sc=np.ptp(u[:,1])+(5 if th>0 else 0)
            if best is None or sc<best[0]: best=(sc,t)
        P0['hand_'+s]={'d':(0,0,1),'t':best[1]}
    return P0
def level(sex,mk,lo,hi):
    wm=[B.names[i] for i in B.WM.argmax(1)[:13380]];hd=np.array([w.startswith('hand') or w.split('_')[0] in('index','middle') for w in wm]);ft=np.array([w.startswith(('foot','ball')) for w in wm])
    for _ in range(12):
        c=(lo+hi)/2;v,_o=B.pose(sex,mk(c));e=v[:13380][hd,1].min()-v[:13380][ft,1].min()
        if e<0: lo=c
        else: hi=c
    return c
ST=dict(m=dict(sex='male',hairst='short',hairvol=.07,sl=3.3,hem=-2.5,flare=.75,waist=1.5,nw=.95,nd=.85),f=dict(sex='female',hairst='bun',hairvol=.12,sl=2.6,hem=-7.2,flare=.1,waist=1.7,nw=.95,nd=.85))
MK={'pu':lambda c:body(c,(.16,-1,.02),0,(.02,-1,-.02)),'pd':lambda c:body(c,(.62,.22,-.74),0,(-.10,-1,.16)),'pm':lambda c:body(c,(.42,-.55,-.6),0,(-.06,-1,.25)),'plank':lambda c:body(c,(.08,-1,-.02),0,(-.05,-.03,1))}
FL={}
def getp(sex,p):
    if p not in MK: return P[p]
    if (sex,p) not in FL:
        P['_']=MK[p](10);T=solve(sex,'_');h={k:T[k] for k in('hand_l','hand_r')}
        f=lambda c:{**MK[p](c),**h};FL[sex,p]=f(level(sex,f,-8,40))
    return FL[sex,p]
LIGHT=(-.45,.8,.45)
def render(name,who,pose,yaw,pitch=0,ppu=46,pad=.5,ss=3,dist=45):
    """writes id map + shade, colour applied later"""
    st=dict(ST[who]);v,_=B.pose(st['sex'],getp(st['sex'],pose));v=v.copy();v[:,1]-=v[:13380,1].min();v[:,2]-=v[:13380,2].mean();v[:,0]-=v[:13380,0].mean()
    M=B.rot('x',pitch)@B.rot('y',yaw)
    u=v[:13380]@M.T;k=dist/(dist-u[:,2]);x=u[:,0]*k;y=u[:,1]*k
    x0,x1,y0,y1=x.min()-pad,x.max()+pad,y.min()-pad,y.max()+1.6
    W=int((x1-x0)*ppu);H=int((y1-y0)*ppu)
    s=ppu*ss
    Z=np.full((H*ss,W*ss),1e9);I=np.zeros((H*ss,W*ss),np.int64);NB=np.zeros((H*ss,W*ss,3))
    for g,T,c0,c1,CUT,SEL,n in R.layers(v,st,st['sex']):
        g=g@M.T;n=n@M.T;q=s*dist/(dist-g[:,2])
        PP=np.stack([(g[:,0]*q-x0*s),(y1*s-g[:,1]*q),-g[:,2]],1)
        R.raster(PP,n,T.astype(np.int64),c0,c1,CUT.astype(float),SEL.astype(float),W*ss,H*ss,Z,I,NB)
    # small holes / smoothing of ids
    n=NB/np.maximum(np.linalg.norm(NB,axis=2,keepdims=True),1e-9)
    L=np.array(LIGHT);L=L/np.linalg.norm(L);d=np.clip(n@L,-1,1)
    np.savez_compressed(f'out/{name}.npz',I=I.astype(np.uint8),d=(d*127).astype(np.int8),rim=(np.clip(1-np.abs(n[...,2]),0,1)*255).astype(np.uint8),ss=ss)
    print(name,W,H)
hexc=lambda s:np.array([int(s[i:i+2],16) for i in(1,3,5)],float)
def paint(name,cols,out,mode='toon',h=None,flip=False):
    """cols: skin,top,bottom,shoe,hair each (light,shadow)"""
    z=np.load(f'out/{name}.npz');I=z['I'].copy();d=z['d'].astype(float)/127;ss=int(z['ss']);H,W=I.shape
    al=nd.binary_opening(nd.binary_closing(I>0,iterations=2),iterations=2)
    f=np.stack([nd.gaussian_filter((I==c).astype(np.float32),ss*.9) for c in range(1,6)]);lb=f.argmax(0)
    d=nd.gaussian_filter(d,ss*1.6);o=np.zeros((H,W,4),np.uint8)
    for c in range(5):
        k=lb==c
        a,b=hexc(cols[c][0]),hexc(cols[c][1])
        if mode=='toon': t=np.clip((d[k]-.18)/.03,0,1)[:,None]
        elif mode=='soft': t=np.clip(d[k]*.62+.42,0,1)[:,None]
        else: t=np.ones((k.sum(),1))
        o[k,:3]=b+(a-b)*t
    o[...,3]=nd.gaussian_filter(al.astype(float),ss*.6)*255
    im=Image.fromarray(o).convert('RGBa').resize((W//ss,H//ss),Image.LANCZOS).convert('RGBA')
    im=im.crop(im.getchannel('A').point(lambda v:255*(v>8)).getbbox())
    if flip: im=im.transpose(0)
    im.save(out);return im.size
if __name__=='__main__':
    J=[('pu_s','m','pu',90),('pd_s','m','pd',90),('puf_s','f','pu',90),('pdf_s','f','pd',90),('pu_q','m','pu',38),('pd_q','m','pd',38),('pu_f','m','pu',8),('pd_f','m','pd',8),('puf_q','f','pu',-38),
     ('squat_s','f','squat',70),('squat_q','m','squat',38),('lunge_s','m','lunge',72),('lungef_s','f','lunge',72),('situp_s','m','situp',80),('situpf_s','f','situp',74),('jack_f','f','jack',14),('jackm_f','m','jack',-12),('pm_s','m','pm',90),('pm_f','m','pm',8),('plank_s','f','plank',90),('plank_q','f','plank',40),('stand_f','m','stand',16)]
    k=int(sys.argv[1]) if len(sys.argv)>1 else -1
    if 0<=k<4:
        for n,w,p,y in J[k::4]: render(n,w,p,y,pitch=6)
        sys.exit()
    C=[('#C98A62','#8E5434'),('#FF4A1C','#C42A0A'),('#17131A','#000000'),('#FFFFFF','#C9CBD6'),('#1b1212','#000000')]
    import glob,os
    fs=sorted(glob.glob('out/*.npz'));S=Image.new('RGB',(1800,1300),'#cfd6ff');x=y=0;rh=0
    for f in fs:
        n=os.path.basename(f)[:-4];paint(n,C,f'out/{n}.png');im=Image.open(f'out/{n}.png');im.thumbnail((350,310))
        if x+im.width>1800:x=0;y+=rh+8;rh=0
        S.paste(im,(x,y),im);x+=im.width+14;rh=max(rh,im.height)
    S.save('sheet.jpg')
