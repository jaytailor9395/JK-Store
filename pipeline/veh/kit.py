# Small modelling kit on top of Blender: smooth bodies from cross-sections, parts laid on the body by ray, soft shade baked into the vertices
import bpy,bmesh,math,random
from mathutils import Vector as V,Matrix
from mathutils.bvhtree import BVHTree
# game axes are used everywhere: x forward, y up, z to the right
MAT={}
def mat(n):
    if n not in MAT: MAT[n]=bpy.data.materials.new(n)
    return MAT[n]
class B:
    def __init__(s): s.v=[]; s.f=[]; s.m=[]; s.sm=[]
    def add(s,vs,fs,m,sm=True):
        o=len(s.v); s.v+= [tuple(x) for x in vs]; s.f+=[tuple(i+o for i in f) for f in fs]; s.m+=[m]*len(fs) if isinstance(m,str) else list(m); s.sm+=[sm]*len(fs)
    def join(s,b,M=None): s.add([M@V(x) if M else x for x in b.v],b.f if not M or M.determinant()>0 else [f[::-1] for f in b.f],b.m); s.sm[-len(b.f):]=b.sm
    def bvh(s): return BVHTree.FromPolygons([V(x) for x in s.v],s.f)
def subd(vs,fs,ms,lev=2,crease=None):
    me=bpy.data.meshes.new('t'); me.from_pydata([tuple(v) for v in vs],[],fs); me.update()
    names=sorted(set(ms)); [me.materials.append(mat(n)) for n in names]; me.polygons.foreach_set('material_index',[names.index(m) for m in ms])
    if crease:
        a=me.attributes.new('crease_edge','FLOAT','EDGE')
        for e in me.edges:
            k=crease(*[V(me.vertices[i].co) for i in e.vertices],e,me)
            if k: a.data[e.index].value=k
    o=bpy.data.objects.new('t',me); bpy.context.scene.collection.objects.link(o); d=o.modifiers.new('s','SUBSURF'); d.levels=d.render_levels=lev
    dg=bpy.context.evaluated_depsgraph_get(); ev=o.evaluated_get(dg).to_mesh(); r=([tuple(v.co) for v in ev.vertices],[tuple(p.vertices) for p in ev.polygons],[names[p.material_index] for p in ev.polygons]); bpy.data.objects.remove(o); return r
def loft(b,rows,face,lev=2,crease=None,caps=True): # rows: half sections from the underside to the roof (y,z); mirrored in z
    n=len(rows[0][1]); vs=[]; idx={}
    def vid(i,j,s):
        z=rows[i][1][j][1]*s; k=(i,j,0 if abs(rows[i][1][j][1])<1e-6 else s)
        if k not in idx: idx[k]=len(vs); vs.append((rows[i][1][j][2] if len(rows[i][1][j])>2 else rows[i][0],rows[i][1][j][0],z))
        return idx[k]
    fs=[]; ms=[]
    for i in range(len(rows)-1):
        for j in range(n-1):
            for s in(1,-1):
                q=[vid(i,j,s),vid(i+1,j,s),vid(i+1,j+1,s),vid(i,j+1,s)]
                if s<0: q=q[::-1]
                q2=[]; [q2.append(x) for x in q if x not in q2]
                if len(q2)>2: fs.append(q2); ms.append(face(i,j))
    if caps:
        for i in(0,len(rows)-1):
            for j in range(n-1):
                q=[vid(i,j,1),vid(i,j+1,1),vid(i,j+1,-1),vid(i,j,-1)]; q2=[]; [q2.append(x) for x in (q if i==0 else q[::-1]) if x not in q2]
                if len(q2)>2: fs.append(q2); ms.append(face(-1 if i==0 else -2,j))
    v,f,m=subd(vs,fs,ms,lev,crease); vol=0
    for q in f:
        for k in range(1,len(q)-1): vol+=V(v[q[0]]).dot(V(v[q[k]]).cross(V(v[q[k+1]])))
    b.add(v,f if vol>0 else [q[::-1] for q in f],m)
def box(b,c,s,m,r=.0,R=None): # rounded box
    x,y,z=[k/2 for k in s]
    if r<=0:
        vs=[(sx*x,sy*y,sz*z) for sx in(-1,1) for sy in(-1,1) for sz in(-1,1)]; fs=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]; sm=False
    else:
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); bmesh.ops.scale(bm,vec=(2*x,2*y,2*z),verts=bm.verts); bmesh.ops.bevel(bm,geom=bm.edges[:]+bm.verts[:],offset=min(r,x*.98,y*.98,z*.98),segments=3,profile=.5,affect='EDGES'); bm.verts.ensure_lookup_table(); vs=[tuple(v.co) for v in bm.verts]; fs=[tuple(v.index for v in f.verts) for f in bm.faces]; bm.free(); sm=True
    M=Matrix.Translation(V(c))@(R.to_4x4() if R else Matrix()); b.add([M@V(v) for v in vs],fs,m,sm)
def tube(b,P,r,m,k=10,cap=True,closed=False): # pipe through points; r may change along it
    P=[V(p) for p in P]; n=len(P); R=r if isinstance(r,(list,tuple)) else [r]*n; vs=[]; fs=[]; up=None
    for i,p in enumerate(P):
        d=(P[min(i+1,n-1)]-P[max(i-1,0)]) if not closed else P[(i+1)%n]-P[i-1]; d.normalize()
        a=(up-d*up.dot(d)).normalized() if up is not None and (up-d*up.dot(d)).length>1e-4 else d.cross(V((0,1,0)) if abs(d.y)<.9 else V((1,0,0))).normalized(); up=a; c=d.cross(a)
        for q in range(k): t=2*math.pi*q/k; vs.append(p+(a*math.cos(t)+c*math.sin(t))*R[i])
    for i in range(n if closed else n-1):
        for q in range(k): j=(i+1)%n; fs.append((i*k+q,i*k+(q+1)%k,j*k+(q+1)%k,j*k+q))
    if cap and not closed: fs.append(tuple(range(k))[::-1]); fs.append(tuple((n-1)*k+q for q in range(k)))
    b.add(vs,fs,m)
def smooth(P,n=6): # round the corners of a path
    P=[V(p) for p in P]; o=[]
    for i in range(len(P)-1):
        a,p,q,c=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(n): t=k/n; o.append(.5*((2*p)+(q-a)*t+(2*a-5*p+4*q-c)*t*t+(3*p-a-3*q+c)*t**3))
    return o+[P[-1]]
def lathe(b,c,ax,prof,m,k=28,close=False): # profile (r,h) turned round an axis through c
    ax=V(ax).normalized(); a=ax.cross(V((0,1,0)) if abs(ax.y)<.9 else V((1,0,0))).normalized(); d=ax.cross(a); vs=[]; fs=[]; ms=[]; n=len(prof)
    for r,h,*_ in prof:
        for q in range(k): t=2*math.pi*q/k; vs.append(V(c)+ax*h+(a*math.cos(t)+d*math.sin(t))*max(r,1e-4))
    for i in range(n-1):
        for q in range(k): fs.append((i*k+q,i*k+(q+1)%k,(i+1)*k+(q+1)%k,(i+1)*k+q)); ms.append(prof[i][2] if len(prof[i])>2 else m)
    b.add(vs,fs,ms)
def wheel(b,c,R,w,rim='alloy',spokes=5,sd=1): # axis along z, outer face towards sd
    x,y,z=c; h=w/2; r=R*.64
    lathe(b,c,(0,0,sd),[(r,-h,'tyre'),(R*.90,-h,'tyre'),(R*.985,-h*.7,'tyre'),(R,-h*.3,'tyre'),(R,h*.3,'tyre'),(R*.985,h*.7,'tyre'),(R*.90,h,'tyre'),(r*1.04,h*.94,'tyre'),(r,h*.86,rim),(r*.95,h*.80,rim),(r*.92,h*.30,'black'),(0,h*.24,'black')],'tyre',30)
    for i in range(spokes):
        t=2*math.pi*i/spokes; M=Matrix.Translation(V(c))@Matrix.Rotation(t,4,'Z'); bb=B(); box(bb,(r*.5,0,sd*h*.62),(r*.96,R*.17 if spokes<8 else R*.05,h*.34),rim,.01); b.join(bb,M)
    lathe(b,c,(0,0,sd),[(R*.15,h*.4),(R*.15,h*.88),(R*.11,h*.96),(0,h*.97)],rim,14)
def lay(b,T,poly,ax,m,off=.004,step=.05,sd=1): # a flat outline thrown onto the body. ax 'z': seen from the side (x,y), 'x': from the front (z,y), 'y': from above (x,z)
    import mathutils
    xs=[p[0] for p in poly]; ys=[p[1] for p in poly]; nx=max(1,int((max(xs)-min(xs))/step)); ny=max(1,int((max(ys)-min(ys))/step)); from mathutils.geometry import delaunay_2d_cdt
    pts=[mathutils.Vector(p) for p in dens(poly,step)]; ne=len(pts); ed=[(i,(i+1)%ne) for i in range(ne)]
    for i in range(1,nx):
        for j in range(1,ny):
            q=(min(xs)+(max(xs)-min(xs))*i/nx,min(ys)+(max(ys)-min(ys))*j/ny)
            if inside(q,poly): pts.append(mathutils.Vector(q))
    vs,_,fs,*_r=delaunay_2d_cdt(pts,ed,[list(range(ne))],1,1e-5); o=[]; ok=[]
    for p in vs:
        if ax=='z': a,d=V((p[0],p[1],3*sd)),V((0,0,-sd))
        elif ax=='x': a,d=V((4*sd,p[1],p[0])),V((-sd,0,0))
        else: a,d=V((p[0],4,p[1])),V((0,-1,0))
        h=T.ray_cast(a,d); ok.append(h[0] is not None); o.append(h[0]+(h[1] if h[1].dot(d)<0 else -h[1])*off-d*off*.5 if h[0] else V((0,0,0)))
    F=[f for f in fs if all(ok[i] for i in f)]; out=[]
    for f in F:
        n=(o[f[1]]-o[f[0]]).cross(o[f[2]]-o[f[0]]); d={'z':V((0,0,sd)),'x':V((sd,0,0)),'y':V((0,1,0))}[ax]; out.append(tuple(f) if n.dot(d)>0 else tuple(f)[::-1])
    b.add(o,out,m)
def dens(P,st):
    o=[]
    for i in range(len(P)):
        a,c=P[i],P[(i+1)%len(P)]; n=max(1,int(math.hypot(c[0]-a[0],c[1]-a[1])/st)); o+=[(a[0]+(c[0]-a[0])*k/n,a[1]+(c[1]-a[1])*k/n) for k in range(n)]
    return o
def inside(q,P):
    c=False; j=len(P)-1
    for i in range(len(P)):
        if (P[i][1]>q[1])!=(P[j][1]>q[1]) and q[0]<(P[j][0]-P[i][0])*(q[1]-P[i][1])/(P[j][1]-P[i][1]+1e-12)+P[i][0]: c=not c
        j=i
    return c
def line(P,w): # a thin band along a path, as an outline
    P=smooth([(p[0],p[1],0) for p in P],4); L=[]; R=[]
    for i in range(len(P)): d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized(); n=V((-d.y,d.x,0))*w/2; L.append((P[i]+n)[:2]); R.append((P[i]-n)[:2])
    return [tuple(p) for p in L]+[tuple(p) for p in R[::-1]]
def disc(x,y,r,n=20,a0=0,a1=2*math.pi): return [(x+r*math.cos(a0+(a1-a0)*i/n),y+r*math.sin(a0+(a1-a0)*i/n)) for i in range(n+(0 if a1-a0>6.28 else 1))]
def shade(b,n=40,far=1.6,ground=True,seed=1): # how much open sky every vertex sees
    r=random.Random(seed); D=[]
    while len(D)<n:
        d=V((r.gauss(0,1),r.gauss(0,1),r.gauss(0,1)))
        if d.length>.01: D.append(d.normalized())
    T=b.bvh(); N=[V((0,0,0)) for _ in b.v]
    for f in b.f:
        q=(V(b.v[f[1]])-V(b.v[f[0]])).cross(V(b.v[f[-1]])-V(b.v[f[0]]))
        for i in f: N[i]+=q
    o=[]
    for v,nn in zip(b.v,N):
        nn=nn.normalized() if nn.length>0 else V((0,1,0)); p=V(v)+nn*.012; s=0; w=0; back=0
        for d in D:
            c=d.dot(nn)
            if c<0: d=-d; c=-c
            w+=c; h=T.ray_cast(p,d,far); k=1.0
            if h[0] is not None:
                k=min(1.0,(h[3]/far)**.7)*.75; back+=h[1].dot(d)>0
            elif ground and d.y<0 and p.y/-d.y<far: k=.35+.35*min(1,(p.y/-d.y)/far)
            s+=c*k
        o.append(max(.12,min(1.0,(s/w)*1.12)) if back<n*.35 else .80)
    return o
def obj(name,b,ao=True):
    me=bpy.data.meshes.new(name); me.from_pydata([(v[0],-v[2],v[1]) for v in b.v],[],b.f); names=list(dict.fromkeys(b.m)); [me.materials.append(mat(n)) for n in names]; me.polygons.foreach_set('material_index',[names.index(m) for m in b.m]); me.polygons.foreach_set('use_smooth',b.sm)
    A=shade(b) if ao else [1.0]*len(b.v); a=me.color_attributes.new(name='Color',type='BYTE_COLOR',domain='POINT')
    for i,k in enumerate(A): a.data[i].color=(k,k,k,1)
    me.update(); me.validate(); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o)
    try:
        me.attributes['Color']; bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38)); o.select_set(False)
    except Exception as e: print('smooth',e)
    print(name,len(b.v),'verts',sum(len(f)-2 for f in b.f),'tris',flush=True); return o
def save(p): bpy.ops.export_scene.gltf(filepath=p,export_format='GLB',export_apply=True,export_vertex_color='ACTIVE' if True else 'MATERIAL',export_all_vertex_colors=True,export_yup=True,export_animations=False)
def fresh(): bpy.ops.wm.read_factory_settings(use_empty=True)
