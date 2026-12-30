import bpy,glob,os,sys,numpy as np
sys.path.insert(0,'/home/claude/g');from rig import *
from ext import P as PM
OUT='/home/claude/g/work/rb/';os.makedirs(OUT,exist_ok=True)
def rm(f):
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.fbx(filepath=f);arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];W=np.array(arm.matrix_world);W=W[:3,:3]/np.cbrt(np.linalg.det(W[:3,:3]));p=arm.data.bones[0].name.split(' ')[0]+' '
    return [W@np.array(arm.data.bones[p+k].matrix_local)[:3,:3] for k in KEEP]
B='/home/claude/g/dl/rb/Assets/Avatars/Adults/';RMM=rm(B+'Male_Adult_01/Export/Male_Adult_01.fbx');RMF=rm(B+'Female_Adult_01/Export/Female_Adult_01.fbx')
for f in open('/tmp/an.txt').read().split():
    n=os.path.basename(f)[:-8]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    try:bpy.ops.import_scene.fbx(filepath='/home/claude/g/dl/rb/'+f)
    except Exception as e:print('FAIL',n,e);continue
    arms=[o for o in bpy.data.objects if o.type=='ARMATURE'];
    if not arms:print('noarm',n,[o.name for o in bpy.data.objects][:5]);continue
    arm=arms[0];pre=arm.data.bones[0].name.split(' ')[0]+' ';sc=bpy.context.scene;fps=sc.render.fps/sc.render.fps_base;a=arm.animation_data.action;f0,f1=a.frame_range
    st=max(1,int(round(fps/30)));fr=np.arange(f0,f1+.01,st);G=np.zeros((len(fr),NB,4));H=np.zeros((len(fr),3));hd=np.zeros((len(fr),NB,3))
    C=np.array([[1,0,0],[0,0,1],[0,-1,0]],float);RZ=np.array([[0,1,0],[-1,0,0],[0,0,1]],float)
    RM=RMF if n[0]=='f' else RMM
    for t,x in enumerate(fr):
        sc.frame_set(int(x));W=np.array(arm.matrix_world);WR=W[:3,:3]/np.cbrt(np.linalg.det(W[:3,:3]))
        for i,k in enumerate(KEEP):
            M=np.array(arm.pose.bones[pre+k].matrix)[:3,:3];G[t,i]=m2q(C@WR@(M/np.cbrt(np.linalg.det(M)))@RM[i].T@C.T)
        M=np.array(arm.pose.bones[pre+'Pelvis'].matrix);H[t]=C@((W@np.r_[M[:3,3],1])[:3])
    aw=W
    np.savez_compressed(OUT+n+'.npz',G=G,hip=H,fps=fps/st,aw=aw)
    print(n,len(fr),fps,'hip0',H[0].round(2),'hip1',H[-1].round(2),'q0',G[0,0].round(2),aw[:3,3].round(2),flush=True)
