import bpy,numpy as np,time,sys
d=np.load('/home/claude/g/work/env.npz');LS=2048;SP=int(sys.argv[1]) if len(sys.argv)>1 else 48
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=SP;sc.cycles.use_denoising=False;sc.cycles.max_bounces=3;sc.cycles.diffuse_bounces=2;sc.render.threads_mode='AUTO'
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1);w.node_tree.nodes['Background'].inputs[1].default_value=1
img=bpy.data.images.new('lm',LS,LS,float_buffer=True)
def mesh(name,ms,lm):
    P=np.concatenate([d[m+'_p'] for m in ms]).reshape(-1,3);P=np.c_[P[:,0],-P[:,2],P[:,1]];n=len(P)//4;me=bpy.data.meshes.new(name);me.from_pydata(P.tolist(),[],[[4*i,4*i+1,4*i+2,4*i+3] for i in range(n)]);me.uv_layers.new(name='lm');uv=me.uv_layers['lm'];L=np.concatenate([d[m+'_l'] for m in ms]).reshape(-1,2).copy();L[:,1]=1-L[:,1];uv.data.foreach_set('uv',L.astype(np.float32).ravel())
    me.color_attributes.new(name='c',type='FLOAT_COLOR',domain='POINT');ca=me.attributes['c'];C=np.repeat(np.concatenate([d[m+'_c'] for m in ms]),4,0);C=np.c_[C**2.2*.75,np.ones(len(C))];ca.data.foreach_set('color',np.ascontiguousarray(C,dtype=np.float32).ravel());o=bpy.data.objects.new(name,me);sc.collection.objects.link(o);m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();out=nt.nodes.new('ShaderNodeOutputMaterial');df=nt.nodes.new('ShaderNodeBsdfDiffuse');at=nt.nodes.new('ShaderNodeVertexColor');at.layer_name='c';nt.links.new(at.outputs[0],df.inputs[0])
    if lm:nt.links.new(df.outputs[0],out.inputs[0]);t=nt.nodes.new('ShaderNodeTexImage');t.image=img;nt.nodes.active=t
    else:
        tr=nt.nodes.new('ShaderNodeBsdfTransparent');mx=nt.nodes.new('ShaderNodeMixShader');mx.inputs[0].default_value=.72;nt.links.new(df.outputs[0],mx.inputs[1]);nt.links.new(tr.outputs[0],mx.inputs[2]);nt.links.new(mx.outputs[0],out.inputs[0])
    me.materials.append(m);return o
ks=[k[:-2] for k in d.files if k.endswith('_p')];sol=[k for k in ks if k in('sand','paver','concrete','plaster','facade','metal','bark','banner')];lf=[k for k in ks if k.startswith('leaf')]
o=mesh('solid',sol,True);mesh('leaf',lf,False);bpy.context.view_layer.objects.active=o;o.select_set(True);t=time.time()
bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT'},margin=2,use_clear=True);print('bake',time.time()-t)
a=np.empty(LS*LS*4,np.float32);img.pixels.foreach_get(a);a=a.reshape(LS,LS,4)[::-1,:,:3];np.save('/home/claude/g/work/lm.npy',a);print(a.mean(),a.max())
