from rig import *
from scipy.interpolate import Akima1DInterpolator,PchipInterpolator
R0=rest();HY=.912
DEF=dict(hp=(0,HY-.012,0),hr=(0,0,0),sp=(0,0,0),hd=(0,0,0),lh=(.24,-.52,.06),rh=(-.24,-.52,.06),lp=(.4,-.2,-1),rp=(-.4,-.2,-1),lw=(0,0),rw=(0,0),
 lf=(.11,.118,0),rf=(-.11,.118,0),lft=(0,8,0),rft=(0,-8,0),fg=(.35,),lhr=(0,0,0),rhr=(0,0,0),hw=(0,),lk=(.12,0,1),rk=(-.12,0,1),jw=(0,))
def E(v):return qm(qm(ax([0,1,0],v[:,1]),ax([1,0,0],v[:,0])),ax([0,0,1],v[:,2]))
def author(keys,fps=60,loop=False,marks=None,kind='ak',base=None):
    # keys: {t:{chan:val}} ; channels hold spline only over keys that define them
    base={**DEF,**(base or {})};ts=sorted(keys);T0,T1=ts[0],ts[-1];n=int(round((T1-T0)*fps))+1;t=np.linspace(T0,T1,n);C={}
    for c,d in base.items():
        K=[(k,keys[k][c]) for k in ts if c in keys[k]]
        if not K or K[0][0]>T0:K=[(T0,d)]+K
        if K[-1][0]<T1:K=K+[(T1,K[-1][1] if not loop else K[0][1])]
        x=np.array([k[0] for k in K],float);y=np.array([k[1] for k in K],float)
        if len(x)==2:
            u=np.clip((t-x[0])/(x[1]-x[0]),0,1)[:,None];u=u*u*(3-2*u);C[c]=y[0]*(1-u)+y[1]*u
        else:C[c]=PchipInterpolator(x,y,axis=0)(t) if kind=='pc' else Akima1DInterpolator(x,y,axis=0,method='makima')(t)
    return Clip(*pose(C,n),fps,loop,marks or {})
def pose(C,n,G=None):
    G=np.tile(ID,(n,NB,1)) if G is None else G;R=R0;hip=C['hp']
    q=E(C['hr']);G[:,0]=q
    for k,b in enumerate(['Spine','Spine1','Spine2']):q=qm(q,E(C['sp']/3));G[:,BI[b]]=q
    ch=q;G[:,BI['Neck']]=qm(ch,E(C['hd']*.4));G[:,BI['Head']]=qm(ch,E(C['hd']));G[:,BI['MJaw']]=qm(G[:,BI['Head']],ax([1,0,0],C['jw'][:,0]))
    P=fk(G,hip,R);S2=P[:,BI['Spine2']]
    for s,sg in(('L',1),('R',-1)):
        h=C[s.lower()+'h'];tg=S2+qr(ch,h);wt=C['hw'];tg=tg*(1-wt)+C[s.lower()+'hr']*wt;h=qr(qi(ch),tg-S2);cl=BI[s+' Clavicle'];ua=BI[s+' UpperArm']
        up=np.clip((h[:,1]-.05)/.55,-.25,1)*24;fw=np.clip((h[:,2]-.25)/.4,0,1)*12
        G[:,cl]=qm(ch,qm(ax([0,0,1],sg*up),ax([0,1,0],-sg*fw)))
        P[:,cl]=S2+qr(ch,R[cl]-R[BI['Spine2']]);P[:,ua]=P[:,cl]+qr(G[:,cl],R[ua]-R[cl])
        l1=np.linalg.norm(R[BI[s+' Forearm']]-R[ua]);l2=np.linalg.norm(R[BI[s+' Hand']]-R[BI[s+' Forearm']])
        m,e=ik2(P[:,ua],tg,qr(ch,C[s.lower()+'p']),l1,l2);limb_set(G,P,R,s,'arm',m,e)
        fa=BI[s+' Forearm'];w=C[s.lower()+'w'];d=R[BI[s+' Hand']]-R[fa];hin=np.cross(R[fa]-R[ua],d);hin/=np.linalg.norm(hin);d=d/np.linalg.norm(d)
        # wrist: flex about hinge-ish (palm) axis, twist about forearm
        pn=np.cross(d,[0,0,1.]);  # palm normal axis basis
        fl=np.cross(d,pn/np.linalg.norm(pn))
        G[:,BI[s+' Hand']]=qm(G[:,fa],qm(ax(d,sg*w[:,1]),ax(fl,sg*w[:,0])))
        for f in('Finger0','Finger1','Finger2'):
            c=C['fg'][:,0]*(45 if f!='Finger0' else 18);q1=qm(G[:,BI[s+' Hand']],ax(fl,-sg*c*-1));G[:,BI[s+' '+f]]=q1;G[:,BI[s+' '+f+'1']]=qm(q1,ax(fl,sg*c*1.1))
        th=BI[s+' Thigh'];P[:,th]=hip+qr(G[:,0],R[th]-R[0]);l1=np.linalg.norm(R[BI[s+' Calf']]-R[th]);l2=np.linalg.norm(R[BI[s+' Foot']]-R[BI[s+' Calf']])
        ft=C[s.lower()+'f'];kn=qr(G[:,0],C[s.lower()+'k']);m,e=ik2(P[:,th],ft,kn,l1,l2);limb_set(G,P,R,s,'leg',m,e)
        fr=C[s.lower()+'ft'];G[:,BI[s+' Foot']]=E(np.c_[fr[:,0],fr[:,1],0*fr[:,0]]);G[:,BI[s+' Toe0']]=E(np.c_[fr[:,0]-fr[:,2],fr[:,1],0*fr[:,0]])
    return g2l(G),hip
def lay(clip,C): # overlay arms/spine channels from author C onto mocap clip? (unused)
    pass
