extends SceneTree
# vehicles, gate, parking stand: raw file -> one compact resource each, with simpler versions for far away
func _init():
	var W="/home/claude/g/work/"; var J=JSON.parse_string(FileAccess.get_file_as_string(W+"veh.json")); var f=FileAccess.open(W+"veh.bin",FileAccess.READ); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://res/veh"))
	for n in J:
		var q=J[n]; f.seek(int(q.o)); var nv=int(q.nv); var p=f.get_buffer(nv*12).to_float32_array(); var nn=f.get_buffer(nv*12).to_float32_array(); var c=f.get_buffer(nv*12).to_float32_array(); var u=f.get_buffer(nv*8).to_float32_array(); var v=f.get_buffer(nv*8).to_float32_array(); var ix=f.get_buffer(int(q.ni)*4).to_int32_array(); var P=PackedVector3Array(); var N=PackedVector3Array(); var C=PackedColorArray(); var U=PackedVector2Array(); var V=PackedVector2Array()
		for i in nv: P.append(Vector3(p[i*3],p[i*3+1],p[i*3+2])); N.append(Vector3(nn[i*3],nn[i*3+1],nn[i*3+2])); C.append(Color(c[i*3],c[i*3+1],c[i*3+2])); U.append(Vector2(u[i*2],u[i*2+1])); V.append(Vector2(v[i*2],v[i*2+1]))
		var a=[]; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=P; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_COLOR]=C; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_TEX_UV2]=V; a[Mesh.ARRAY_INDEX]=ix; var im=ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a,[],{},null,n); im.generate_lods(45,60,[]); ResourceSaver.save(im.get_mesh(),"res://res/veh/%s.res"%n,ResourceSaver.FLAG_COMPRESS); print(n," ",nv," lods ",im.get_surface_lod_count(0))
	quit()
