extends RefCounted
# What lies under a finger: the thing, its picture file, the place in the world and on the picture
static var tri:={}
const NAME=[["env_sand","રેતી"],["env_plaster","બિલ્ડિંગની દીવાલ"],["env_facade","બારી અને બાલ્કની"],["env_paver","બહારની ફરસ"],["env_concrete","સિમેન્ટ"],["env_bark","ઝાડનું થડ"],["env_leaf","ઝાડનાં પાન"],["env_metal","લોખંડ"],["env_rail","જાળી"],["env_cloth","સુકાતાં કપડાં"],["env_banner","બેનર"],["env_lamp","લાઇટ"],
	["veh/rick","રિક્ષા"],["veh/activa","એક્ટિવા"],["veh/bike","બાઇક"],["veh/hatch","નાની કાર"],["veh/sedan","કાર"],["veh/muv","મોટી કાર"],["veh/van","વાન"],["veh/gate","ગેટ"],["veh/leaf","ગેટનો દરવાજો"],["veh/shed","પાર્કિંગનો શેડ"],["veh/cabin","ચોકીદારની કેબિન"],["veh/board_","નોટિસ બોર્ડ"],["veh/planter","કૂંડું"],["veh/pole","થાંભલો"],["veh/cable","વાયર"],
	["res/b0","ખેલાડીનું શરીર અને કપડાં"],["res/b1","સામેની ટીમનું શરીર અને કપડાં"],["res/h","ખેલાડીનું મોઢું"],["res/k","કોચ કે અમ્પાયર"],["res/c","પબ્લિક"],["res/w","કેમેરામેન"]]
const BY={"court":"નેટ, પોલ કે બોલ","ads":"જાહેરાતનું બોર્ડ","led":"મોટી સ્ક્રીન","crew":"કેમેરાનો સામાન","street":"રસ્તો અને પાર્કિંગ","thela":"લારી","fest":"તહેવારની વસ્તુ","world":"મેદાનની વસ્તુ","paani":"પાણી કે નાસ્તો","feel":"ધૂળ કે પગલાં","matchview":"મેચની વસ્તુ","main":"હોમની વસ્તુ","megh":"વરસાદ"}
const BONE={"Pelvis":"કમર","Spine":"પેટ","Spine1":"પેટ","Spine2":"છાતી","Neck":"ગળું","Head":"માથું","MJaw":"મોઢું","Clavicle":"ખભો","UpperArm":"ઉપરનો હાથ","Forearm":"કોણી પાસે","Hand":"પંજો","Thigh":"જાંઘ","Calf":"ઘૂંટણ પાસે","Foot":"પગ","Toe0":"બૂટ"}
static func bone_name(b:String)->String:
	var sd="ડાબો " if b.begins_with("L ") else "જમણો " if b.begins_with("R ") else ""; var k=b.trim_prefix("L ").trim_prefix("R "); if k.begins_with("Finger"): k="Hand"
	return sd+str(BONE.get(k,k))
static func friendly(h:Dictionary)->String:
	if h.has("who"): return h.who
	if h.by=="court": var t=str(h.tex[0]) if h.tex.size() else ""; return "બોલ" if t=="ball.gdshader" else "નેટ" if t=="net.gdshader" else "નેટનો પોલ કે પટ્ટી"
	for q in NAME: if str(h.get("mesh","")).begins_with("res://res/"+q[0].trim_prefix("res/")) : return q[1]
	return BY.get(h.get("by",""),"વસ્તુ")
static func under(top:Node,cam:Camera3D,sp:Vector2,most:=4)->Array:
	if cam==null: return []
	var o=cam.project_ray_origin(sp); var d=cam.project_ray_normal(sp); var out=[]
	for n in top.find_children("*","GeometryInstance3D",true,false):
		if not n.is_visible_in_tree() or not (n.layers&cam.cull_mask): continue
		if n is MeshInstance3D and n.mesh: one(n,n.mesh,n.global_transform,o,d,out)
		elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
			var mm=n.multimesh; var c=mm.visible_instance_count if mm.visible_instance_count>=0 else mm.instance_count; var person=str(mm.mesh.resource_path).begins_with("res://res/c")
			for i in c:
				var x=n.global_transform*mm.get_instance_transform(i)
				if person: body(n,mm.mesh,x.origin+Vector3(0,.85,0),.9,o,d,out,i)
				else: one(n,mm.mesh,x,o,d,out,i)
		elif n is Label3D:
			var t=plane(n,o,d)
			if t>0.0: out.append(info(n,null,t,o+d*t,-1).merged({"text":n.text}))
	out.sort_custom(func(a,b): return a.dist<b.dist); return out.slice(0,most)
static func plane(n:Node3D,o:Vector3,d:Vector3)->float:
	var v=n.global_transform.affine_inverse(); var a=v*o; var b=v.basis*d; var bx:AABB=n.get_aabb()
	if absf(b.z)<.0001: return -1.0
	var t=-a.z/b.z; var p=a+b*t; return t if t>0.0 and bx.grow(.02).has_point(Vector3(p.x,p.y,bx.get_center().z)) else -1.0
static func body(n,mesh,c:Vector3,half:float,o:Vector3,d:Vector3,out:Array,i:int):
	var t=(c-o).dot(d)
	if t<=0.0: return
	var p=o+d*t; if absf(p.y-c.y)<half and Vector2(p.x-c.x,p.z-c.z).length()<.30: out.append(info(n,mesh,t,p,i))
static func one(n,mesh:Mesh,x:Transform3D,o:Vector3,d:Vector3,out:Array,i:=-1):
	if n is MeshInstance3D and n.skin and n.get_node_or_null(n.skeleton) is Skeleton3D: bones(n,mesh,o,d,out); return
	var v=x.affine_inverse(); var a=v*o; var b=v.basis*d; var bx=mesh.get_aabb().grow(.01)
	if bx.intersects_ray(a,b)==null and not bx.has_point(a): return
	if not tri.has(mesh): tri[mesh]=mesh.generate_triangle_mesh()
	if tri[mesh]==null: return
	var h=tri[mesh].intersect_ray(a,b.normalized())
	if h.is_empty(): return
	var p=x*h.position; var q=info(n,mesh,(p-o).dot(d),p,i); q.merge(uv(mesh,h)); out.append(q)
static func bones(n,mesh,o:Vector3,d:Vector3,out:Array):
	var s:Skeleton3D=n.get_node(n.skeleton); var best=.17; var bi=-1; var bt=0.0; var head=str(mesh.resource_path).get_file().begins_with("h")
	for k in s.get_bone_count():
		var p=s.global_transform*s.get_bone_global_pose(k).origin; var t=(p-o).dot(d); var e=(o+d*t).distance_to(p)
		if t>0.0 and e<best: best=e; bi=k; bt=t
	if bi<0: return
	var b=s.get_bone_name(bi); if head!=(b in ["Head","Neck","HeadTop","Head_end"]) and mesh.resource_path.get_file()[0]!="k": return
	out.append(info(n,mesh,bt,o+d*bt,-1).merged({"bone":b}))
	var L=out[-1]; L.name="%s: %s"%[L.name,bone_name(b)]
static func info(n,mesh,t:float,p:Vector3,i:int)->Dictionary:
	var r={"dist":snappedf(t,.01),"at":v3(p),"mesh":str(mesh.resource_path) if mesh else "","node":n.get_class(),"by":"","tex":[]}
	if i>=0: r["nr"]=i
	var q=n
	while q: # the script it belongs to
		if q.get_script(): r.by=str(q.get_script().resource_path).get_file().get_basename()
		if r.by=="athlete": r["head"]=q.head_i; if q.has_meta("who"): r["who"]=q.get_meta("who")
		if r.by!="": break
		q=q.get_parent()
	var ms=[]
	if n.material_override: ms=[n.material_override]
	elif n is MeshInstance3D and mesh: for k in mesh.get_surface_count(): ms.append(n.get_active_material(k))
	for m in ms:
		if m is ShaderMaterial and m.shader:
			r.tex.append(str(m.shader.resource_path).get_file())
			for u in m.shader.get_shader_uniform_list(): var w=m.get_shader_parameter(u.name); if w is Texture2D: r.tex.append("%s=%s"%[u.name,str(w.resource_path).trim_prefix("res://") if w.resource_path!="" else "made in game"])
		elif m is StandardMaterial3D: r.tex.append(str(m.albedo_texture.resource_path).trim_prefix("res://") if m.albedo_texture else "colour #"+m.albedo_color.to_html(false))
	r["name"]=friendly(r); return r
static func uv(mesh:Mesh,h:Dictionary)->Dictionary: # which spot of the picture
	if not h.has("face_index") or not mesh is ArrayMesh: return {}
	var f=int(h.face_index)
	for s in mesh.get_surface_count():
		var A=mesh.surface_get_arrays(s); var V=A[Mesh.ARRAY_VERTEX]; var I=A[Mesh.ARRAY_INDEX]; var c=(I.size() if I else V.size())/3
		if f>=c: f-=c; continue
		var U=A[Mesh.ARRAY_TEX_UV]; if U==null or U.is_empty(): return {"surface":s}
		var k=[f*3,f*3+1,f*3+2]; if I: k=k.map(func(z): return I[z])
		var w=Geometry3D.get_triangle_barycentric_coords(h.position,V[k[0]],V[k[1]],V[k[2]]); var u=U[k[0]]*w.x+U[k[1]]*w.y+U[k[2]]*w.z; return {"surface":s,"uv":[snappedf(u.x,.001),snappedf(u.y,.001)]}
	return {}
static func v3(p:Vector3)->Array: return [snappedf(p.x,.01),snappedf(p.y,.01),snappedf(p.z,.01)]
static func words(top:Node,sp:Vector2)->Dictionary: # the smallest text, button or picture of the page under the finger
	var best=null; var area=1e12
	for c in top.find_children("*","Control",true,false):
		if not c.is_visible_in_tree(): continue
		var r=c.get_global_rect(); var a=r.get_area()
		if a<4.0 or a>=area or not r.has_point(sp): continue
		if c is Label or c is Button or c is TextureRect or c is RichTextLabel: best=c; area=a
	if best==null: return {}
	var t=str(best.get("text")) if best.get("text")!=null else ""; if t=="" and best.get("a")!=null: t=str(best.a)
	var r2=best.get_global_rect(); return {"kind":best.get_class(),"text":t.left(120),"rect":[int(r2.position.x),int(r2.position.y),int(r2.size.x),int(r2.size.y)]}
