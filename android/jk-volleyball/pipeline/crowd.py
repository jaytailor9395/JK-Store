import sys;sys.path.insert(0,'/home/claude/g')
import bpy,glob,json,numpy as np
from rig import *
from clips import rb,close,inplace
from tex import tx,lin,srgb,skinmask,B
from PIL import Image
W=(182,132,97);M=(164,114,81);D=(142,97,68)
CR=[('Male_Adult_01',M,.5,'m_cheer_02',1.7),('Male_Adult_06',W,.4,'m_cheer_03',.6),('Male_Adult_08',M,.4,'m_cheer_05',.8),('Male_Adult_10',M,.9,'m_cheer_04',1.),('Male_Adult_14',D,.6,'m_claphands_02',2.),('Male_Adult_15',M,.9,'m_cheer_02',3.2),('Male_Adult_17',D,.9,'m_cheer_03',1.4),('Male_Adult_20',M,.5,'m_cheer_05',2.4),
 ('Male_Adult_05',M,.8,'m_claphands_01',1.2),('Female_Adult_01',W,.5,'f_cheer_01',2.),('Female_Adult_08',M,.5,'f_cheer_02',3.),('Female_Adult_05',W,.5,'f_cheer_01',5.),('Female_Adult_17',M,.45,'f_cheer_02',6.),('Male_Child_01',M,.6,'m_cheer_03',.4),('Female_Child_01',W,.6,'m_cheer_02',2.0),('Male_Child_02',D,.9,'m_cheer_05',.4)]
TR=1150;FR=20;FP=10.;O='/home/claude/g/game/res/';TXO='/home/claude/g/game/tex/crowd/'
import os;os.makedirs(TXO,exist_ok=True)
def clip(n,t0,T):
    c=rb(n);T=min(T,(c.n-1)/c.fps-t0-.05);x=close(inplace(c.cut(t0,t0+T)));t=np.arange(FR)/FR*(x.n-1)/x.fps;L,h=x.at(t);return L,h
def retone(c,mask,T,hair,head):
    L=lin(c);sk=mask
    if head:
        S=c.shape[0];yy,xx=np.mgrid[0:S,0:S]/S;f=(xx>.38)&(xx<.62)&(yy>.2)&(yy<.4)&sk;m=np.median(L[f],0)
    else:
        if sk.sum()<300:return c
        m=np.median(L[sk],0)
    g=lin(np.array(T)/255.)/m;cd=np.linalg.norm(L/(L.sum(-1,keepdims=True)+1e-4)-m/m.sum(),axis=-1);w=np.clip(1.3-cd*(7 if head else 14),0,1)*np.clip((L.mean(-1)/m.mean()-.12)/.3,0,1);hg=hair*min(1,g.mean()) if head else 1.
    return srgb(L*(g*w[...,None]+hg*(1-w[...,None])))
J=[]
for ci,(n,T,hr,cc,ct) in enumerate(CR):
    d=np.load(A+n+'.npz');R=d['bones'];P=[];UV=[];BIx=[];BW=[];Tr=[];o=0
    for k,(u0,v0,us,vs) in dict(body=(0,0,.6667,1),head=(.6667,0,.3333,.5),opac=(.6667,.5,.3333,.5)).items():
        if k+'_p' not in d:continue
        P.append(d[k+'_p']);u=d[k+'_uv'];u=u-np.floor(u);UV.append(np.c_[u0+u[:,0]*us,v0+u[:,1]*vs]);BIx.append(d[k+'_bi']);BW.append(d[k+'_bw']);Tr.append(d[k+'_t']+o);o+=len(P[-1])
    P=np.concatenate(P);UV=np.concatenate(UV);BIx=np.concatenate(BIx);BW=np.concatenate(BW);Tr=np.concatenate(Tr)
    # weld for decimation
    key,fi,inv=np.unique(np.round(P,5),axis=0,return_index=True,return_inverse=True);inv=inv.reshape(-1)
    bpy.ops.wm.read_factory_settings(use_empty=True);me=bpy.data.meshes.new('m');F=inv[Tr];ok=(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2]);F=F[ok];TT=Tr[ok];me.from_pydata(P[fi].tolist(),[],F.tolist());me.uv_layers.new(name='u');uvl=me.uv_layers['u'];li=np.empty(len(me.loops),int);me.loops.foreach_get('vertex_index',li)
    uvl.data.foreach_set('uv',UV[TT.reshape(-1)].astype(np.float32).ravel());ob=bpy.data.objects.new('m',me);bpy.context.scene.collection.objects.link(ob)
    for b in range(NB):ob.vertex_groups.new(name=str(b))
    bi=BIx[fi];bw=BW[fi]
    for v in range(len(fi)):
        for a in range(4):
            if bw[v,a]>.01:ob.vertex_groups[int(bi[v,a])].add([v],float(bw[v,a]),'REPLACE')
    md=ob.modifiers.new('d','DECIMATE');md.ratio=TR/len(F);md.use_collapse_triangulate=True;dg=bpy.context.evaluated_depsgraph_get();e=ob.evaluated_get(dg).to_mesh(preserve_all_data_layers=True,depsgraph=dg);e.calc_loop_triangles()
    nv=len(e.vertices);co=np.array([v.co[:] for v in e.vertices]);WW=np.zeros((nv,NB))
    for v in e.vertices:
        for g in v.groups:WW[v.index,g.group]=g.weight
    WW/=WW.sum(1,keepdims=True)+1e-9;tl=np.array([t.loops[:] for t in e.loop_triangles]);lv=np.array([l.vertex_index for l in e.loops]);lu=np.array([u.uv[:] for u in e.uv_layers['u'].data])
    ky=np.c_[lv,np.round(lu*2048)];_,f2,i2=np.unique(ky,axis=0,return_index=True,return_inverse=True);i2=i2.reshape(-1);vi=lv[f2];uv=lu[f2];tri=i2[tl];p0=co[vi];w=WW[vi];N0=np.zeros((nv,3));ft=lv[tl];fn=np.cross(co[ft[:,1]]-co[ft[:,0]],co[ft[:,2]]-co[ft[:,0]])
    for a in range(3):np.add.at(N0,ft[:,a],fn)
    N0/=np.linalg.norm(N0,axis=1,keepdims=True)+1e-12;n0=N0[vi];m=len(vi)
    fem=n.startswith('Female');cl=[clip('f_idle_neutral_01' if fem else ['m_idle_neutral_02','m_idle_look_around_01'][ci%2],1.,3.2),clip('f_claphands_01' if fem else 'm_claphands_0'+str(1+ci%2),1.2,2.),clip(cc,ct,2.0)]
    VP=np.zeros((3*FR,m,4),np.float32);VN=np.zeros((3*FR,m,3),np.float32)
    for s,(L,h) in enumerate(cl):
        h=h*np.array([1,R[0,1]/.896,1]);G=l2g(L);J3=fk(G,h,R)
        for t in range(FR):
            M_=np.stack([qr(np.tile(G[t,b],(m,1)),p0-R[b])+J3[t,b] for b in range(NB)],1);VP[s*FR+t,:,:3]=(M_*w[...,None]).sum(1);q=np.stack([qr(np.tile(G[t,b],(m,1)),n0) for b in range(NB)],1);q=(q*w[...,None]).sum(1);VN[s*FR+t]=q/np.linalg.norm(q,axis=1,keepdims=True)
    VP.astype('<f2').tofile(f'{O}c{ci}_p.bin');Image.fromarray(((VN*.5+.5)*255).astype(np.uint8)).save(f'{TXO}c{ci}_n.png')
    bc=retone(tx(n,'body_color',512),skinmask(tx(n,'body_color',512)),T,1,False);hc=retone(tx(n,'head_color',256),skinmask(tx(n,'head_color',256)),T,hr,True);at=np.zeros((512,768,4),np.float32);at[...,3]=1;at[:,:512,:3]=bc;at[:256,512:,:3]=hc
    f=glob.glob(f'{B}*/{n}/Textures/*opacity_color.tga')
    if f:
        o_=np.asarray(Image.open(f[0]).convert('RGBA').resize((256,256),Image.LANCZOS)).astype(np.float32)/255;o_[...,:3]=srgb(lin(o_[...,:3])*hr);at[256:,512:]=o_
    Image.fromarray((np.clip(at,0,1)*255).astype(np.uint8)).save(f'{TXO}c{ci}.png')
    mb=open(f'/home/claude/g/work/c{ci}.bin','wb')
    for a in(p0,n0,uv):mb.write(a.astype('<f4').tobytes())
    mb.write(tri[:,[0,2,1]].astype('<i4').tobytes());mb.close();J.append(dict(n=m,i=len(tri)*3,name=n,kid='Child' in n));print(ci,n,m,len(tri),flush=True)
json.dump(dict(fr=FR,fps=FP,c=J),open(O+'crowd.json','w'))
