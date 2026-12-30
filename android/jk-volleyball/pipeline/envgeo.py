import numpy as np,json,math,random
rng=random.Random(7);Q={}  # mat -> list of (P4x3,uv4x2,col3,lm_density)
SPOTS=[];LAMPS=[];BULBS=[]
class M:
    def __init__(s):s.m=np.eye(4)
cur=[np.eye(4)]
def push(x,y,z,ry=0):
    c,s=math.cos(ry),math.sin(ry);cur.append(cur[-1]@np.array([[c,0,s,x],[0,1,0,y],[-s,0,c,z],[0,0,0,1.]]))
def pop():cur.pop()
def T(p):
    p=np.asarray(p,float);return (cur[-1][:3,:3]@p.T).T+cur[-1][:3,3]
def quad(mat,P,uv=None,col=(1,1,1),lm=10,two=False,nrm=None):
    P=T(P)
    if uv is None:
        w=np.linalg.norm(P[1]-P[0]);h=np.linalg.norm(P[3]-P[0]);s=UVS.get(mat,3.);o=(P[0]*np.array([.31,.17,.23])).sum() if mat in UVS else 0;uv=[(o,h/s),(o+w/s,h/s),(o+w/s,0),(o,0)]
    Q.setdefault(mat,[]).append((P,np.array(uv,float),col,lm,nrm))
UVS={'plaster':3.4,'concrete':2.6,'paver':1.6,'metal':1.,'sand':4.}
def box(mat,x0,y0,z0,x1,y1,z1,col=(1,1,1),faces='xXyYzZ',lm=10):
    # P order: bl, br, tr, tl seen from outside
    F={'Z':[(x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)],'z':[(x1,y0,z0),(x0,y0,z0),(x0,y1,z0),(x1,y1,z0)],'X':[(x1,y0,z1),(x1,y0,z0),(x1,y1,z0),(x1,y1,z1)],'x':[(x0,y0,z0),(x0,y0,z1),(x0,y1,z1),(x0,y1,z0)],'Y':[(x0,y1,z1),(x1,y1,z1),(x1,y1,z0),(x0,y1,z0)],'y':[(x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1)]}
    for f in faces:quad(mat,F[f],None,col,lm)
def cyl(mat,p0,p1,r0,r1,n=8,col=(1,1,1),lm=8,cap=False,uvs=None):
    p0=np.array(p0,float);p1=np.array(p1,float);d=p1-p0;L=np.linalg.norm(d);d/=L;a=np.cross(d,[0,0,1.] if abs(d[2])<.9 else [1.,0,0]);a/=np.linalg.norm(a);b=np.cross(d,a)
    for i in range(n):
        t0,t1=2*math.pi*i/n,2*math.pi*(i+1)/n;v0=a*math.cos(t0)+b*math.sin(t0);v1=a*math.cos(t1)+b*math.sin(t1)
        N=np.array([v0,v1,v1,v0]);N=(cur[-1][:3,:3]@N.T).T
        quad(mat,[p0+v0*r0,p0+v1*r0,p1+v1*r1,p1+v0*r1],[(i/n*2,0),((i+1)/n*2,0),((i+1)/n*2,L),(i/n*2,L)],col,lm,nrm=N)
        if cap:quad(mat,[p1+v0*r1,p1+v1*r1,p1,p1],[(0,0),(1,0),(1,1),(0,1)],col,lm)
def fac(i,x0,y0,x1,y1,z,col=(1,1,1),lm=12):
    u,v=(i%4)/4,(i//4)/2;e=.002;quad('facade',[(x0,y0,z),(x1,y0,z),(x1,y1,z),(x0,y1,z)],[(u+e,v+.5-e),(u+.25-e,v+.5-e),(u+.25-e,v+e),(u+e,v+e)],col,lm)
WALLS=[(.93,.83,.66),(.90,.70,.52),(.86,.89,.80),(.93,.77,.70),(.78,.86,.90),(.95,.92,.84),(.88,.76,.45),(.84,.62,.55),(.70,.81,.72),(.90,.84,.90),(.97,.95,.92),(.74,.80,.66)]
TR=[(.97,.93,.85),(.62,.24,.17),(.96,.96,.95),(.50,.36,.28),(.30,.42,.48),(.80,.52,.22)]
def flower(x,y,z):
    cyl('metal',(x,y,z),(x,y+.22,z),.10,.14,8,(.62,.28,.16));leafball(x,y+.40,z,.26,9,'leaf_mango',.42)
def leafball(cx,cy,cz,R,n,mat,s,ys=1.):
    for i in range(n):
        th=rng.uniform(0,6.283);ph=math.acos(rng.uniform(-.75,1));d=np.array([math.sin(ph)*math.cos(th),math.cos(ph)*ys,math.sin(ph)*math.sin(th)]);p=np.array([cx,cy,cz])+d*R*rng.uniform(.55,1.);card(mat,p,d,s*rng.uniform(.8,1.25),.55+.45*(p[1]-cy+R)/(2*R))
def card(mat,p,d,s,ao=1.):
    d=np.asarray(d,float);d=d/np.linalg.norm(d);up=d*.75+np.array([rng.uniform(-.5,.5),rng.uniform(.0,.7),rng.uniform(-.5,.5)]);up/=np.linalg.norm(up);r=np.cross(up,[rng.uniform(-1,1),rng.uniform(-1,1),rng.uniform(-1,1)]);r/=np.linalg.norm(r);b=p-up*s*.3
    N=d*.75+np.array([0,.45,0]);N/=np.linalg.norm(N);t=rng.uniform(.82,1.12)*ao;quad(mat,[b-r*s/2,b+r*s/2,b+r*s/2+up*s,b-r*s/2+up*s],[(0,1),(1,1),(1,0),(0,0)],(t,t,t),0,nrm=np.array([(cur[-1][:3,:3]@N)]*4))
def house(x,z,ry,w,fl,back=9.,crowd=.0,detail=True):
    push(x,0,z,ry);c=rng.choice(WALLS);k=rng.uniform(.88,1.03);c=tuple(v*k for v in c);tr=rng.choice(TR);h=3.0;base=.45;H=base+fl*h;x0,x1=-w/2,w/2;par=rng.random()<.35;rc=rng.choice([(.9,.9,.88),(.22,.2,.19),(.55,.25,.16),(.75,.70,.5)])
    quad('plaster',[(x0,0,0),(x1,0,0),(x1,H,0),(x0,H,0)],None,c,11)
    for sx,f in((x0,'x'),(x1,'X')):box('plaster',x0,0,-back,x1,H,0,c,f,4)
    box('concrete',x0,0,-back,x1,H,0,(.8,.8,.8),'Y',4)
    # plinth and steps
    box('concrete',x0+.02,0,0,x1-.02,base,1.15,(.95,.92,.88),'XxYZ');box('concrete',-.3 if rng.random()<.5 else -1.6,0,1.15,.9,base/2,1.5,(.9,.88,.84),'XxYZ')
    dside=rng.choice([-1,1]);dr=rng.choice([0,0,1]);wn=rng.choice([2,3,4,5])
    for f in range(fl):
        y=base+f*h
        if f:
            box('plaster',x0+.04,y-.13,0,x1-.04,y,1.12,tr,'XxYyZ')  # slab edge
        box('plaster',x0,y+h-.2,0,x1,y+h-.02,.07,tr,'yYZ',8)
        dx=dside*w*.24;wx=-dside*w*.22
        if f==0 and rng.random()<.16:fac(7,x0+.3,y,x1-.3,y+2.4,.03)
        else:
            fac(dr,dx-.5,y,dx+.5,y+2.12,.035);box('plaster',dx-.60,y,0,dx-.5,y+2.2,.09,tr,'XxZ');box('plaster',dx+.5,y,0,dx+.6,y+2.2,.09,tr,'XxZ');box('plaster',dx-.6,y+2.12,0,dx+.6,y+2.22,.09,tr,'XxYyZ')
            ww=rng.uniform(1.25,1.6);fac(wn,wx-ww/2,y+.85,wx+ww/2,y+2.1,.03);box('plaster',wx-ww/2-.12,y+2.14,0,wx+ww/2+.12,y+2.22,.42,tr,'XxYyZ');box('plaster',wx-ww/2-.08,y+.77,0,wx+ww/2+.08,y+.85,.14,tr,'XxYyZ')
        if f:
            zr=1.08
            if par:box('plaster',x0+.05,y,zr-.09,x1-.05,y+.82,zr,c,'xXzZ');box('plaster',x0+.02,y+.82,zr-.12,x1-.02,y+.90,zr+.03,tr,'XxYyZz')
            else:
                n=(w-.1)/1.0
                for q in([(x0+.05,y,zr),(x1-.05,y,zr),(x1-.05,y+.98,zr),(x0+.05,y+.98,zr)],):quad('rail',q,[(0,1),(n,1),(n,0),(0,0)],rc,0)
                for sx in(x0+.05,x1-.05):quad('rail',[(sx,y,.02),(sx,y,zr),(sx,y+.98,zr),(sx,y+.98,.02)],[(0,1),(1,1),(1,0),(0,0)],rc,0)
                box('metal',x0+.04,y+.96,zr-.03,x1-.04,y+1.02,zr+.03,rc,'XxYyZz',6)
            if rng.random()<.35:box('facade',wx-.42 if False else dx+dside*.0-.4,y+2.3,.02,dx+.4,y+2.82,.30,(1,1,1),'XxYy',8);fac(6,dx-.4,y+2.3,dx+.4,y+2.82,.302)
            if rng.random()<.5: # washing line
                n=rng.randint(3,6);xx=x0+.35
                for i in range(n):
                    cw=rng.uniform(.35,.75);cc=rng.choice([(.78,.18,.15),(.15,.38,.62),(.93,.72,.22),(.22,.55,.38),(.93,.92,.88),(.85,.45,.60),(.35,.25,.55),(.95,.55,.20)])
                    if xx+cw>x1-.2:break
                    ch=rng.uniform(.5,.95);yy=y+1.0 if not par else y+.94;quad('cloth',[(xx,yy-ch,zr+.06),(xx+cw,yy-ch,zr+.06),(xx+cw,yy,zr+.05),(xx,yy,zr+.05)],[(0,1),(1,1),(1,0),(0,0)],cc,0);xx+=cw+rng.uniform(.03,.12)
            if rng.random()<.45:
                for i in range(rng.randint(1,3)):flower(rng.uniform(x0+.3,x1-.3),y+(.0 if not par else .0),.88)
            if rng.random()<crowd:
                for i in range(rng.randint(1,3)):SPOTS.append([*T([[rng.uniform(x0+.5,x1-.5),y,.72]])[0].tolist(),ry,2])
        elif rng.random()<crowd*.8:SPOTS.append([*T([[rng.uniform(x0+.5,x1-.5),base,.75]])[0].tolist(),ry,2])
    # drain pipe, parapet, roof things
    px=x0+.12 if rng.random()<.5 else x1-.12;cyl('metal',(px,0,.07),(px,H,.07),.05,.05,6,(.62,.60,.56),6)
    box('plaster',x0,H,-.12,x1,H+.85,.02,c,'XxzZ',8);box('plaster',x0,H+.85,-.16,x1,H+.93,.06,tr,'XxYyzZ',6)
    if rng.random()<.6:
        mx=rng.uniform(-.8,.8);box('plaster',mx-1.3,H,-back*.8,mx+1.3,H+2.5,-back*.45,c,'XxYzZ',5)
    if rng.random()<.75:
        tx=rng.uniform(x0+.9,x1-.9);tz=-back*rng.uniform(.2,.4);tc=rng.choice([(.06,.06,.07),(.06,.06,.07),(.85,.85,.82)]);cyl('metal',(tx,H+.4,tz),(tx,H+1.5,tz),.55,.55,14,tc,6,True);cyl('metal',(tx,H+1.5,tz),(tx,H+1.7,tz),.55,.2,14,tc,6,True)
    if rng.random()<.5:
        tx=rng.uniform(x0+.8,x1-.8);cyl('metal',(tx,H,-.8),(tx,H+1.2,-.8),.02,.02,5,(.5,.5,.5),0);cyl('metal',(tx,H+1.25,-.72),(tx+.05,H+1.35,-.62),.03,.33,12,(.78,.78,.78),6)
    pop()
def tree(x,z,h,kind,R):
    cyl('bark',(x,0,z),(x+rng.uniform(-.1,.1),h*.42,z),.17*h/6,.12*h/6,8,(1,1,1),8)
    if kind=='asop':
        cyl('bark',(x,h*.42,z),(x,h*.95,z),.12*h/6,.03,6,(1,1,1),0)
        for i in range(150):
            t=rng.random()**.8;y=h*(.12+.86*t);r=R*(1-t*.75)*rng.uniform(.35,1);a=rng.uniform(0,6.283);d=np.array([math.cos(a),-.75,math.sin(a)]);card('leaf_asop',np.array([x+math.cos(a)*r,y,z+math.sin(a)*r]),d,rng.uniform(.9,1.3),.55+.45*r/R)
        return
    c=[]
    for i in range(7):
        a=i/7*6.283+rng.uniform(-.3,.3);e=rng.uniform(.35,1.1);L=h*rng.uniform(.28,.42);p0=np.array([x,h*rng.uniform(.32,.44),z]);p1=p0+np.array([math.cos(a)*math.cos(e),math.sin(e),math.sin(a)*math.cos(e)])*L;cyl('bark',p0,p1,.07*h/6,.03,5,(1,1,1),0);c.append((p1,rng.uniform(.8,1.1)))
    c.append((np.array([x,h*.80,z]),1.2));mat='leaf_neem' if kind=='neem' else 'leaf_mango';cen=np.array([x,h*.66,z])
    for p,k in c:
        for i in range(34):
            d=np.array([rng.gauss(0,1),rng.gauss(0,.8),rng.gauss(0,1)]);d/=np.linalg.norm(d);q=p+d*R*k*rng.uniform(.25,.62);o=q-cen;o/=np.linalg.norm(o)+1e-6;card(mat,q,o*.7+d*.3,rng.uniform(.9,1.5),.5+.5*min(1,np.linalg.norm(q-cen)/(R*1.25)))
# ================= layout: court centre at 0, net along x, home side +z
PX,PZ=15.2,17.4
n=30
for i in range(8):
    for j in range(8):
        a,b=-PX+i*PX/4,-PX+(i+1)*PX/4;c0,c1=-PZ+j*PZ/4,-PZ+(j+1)*PZ/4;quad('sand',[(a,0,c1),(b,0,c1),(b,0,c0),(a,0,c0)],[(a/4,c1/4),(b/4,c1/4),(b/4,c0/4),(a/4,c0/4)],(1,1,1),12)
def ground(mat,x0,z0,x1,z1,y=-.04,lm=4,st=7):
    nx,nz=max(1,int((x1-x0)/st)),max(1,int((z1-z0)/st))
    for i in range(nx):
        for j in range(nz):
            a,b=x0+(x1-x0)*i/nx,x0+(x1-x0)*(i+1)/nx;c0,c1=z0+(z1-z0)*j/nz,z0+(z1-z0)*(j+1)/nz;s=UVS[mat];quad(mat,[(a,y,c1),(b,y,c1),(b,y,c0),(a,y,c0)],[(a/s,c1/s),(b/s,c1/s),(b/s,c0/s),(a/s,c0/s)],(1,1,1),lm)
ground('paver',-20,-22,20,-PZ);ground('paver',-20,PZ,20,27);ground('paver',-20,-PZ,-PX,PZ);ground('paver',PX,-PZ,20,PZ);ground('concrete',-70,-75,-20,75,-.06,1,25);ground('concrete',20,-75,70,75,-.06,1,25);ground('concrete',-20,-75,20,-22,-.06,1,25);ground('concrete',-20,27,20,75,-.06,1,25)
# low compound wall with openings
def wall(x0,z0,x1,z1):
    L=math.hypot(x1-x0,z1-z0);a=math.atan2(-(z1-z0),x1-x0);push(x0,0,z0,a);c=(.92,.80,.62);box('plaster',0,0,-.09,L,.82,.09,c,'xXzZ',14);box('plaster',-.03,.82,-.13,L+.03,.90,.13,(.60,.25,.17),'xXyYzZ',10)
    m=int(L/2.6)
    for i in range(m+1):
        p=i*L/m;box('plaster',p-.14,0,-.14,p+.14,1.02,.14,(.95,.86,.70),'xXYzZ',10)
    pop()
wall(-PX,-PZ,PX,-PZ);wall(-PX,-PZ,-PX,PZ);wall(PX,-PZ,PX,PZ);wall(-PX,PZ,-3.2,PZ);wall(3.2,PZ,PX,PZ)
# rows of homes
def row(fx,crowd,back=9.):
    p=-23.
    while p<23:
        w=rng.uniform(5.2,6.2);fx(p+w/2,w);p+=w
row(lambda p,w:house(p,-21.6,0,w,rng.choice([3,4,4]),9,.55),1)
row(lambda p,w:house(-19.6,p,math.pi/2,w,rng.choice([3,3,4]),9,.45),1)
row(lambda p,w:house(19.6,p,-math.pi/2,w,rng.choice([3,4,4]),9,.45),1)
row(lambda p,w:house(p,27.4,math.pi,w,rng.choice([3,3,4]),9,.3),1)
# far blocks for the skyline
for i in range(22):
    a=i/22*6.283;R=rng.uniform(46,66);w=rng.uniform(9,15);fl=rng.choice([4,5,6,7]);push(math.cos(a)*R,0,math.sin(a)*R,-a-math.pi/2 if False else math.atan2(-math.cos(a),-math.sin(a)));c=rng.choice(WALLS);H=fl*3.
    box('plaster',-w/2,0,-10,w/2,H,0,c,'xXYZ',2)
    for f in range(fl):
        box('plaster',-w/2-.1,f*3+2.8,-.1,w/2+.1,f*3+3.0,.5,rng.choice(TR),'YyZ',2)
        for k in range(int(w/3)):fac(rng.choice([2,3,4,5]),-w/2+k*3+.6,f*3+.8,-w/2+k*3+2.1,f*3+2.2,.04,(1,1,1),2)
    cyl('metal',(1,H,-4),(1,H+1.6,-4),.7,.7,10,(.06,.06,.07),2,True);pop()
# trees
for x,z,h,k,R in[(-13.6,-15.9,7.5,'neem',2.3),(13.5,-15.6,7.0,'mango',2.2),(-13.8,2.,6.6,'neem',2.),(13.9,4.5,7.2,'neem',2.2),(-13.7,13.8,6.4,'mango',2.),(13.6,-4.8,6.,'mango',1.9)]:tree(x,z,h,k,R)
for x in(-10.2,-7.0,7.0,10.2):tree(x,-16.4,5.6,'asop',.62)
for z in(-9.,9.):
    tree(-14.2,z,5.2,'asop',.6);tree(14.2,z-2,5.2,'asop',.6)
# floodlights
for sx in(-1,1):
    for z in(-10.6,10.6):
        x=sx*9.6;cyl('metal',(x,0,z),(x,8.6,z),.10,.065,10,(.55,.58,.60),8);box('concrete',x-.28,0,z-.28,x+.28,.35,z+.28,(1,1,1),'xXYzZ');box('metal',x-.75,8.45,z-.05,x+.75,8.58,z+.05,(.45,.47,.5),'xXyYzZ',6)
        for k in(-.5,0,.5):
            d=np.array([-x*.9,-8.0,-z*.55]);d/=np.linalg.norm(d);p=np.array([x+k,8.75,z]);yaw=math.atan2(d[0],d[2]);push(p[0],p[1],p[2],yaw);box('metal',-.21,-.17,-.14,.21,.17,.02,(.25,.26,.28),'xXyYz',6);quad('lamp',[(-.2,-.16,.025),(.2,-.16,.025),(.2,.16,.025),(-.2,.16,.025)],[(0,0),(1,0),(1,1),(0,1)],(1,1,1),0);pop()
        LAMPS.append([x,8.75,z])
# string lights and bunting between the poles and the homes
def cat(a,b,sag,n):
    a=np.array(a,float);b=np.array(b,float);return[a+(b-a)*t+np.array([0,-sag*4*t*(1-t),0]) for t in np.linspace(0,1,n+1)]
for a,b,s in[((-9.6,8.2,-10.6),(9.6,8.2,-10.6),1.6),((-9.6,8.2,10.6),(-9.6,8.2,-10.6),1.7),((9.6,8.2,10.6),(9.6,8.2,-10.6),1.7),((-9.6,8.2,-10.6),(-18.4,6.4,-14),.9),((9.6,8.2,-10.6),(18.4,6.4,-14),.9),((-9.6,8.0,-10.6),(-4,7.0,-20.5),.9),((9.6,8.0,-10.6),(4,7.0,-20.5),.9)]:
    P=cat(a,b,s,26)
    for i in range(26):cyl('metal',P[i],P[i+1],.008,.008,3,(.08,.08,.08),0)
    for i in range(1,26):BULBS.append(P[i].tolist())
for a,b,s in[((-9.6,6.6,-10.6),(9.6,6.6,-10.6),1.3),((-15.2,3.2,-17.4),(15.2,3.2,-17.4),.9),((-9.6,6.4,10.6),(-9.6,6.4,-10.6),1.2),((9.6,6.4,10.6),(9.6,6.4,-10.6),1.2)]:
    P=cat(a,b,s,44)
    for i in range(44):
        p,q=P[i],P[i+1];cyl('metal',p,q,.006,.006,3,(.8,.8,.75),0)
        c=[(.80,.20,.12),(.06,.46,.50),(.96,.66,.16),(.95,.93,.88),(.20,.55,.30)][i%5];m=(p+q)/2;quad('cloth',[m+[0,-.30,0],m+[0,-.30,0],q,p],[(0,1),(1,1),(1,0),(0,0)],c,0)
# umpire stand
push(-6.15,0,0,0);S=(.20,.36,.42)
for sx in(-.34,.34):
    for sz in(-.34,.34):cyl('metal',(sx*1.25,0,sz*1.25),(sx,1.3,sz),.028,.028,6,S,10)
box('metal',-.42,1.26,-.42,.42,1.31,.42,(.55,.42,.28),'xXyYzZ',14)
for k in range(4):box('metal',-.42-.0*k,.22+k*.27,-.36,-.36,.26+k*.27,.36,S,'xXyYzZ',8)
for sz in(-.38,.38):cyl('metal',(-.36,1.3,sz),(-.36,2.25,sz),.02,.02,6,S,8);cyl('metal',(-.36,2.25,sz),(.30,2.25,sz),.02,.02,6,S,8)
pop()
# benches / chairs / props along the sides
def chair(x,z,ry,c):
    push(x,0,z,ry)
    for a in(-.2,.2):
        for b in(-.2,.2):cyl('metal',(a*1.1,0,b*1.1),(a,.43,b),.022,.022,5,c,8)
    box('metal',-.23,.42,-.22,.23,.46,.23,c,'xXyYzZ',10);box('metal',-.23,.46,-.25,.23,.92,-.20,c,'xXYzZ',10);box('metal',-.25,.62,-.22,-.20,.66,.2,c,'xXyYzZ',8);box('metal',.20,.62,-.22,.25,.66,.2,c,'xXyYzZ',8);pop()
for sx in(-1,1):
    for i in range(5):
        z=5.0+i*.75;chair(sx*7.6,z,-sx*math.pi/2,rng.choice([(.12,.35,.62),(.75,.16,.14),(.92,.92,.90)]));z=-5.0-i*.75;chair(sx*7.6,z,-sx*math.pi/2,rng.choice([(.12,.35,.62),(.75,.16,.14),(.92,.92,.90)]))
def table(x,z):
    push(x,0,z,0);box('metal',-.6,.70,-.35,.6,.74,.35,(.45,.32,.22),'xXyYzZ',12)
    for a in(-.54,.54):
        for b in(-.3,.3):box('metal',a-.025,0,b-.025,a+.025,.70,b+.025,(.3,.3,.32),'xXzZ',6)
    cyl('metal',(-.3,.74,0),(-.3,1.12,0),.15,.15,12,(.10,.42,.66),8,True);cyl('metal',(-.3,1.12,0),(-.3,1.18,0),.15,.05,12,(.95,.95,.95),8,True)
    for k in range(5):cyl('metal',(0+k*.1,.74,.1*(k%2)),(k*.1,.94,.1*(k%2)),.032,.03,7,(.72,.86,.92),6,True)
    pop()
table(7.9,-1.6);table(-8.2,-2.4)
for sx in(-1,1): # speaker stacks
    push(sx*10.6,0,-12.4,-sx*.5);box('metal',-.36,0,-.32,.36,1.25,.32,(.05,.05,.055),'xXYzZ',12);cyl('metal',(0,.42,.325),(0,.42,.33),.26,.26,16,(.13,.13,.14),8,True);cyl('metal',(0,.95,.325),(0,.95,.33),.17,.17,16,(.13,.13,.14),8,True);pop()
# banners
B=[((-6.0,1.02,-17.24),(12.0,1.5),0),((-15.02,1.02,5.),(8.,1.),math.pi/2),((15.02,1.02,-5.),(8.,1.),-math.pi/2)]
quad('banner',[(-6.,.98,-17.2),(6.,.98,-17.2),(6.,2.35,-17.2),(-6.,2.35,-17.2)],[(0,.5),(1,.5),(1,0),(0,0)],(1,1,1),8)
for sx in(-6.05,6.05):cyl('metal',(sx,0,-17.2),(sx,2.45,-17.2),.03,.03,6,(.4,.4,.42),6)
quad('banner',[(-15.05,.92,4.5),(-15.05,.92,-4.5),(-15.05,1.95,-4.5),(-15.05,1.95,4.5)],[(0,1),(1,1),(1,.5),(0,.5)],(1,1,1),8)
quad('banner',[(15.05,.92,-4.5),(15.05,.92,4.5),(15.05,1.95,4.5),(15.05,1.95,-4.5)],[(0,1),(1,1),(1,.5),(0,.5)],(1,1,1),8)
# standing crowd spots around the ground
def stand(x,z,k):SPOTS.append([x,0,z,math.atan2(-x*(.8 if abs(x)>7 else .3),-z*(.35 if abs(x)>7 else .9)),k])
r=random.Random(21)
for sx in(-1,1):
    for ro,xr in enumerate((8.7,9.7,10.7,11.7)):
        z=-9.6+ro*.3
        while z<9.4:
            if not(abs(z)<1.3 and sx<0 and ro==0) and not(abs(abs(z)-10.6)<.7) and r.random()<(.86 if ro<2 else .66):stand(sx*(xr+r.uniform(-.18,.18)),z,0 if z*1>1.5 else 1)
            z+=r.uniform(.62,.95)
for ro,zr in enumerate((-13.0,-13.9,-14.8)):
    x=-8.6
    while x<8.6:
        if r.random()<.85:stand(x,zr+r.uniform(-.15,.15),1 if abs(x)<4 else 0)
        x+=r.uniform(.6,.9)
for x in np.arange(-8,8.5,.95):
    if abs(x)>2.6 and r.random()<.8:stand(float(x),14.4+r.uniform(-.3,.3),0)
if __name__=='__main__':
    print({m:len(v) for m,v in Q.items()},sum(len(v) for v in Q.values()),'spots',len(SPOTS))
    # ---- pack lightmap
    LS=2048;R=[]
    for m,v in Q.items():
        for i,(P,uv,c,lm,n) in enumerate(v):
            if lm>0:
                w=max(np.linalg.norm(P[1]-P[0]),np.linalg.norm(P[2]-P[3]));h=max(np.linalg.norm(P[3]-P[0]),np.linalg.norm(P[2]-P[1]));R.append([m,i,w,h,lm])
    k=1.42
    while True:
        rs=[];
        for r_ in R:
            a=max(2,int(math.ceil(r_[2]*r_[4]*k)));b=max(2,int(math.ceil(r_[3]*r_[4]*k)));a,b=min(a,400),min(b,400);rot=b>a;rs.append((r_[0],r_[1],b if rot else a,a if rot else b,rot))
        rs.sort(key=lambda q:-q[3]);x=y=0;sh=0;ok=True;pl=[]
        for m,i,a,b,rot in rs:
            if x+a+2>LS:x=0;y+=sh;sh=0
            if y+b+2>LS:ok=False;break
            pl.append((m,i,x+1,y+1,a,b,rot));x+=a+2;sh=max(sh,b+2)
        if ok:break
        k*=.93
    print('lightmap scale',k,'rects',len(pl),'fill',y/LS)
    LM={m:np.zeros((len(v),4,2)) for m,v in Q.items()}
    for m,i,x,y,a,b,rot in pl:
        q=[(x+.5,y+b-.5),(x+a-.5,y+b-.5),(x+a-.5,y+.5),(x+.5,y+.5)]
        if rot:q=[(x+.5,y+.5),(x+.5,y+b-.5),(x+a-.5,y+b-.5),(x+a-.5,y+.5)];q=[(x+.5,y+.5),(x+a-.5,y+.5),(x+a-.5,y+b-.5),(x+.5,y+b-.5)]
        LM[m][i]=np.array(q)/LS
    out={}
    for m,v in Q.items():
        P=np.array([q[0] for q in v]);U=np.array([q[1] for q in v]);C=np.array([q[2] for q in v]);N=[]
        for q in v:
            if q[4] is not None:N.append(q[4])
            else:
                a=q[0];n=np.cross(a[1]-a[0],a[2]-a[0]);l=np.linalg.norm(n)
                if l<1e-9:n=np.cross(a[2]-a[0],a[3]-a[0]);l=np.linalg.norm(n)+1e-12
                N.append(np.repeat((n/l)[None],4,0))
        out[m+'_p']=P;out[m+'_u']=U;out[m+'_c']=C;out[m+'_n']=np.array(N);out[m+'_l']=LM[m]
    np.savez('/home/claude/g/work/env.npz',**out);json.dump(dict(spots=SPOTS,lamps=LAMPS,bulbs=BULBS),open('/home/claude/g/work/env.json','w'))
