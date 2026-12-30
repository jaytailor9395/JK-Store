import bpy,sys,glob,os,numpy as np
from mathutils import Matrix
KEEP=['Pelvis','Spine','Spine1','Spine2','Neck','Head','MJaw']
for s in 'LR':
    KEEP+=[f'{s} {n}' for n in ['Clavicle','UpperArm','Forearm','Hand','Finger0','Finger01','Finger1','Finger11','Finger2','Finger21','Thigh','Calf','Foot','Toe0']]
def tgt(b):
    n=b.name.split(' ',1)[-1]
    if n in KEEP:return KEEP.index(n)
    for s in 'LR':
        for f in '34':
            if n==f'{s} Finger{f}':return KEEP.index(f'{s} Finger2')
            if n.startswith(f'{s} Finger{f}'):return KEEP.index(f'{s} Finger21')
    if n in('MBottomLip','MTongue','LMouthBottom','RMouthBottom'):return KEEP.index('MJaw')
    return tgt(b.parent)
P=np.array([[0,1,0],[0,0,1],[1,0,0]],float) # blender arm space->godot
def conv(v):return v@P.T
OUT='/home/claude/g/work/av/'
def load(f):
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.fbx(filepath=f)
    arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];return arm
def bones(arm):
    pre=arm.data.bones[0].name.split(' ')[0]+' ';H=np.array([list(arm.data.bones[pre+k].head_local) for k in KEEP]);return conv(H)/100
def extract(o,arm):
    me=o.data;M=np.array(arm.matrix_world.inverted()@o.matrix_world)
    nv=len(me.vertices);co=np.empty(nv*3);me.vertices.foreach_get('co',co);co=co.reshape(-1,3)@M[:3,:3].T+M[:3,3]
    me.calc_loop_triangles();nl=len(me.loops);nr=np.empty(nl*3);me.corner_normals.foreach_get('vector',nr);R=M[:3,:3]/np.cbrt(np.linalg.det(M[:3,:3]));nr=nr.reshape(-1,3)@R.T
    uv=np.empty(nl*2);me.uv_layers[0].data.foreach_get('uv',uv);uv=uv.reshape(-1,2)
    li=np.empty(nl,int);me.loops.foreach_get('vertex_index',li)
    W=np.zeros((nv,len(KEEP)));g=[tgt(arm.data.bones[v.name]) if v.name in arm.data.bones else -1 for v in o.vertex_groups]
    for v in me.vertices:
        for e in v.groups:
            if g[e.group]>=0:W[v.index,g[e.group]]+=e.weight
    idx=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,idx,1);w/=w.sum(1,keepdims=True)+1e-9
    res={}
    T=np.array([(t.loops[0],t.loops[1],t.loops[2],t.material_index) for t in me.loop_triangles])
    for mi,m in enumerate(me.materials):
        t=T[T[:,3]==mi][:,:3]
        if len(t)==0:continue
        l=t.reshape(-1);key=np.concatenate([li[l,None],np.round(uv[l]*8192),np.round(nr[l]*50)],1)
        _,fi,inv=np.unique(key,axis=0,return_index=True,return_inverse=True);L=l[fi]
        k='head' if 'head' in m.name else 'opac' if 'opac' in m.name else 'body'
        res[k]=dict(p=conv(co[li[L]])/100,n=conv(nr[L]),uv=np.c_[uv[L,0],1-uv[L,1]],bi=idx[li[L]],bw=w[li[L]],t=inv.reshape(-1,3))
    return res
if __name__=='__main__':
    ref=None
    for f in sorted(x for x in glob.glob('/home/claude/g/dl/rb/Assets/Avatars/*/*/Export/*.fbx') if not os.path.exists(OUT+os.path.basename(x)[:-4]+'.npz')):
        n=os.path.basename(f)[:-4];arm=load(f);H=bones(arm);d={}
        for o in bpy.data.objects:
            if o.type=='MESH':
                for k,r in extract(o,arm).items():
                    for a,b in r.items():d[k+'_'+a]=b
        lo=min(d[k][:,1].min() for k in d if k.endswith('_p'));hi=max(d[k][:,1].max() for k in d if k.endswith('_p'))
        for k in d:
            if k.endswith('_p'):d[k][:,1]-=lo
        H[:,1]-=lo;d['bones']=H
        if n.startswith('Sports_Male_02'):ref=H
        np.savez_compressed(OUT+n+'.npz',**d)
        print(n,'h=%.2f'%(hi-lo),{k[:-2]:len(d[k]) for k in d if k.endswith('_t')},'hip',H[0].round(3),'hand',H[KEEP.index('L Hand')].round(3),flush=True)
    import json;json.dump(KEEP,open(OUT+'keep.json','w'))
