import numpy as np,os
from PIL import Image,ImageDraw,ImageFilter
from scipy.ndimage import gaussian_filter as gf, map_coordinates
O='/home/claude/g/game/tex/env/';os.makedirs(O,exist_ok=True)
rng=np.random.default_rng(11)
def fbm(S,f0,oct=6,p=.5,seed=0,ax=(1,1)):
    r=np.random.default_rng(seed);o=np.zeros((S,S));a=1;t=0
    for k in range(oct):
        f=f0*2**k;fx=max(1,int(f*ax[0]));fy=max(1,int(f*ax[1]))
        if max(fx,fy)>S//2:break
        g=r.random((fy,fx));y=np.arange(S)*fy/S;x=np.arange(S)*fx/S;Y,X=np.meshgrid(y,x,indexing='ij');o+=a*map_coordinates(g,[Y,X],order=3,mode='grid-wrap');t+=a;a*=p
    o=(o-o.min())/(o.max()-o.min());return o
def nrm(h,s):
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*s;gy=(np.roll(h,-1,0)-np.roll(h,1,0))*s;n=np.stack([-gx,gy,np.ones_like(h)],-1);n/=np.linalg.norm(n,axis=-1,keepdims=True);return n*.5+.5
def sv(n,a):Image.fromarray((np.clip(a,0,1)*255+.5).astype(np.uint8)).save(O+n)
S=1024
def dots(S,n,r0,r1,seed,soft=1.):
    r=np.random.default_rng(seed);h=np.zeros((S,S));yy,xx=np.mgrid[0:S,0:S]
    for i in range(n):
        R=r.uniform(r0,r1);cx,cy=r.integers(0,S,2);k=int(R*1.6)+2;ys=np.arange(cy-k,cy+k+1);xs=np.arange(cx-k,cx+k+1);Y,X=np.meshgrid(ys,xs,indexing='ij');e=r.uniform(.6,1);th=r.uniform(0,3.14);dx=(X-cx)*np.cos(th)+(Y-cy)*np.sin(th);dy=(-(X-cx)*np.sin(th)+(Y-cy)*np.cos(th))/e;d=np.clip(1-(dx*dx+dy*dy)/R/R,0,1)**.5*r.uniform(.5,1)
        a=h[Y%S,X%S];h[Y%S,X%S]=np.maximum(a,d)
    return h
def lerp(a,b,t):return np.asarray(a)*(1-t[...,None])+np.asarray(b)*t[...,None]
# sand / dry earth
big=fbm(S,3,5,.55,1);med=fbm(S,14,5,.6,2);fine=fbm(S,90,3,.6,3);peb=dots(S,900,1.6,5.5,4);grain=rng.random((S,S))
foot=np.zeros((S,S));
for i in range(70):
    a=rng.uniform(0,6.28);cx,cy=rng.integers(0,S,2);L,W=rng.uniform(24,32),rng.uniform(9,12);k=36;ys=np.arange(cy-k,cy+k);xs=np.arange(cx-k,cx+k);Y,X=np.meshgrid(ys,xs,indexing='ij');u=(X-cx)*np.cos(a)+(Y-cy)*np.sin(a);v=-(X-cx)*np.sin(a)+(Y-cy)*np.cos(a);w=W*(1+.25*np.sin(u/L*3));d=np.clip(1-(u/L)**2-(v/w)**2,0,1)**.5
    foot[Y%S,X%S]=np.maximum(foot[Y%S,X%S],d*rng.uniform(.4,1))
c=lerp([.545,.405,.270],[.735,.585,.415],np.clip(big*.55+med*.6-.1,0,1));c=c*(.90+.2*fine[...,None])*(.955+.09*grain[...,None]);c=c*(1-.13*foot[...,None]);pc=lerp([.42,.35,.28],[.72,.66,.58],np.random.default_rng(5).random((S,S))*0+fbm(S,60,2,.5,6));m=(peb>.12)[...,None]*1.;c=c*(1-m)+pc*m*(.7+.4*peb[...,None])
sv('sand.png',c);sv('sand_n.png',nrm(gf(med,1)*2.6+fine*.7+peb*1.0-gf(foot,2)*2.0+big*2,2.2))
# plaster (grey-white, tinted per house)
a=fbm(S,4,6,.55,21);b=fbm(S,30,4,.6,22);st=fbm(S,26,4,.6,23,(1,.05));cr=np.abs(fbm(S,7,6,.6,24)-.5);crack=np.clip(1-cr/.0055,0,1)*(fbm(S,3,2,.5,25)>.55)
v=.86+.10*a+.05*b;v*=1-.17*np.clip(st-.50,0,1)*2*np.clip(fbm(S,3,3,.5,26)*1.5-.3,0,1);v*=1-.38*gf(crack,.6);p=np.stack([v,v*.985,v*.955],-1);p*=(.985+.03*rng.random((S,S)))[...,None]
sv('plaster.png',p);sv('plaster_n.png',nrm(b*.9+a*.6-crack*.8+fbm(S,120,2,.5,27)*.45,1.6))
# concrete / cement
a=fbm(S,5,6,.6,31);b=fbm(S,50,4,.6,32);pit=dots(S,500,1,4,33);v=.52+.16*a+.06*b-.18*(pit>.2)*pit;c=np.stack([v,v*.975,v*.93],-1);sv('concrete.png',c);sv('concrete_n.png',nrm(b*.8-pit*.9+a*.5,1.8))
# paver blocks
S2=1024;yy,xx=np.mgrid[0:S2,0:S2];bw,bh=128,64;row=yy//bh;ox=(xx+(row%2)*bw//2)%S2;ci=ox//bw;ex=np.minimum(ox%bw,bw-1-ox%bw);ey=np.minimum(yy%bh,bh-1-yy%bh);e=np.minimum(ex,ey);jn=np.clip((e-2)/4,0,1);r=np.random.default_rng(41).random((64,64))[row,ci];b=fbm(S2,40,4,.6,42);v=(.40+.13*r+.10*b);rd=(np.random.default_rng(43).random((64,64))[row,ci]>.55);c=np.where(rd[...,None],np.stack([v*1.12,v*.80,v*.68],-1),np.stack([v,v*.97,v*.92],-1));c=c*(.35+.65*jn)[...,None]*(.75+.4*fbm(S2,3,3,.5,44))[...,None];sv('paver.png',c);sv('paver_n.png',nrm(jn*1.6+b*.35,2.0))
# ---- facade atlas (doors, windows, ac...) 4x2 cells of 512x512?
A=2048;im=Image.new('RGBA',(A,A),(200,195,185,255));hm=Image.new('L',(A,A),128);d=ImageDraw.Draw(im);h=ImageDraw.Draw(hm)
def cell(i):return (i%4)*512,(i//4)*512
def wood(x0,y0,x1,y1,col,sd):
    w,hh=x1-x0,y1-y0;g=fbm(512,6,6,.6,sd,(6,.4))[:hh,:w];n=np.asarray(col)*(.62+.6*g[...,None]);im.paste(Image.fromarray(np.clip(n,0,255).astype(np.uint8)),(x0,y0))
def door(i,col,sd):
    x,y=cell(i);wood(x,y,x+512,y+512,[c*.7 for c in col],sd);wood(x+36,y+26,x+476,y+512,col,sd+1);h.rectangle((x,y,x+511,y+511),fill=170);h.rectangle((x+36,y+26,x+476,y+512),fill=110)
    for k in range(2):
        for j in range(3):
            a0,b0=x+66+k*206,y+56+j*150;d.rectangle((a0,b0,a0+176,b0+126),outline=(20,12,8,255),width=5);h.rectangle((a0,b0,a0+176,b0+126),fill=78);h.rectangle((a0+16,b0+16,a0+160,b0+110),fill=120);d.line((a0+4,b0+124,a0+176,b0+124),fill=(255,220,180,60),width=3)
    d.rectangle((x+254,y+26,x+258,y+512),fill=(15,9,6,255));h.rectangle((x+252,y+26,x+260,y+512),fill=40);d.ellipse((x+226,y+262,x+244,y+280),fill=(200,170,90,255));d.rectangle((x+270,y+246,x+280,y+300),fill=(190,160,90,255))
def window(i,frame,cur,sd,grill=True,lit=False):
    x,y=cell(i);d.rectangle((x,y,x+511,y+511),fill=frame);h.rectangle((x,y,x+511,y+511),fill=170);r=np.random.default_rng(sd)
    d.rectangle((x+30,y+30,x+481,y+481),fill=(24,30,36,255));h.rectangle((x+30,y+30,x+481,y+481),fill=60)
    for k in range(30,482,2): # curtains
        s=.62+.38*np.sin(k*.11+r.uniform(0,.4));o=abs(k-256)<r.integers(30,70)
        if not o:d.line((x+k,y+34,x+k,y+478),fill=tuple(int(c*s*.62) for c in cur)+(255,),width=2)
    g=Image.new('RGBA',(452,452),(0,0,0,0));gd=ImageDraw.Draw(g);gd.polygon([(0,300),(300,0),(420,0),(0,420)],fill=(200,220,235,34));im.paste(Image.alpha_composite(im.crop((x+30,y+30,x+482,y+482)),g),(x+30,y+30))
    for q in((x+248,y+30,x+264,y+481),(x+30,y+150,x+481,y+162)):d.rectangle(q,fill=frame);h.rectangle(q,fill=140)
    if grill:
        for k in range(64,482,38):d.rectangle((x+k,y+22,x+k+7,y+490),fill=(38,34,32,255));d.line((x+k+1,y+22,x+k+1,y+490),fill=(110,104,98,255));h.rectangle((x+k,y+22,x+k+7,y+490),fill=230)
        for k in(110,256,400):d.rectangle((x+24,y+k,x+488,y+k+8),fill=(44,40,37,255));h.rectangle((x+24,y+k,x+488,y+k+8),fill=235)
door(0,(120,70,38),50);door(1,(70,92,84),52);window(2,(92,58,36,255),(196,150,92),54);window(3,(205,203,196,255),(120,150,165),55,False);window(4,(96,104,108,255),(190,96,84),56);window(5,(74,46,30,255),(150,168,120),57)
x,y=cell(6);d.rectangle((x,y,x+511,y+511),fill=(214,214,208,255));h.rectangle((x,y,x+511,y+511),fill=150);d.rectangle((x+20,y+60,x+350,y+450),fill=(196,197,192,255));
for k in range(8):d.ellipse((x+185-20-k*19,y+255-20-k*19,x+185+20+k*19,y+255+20+k*19),outline=(60,62,64,255),width=5)
d.ellipse((x+165,y+235,x+205,y+275),fill=(70,72,74,255))
for k in range(80,440,14):d.line((x+375,y+k,x+490,y+k),fill=(120,122,122,255),width=4)
x,y=cell(7);d.rectangle((x,y,x+511,y+511),fill=(116,122,128,255)) # rolling shutter
for k in range(0,512,18):d.rectangle((x,y+k,x+511,y+k+3),fill=(66,70,75,255));d.rectangle((x,y+k+4,x+511,y+k+6),fill=(158,164,170,255));h.rectangle((x,y+k,x+511,y+k+8),fill=70);h.rectangle((x,y+k+9,x+511,y+k+17),fill=170)
arr=np.asarray(im.convert('RGB')).astype(np.float32)/255;gr=fbm(A//2,5,5,.6,60);gr=np.kron(gr,np.ones((2,2)));arr[:1024]*=(.80+.28*gr)[:1024,:,None];sv('facade.png',arr[:1024]);sv('facade_n.png',nrm(gf(np.asarray(hm).astype(np.float32)[:1024]/255,1.0),5.0))
# railing cutout
R=512;im=Image.new('RGBA',(R,R),(60,58,56,0));d=ImageDraw.Draw(im)
for k in range(16,R,32):d.rectangle((k-3,0,k+3,R),fill=(230,230,230,255));d.ellipse((k-10,R//2-10,k+10,R//2+10),fill=(230,230,230,255))
for q in((0,0,R,16),(0,R-26,R,R-12),(0,90,R,100)):d.rectangle(q,fill=(235,235,235,255))
im.save(O+'rail.png')
# leaves
def leaves(fn,cols,n,L,W,sd,droop=0):
    K=1024;im=Image.new('RGBA',(K,K),(60,90,40,0));r=np.random.default_rng(sd)
    d=ImageDraw.Draw(im)
    for b in range(9):
        x0,y0=K/2+r.uniform(-60,60),K*.98;a=r.uniform(-1.0,1.0);pts=[(x0,y0)];ln=r.uniform(.5,.92)*K
        for s in range(14):a+=r.uniform(-.09,.09)+droop*np.sign(a)*.04;x0+=np.sin(a)*ln/14;y0-=np.cos(a)*ln/14;pts.append((x0,y0))
        d.line(pts,fill=(84,66,44,255),width=6)
        for s in range(2,15):
            for q in range(n):
                px,py=pts[min(s,14)];an=a+r.choice([-1,1])*r.uniform(.4,1.4);l=L*r.uniform(.7,1.2);w=W*r.uniform(.8,1.2);dx,dy=np.sin(an),-np.cos(an);nx,ny=-dy,dx;c=np.array(cols[r.integers(len(cols))])*r.uniform(.75,1.15);c=tuple(int(np.clip(v,0,255)) for v in c)
                P=[(px,py),(px+dx*l*.35+nx*w,py+dy*l*.35+ny*w),(px+dx*l*.7+nx*w*.7,py+dy*l*.7+ny*w*.7),(px+dx*l,py+dy*l),(px+dx*l*.7-nx*w*.7,py+dy*l*.7-ny*w*.7),(px+dx*l*.35-nx*w,py+dy*l*.35-ny*w)]
                d.polygon(P,fill=c+(255,));d.line((px,py,px+dx*l,py+dy*l),fill=tuple(int(v*1.25) if v*1.25<255 else 255 for v in c)+(255,),width=2)
    a=np.asarray(im).astype(np.float32);al=a[...,3:]/255;rgb=a[...,:3]*al;w=al.copy()
    for s in(2,6,18):rgb2=gf(rgb,(s,s,0));w2=gf(w,(s,s,0));f=(al<.5);a[...,:3]=np.where(f&(w2>1e-3),rgb2/np.maximum(w2,1e-3),a[...,:3])
    Image.fromarray(a.astype(np.uint8)).resize((512,512),Image.LANCZOS).save(O+fn)
leaves('leaf_neem.png',[(74,112,44),(92,132,52),(60,96,40),(112,146,64)],9,46,9,70);leaves('leaf_asop.png',[(44,92,40),(58,110,44),(36,78,36)],7,96,13,71,1);leaves('leaf_mango.png',[(52,84,38),(70,104,44),(44,72,36),(96,112,56)],7,74,13,72)
b=fbm(512,8,5,.6,80,(3,.6));c=lerp([.24,.18,.13],[.46,.37,.28],b);sv('bark.png',c);sv('bark_n.png',nrm(b*3,2.))
