extends SceneTree
# the public as ready meshes: whole ones, and light ones for modest phones. reads work/c*.bin
func _init():
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/crowd.json"))
	for i in J.c.size():
		var c=J.c[i]; var nv=int(c.n); var f=FileAccess.open("/home/claude/g/work/c%d.bin"%i,FileAccess.READ); var a=[]; a.resize(Mesh.ARRAY_MAX); var p=f.get_buffer(nv*12).to_float32_array(); var q=f.get_buffer(nv*12).to_float32_array(); var u=f.get_buffer(nv*8).to_float32_array(); var ix=f.get_buffer(int(c.i)*4).to_int32_array(); var P=PackedVector3Array(); var N=PackedVector3Array(); var U=PackedVector2Array()
		for j in nv: P.append(Vector3(p[j*3],p[j*3+1],p[j*3+2])); N.append(Vector3(q[j*3],q[j*3+1],q[j*3+2])); U.append(Vector2(u[j*2],u[j*2+1]))
		a[Mesh.ARRAY_VERTEX]=P; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_INDEX]=ix; var im=ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a); im.generate_lods(60.0,25.0,[]); var L=[ix]
		for k in im.get_surface_lod_count(0): L.append(im.get_surface_lod_indices(0,k))
		var lo=L[0]; for x in L: if x.size()/3>=430: lo=x
		if i in [10,11,24]: lo=ix # thin arms and an open collar: these three fall apart when half of the triangles go
		for k in 2: var b=a.duplicate(); b[Mesh.ARRAY_INDEX]=[ix,lo][k]; var m=ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,b); m.custom_aabb=AABB(Vector3(-1,-.1,-1),Vector3(2,2.7,2)); ResourceSaver.save(m,"res://res/c%d%s.res"%[i,["","l"][k]],ResourceSaver.FLAG_COMPRESS)
		print(i," ",ix.size()/3," -> ",lo.size()/3," sit ",c.get("sit",false))
	quit()
