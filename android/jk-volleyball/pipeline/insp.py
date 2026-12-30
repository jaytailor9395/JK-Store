import bpy,sys
for f in sys.argv[1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=f)
    print('==',f.split('/')[-1])
    for o in bpy.data.objects:
        if o.type=='MESH':
            me=o.data;me.calc_loop_triangles();print(o.name,len(me.loop_triangles),len(me.vertices),[m.name for m in me.materials],[u.name for u in me.uv_layers],o.dimensions[:],o.scale[:],o.rotation_euler[:])
            import collections
            c=collections.Counter(t.material_index for t in me.loop_triangles);print(c)
        elif o.type=='ARMATURE': print(o.name,len(o.data.bones),o.scale[:],o.rotation_euler[:])
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
for b in arm.data.bones: print(b.name,'<',b.parent.name if b.parent else None,[round(x,3) for x in b.head_local],[round(x,3) for x in b.tail_local])
