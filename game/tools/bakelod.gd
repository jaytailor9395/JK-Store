extends SceneTree
# Bodies and heads as they go into the game: every head gets its own neck, drawn out of its lower edge down into the shirt, and
# every mesh gets lighter copies of itself for when it is far away or small on the screen. Reads work/res0, writes res/.
const IN:="/home/claude/g/work/res0/"
var body:=[]
func arr(n:String,s:int)->Array: return load(IN+n+".res").surface_get_arrays(s)
func _init():
	var b=arr("b0",0); for i in b[Mesh.ARRAY_VERTEX].size(): var v=b[Mesh.ARRAY_VERTEX][i]; if v.y>1.44 and v.y<1.60 and absf(v.x)<.16: body.append([v,i])
	for f in DirAccess.get_files_at(IN):
		if not f.ends_with(".res") or f=="neck.res": continue
		if OS.get_cmdline_user_args().size() and not f.get_basename() in OS.get_cmdline_user_args(): continue
		var n=f.get_basename(); var m:ArrayMesh=load(IN+f); var im=ImporterMesh.new(); var t0=0; var add=0
		for s in m.get_surface_count():
			var a=m.surface_get_arrays(s)
			if n.begins_with("h") and s==0: a=bib(a); add=skirt(a,b)
			t0+=a[Mesh.ARRAY_INDEX].size()/3; im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a,[],{},null,"s%d"%s,m.surface_get_format(s)&(Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS|Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES))
		im.generate_lods(60.0,25.0,[]); var o:ArrayMesh=im.get_mesh(); if m.custom_aabb.size!=Vector3.ZERO: o.custom_aabb=m.custom_aabb
		var L=[]
		for s in im.get_surface_count():
			for k in im.get_surface_lod_count(s): L.append("%d@%.3f"%[im.get_surface_lod_indices(s,k).size()/3,im.get_surface_lod_size(s,k)])
		ResourceSaver.save(o,"res://res/"+f,ResourceSaver.FLAG_COMPRESS); print("%-5s tris %d neck +%d lods %s"%[n,t0,add," ".join(L)])
	quit()
func bib(a:Array)->Array: # a head that came with a piece of its chest (h10): that piece would show through the shirt
	var V=a[Mesh.ARRAY_VERTEX]; var I=a[Mesh.ARRAY_INDEX]; var o=PackedInt32Array(); var cut=false
	for v in V: if v.y<1.40: cut=true
	if not cut: return a
	for t in range(0,I.size(),3):
		if minf(V[I[t]].y,minf(V[I[t+1]].y,V[I[t+2]].y))>1.462: o.append_array(I.slice(t,t+3))
	a[Mesh.ARRAY_INDEX]=o; print("cut off ",(I.size()-o.size())/3); return a
func skirt(a:Array,b:Array)->int:
	var V:PackedVector3Array=a[Mesh.ARRAY_VERTEX]; var I:PackedInt32Array=a[Mesh.ARRAY_INDEX]; var w={}; var id=[]; id.resize(V.size())
	for i in V.size():
		var k="%d,%d,%d"%[roundi(V[i].x*8000),roundi(V[i].y*8000),roundi(V[i].z*8000)]
		if not w.has(k): w[k]=i
		id[i]=w[k]
	var E={}
	for t in range(0,I.size(),3):
		for e in 3:
			var p=I[t+e]; var q=I[t+(e+1)%3]; var x=id[p]; var y=id[q]; var k=Vector2i(mini(x,y),maxi(x,y))
			if E.has(k): E[k][2]+=1
			else: E[k]=[p,q,1]
	var N:PackedVector3Array=a[Mesh.ARRAY_NORMAL]; var U:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]; var T=a[Mesh.ARRAY_TANGENT]; var B=a[Mesh.ARRAY_BONES]; var W=a[Mesh.ARRAY_WEIGHTS]; var nb=B.size()/V.size(); var bB=b[Mesh.ARRAY_BONES]; var bW=b[Mesh.ARRAY_WEIGHTS]; var bn=bB.size()/b[Mesh.ARRAY_VERTEX].size()
	var rim=[]
	for k in E:
		var e=E[k]
		if e[2]==1 and V[e[0]].y<1.64 and V[e[1]].y<1.64: rim.append(e)
	var C=Vector3.ZERO; var n=0
	for q in body: C+=q[0]; n+=1
	C/=n; var made={}; var add=0; var R=[[.034,.05],[.085,.16]]
	for e in rim:
		var ids=[]
		for v in [e[0],e[1]]:
			var key=int(v)
			if not made.has(key):
				var o=[v]
				for r in R: # down, and a little towards the middle
					var p=V[v]; var g=Vector3(lerpf(p.x,0.0,r[1]),p.y-r[0]*(1.0 if p.y>1.50 else .55),lerpf(p.z,-.028,r[1])); V.append(g); N.append(Vector3(p.x,0,p.z+.028).normalized()); U.append(U[v]); if T: for j in 4: T.append(T[v*4+j])
					var nr=0; var nd=9.0
					for q in body: var d=q[0].distance_squared_to(g); if d<nd: nd=d; nr=q[1]
					for j in nb: # the lower ring belongs to the shoulders, the upper one still to the head
						if r[0]>.05: B.append(bB[nr*bn+j] if j<bn else 0); W.append(bW[nr*bn+j] if j<bn else 0.0)
						else: B.append(B[v*nb+j]); W.append(W[v*nb+j])
					o.append(V.size()-1)
				made[key]=o
			ids.append(made[key])
		for r in 2: I.append_array([ids[1][r],ids[0][r],ids[0][r+1],ids[1][r],ids[0][r+1],ids[1][r+1]]); add+=2
	a[Mesh.ARRAY_VERTEX]=V; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_TEX_UV]=U; if T: a[Mesh.ARRAY_TANGENT]=T
	a[Mesh.ARRAY_BONES]=B; a[Mesh.ARRAY_WEIGHTS]=W; a[Mesh.ARRAY_INDEX]=I
	for x in [Mesh.ARRAY_TEX_UV2,Mesh.ARRAY_COLOR]: if a[x]!=null and a[x].size()!=V.size(): var z=a[x]; while z.size()<V.size(): z.append(z[0])
	return add
