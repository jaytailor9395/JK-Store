# patterns -> where every board is in the photo (homography for flat boards, a small net of points for cloth), its light, and the photo with dark boards
import json,sys,os
import numpy as np
sys.path.insert(0,'/tmp'); from tone import inv
from PIL import Image
from scipy import ndimage as nd
from skimage.restoration import unwrap_phase
K=["wall","ring","floor","led","hand","flag","ump","gate","start","break","replay","result"]; KIND=dict(wall=0,ring=1,floor=1,led=0,hand=1,flag=2,ump=1,gate=0,start=0,replay=1,result=1); KIND["break"]=0
OUT=sys.argv[1]; S=(960,540); ND={}; 
def L(k,p): return np.asarray(Image.open(f'/tmp/cal/{k}_{p}.png').convert('RGB'),float)
def hom(x,y,u,v):
    # u,v from x,y; 8 numbers
    A=np.zeros((2*len(x),8)); A[0::2,0]=x; A[0::2,1]=y; A[0::2,2]=1; A[0::2,6]=-u*x; A[0::2,7]=-u*y; A[1::2,3]=x; A[1::2,4]=y; A[1::2,5]=1; A[1::2,6]=-v*x; A[1::2,7]=-v*y; b=np.empty(2*len(x)); b[0::2]=u; b[1::2]=v
    return np.linalg.lstsq(A,b,rcond=None)[0]
def ev(h,x,y): w=h[6]*x+h[7]*y+1; return (h[0]*x+h[1]*y+h[2])/w,(h[3]*x+h[4]*y+h[5])/w
def robust(x,y,u,v):
    i=np.arange(len(x)); 
    if len(i)>4000: i=np.random.default_rng(1).choice(i,4000,replace=False)
    for _ in range(6):
        h=hom(x[i],y[i],u[i],v[i]); a,b=ev(h,x[i],y[i]); e=np.hypot(a-u[i],b-v[i]); t=max(.004,2.5*np.median(e)); j=i[e<t]
        if len(j)<12: break
        i=j
    return h
res={}
for k in (sys.argv[2].split() if len(sys.argv)>2 else K):
    W,B=L(k,'w'),L(k,'b'); D=W-B; d=D.mean(2); g=lambda p:L(k,p).mean(2); q={}
    for a,f in (("u",8),("v",4)):
        I=[g(f'{a}{i}') for i in range(6)]; t=2*np.pi*np.arange(6)/6; C=sum(I[i]*np.cos(t[i]) for i in range(6)); Z=sum(I[i]*np.sin(t[i]) for i in range(6)); ph=(np.arctan2(Z,C)/(2*np.pi))%1; li=lambda z:np.where(z<10.3,z/255/12.92,((z/255+.055)/1.055)**2.4); r=np.clip((li(g(a+'r'))-li(B.mean(2)))/np.maximum(li(W.mean(2))-li(B.mean(2)),1e-4),0,1); q[a]=(r**.45,ph,f)
    cu,pu,fu=q["u"]; cv,pv,fv=q["v"]; m=d>40; h,w=m.shape; Y,X=np.mgrid[0:h,0:w]; lit=nd.maximum_filter(d,9)
    # pieces where the patterns run on without a jump
    wr=lambda z:np.abs(z-np.round(z)); cut=np.zeros_like(m); P=lambda A,ax:np.abs(np.diff(A,axis=ax))
    cut[:,1:]|=(wr(np.diff(pu,axis=1))>.2)|(wr(np.diff(pv,axis=1))>.2)|(P(cu,1)>.25)|(P(cv,1)>.3); cut[1:]|=(wr(np.diff(pu,axis=0))>.2)|(wr(np.diff(pv,axis=0))>.2)|(P(cu,0)>.25)|(P(cv,0)>.3)
    core=m&~cut&(d>.6*lit); lab,n=nd.label(core); sz=nd.sum(core,lab,range(1,n+1)) if n else []; u=np.full((h,w),9.); v=np.full((h,w),9.)
    def unwrap(s): # the fine pattern followed from pixel to pixel; the slow one only says which stripe we are on
        ys,xs=np.nonzero(s); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1; t=s[y0:y1,x0:x1]
        if min(t.shape)<2: return
        for T,C,P_,f in ((u,cu,pu,fu),(v,cv,pv,fv)):
            a=np.ma.array(P_[y0:y1,x0:x1]*2*np.pi-np.pi,mask=~t); z=(np.asarray(unwrap_phase(a,rng=1).filled(0))+np.pi)/2/np.pi; z=z[t]; c=C[s]*f; n0=int(np.round(np.median(c-z))); best=min(range(n0-2,n0+3),key=lambda n:30*(max(0,-.02-np.percentile(z+n,1)/f)+max(0,np.percentile(z+n,99)/f-1.02))+abs(np.median(c-z)-n)/f); T[s]=(z+best)/f
    CLOTH=k in("hand","flag")
    for i in range(1,n+1):
        if sz[i-1]>=40: unwrap(lab==i)
    order=[i+1 for i in np.argsort(-np.array(sz)) if sz[i]>=40]; left=core&(u<5); comps=[]
    def basis(x,y,c,D): x=(x-c[0])/c[2]; y=(y-c[1])/c[3]; return np.stack([x**a*y**b for a in range(D[0]+1) for b in range(D[1]+1)],1)
    def surf(s,D): # cloth: a smooth surface instead of a flat board
        x,y=X[s]/w,Y[s]/h; c=(x.mean(),y.mean(),np.ptp(x)/2+1e-6,np.ptp(y)/2+1e-6); M=basis(x,y,c,D); T=np.stack([u[s],v[s]],1); ok=np.ones(len(x),bool)
        for _ in range(4): A=np.linalg.lstsq(M[ok],T[ok],rcond=None)[0]; e=np.abs(M@A-T).max(1); ok=e<max(.006,3*np.median(e))
        return (lambda x,y:(lambda R:(R[:,0].reshape(x.shape),R[:,1].reshape(x.shape)))(basis(x.ravel(),y.ravel(),c,D)@A)),float(np.median(e))
    for i in order:
        s=(lab==i)&left
        if s.sum()<30: continue
        H=robust(X[s]/w,Y[s]/h,u[s],v[s]); ys,xs=np.nonzero(s); pad=np.zeros_like(s); pad[max(0,ys.min()-60):ys.max()+60,max(0,xs.min()-(900 if not CLOTH else 120)):xs.max()+(900 if not CLOTH else 120)]=True
        for _ in range(3): # everything else that lies on the same board: cut up by people, strings, nets
            a,b=ev(H,X/w,Y/h); near=s|(left&pad&(np.hypot(a-u,b-v)<(.05 if CLOTH else .015))); H=robust(X[near]/w,Y[near]/h,u[near],v[near])
        a,b=ev(H,X[near]/w,Y[near]/h); err=float(np.median(np.hypot(a-u[near],b-v[near]))); F=None
        if CLOTH and err>.0015: F,err=surf(near,(6,2) if k=="hand" else (5,3))
        left&=~near; comps.append(dict(H=H,F=F,err=err,near=near,n=int(near.sum())))
    # the mask: how much of each pixel is board, and which board it belongs to
    full=nd.gaussian_filter(nd.maximum_filter(d,13),3); M=np.clip(d/np.maximum(full*.985,12),0,1)*(d>6); own=np.full((h,w),-1)
    for j,c in sorted(enumerate(comps),key=lambda t:t[1]["n"]):
        a,b=c["F"](X/w,Y/h) if c["F"] else ev(c["H"],X/w,Y/h); wv=c["H"][6]*X/w+c["H"][7]*Y/h+1; ins=(a>-.03)&(a<1.03)&(b>-.06)&(b<1.06)&(M>0)&(c["F"] is not None or True)
        if not c["F"]: sgn=np.sign(np.median(wv[c["near"]])); ins&=wv*sgn>0
        if c["F"]: ins&=nd.binary_dilation(c["near"],iterations=14)
        own[ins]=j; c["a"]=a; c["b"]=b
    lost=(M>.1)&(own<0); Wp=np.where(lost[...,None],B,W); M[own<0]=0
    photo=Image.fromarray(Wp.round().clip(0,255).astype("uint8")).resize(S,Image.LANCZOS); mask=Image.fromarray((M*255).round().astype("uint8")).resize(S,Image.BOX)
    os.makedirs(OUT,exist_ok=True); photo.save(f"{OUT}/{k}.webp",quality=80,method=6); mask.save(f"{OUT}/{k}-m.png",optimize=True); js=[]
    for j,c in enumerate(comps):
        ys,xs=np.nonzero(own==j)
        if len(xs)<30: continue
        b=[max(0,int(xs.min()*S[0]/w)-1),max(0,int(ys.min()*S[1]/h)-1),min(S[0],int(xs.max()*S[0]/w)+2),min(S[1],int(ys.max()*S[1]/h)+2)]; o=dict(k=KIND[k],b=b,n=c["n"])
        if k not in("start","break","replay","result"): o["L"]=[float("%.5g"%z) for z in np.r_[inv(np.median(W[c["near"]],axis=0)/255),inv(np.median(B[c["near"]],axis=0)/255)]]
        if c["F"]:
            st=12; gx=np.arange(b[0],b[2]+st,st); gy=np.arange(b[1],b[3]+st,st); gX,gY=np.meshgrid((gx+.5)/S[0],(gy+.5)/S[1]); a,q_=c["F"](gX,gY); o["g"]=[len(gx),len(gy)]+np.stack([a,q_],2).ravel().__mul__(4096).round().clip(-4096,8192).astype(int).tolist()
        else: o["H"]=[float("%.7g"%z) for z in c["H"]]
        js.append(o)
    js.sort(key=lambda o:-o["n"]); json.dump(js,open(f"/tmp/cal/{k}.json","w")); print(k,"boards",len(js),[(o["n"],o["b"],"net" if "g" in o else "") for o in js],"err",["%.4f"%c["err"] for c in comps],"lost",int(lost.sum()),"kB",os.path.getsize(f"{OUT}/{k}.webp")//1024,os.path.getsize(f"{OUT}/{k}-m.png")//1024)
