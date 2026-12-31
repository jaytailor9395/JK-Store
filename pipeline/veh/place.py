from kit import *
rnd=random.Random(5)
def mould(b,c,w,d,steps,m): # stepped cornice
    y=c[1]
    for dw,h in steps: box(b,(c[0],y+h/2,c[2]),(w+dw,h,d+dw),m,.012); y+=h
def ball(b,c,r,m,k=18): lathe(b,c,(0,1,0),[(r*math.sin(math.pi*i/10),-r*math.cos(math.pi*i/10)) for i in range(11)],m,k)
def gate():
    b=B()
    for s in(1,-1):
        x=s*3.55; mould(b,(x,0,0),.86,.86,[(.10,.10),(.04,.32)],'stone'); box(b,(x,2.05,0),(.72,3.3,.72),'cream',.02)
        for z in(.365,-.365): # stone cladding on the faces
            y=.46
            while y<2.95:
                h=rnd.uniform(.13,.19); X=x-.27
                while X<x+.26: w=min(rnd.uniform(.12,.24),x+.27-X); box(b,(X+w/2,y+h/2,z),(w-.012,h-.012,rnd.uniform(.035,.06)),'stone%d'%rnd.randint(1,3)); X+=w
                y+=h
        for y in(3.05,3.18,3.31): box(b,(x,y,0),(.76,.035,.76),'redp',.006)
        mould(b,(x,3.66,0),.72,.72,[(.06,.06),(.16,.08),(.26,.07),(.10,.05)],'redp'); lathe(b,(x,3.92,0),(0,1,0),[(.13,0),(.13,.04),(.06,.08),(.05,.18),(.09,.20),(.09,.23)],'iron',16); ball(b,(x,4.31,0),.17,'lamp')
        box(b,(x-s*.40,2.95,.30),(.05,.09,.09),'whitep',.01); lathe(b,(x-s*.42,2.93,.34),(-s*.35,-.35,1),[(0,-.10),(.035,-.10),(.04,.12),(.03,.13),(0,.10)],'whitep',12) # camera
        box(b,(x,1.95,.42),(.40,.30,.02),'iron',.006); box(b,(x,1.95,.433),(.36,.26,.012),'brass',.004)
    # board and arch
    N=28; top=[]; bot=[]
    for i in range(N+1): u=i/N*2-1; top.append((u*3.2,4.62+.42*(1-u*u))); bot.append((u*3.2,3.62+.05*(1-u*u)))
    for z0,z1,ins,m in((-.13,.13,0,'redp'),(-.155,.155,.10,'board')):
        vs=[]; fs=[]; n=N+1
        T2=[(x*(1-ins*.32),y-ins) for x,y in top]; B2=[(x*(1-ins*.32),y+ins*.9) for x,y in bot]
        for z in(z0,z1): vs+=[(x,y,z) for x,y in T2]+[(x,y,z) for x,y in B2]
        for i in range(N): fs+=[(i+1,i,n+i,n+i+1),(2*n+i,2*n+i+1,3*n+i+1,3*n+i)]; fs+=[(i,i+1,2*n+i+1,2*n+i),(n+i+1,n+i,3*n+i,3*n+i+1)]
        fs+=[(0,2*n,3*n,n),(N,n+N,3*n+N,2*n+N)]; b.add(vs,fs,m,False)
    for sz in(-.17,.17): tube(b,[(x*.985,y+.0,sz) for x,y in top],.028,'brass',7); tube(b,[(x*.985,y,sz) for x,y in bot],.022,'brass',7)
    for i in range(15): x=-2.8+i*.4; tube(b,[(x,3.64,0),(x,3.44,0)],.012,'iron',6); lathe(b,(x,3.42,0),(0,0,1),[(.05,-.008),(.065,-.008),(.065,.008),(.05,.008),(.05,-.008)],'iron',12)
    tube(b,[(-3.2,3.35,0),(3.2,3.35,0)],.018,'iron',7)
    for s in(1,-1): box(b,(s*3.05,.03,0),(.30,.06,.30),'conc',.01)
    box(b,(0,.004,.2),(6.4,.010,.16),'iron',0); return b
def leaf(): # one door, hinge at the origin, opening towards +x
    b=B(); W=3.10; H=2.30
    for x in(.03,W-.03): box(b,(x,H/2+.08,0),(.07,H,.055),'iron',.012)
    for y in(.12,.78,1.55,H+.02): box(b,(W/2,y,0),(W,.055,.05),'iron',.010)
    box(b,(W/2,.45,0),(W-.12,.60,.012),'irons',0)
    for i in range(3): box(b,(W*(i+.5)/3,.45,0),(W/3-.16,.44,.030),'iron',.014); box(b,(W*(i+.5)/3,.45,0),(W/3-.30,.30,.042),'irons',.014)
    n=20
    for i in range(1,n):
        x=W*i/n; tube(b,[(x,.78,0),(x,H+.05,0)],.0125,'iron',7); lathe(b,(x,H+.05,0),(0,1,0),[(.014,0),(.030,.035),(.026,.06),(0,.17)],'brass',8)
        if i%2: lathe(b,(x,1.17,0),(0,1,0),[(.013,-.05),(.028,0),(.013,.05)],'brass',8)
    for i in range(9): x=W*(i+.5)/9; lathe(b,(x,1.90,0),(0,0,1),[(.115,-.010),(.140,-.010),(.140,.010),(.115,.010),(.115,-.010)],'iron',18)
    lathe(b,(W/2,1.17,0),(0,0,1),[(0,-.022),(.27,-.022),(.29,-.010),(.29,.010),(.27,.022),(0,.022)],'brass',28)
    lathe(b,(W-.18,.06,0),(0,0,1),[(0,-.02),(.055,-.02),(.055,.02),(0,.02)],'tyre',14); box(b,(W-.10,1.25,.06),(.03,.22,.05),'brass',.01); return b
def shed(): # two-wheeler stand: 8.6 m long, 2 m deep, front to +z
    b=B(); L=8.6
    box(b,(0,.035,0),(L,.07,2.0),'conc',.015)
    for i in range(5):
        x=-L/2+.15+i*(L-.3)/4; tube(b,[(x,.05,.92),(x,2.42,.92)],.035,'green2',9); tube(b,[(x,.05,-.90),(x,2.12,-.90)],.035,'green2',9); tube(b,[(x,2.42,1.05),(x,2.10,-.98)],.028,'green2',8); tube(b,[(x,2.05,.92),(x,2.36,.45)],.018,'green2',6); box(b,(x,.08,.92),(.16,.02,.16),'iron',0); box(b,(x,.08,-.90),(.16,.02,.16),'iron',0)
    for z,y in((1.02,2.402),(.05,2.247),(-.92,2.098)): tube(b,[(-L/2,y,z),(L/2,y,z)],.022,'green2',7)
    nx=int(L/.055); vs=[]; fs=[]
    for i in range(nx+1):
        x=-L/2-.12+(L+.24)*i/nx; k=.016*math.cos(i*math.pi/2*1.0)
        for z,y in((1.22,2.485),(.1,2.31),(-1.05,2.13)): vs.append((x,y+k,z))
    for i in range(nx):
        for q in range(2): a=i*3+q; fs.append((a,a+1,a+4,a+3))
    o=len(vs); vs+=[(x,y-.004,z) for x,y,z in vs]; fs+=[tuple(i+o for i in f)[::-1] for f in fs]; b.add(vs,fs,'sheet')
    for i in range(3): x=-L/2+1.5+i*2.8; box(b,(x,2.05,.50),(.9,.05,.08),'lamp',.01) # tube lights
    tube(b,smooth([(-L/2+.3,.07,-.62),(-L/2+.3,.40,-.62),(L/2-.3,.40,-.62),(L/2-.3,.07,-.62)],1),.018,'iron',7)
    for i in range(12): x=-L/2+.45+i*(L-.9)/11; box(b,(x,.074,.10),(.05,.004,1.5),'yellowp',0)
    box(b,(0,2.72,1.10),(3.3,.56,.05),'board',.012); box(b,(0,2.72,1.10),(3.42,.68,.03),'whitep',.012)
    for s in(1,-1): tube(b,[(s*1.4,2.45,1.06),(s*1.4,2.98,1.06)],.02,'iron',6)
    return b
def cabin(): # the watchman's room, door to +x, window to +z
    b=B(); W=1.5; D=1.35; H=2.35
    box(b,(0,.08,0),(W+.2,.16,D+.2),'stone',.015)
    for x,z,sx,sz in((-W/2+.05,0,.10,D),(0.045,-D/2+.05,W-.19,.10)): box(b,(x,H/2+.1,z),(sx,H,sz),'cream',.008)
    box(b,(0,.62,D/2-.05),(W-.20,.92,.10),'cream',.008); box(b,(0,2.20,D/2-.05),(W-.20,.50,.10),'cream',.008)
    for x in(-W/2+.15,W/2-.20): box(b,(x,1.53,D/2-.05),(.10,.84,.10),'cream',.008)
    for z in(-D/2+.12,D/2-.12): box(b,(W/2-.05,1.13,z),(.10,2.02,.24),'cream',.008)
    box(b,(W/2-.05,2.28,0),(.10,.34,D),'cream',.008); mould(b,(0,H+.08,0),W,D,[(.30,.06),(.42,.07),(.30,.05)],'redp'); box(b,(0,1.52,D/2-.05),(1.10,.90,.02),'glass',0)
    for i in range(6): x=-.5+i*.2; tube(b,[(x,1.07,D/2-.02),(x,1.97,D/2-.02)],.008,'iron',5)
    box(b,(0,1.05,D/2+.04),(1.25,.05,.26),'stone',.01); box(b,(0,1.52,D/2-.015),(1.16,.96,.03),'iron',.0) if False else None
    for y in(1.07,1.52,1.97): tube(b,[(-.55,y,D/2-.02),(.55,y,D/2-.02)],.010,'iron',5)
    box(b,(.25,.98,.05),(.8,.05,.5),'wood',.01); box(b,(-.1,2.62,D/2-.2),(.0,.0,.0),'wood',0) if False else None
    return b
def board(): # society notice board
    b=B()
    for s in(1,-1): tube(b,[(s*.72,0,0),(s*.72,2.05,0)],.028,'iron',8)
    box(b,(0,1.50,0),(1.56,1.02,.05),'wood',.012); box(b,(0,1.50,.028),(1.44,.90,.010),'green2',0); box(b,(0,2.10,.03),(1.70,.05,.28),'sheet',.01)
    for i in range(7): x=rnd.uniform(-.55,.55); y=1.5+rnd.uniform(-.28,.28); box(b,(x,y,.036+i*.0012),(rnd.uniform(.16,.26),rnd.uniform(.20,.32),.002),['paper','paper2','paper3'][i%3],0,Matrix.Rotation(rnd.uniform(-.06,.06),3,'Z'))
    return b
def pole(): # electricity pole with a lamp towards +z
    b=B(); tube(b,[(0,0,0),(0,7.6,0)],[.13,.09],'conc',10)
    for y in(6.9,7.35): box(b,(0,y,0),(1.5,.07,.08),'iron',.0); [lathe(b,(x,y+.03,0),(0,1,0),[(.02,0),(.045,.02),(.03,.05),(.045,.08),(.02,.11),(0,.115)],'whitep',10) for x in(-.65,-.3,.3,.65)]
    tube(b,smooth([(0,5.9,.08),(0,6.25,.55),(0,6.35,1.35)],5),.028,'iron',7); box(b,(0,6.36,1.62),(.20,.09,.60),'steel',.03); box(b,(0,6.31,1.64),(.15,.02,.48),'lamp',0); box(b,(.0,1.6,.16),(.34,.5,.16),'steel',.02); box(b,(.0,1.6,.245),(.22,.10,.004),'yellowp',0); return b
def cable(): # three sagging wires between two poles 26 m apart, laid along x
    b=B()
    for x in(-.65,.3,.65):
        for y in(7.47,): tube(b,[(-13+26*i/14,y-.75*(1-(2*i/14-1)**2),x) for i in range(15)],.012,'black',4,False)
    return b
def blk(): # gulmohar box / planter with a low hedge
    b=B(); box(b,(0,.22,0),(1.4,.44,.42),'redp',.03); box(b,(0,.45,0),(1.24,.03,.28),'soil',0)
    for i in range(16): x=-.56+i*.075; ball(b,(x,.56+rnd.uniform(-.03,.05),rnd.uniform(-.06,.06)),rnd.uniform(.09,.14),'hedge%d'%(i%2),7)
    return b
L_=(('gate',gate),('leaf',leaf),('shed',shed),('cabin',cabin),('board_',board),('pole',pole),('cable',cable),('planter',blk))
if __name__=='__main__':
    fresh()
    for n,f in L_: obj(n,f(),n!='cable')
    save('/tmp/place.glb')
