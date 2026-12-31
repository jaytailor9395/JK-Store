extends SceneTree
func _init():
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/crew.json"))
	for i in J.c.size():
		var c=J.c[i]; var nv=int(c.n); var f=FileAccess.open("/home/claude/g/work/w%d.bin"%i,FileAccess.READ); var a=[]; a.resize(Mesh.ARRAY_MAX); var p=f.get_buffer(nv*12).to_float32_array(); var q=f.get_buffer(nv*12).to_float32_array(); var u=f.get_buffer(nv*8).to_float32_array(); var v=f.get_buffer(nv*4).to_float32_array(); var ix=f.get_buffer(int(c.i)*4).to_int32_array(); var P=PackedVector3Array(); var N=PackedVector3Array(); var U=PackedVector2Array(); var C=PackedColorArray()
		for j in nv: P.append(Vector3(p[j*3],p[j*3+1],p[j*3+2])); N.append(Vector3(q[j*3],q[j*3+1],q[j*3+2])); U.append(Vector2(u[j*2],u[j*2+1])); C.append(Color(v[j],0,0))
		a[Mesh.ARRAY_VERTEX]=P; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_COLOR]=C; a[Mesh.ARRAY_INDEX]=ix; var m=ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); m.custom_aabb=AABB(Vector3(-1,-.1,-1),Vector3(2,2.7,2)); ResourceSaver.save(m,"res://res/w%d.res"%i,ResourceSaver.FLAG_COMPRESS); print(i," ",nv)
	quit()
