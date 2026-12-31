from kit import *
PL=[]
def body(S,cab,lev=2):
    """S: stations [x, sill y, sill half width, widest, belt y, belt half width, roof y, roof half width]; cab(i): what lies between stations i and i+1: h hood, w windscreen, g side window, p pillar, b boot/closed"""
    rows=[]
    for x,y0,ws,wm,yb,wb,yt,wt in S:
        ym=(y0+yb)*.5
        rows.append((x,[(y0,0),(y0,ws*.90),(y0+.05,ws),(ym,wm),(yb-.045,wb+.012),(yb,wb-.01),(yt-.05,wt+.03),(yt,wt-.06),(yt+.025,0)]))
    def face(i,j):
        if i<0: return 'paint' if j>0 else 'black'
        k=cab[i]
        if j==0: return 'black'
        if j<5: return 'paint'
        if j==5: return {'g':'glass','w':'paint','r':'paint','R':'paint'}.get(k,'paint')
        return {'w':'glass','r':'glass'}.get(k,'paint')
    b=B()
    def cr(a,c,e,me):
        ms={me.materials[p.material_index].name for p in me.polygons if e.key in p.edge_keys} if False else None; return 0
    # creases where glass meets paint
    fs=[]
    loft(b,rows,face,lev); return b,rows
def finish(b,wx,R,w,zw,rim='alloy',sp=5):
    for x in wx:
        for s in(1,-1): wheel(b,(x,R,s*zw),R,w,rim,sp,s)
def car(kind):
    if kind=='hatch': # small hatchback
        S=[[1.86,.34,.52,.60,.56,.52,.60,.42],[1.78,.24,.66,.76,.70,.68,.74,.60],[1.40,.20,.76,.83,.86,.77,.90,.66],[.92,.18,.79,.845,.945,.79,.985,.68],[.36,.17,.79,.85,.965,.80,1.42,.60],[.10,.17,.79,.85,.97,.80,1.485,.605],[-.02,.17,.79,.85,.97,.80,1.495,.605],[-.78,.17,.79,.85,.985,.80,1.49,.60],[-.90,.17,.79,.85,.99,.80,1.485,.595],[-1.30,.19,.78,.845,1.01,.785,1.45,.575],[-1.66,.24,.74,.82,1.02,.74,1.36,.55],[-1.86,.32,.68,.76,.96,.68,1.02,.52]]; cab='hhhwgpgpgRr'; wx=(1.20,-1.20); R=.295; zw=.755; wd=.19; L=1.86; T=-1.86
    elif kind=='sedan':
        S=[[2.18,.34,.56,.64,.56,.56,.60,.46],[2.08,.24,.70,.80,.70,.72,.74,.62],[1.60,.20,.79,.86,.85,.80,.885,.68],[1.05,.18,.82,.875,.93,.82,.97,.70],[.42,.17,.82,.88,.95,.83,1.40,.62],[.14,.17,.82,.88,.955,.83,1.46,.625],[.02,.17,.82,.88,.955,.83,1.47,.625],[-.80,.17,.82,.88,.965,.83,1.455,.62],[-.92,.17,.82,.88,.97,.83,1.445,.615],[-1.26,.18,.82,.875,.98,.82,1.37,.60],[-1.72,.20,.80,.87,.985,.81,1.04,.66],[-2.06,.26,.76,.84,.97,.76,1.01,.64],[-2.18,.34,.68,.76,.90,.68,.95,.54]]; cab='hhhwgpgpgrbb'; wx=(1.33,-1.33); R=.305; zw=.785; wd=.20; L=2.18; T=-2.18
    elif kind=='muv': # big family car
        S=[[2.22,.42,.62,.70,.68,.62,.74,.52],[2.12,.30,.76,.86,.86,.78,.92,.68],[1.62,.26,.84,.90,1.00,.84,1.05,.72],[1.12,.24,.86,.915,1.07,.86,1.12,.74],[.52,.23,.86,.92,1.09,.87,1.62,.66],[.26,.23,.86,.92,1.09,.87,1.70,.665],[.14,.23,.86,.92,1.095,.87,1.715,.665],[-.72,.23,.86,.92,1.10,.87,1.725,.66],[-.84,.23,.86,.92,1.105,.87,1.72,.66],[-1.74,.25,.86,.915,1.12,.86,1.68,.64],[-1.88,.27,.85,.91,1.125,.85,1.66,.63],[-2.16,.33,.80,.88,1.12,.80,1.50,.60],[-2.24,.42,.74,.82,1.06,.74,1.12,.56]]; cab='hhhwgpgpgpRr'; wx=(1.38,-1.40); R=.335; zw=.82; wd=.22; L=2.22; T=-2.24
    else: # van: flat nose
        S=[[1.72,.40,.52,.62,.72,.54,.80,.44],[1.66,.28,.66,.74,.92,.66,.98,.56],[1.52,.24,.70,.755,1.02,.71,1.08,.60],[1.06,.22,.71,.76,1.05,.72,1.66,.58],[.90,.22,.71,.76,1.05,.72,1.73,.585],[.10,.22,.71,.76,1.055,.72,1.77,.59],[-.02,.22,.71,.76,1.055,.72,1.77,.59],[-.86,.22,.71,.76,1.06,.72,1.77,.59],[-.98,.22,.71,.76,1.06,.72,1.77,.59],[-1.50,.24,.71,.755,1.06,.715,1.75,.585],[-1.68,.30,.68,.74,1.05,.68,1.66,.56],[-1.74,.40,.62,.70,1.02,.62,1.10,.50]]; cab='hhwpgpgpgRr'; wx=(1.10,-1.08); R=.265; zw=.665; wd=.165; L=1.72; T=-1.74
    PL.clear(); b,rows=body(S,cab); T0=b.bvh(); belt=lambda x:np_i(x,[s[0] for s in S],[s[4] for s in S]); roof=lambda x:np_i(x,[s[0] for s in S],[s[6] for s in S]); y0=S[4][1]
    cow=S[3][0]
    # wheel wells, lower sill, seams, handles, lamps, plates
    for s in(1,-1):
        for x in wx: lay(b,T0,disc(x,R+.02,R*1.19,28),'z','black',.004,.06,s); lay(b,T0,[p for p in disc(x,R+.02,R*1.27,28,-.12,math.pi+.12)]+[p for p in disc(x,R+.02,R*1.18,28,-.12,math.pi+.12)][::-1],'z','trim' if kind in('muv',) else 'paint2',.007,.05,s)
        lay(b,T0,[(wx[1]+R*1.25,y0+.02),(wx[0]-R*1.25,y0+.02),(wx[0]-R*1.25,y0+.115),(wx[1]+R*1.25,y0+.115)],'z','trim',.006,.12,s)
        ds={'hatch':[.98,-.02,-.86],'sedan':[1.02,.02,-.88],'muv':[1.06,.14,-.80],'van':[1.02,.02,-.94]}[kind]
        for k,x in enumerate(ds): dx=.10 if k==0 else 0.0; lay(b,T0,line([(x-dx,belt(x)-.005),(x,belt(x)-.25),(x,y0+.18)],.012),'z','seam',.003,.05,s)
        for k in range(2): x=(ds[k+1]+.10); yy=belt(x)-.085; lay(b,T0,[(x,yy-.018),(x+.17,yy-.018),(x+.17,yy+.014),(x,yy+.014)],'z','chrome' if kind!='van' else 'black',.022,.05,s)
        lay(b,T0,line([(wx[0]-R*1.3,belt(0)-.235),(0,belt(0)-.225),(wx[1]+R*1.3,belt(-1)-.225)],.010),'z','seam',.002,.08,s)
        # window frames
        for k,c in enumerate(cab):
            if c=='p': xa,xb=S[k][0],S[k+1][0]; lay(b,T0,[(xa+.018,belt(xa)+.03),(xb-.018,belt(xb)+.03),(xb-.012,roof(xb)-.10),(xa+.012,roof(xa)-.10)],'z','black',.006,.06,s)
        # mirror
        mx=S[4][0]+ (.30 if kind!='van' else .42); my=belt(mx)+.075; mz=np_i(mx,[q[0] for q in S],[q[5] for q in S]); box(b,(mx,my,s*(mz+.115)),(.10,.115,.17),'paint',.035); box(b,(mx-.052,my,s*(mz+.115)),(.004,.085,.13),'glass',0); box(b,(mx+.01,my-.045,s*(mz+.02)),(.05,.03,.10),'black',.01)
        # lamps
        yl=belt(L-.25)
        if kind=='van': lay(b,T0,disc(s*.42,.80,.10,18),'x','lampw',.012,.05,1); lay(b,T0,disc(s*.42,.80,.118,18),'x','chrome',.006,.05,1)
        else:
            hl={'hatch':[(.40,.66),(.70,.70),(.76,.80),(.66,.825),(.42,.745)],'sedan':[(.38,.655),(.72,.69),(.79,.785),(.68,.80),(.42,.73)],'muv':[(.44,.80),(.76,.84),(.83,.965),(.72,.985),(.48,.90)]}[kind]
            lay(b,T0,[(s*p[0],p[1]) for p in hl],'x','lampw',.010,.05,1); lay(b,T0,disc(s*(.62 if kind!='muv' else .68),.40 if kind!='muv' else .50,.055,14),'x','lampw',.012,.05,1)
        tl={'hatch':[(.52,.80),(.735,.80),(.735,1.03),(.62,1.10),(.56,1.02)],'sedan':[(.40,.79),(.80,.79),(.80,.93),(.44,.95)],'muv':[(.62,.86),(.84,.86),(.84,1.22),(.74,1.30),(.66,1.2)],'van':[(.56,.70),(.70,.70),(.70,.98),(.56,.98)]}[kind]
        lay(b,T0,[(s*p[0],p[1]) for p in tl],'x','lampr',.010,.05,-1)
    g={'hatch':[(-.40,.60),(.40,.60),(.36,.70),(-.36,.70)],'sedan':[(-.36,.58),(.36,.58),(.40,.71),(-.40,.71)],'muv':[(-.44,.72),(.44,.72),(.46,.88),(-.46,.88)],'van':[(-.30,.77),(.30,.77),(.30,.83),(-.30,.83)]}[kind]; lay(b,T0,g,'x','black',.008,.06,1)
    if kind!='van':
        for k in range(1,4 if kind=='muv' else 3): yy=g[0][1]+(g[2][1]-g[0][1])*k/(4 if kind=='muv' else 3); lay(b,T0,[(g[0][0]+.03,yy-.008),(g[1][0]-.03,yy-.008),(g[1][0]-.03,yy+.008),(g[0][0]+.03,yy+.008)],'x','chrome',.014,.08,1)
        lay(b,T0,disc(0,(g[0][1]+g[2][1])/2+.01,.045,16),'x','chrome',.020,.05,1)
    lo=S[1][1]; lay(b,T0,[(-.50,lo+.07),(.50,lo+.07),(.46,lo+.19),(-.46,lo+.19)],'x','black',.006,.06,1); lay(b,T0,[(-.60,lo+.05),(.60,lo+.05),(.60,lo+.15),(-.60,lo+.15)],'x','trim',.006,.08,-1)
    for sd,yy in((1,lo+.235),(-1,{'hatch':.74,'sedan':.62,'muv':.80,'van':.62}[kind])):
        h=T0.ray_cast(V((4*sd,yy,0)),V((-sd,0,0)))[0]; box(b,(h.x+sd*.012,yy,0),(.012,.115,.50),'plate',0); PL.append((round(h.x+sd*.020,3),round(yy,3),sd))
    # seams of bonnet and boot, wipers, aerial
    lay(b,T0,line([(cow-.02,-.60),(cow+.35,-.64),(L-.28,-.55)],.010),'y','seam',.003,.06); lay(b,T0,line([(cow-.02,.60),(cow+.35,.64),(L-.28,.55)],.010),'y','seam',.003,.06)
    for z in(-.12,.32):
        P=[]
        for t in(0,.5,1): x=cow-.02-t*.26; h=T0.ray_cast(V((x,4,z+t*.36)),V((0,-1,0)))[0]; P.append(h+V((.006,.014,0)))
        tube(b,smooth(P,3),.007,'black',5)
    if kind in('hatch','muv'): tube(b,[(-1.2,roof(-1.2),0),(-1.42,roof(-1.2)+.16,0)],.004,'black',5)
    if kind=='muv':
        for s in(1,-1): tube(b,smooth([(.05,1.70,s*.60),(-.05,1.765,s*.60),(-1.60,1.75,s*.58),(-1.70,1.69,s*.58)],4),.016,'chrome',7)
    # inside: dark floor, seats seen through the glass
    for x in((.18,-.62) if kind!='van' else (.55,-.35)):
        for z in(-.36,.36): box(b,(x-.14,belt(x)-.05,z),(.13,.62,.44),'seat',.05); box(b,(x-.17,belt(x)+.33,z),(.08,.16,.24),'seat',.03)
    lathe(b,(S[4][0]-.02,belt(.4)-.02,.36),(-.85,.5,0),[(.17,-.012),(.185,0),(.17,.012),(.155,0),(.17,-.012)],'black',18)
    finish(b,wx,R,wd,zw,'alloy' if kind in('hatch','muv') else 'steel',{'hatch':6,'sedan':9,'muv':5,'van':8}[kind]); return b
def np_i(x,X,Y):
    P=sorted(zip(X,Y))
    if x<=P[0][0]: return P[0][1]
    for (a,ya),(c,yc) in zip(P,P[1:]):
        if x<=c: return ya+(yc-ya)*(x-a)/(c-a)
    return P[-1][1]
if __name__=='__main__':
    fresh()
    for k in('hatch','sedan','muv','van'): obj(k,car(k))
    save('/tmp/cars.glb')
