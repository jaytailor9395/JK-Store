# everything into one file for the game: position, normal, colour with baked shade, roughness/metal, glow/paint
import sys,numpy as np,json,re
from kit import *
import cars,small,place
C=eval(re.search(r"^C=(\{.*\})$",open('look.py').read(),re.M).group(1)); C.update(orange=(.75,.25,.02,.2,0),platey=(.80,.58,.06,.5,0)); C['glass']=(.012,.018,.022,.06,.0); C['seam']=(.35,.35,.35,.6,0)
fresh(); J={}; PLT={}; F=open('/home/claude/g/work/veh.bin','wb'); L=[(k,lambda k=k:cars.car(k)) for k in('hatch','sedan','muv','van')]+[('rick',small.rick),('activa',small.activa),('bike',small.bike)]+list(place.L_)
for n,f in L:
    o=obj(n,f(),n!='cable'); me=o.data; me.calc_loop_triangles(); nl=len(me.loops); T=np.empty(len(me.loop_triangles)*3,np.int32); me.loop_triangles.foreach_get('loops',T); lv=np.empty(nl,np.int32); me.loops.foreach_get('vertex_index',lv); co=np.empty(len(me.vertices)*3,np.float32); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); N=np.empty(nl*3,np.float32); me.corner_normals.foreach_get('vector',N); N=N.reshape(-1,3); ao=np.array([d.color[0] for d in me.color_attributes['Color'].data],np.float32); mi=np.empty(len(me.polygons),np.int32); me.polygons.foreach_get('material_index',mi); lm=np.empty(nl,np.int32)
    for p in me.polygons: lm[p.loop_start:p.loop_start+p.loop_total]=mi[p.index]
    nm=[m.name.split('.')[0] for m in me.materials]; K=np.c_[lv,lm,np.round(N*40).astype(np.int32)]; u,ix,inv=np.unique(K,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1)
    P=co[lv[ix]]; P=np.c_[P[:,0],P[:,2],-P[:,1]]; Q=N[ix]; Q=np.c_[Q[:,0],Q[:,2],-Q[:,1]]; c=np.array([C[k] for k in nm],np.float32)[lm[ix]]; pa=np.array([1. if k in('paint','paint2') else 0. for k in nm],np.float32)[lm[ix]]; gl=np.array([{'lampw':1.,'lamp':1.6,'lampr':.35}.get(k,0.) for k in nm],np.float32)[lm[ix]]; A=ao[lv[ix]][:,None]
    rgb=np.where(pa[:,None]>0,1.0,c[:,:3])*A; ti=inv[T].reshape(-1,3)[:,::-1].astype(np.int32); off=F.tell()
    for a in(P,Q,rgb,np.c_[c[:,3:5]],np.c_[gl,pa]): F.write(a.astype('<f4').tobytes())
    F.write(ti.astype('<i4').tobytes()); J[n]=dict(o=off,nv=len(P),ni=ti.size); PLT[n]=[list(q) for q in cars.PL] if n in('hatch','sedan','muv','van') else [[1.303,.48,1],[-1.40,.50,-1]] if n=='rick' else [[-.908,.47,-1]] if n=='activa' else [[-.962,.60,-1],[.707,.68,1]] if n=='bike' else []; print(n,len(P),ti.size//3,flush=True)
json.dump(J,open('/home/claude/g/work/veh.json','w'))
json.dump(PLT,open('/home/claude/g/game/res/veh.json','w'))
