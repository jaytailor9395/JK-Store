extends SceneTree
func _init():
	var J=JSON.parse_string(FileAccess.get_file_as_string("/home/claude/g/work/envmesh.json")); var f=FileAccess.open("/home/claude/g/work/envmesh.bin",FileAccess.READ)
	for m in J:
		var n=int(m.n); f.seek(int(m.o)); var a=[]; a.resize(Mesh.ARRAY_MAX)
		var g=func(k): return f.get_buffer(n*k*4).to_float32_array()
		var p=g.call(3); var nr=g.call(3); var c=g.call(4); var u=g.call(2); var l=g.call(2); var ix=f.get_buffer(int(m.i)*4).to_int32_array(); var P=PackedVector3Array(); var N=PackedVector3Array(); var C=PackedColorArray(); var U=PackedVector2Array(); var L=PackedVector2Array()
		for i in n: P.append(Vector3(p[i*3],p[i*3+1],p[i*3+2])); N.append(Vector3(nr[i*3],nr[i*3+1],nr[i*3+2])); C.append(Color(c[i*4],c[i*4+1],c[i*4+2])); U.append(Vector2(u[i*2],u[i*2+1])); L.append(Vector2(l[i*2],l[i*2+1]))
		a[Mesh.ARRAY_VERTEX]=P; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_COLOR]=C; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_TEX_UV2]=L; a[Mesh.ARRAY_INDEX]=ix
		var st=SurfaceTool.new(); st.create_from_arrays(a); st.generate_tangents(); a=st.commit_to_arrays(); var am=ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); am.surface_set_name(0,m.mat); ResourceSaver.save(am,"res://res/env_%s.res"%m.name,ResourceSaver.FLAG_COMPRESS)
	print("env ",J.size()); quit()
