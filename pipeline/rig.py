import numpy as np,json,re
A='/home/claude/g/work/av/'
KEEP=json.load(open(A+'keep.json'));BI={n:i for i,n in enumerate(KEEP)};NB=len(KEEP)
PAR=[-1]*NB
def _p(c,p):PAR[BI[c]]=BI[p]
_p('Spine','Pelvis');_p('Spine1','Spine');_p('Spine2','Spine1');_p('Neck','Spine2');_p('Head','Neck');_p('MJaw','Head')
for s in 'LR':
    for c,p in[('Clavicle','Neck'),('UpperArm',s+' Clavicle'),('Forearm',s+' UpperArm'),('Hand',s+' Forearm'),('Finger0',s+' Hand'),('Finger01',s+' Finger0'),('Finger1',s+' Hand'),('Finger11',s+' Finger1'),('Finger2',s+' Hand'),('Finger21',s+' Finger2'),('Thigh','Pelvis'),('Calf',s+' Thigh'),('Foot',s+' Calf'),('Toe0',s+' Foot')]:_p(s+' '+c,p if p!='Neck' else 'Spine2')
ORDER=sorted(range(NB),key=lambda i:(lambda f:f(f,i))(lambda f,i:0 if PAR[i]<0 else 1+f(f,PAR[i])))
def rest(n='Sports_Male_02'):return np.load(A+n+'.npz')['bones']
# quats xyzw
def qm(a,b):
    a,b=np.broadcast_arrays(a,b);ax,ay,az,aw=np.moveaxis(a,-1,0);bx,by,bz,bw=np.moveaxis(b,-1,0)
    return np.stack([aw*bx+ax*bw+ay*bz-az*by,aw*by-ax*bz+ay*bw+az*bx,aw*bz+ax*by-ay*bx+az*bw,aw*bw-ax*bx-ay*by-az*bz],-1)
def qi(q):return q*np.array([-1,-1,-1,1.])
def qr(q,v):
    v=np.asarray(v,float);u=q[...,:3];w=q[...,3:];t=2*np.cross(u,v);return v+w*t+np.cross(u,t)
def qn(q):return q/np.linalg.norm(q,axis=-1,keepdims=True)
def ax(a,d):
    a=np.asarray(a,float);a=a/np.linalg.norm(a,axis=-1,keepdims=True);h=np.radians(np.asarray(d,float))[...,None]/2;return np.concatenate([a*np.sin(h),np.cos(h)],-1)
ID=np.array([0,0,0,1.])
def arc(a,b):
    a=a/np.linalg.norm(a,axis=-1,keepdims=True);b=b/np.linalg.norm(b,axis=-1,keepdims=True);c=np.cross(a,b);d=(a*b).sum(-1,keepdims=True);return qn(np.concatenate([c,1+d+1e-9],-1))
def m2q(M):
    M=np.asarray(M);out=np.zeros(M.shape[:-2]+(4,));it=np.ndindex(M.shape[:-2])
    for i in it:
        m=M[i];K=np.array([[m[0,0]-m[1,1]-m[2,2],0,0,0],[m[0,1]+m[1,0],m[1,1]-m[0,0]-m[2,2],0,0],[m[0,2]+m[2,0],m[1,2]+m[2,1],m[2,2]-m[0,0]-m[1,1],0],[m[2,1]-m[1,2],m[0,2]-m[2,0],m[1,0]-m[0,1],m.trace()]])/3
        w,v=np.linalg.eigh(K);q=v[:,-1];out[i]=q if q[3]>=0 else -q
    return out
def basis(f,u): # rotation taking +Z->f,+Y~u
    f=f/np.linalg.norm(f,axis=-1,keepdims=True);x=np.cross(u,f);x/=np.linalg.norm(x,axis=-1,keepdims=True);y=np.cross(f,x);return m2q(np.stack([x,y,f],-1))
def slerp(a,b,t):
    t=np.asarray(t,float)[...,None];d=(a*b).sum(-1,keepdims=True);b=np.where(d<0,-b,b);return qn(a*(1-t)+b*t)
def fk(G,hip,R): # G global rots [T,N,4], hip pos[T,3]-> positions
    P=np.zeros(G.shape[:2]+(3,))
    for i in ORDER:
        P[:,i]=hip if PAR[i]<0 else P[:,PAR[i]]+qr(G[:,PAR[i]],R[i]-R[PAR[i]])
    return P
def g2l(G):
    L=G.copy()
    for i in range(NB):
        if PAR[i]>=0:L[:,i]=qm(qi(G[:,PAR[i]]),G[:,i])
    return cont(qn(L))
def l2g(L):
    G=L.copy()
    for i in ORDER:
        if PAR[i]>=0:G[:,i]=qm(G[:,PAR[i]],L[:,i])
    return G
def cont(q):
    q=q.copy()
    for t in range(1,len(q)):
        s=(q[t]*q[t-1]).sum(-1)<0;q[t][s]*=-1
    return q
def ik2(p0,tgt,pole,l1,l2):
    d=tgt-p0;L=np.linalg.norm(d,axis=-1,keepdims=True);Lc=np.clip(L,abs(l1-l2)+.02,(l1+l2)*.997);n=d/(L+1e-9)
    a=(l1*l1+Lc*Lc-l2*l2)/(2*Lc);h=np.sqrt(np.maximum(l1*l1-a*a,1e-8));pv=pole-(pole*n).sum(-1,keepdims=True)*n;pv/=np.linalg.norm(pv,axis=-1,keepdims=True)+1e-9
    return p0+n*a+pv*h,p0+n*Lc
class Clip:
    def __init__(s,L,hip,fps=30,loop=False,marks=None):s.L=cont(L);s.hip=hip;s.fps=fps;s.loop=loop;s.marks=marks or {}
    @property
    def n(s):return len(s.L)
    def at(s,t):
        f=np.clip(np.asarray(t)*s.fps,0,s.n-1);i=np.floor(f).astype(int);j=np.minimum(i+1,s.n-1);k=f-i
        return slerp(s.L[i],s.L[j],np.repeat(k[:,None],NB,1)),s.hip[i]*(1-k[:,None])+s.hip[j]*k[:,None]
    def cut(s,a,b,speed=1.,fps=None):
        fps=fps or s.fps;n=max(2,int(round((b-a)/speed*fps))+1);t=np.linspace(a,b,n);L,h=s.at(t);return Clip(L,h,fps)
def limb_set(G,P,R,s,kind,mid,end,hinge_ref=None):
    a,b,c=((' UpperArm',' Forearm',' Hand') if kind=='arm' else(' Thigh',' Calf',' Foot'));i,j,k=BI[s+a],BI[s+b],BI[s+c]
    p0=P[:,i];d1=R[j]-R[i];d2=R[k]-R[j]
    # hinge axis: build frames from (bone dir, bend normal)
    nr=np.cross(d1,d2);nr/=np.linalg.norm(nr);v1=mid-p0;v2=end-mid;nt=np.cross(v1,v2);l=np.linalg.norm(nt,axis=-1,keepdims=True)
    prev=qr(G[:,i],nr);nt=np.where(l<1e-5,prev,nt/(l+1e-12));
    def fr(d,n):
        y=d/np.linalg.norm(d,axis=-1,keepdims=True);x=n-(n*y).sum(-1,keepdims=True)*y;x/=np.linalg.norm(x,axis=-1,keepdims=True);return np.stack([x,y,np.cross(x,y)],-1)
    F1=fr(d1[None],nr[None])[0];F2=fr(d2[None],nr[None])[0]
    G[:,i]=m2q(fr(v1,nt)@F1.T);G[:,j]=m2q(fr(v2,nt)@F2.T)
# ---- BVH
def bvh(f):
    s=open(f).read();h,m=s.split('MOTION');names=[];par=[];off=[];ch=[];st=[];
    for ln in h.splitlines():
        w=ln.split()
        if not w:continue
        if w[0] in('ROOT','JOINT'):names.append(w[1]);par.append(st[-1] if st else -1);cur=len(names)-1;off.append(None);ch.append([])
        elif w[0]=='End':cur=None
        elif w[0]=='{':st.append(cur if cur is not None else -2)
        elif w[0]=='}':st.pop()
        elif w[0]=='OFFSET' and st[-1]!=-2:off[st[-1]]=[float(x) for x in w[1:4]]
        elif w[0]=='CHANNELS':ch[st[-1]]=w[2:]
    ls=m.strip().splitlines();ft=float(ls[1].split()[-1]);D=np.array([[float(x) for x in l.split()] for l in ls[2:] if l.strip()]);off=np.array(off)
    T=len(D);G=np.zeros((T,len(names),4));P=np.zeros((T,len(names),3));c=0
    for i in range(len(names)):
        q=np.tile(ID,(T,1));tr=np.tile(off[i],(T,1))
        for x in ch[i]:
            v=D[:,c];c+=1
            if 'position' in x:tr[:,'XYZ'.index(x[0])]=v if par[i]<0 else tr[:,'XYZ'.index(x[0])]+v
            else:q=qm(q,ax(np.eye(3)['XYZ'.index(x[0])],v))
        if par[i]<0:G[:,i]=q;P[:,i]=tr
        else:G[:,i]=qm(G[:,par[i]],q);P[:,i]=P[:,par[i]]+qr(G[:,par[i]],tr)
    return names,par,off,G,P,1/ft
MAP={'Pelvis':'Hips','Spine':'LowerBack','Spine1':'Spine','Spine2':'Spine1','Neck':'Neck','Head':'Head'}
for s,S in(('L','Left'),('R','Right')):MAP.update({s+' Clavicle':S+'Shoulder',s+' UpperArm':S+'Arm',s+' Forearm':S+'ForeArm',s+' Hand':S+'Hand',s+' Thigh':S+'UpLeg',s+' Calf':S+'Leg',s+' Foot':S+'Foot',s+' Toe0':S+'ToeBase'})
CH={'UpperArm':'Forearm','Forearm':'Hand','Thigh':'Calf','Calf':'Foot','Foot':'Toe0'}
def cmu(name,fps=30,yaw0=None):
    import glob
    f=glob.glob(f'/home/claude/g/dl/cmu/**/{name}.bvh',recursive=True)[0];N,par,off,G,P,sf=bvh(f);G=G[1:];P=P[1:];st=int(round(sf/fps));G=G[::st];P=P[::st];ni={n:i for i,n in enumerate(N)}
    R=rest();T=len(G);O=np.tile(ID,(T,NB,1))
    leg=lambda a,b,c,X:np.linalg.norm(X[b]-X[a])+np.linalg.norm(X[c]-X[b])
    sl=np.linalg.norm(off[ni['LeftLeg']])+np.linalg.norm(off[ni['LeftFoot']]);sc=leg(BI['L Thigh'],BI['L Calf'],BI['L Foot'],R)/sl
    for i in ORDER:
        k=KEEP[i]
        if k in MAP:
            j=ni[MAP[k]];AL=ID
            b=k.split(' ')
            if len(b)==2 and b[1] in CH:
                sj=ni[MAP[b[0]+' '+CH[b[1]]]];AL=arc((R[BI[b[0]+' '+CH[b[1]]]]-R[i])[None],off[sj][None])[0]
            elif len(b)==2 and b[1]=='Hand':AL=arc((R[i]-R[PAR[i]])[None],off[j][None])[0]
            O[:,i]=qm(G[:,j],AL)
        else:O[:,i]=O[:,PAR[i]]
    hip=P[:,ni['Hips']]*sc
    c=Clip(g2l(O),hip,fps);return ground(c)
def ground(c,R=None): # drop so lowest toe/foot touches 0 overall (5th pct)
    R=R if R is not None else rest();P=fk(l2g(c.L),c.hip,R);lo=np.minimum(P[:,BI['L Toe0'],1]-R[BI['L Toe0'],1],P[:,BI['R Toe0'],1]-R[BI['R Toe0'],1]);c.hip=c.hip-np.array([0,np.percentile(lo,10),0]);return c
def face(c,t0=None,yaw=None,xz0=True): # rotate so hips face +Z at time(s) t0
    G=l2g(c.L);f=qr(G[:,0],[0,0,1.]);i=slice(None) if t0 is None else slice(int(t0*c.fps),int(t0*c.fps)+1);v=f[i].mean(0);y=np.degrees(np.arctan2(v[0],v[2])) if yaw is None else yaw;q=ax([0,1,0],-y);L=c.L.copy();L[:,0]=qm(q,c.L[:,0]);h=qr(q,c.hip)
    if xz0:h=h-h[i].mean(0)*np.array([1,0,1])
    return Clip(L,h,c.fps,c.loop,c.marks)
def loopify(c,n=6): # crossfade tail to head
    L,h=c.L.copy(),c.hip.copy();
    for k in range(n):
        w=(k+1)/(n+1);i=c.n-n+k;L[i]=slerp(L[i],L[k] if False else c.L[0],np.full(NB,w));h[i]=h[i]*(1-w)+c.hip[0]*w
    return Clip(L,h,c.fps,True,c.marks)
def smooth(c,s=1.):
    from scipy.ndimage import gaussian_filter1d as g
    return Clip(qn(g(c.L,s,axis=0,mode='nearest')),g(c.hip,s,axis=0,mode='nearest'),c.fps,c.loop,c.marks)
