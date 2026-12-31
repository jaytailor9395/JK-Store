extends SceneTree
# Turns the raw mesh / animation binaries into compact engine resources
func rd(f:FileAccess,n:int)->PackedByteArray: return f.get_buffer(n)
func v3(b:PackedByteArray)->PackedVector3Array:
	var f=b.to_float32_array(); var o=PackedVector3Array(); o.resize(f.size()/3)
	for i in o.size(): o[i]=Vector3(f[i*3],f[i*3+1],f[i*3+2])
	return o
func v2(b:PackedByteArray)->PackedVector2Array:
	var f=b.to_float32_array(); var o=PackedVector2Array(); o.resize(f.size()/2)
	for i in o.size(): o[i]=Vector2(f[i*2],f[i*2+1])
	return o
func _init():
	var W="/home/claude/g/work/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://res"))
	var J=JSON.parse_string(FileAccess.get_file_as_string(W+"mesh.json")); var f:FileAccess; var all:=0
	for src in (["mesh","mesh2"] if not "anim" in OS.get_cmdline_user_args() else []):
		var J2=JSON.parse_string(FileAccess.get_file_as_string(W+src+".json")); f=FileAccess.open(W+src+".bin",FileAccess.READ); all+=J2.meshes.size()
		for nm in J2.meshes:
			var im=ImporterMesh.new()
			for s in J2.meshes[nm].s:
				f.seek(int(s.o)); var nv=int(s.nv); var ni=int(s.ni)
				var a=[];a.resize(Mesh.ARRAY_MAX)
				a[Mesh.ARRAY_VERTEX]=v3(rd(f,nv*12)); a[Mesh.ARRAY_NORMAL]=v3(rd(f,nv*12)); a[Mesh.ARRAY_TEX_UV]=v2(rd(f,nv*8)); a[Mesh.ARRAY_TEX_UV2]=v2(rd(f,nv*8))
				a[Mesh.ARRAY_BONES]=rd(f,nv*16).to_int32_array(); a[Mesh.ARRAY_WEIGHTS]=rd(f,nv*16).to_float32_array(); a[Mesh.ARRAY_INDEX]=rd(f,ni*4).to_int32_array()
				var c=PackedColorArray(); c.resize(nv)
				for i in nv: c[i]=Color(a[Mesh.ARRAY_NORMAL][i].z*0.5+0.5,0,0)
				a[Mesh.ARRAY_COLOR]=c
				var st=SurfaceTool.new(); st.create_from_arrays(a); st.generate_tangents(); a=st.commit_to_arrays()
				im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a,[],{},null,s.kind)
			im.generate_lods(45,60,[])
			var m=im.get_mesh(); ResourceSaver.save(m,"res://res/%s.res"%nm,ResourceSaver.FLAG_COMPRESS)
	var A=JSON.parse_string(FileAccess.get_file_as_string(W+"anim.json")); f=FileAccess.open(W+"anim.bin",FileAccess.READ)
	var lib=AnimationLibrary.new(); var bones=A.bones; var nb=bones.size(); var meta={}
	for nm in A.clips:
		var c=A.clips[nm]; f.seek(int(c.o)); var n=int(c.n); var d=f.get_buffer(n*(nb*4+3)*4).to_float32_array(); var st=nb*4+3
		var an=Animation.new(); an.length=(n-1)/c.fps; an.loop_mode=Animation.LOOP_LINEAR if c.loop else Animation.LOOP_NONE
		var tp=an.add_track(Animation.TYPE_POSITION_3D); an.track_set_path(tp,"Skel:"+bones[0])
		for t in n: an.position_track_insert_key(tp,t/c.fps,Vector3(d[t*st+nb*4],d[t*st+nb*4+1],d[t*st+nb*4+2]))
		for b in nb:
			var tr=an.add_track(Animation.TYPE_ROTATION_3D); an.track_set_path(tr,"Skel:"+bones[b])
			for t in n: an.rotation_track_insert_key(tr,t/c.fps,Quaternion(d[t*st+b*4],d[t*st+b*4+1],d[t*st+b*4+2],d[t*st+b*4+3]).normalized())
		an.optimize(0.001,0.004); lib.add_animation(nm,an); meta[nm]=c.marks
	ResourceSaver.save(lib,"res://res/anims.res",ResourceSaver.FLAG_COMPRESS)
	var o={"bones":bones,"par":A.par,"rest":J.meshes.b0.rest,"marks":meta,"tones":J.heads}
	var w=FileAccess.open("res://res/rig.json",FileAccess.WRITE); w.store_string(JSON.stringify(o)); w.close()
	print("baked ",all," meshes ",A.clips.size()," clips"); quit()
