# People who sit and people who eat: the same faces as crowd.py, other poses, something to eat in the left hand
import re
src=open('/home/claude/g/crowd.py').read()
src=src.replace("from clips import rb,close,inplace","from clips import rb,close,inplace,E1,author")
i=src.index('CR=[');j=src.index('TR=1150')
CR='''K=[('Male_Adult_08',M,.4,'sit','popcorn'),('Male_Adult_14',D,.6,'sit','cone'),('Female_Adult_01',W,.5,'sit','packet'),('Male_Adult_17',D,.9,'sit','bottle'),('Male_Child_01',M,.6,'sit','popcorn'),('Female_Adult_17',M,.45,'sit',''),('Male_Adult_05',M,.8,'sit',''),
 ('Male_Adult_10',M,.9,'eat','cone'),('Female_Adult_08',M,.5,'eat','popcorn'),('Male_Adult_06',W,.4,'eat','bottle'),('Male_Child_02',D,.9,'eat','packet')]
CR=[(a,b,c,d,e) for a,b,c,d,e in K]
'''
src=src[:i]+CR+src[j:]
src=src.replace("J=[]\n",'''J=json.load(open(O+'crowd.json'))['c'][:16]
SI=dict(E1,hp=(0,.545,-.08),hr=(-4,0,0),sp=(8,0,0),hd=(-6,0,0),lf=(.13,.118,.34),rf=(-.14,.118,.32),lft=(0,6,0),rft=(0,-8,0),lk=(.15,.6,1),rk=(-.15,.6,1),lh=(.02,-.30,.30),rh=(-.10,-.36,.26),lp=(1,-.5,-.3),rp=(-1,-.5,-.3),fg=(.55,))
ST=dict(E1,lh=(.10,-.24,.32),lp=(.8,-.8,-.2),fg=(.7,))
def poses(B,food,sit):
    B2=dict(B,rh=(-.14,-.26,.30),rp=(-1,-.6,0));dip=dict(B,rh=(-.05,-.17 if not sit else -.20,.33),rp=(-1,-.5,0),hd=(12,4,0));bite=dict(B,rh=(-.045,.10,.215),rp=(-1,-.6,0),hd=(4,-3,0),jw=(20,))
    if food=='bottle':
        up=dict(B,lh=(.055,.15,.225),lp=(1,-.1,.2),hd=(-22,0,0),sp=(B['sp'][0]-6,0,0));a=author({0:B,.45:dict(up,hd=(-10,0,0)),.7:up,1.1:dict(up,hd=(-26,0,0)),1.45:B,2.0:B},30,True,base=B)
    elif food=='':a=author({0:B,.5:dict(B,hd=(-6,9,0)),1.0:dict(B,hd=(-8,2,0),sp=(B['sp'][0]+2,0,0)),1.5:dict(B,hd=(-5,-9,0)),2.0:B},30,True,base=B)
    else:a=author({0:B2,.30:dip,.42:dip,.75:bite,.92:dict(bite,jw=(2,)),1.15:dict(B2,jw=(9,)),1.4:dict(B2,jw=(2,),hd=(-6,7,0)),1.65:dict(B2,jw=(8,)),2.0:B2},30,True,base=B)
    P1=dict(B,rh=(-.20,.16,.30),rp=(-1,-.4,-.2),fg=(1.,),jw=(14,),hd=(-8,0,0));P2=dict(P1,rh=(-.22,-.06,.36),jw=(4,))
    b=author({0:P2,.25:P1,.5:P2,.75:P1,1.0:P2,1.25:P1,1.5:P2,1.75:P1,2.0:P2},30,True,base=B)
    U1=dict(B,rh=(-.20,.52,.08),rp=(-1,.2,-.1),sp=(-4,0,0),hd=(-14,0,0),jw=(24,),fg=(.1,));U2=dict(U1,rh=(-.30,.48,.02),sp=(-3,6,0),jw=(16,));U3=dict(U1,rh=(-.12,.50,.10),sp=(-3,-6,0))
    if food=='':
        for q in(U1,U2,U3):q.update(lh=(.20,.52,.08),lp=(1,.2,-.1))
        P1.update(lh=(.03,-.10,.33),rh=(-.03,-.10,.33),lp=(.8,-.7,0),rp=(-.8,-.7,0),fg=(.2,));P2.update(lh=(.14,-.12,.32),rh=(-.14,-.12,.32),lp=(.8,-.7,0),rp=(-.8,-.7,0),fg=(.1,));b=author({k*.25:(P1 if k%2 else P2) for k in range(9)},30,True,base=B)
    c=author({0:U1,.5:U2,1.0:U1,1.5:U3,2.0:U1},30,True,base=B)
    o=[]
    for x in(a,b,c):t=np.arange(FR)/FR*(x.n-1)/x.fps;o.append(x.at(t))
    return o
def solid(kind): # origin where the hand holds it, y up: vertices, normals, uv in the strip (0..1), triangles
    V=[];N=[];U=[];T=[]
    def ring(prof,u0,u1,v0,v1,k=10):
        o=len(V)
        for a,(r,y) in enumerate(prof):
            for i in range(k+1):
                q=2*np.pi*i/k;V.append((r*np.cos(q),y,r*np.sin(q)));N.append((np.cos(q),.25,np.sin(q)));U.append((u0+(u1-u0)*i/k,v1+(v0-v1)*a/max(1,len(prof)-1)))
        for a in range(len(prof)-1):
            for i in range(k):p=o+a*(k+1)+i;T.extend([(p,p+k+1,p+1),(p+1,p+k+1,p+k+2)])
    if kind=='popcorn':ring([(.040,-.07),(.058,.07)],0,.16,0,1);ring([(.057,.068),(.062,.09),(.045,.115),(.0,.128)],.165,.245,0,1)
    elif kind=='cone':ring([(.004,-.10),(.046,.06)],.25,.41,0,1);ring([(.044,.058),(.034,.080),(.0,.092)],.415,.495,0,1,8)
    elif kind=='packet':
        for z,s in((.018,1),(-.018,-1)):
            o=len(V)
            for y,w,zz in((-.095,.058,0),(-.07,.062,z),(.05,.062,z),(.085,.056,z*1.3)):
                for x,uu in((-w,.505),(w,.745)):V.append((x,y,zz));N.append((0,.1,s));U.append((uu,.5-(y/.19)))
            for a in range(3):
                p=o+a*2;T.extend([(p,p+2,p+1),(p+1,p+2,p+3)] if s>0 else [(p,p+1,p+2),(p+1,p+3,p+2)])
    elif kind=='bottle':ring([(.030,-.10),(.031,.05),(.013,.10),(.013,.125)],.755,.995,0,1)
    return np.array(V),np.array(N),np.array(U),np.array(T,int)
def strip():
    W_,H_=768,128;a=np.zeros((H_,W_,4),np.float32);a[...,3]=1;yy,xx=np.mgrid[0:H_,0:W_];rg=np.random.default_rng(4);nz=lambda k:np.kron(rg.random((H_//k+1,W_//k+1)),np.ones((k,k)))[:H_,:W_];u=xx/W_
    m=u<.163;s=(xx//14)%2;a[m,:3]=np.where(s[...,None]==0,[.80,.09,.07],[.95,.92,.86])[m];m=(u>=.163)&(u<.248);c=np.array([.98,.90,.62])*(.72+.36*nz(7))[...,None];a[m,:3]=c[m]
    m=(u>=.248)&(u<.413);c=np.array([.90,.87,.78])*(1-.38*((yy%9<4)&(nz(3)>.35)))[...,None];a[m,:3]=c[m];m=(u>=.413)&(u<.5);c=np.array([.46,.27,.12])*(.6+.7*nz(8))[...,None];a[m,:3]=c[m]
    m=(u>=.5)&(u<.75);c=np.where((yy<20)[...,None]|(yy>112)[...,None],[.95,.75,.10],[.93,.55,.05]);d=((xx-478)/52.)**2+((yy-62)/30.)**2<1;c=np.where(d[...,None],[.75,.08,.06],c);d2=((xx-478)/34.)**2+((yy-62)/17.)**2<1;c=np.where(d2[...,None],[.98,.86,.35],c);a[m,:3]=c[m]
    m=u>=.75;c=np.where((yy<26)[...,None],[.10,.35,.62],np.where(((yy>58)&(yy<98))[...,None],[.96,.94,.88],[.93,.42,.05]));a[m,:3]=c[m];return np.clip(a,0,1)
SP=strip()
''',1)
src=src.replace("for ci,(n,T,hr,cc,ct) in enumerate(CR):","for ci,(n,T,hr,how,food) in enumerate(CR,16):")
a=src.index("fem=n.startswith('Female');cl=[");b=src.index("\n",a);src=src[:a]+"cl=poses(SI if how=='sit' else ST,food,how=='sit');pv,pn,pu,pt=solid(food);pm=len(pv)"+src[b:]
src=src.replace("VP=np.zeros((3*FR,m,4),np.float32);VN=np.zeros((3*FR,m,3),np.float32)","kd=.62 if 'Child' in n else 1.;VP=np.zeros((3*FR,m+pm,4),np.float32);VN=np.zeros((3*FR,m+pm,3),np.float32)")
src=src.replace("VP[s*FR+t,:,:3]=(M_*w[...,None]).sum(1);","VP[s*FR+t,:m,:3]=(M_*w[...,None]).sum(1);")
src=re.sub(r"VN\[s\*FR\+t\]=q/\(?np\.linalg\.norm\(q,axis=1,keep[^\n]*",lambda k:k.group(0).replace("VN[s*FR+t]=","VN[s*FR+t,:m]=")+"\n            if pm:g=(J3[t,BI['L Finger2']]+J3[t,BI['L Finger0']])*.5;VP[s*FR+t,m:,:3]=pv+g+np.array([0,.02,0]);VN[s*FR+t,m:]=pn/np.linalg.norm(pn,axis=1,keepdims=True)",src)
src=src.replace("at=np.zeros((512,768,4),np.float32)","at=np.zeros((640,768,4),np.float32)").replace("at[:,:512,:3]=bc","at[:512,:512,:3]=bc;at[512:]=SP").replace("at[256:,512:]=o_","at[256:512,512:]=o_")
src=src.replace("    mb=open(","    uv=uv*np.array([1,.8])\n    if pm:p0=np.r_[p0,pv];n0=np.r_[n0,pn];uv=np.r_[uv,np.c_[pu[:,0],.8+.2*pu[:,1]]];tri=np.r_[tri,pt+m];m+=pm\n    mb=open(")
src=src.replace("name=n,kid='Child' in n)","name=n,kid='Child' in n,sit=how=='sit',food=food)").replace("at[...,3]=1;","at[...,3]=1;at[:]=np.where(True,at,at);")
src=src.replace('((VN*.5+.5)*255)','((np.nan_to_num(VN)*.5+.5)*255)')
open('/tmp/crowd2_run.py','w').write(src)
exec(compile(src,'crowd2_run','exec'))
