import sys,numpy as np,body as B,rend as R,fig as F
from PIL import Image
OUT='/home/user/pushup-unlock-ios/tools/bodies/';import os;os.makedirs(OUT,exist_ok=True)
C=dict(m=['#C98A62','#3A6FD8','#22242E','#F2F2F2','#241a16'],f=['#8A5636','#D8486A','#2B2140','#F2F2F2','#120c0a'])
N=9;W,H=720,1280
def aim(a,b,t):
    a=np.array(a,float);b=np.array(b,float);a/=np.linalg.norm(a);b/=np.linalg.norm(b);v=a+(b-a)*t;return tuple(v/np.linalg.norm(v))
def frame(sex,t):
    U,D=F.getp(sex,'pu'),F.getp(sex,'pd');P={}
    for k in set(U)|set(D):
        u,d=U.get(k),D.get(k)
        if 'd' in u and 'd' in d: P[k]={'d':aim(u['d'],d['d'],t)};P[k].update({'t':u['t'] if t<.5 else d['t']} if 't' in u else {})
        else: P[k]={'r':[(a,x+(y-x)*t) for (a,x),(_,y) in zip(u['r'],d['r'])]}
    v,O=B.pose(sex,P);wr=(O['hand_l']+O['hand_r'])/2;v=v-np.array([0,0,wr[2]]);v[:,1]-=v[:13380,1].min();return v
def draw(who,view,i):
    st=dict(F.ST[who]);v=frame(st['sex'],(1-np.cos(np.pi*i/(N-1)))/2)
    yaw,eye,dist=view;v=v-np.array([0,eye,0] if yaw<60 else [0,eye,-6])
    M=B.rot('x',0)@B.rot('y',yaw);ss=2;f=W*ss*1.05
    Z=np.full((H*ss,W*ss),1e9);I=np.zeros((H*ss,W*ss),np.int64);NB=np.zeros((H*ss,W*ss,3))
    for g,T,c0,c1,CUT,SEL,n in R.layers(v,st,st['sex']):
        g=g@M.T;n=n@M.T;z=np.maximum(dist-g[:,2],1);q=f/z
        PP=np.stack([W*ss/2+g[:,0]*q,H*ss*.5-g[:,1]*q,z],1)
        R.raster(PP,n,T.astype(np.int64),c0,c1,CUT.astype(float),SEL.astype(float),W*ss,H*ss,Z,I,NB)
    n=NB/np.maximum(np.linalg.norm(NB,axis=2,keepdims=True),1e-9);L=np.array([-.4,.75,.5]);d=np.clip(n@(L/np.linalg.norm(L))*.45+.6,.15,1.05)
    y=np.linspace(0,1,H*ss)[:,None];hor=.5-(0)*.1
    bg=np.where((y<.5)[...,None],np.array([176,170,160.])*(0.85+.3*y[...,None]),np.array([128,96,68.])*(0.7+.6*y[...,None]));im=np.broadcast_to(bg,(H*ss,W*ss,3)).copy()
    for c in range(5):
        m=I==c+1;h=C[who][c];im[m]=np.array([int(h[j:j+2],16) for j in(1,3,5)])*d[m][:,None]
    im+=np.random.default_rng(i).normal(0,4,im.shape)
    return Image.fromarray(np.clip(im,0,255).astype(np.uint8)).resize((W,H),Image.LANCZOS)
VIEWS={'front':(0,2.2,27),'turned':(28,2.2,29),'far':(8,2.2,40),'side':(90,2.2,34)}
from multiprocessing import Pool
def job(a):
    w,n,i=a;draw(w,VIEWS[n],i).save(f'{OUT}{w}-{n}-{i}.jpg',quality=86)
if __name__=='__main__':
    F.getp('male','pu')
    J=[(w,n,i) for w in 'mf' for n in VIEWS for i in range(N)]
    with Pool(4) as p:p.map(job,J)
    S=Image.new('RGB',(8*180,3*320))
    for a,w in enumerate('mf'):
        for b,n in enumerate(VIEWS):
            for r,i in enumerate((0,4,8)): S.paste(Image.open(f'{OUT}{w}-{n}-{i}.jpg').resize((180,320)),((a*4+b)*180,r*320))
    S.save('/tmp/w/seq.png')
