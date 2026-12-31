class_name Court extends Node3D
# Lines, net, posts and the ball
var bm:ShaderMaterial; var padm:StandardMaterial3D; var tapem:StandardMaterial3D; var steelm:StandardMaterial3D; var netg:Node3D; var trailc:=Color(1,.93,.75); var rainbow:=false; var hue:=0.0; var net_mat:ShaderMaterial; var ball:MeshInstance3D; var ballp:Node3D; var mark:MeshInstance3D; var mark_mat:ShaderMaterial; var trail:MeshInstance3D; var tr_pts:=[]; var shake:=0.0; var aim:MeshInstance3D
static func mat(c:Color,r:=0.8,m:=0.0)->StandardMaterial3D:
	var s=StandardMaterial3D.new(); s.albedo_color=c; s.roughness=r; s.metallic=m; return s
func box(sz:Vector3,p:Vector3,m:Material,par:Node3D=null)->MeshInstance3D:
	var i=MeshInstance3D.new(); var b=BoxMesh.new(); b.size=sz; i.mesh=b; i.material_override=m; i.position=p; (par if par else netg).add_child(i); return i
func cyl(r:float,h:float,p:Vector3,m:Material,par:Node3D=null)->MeshInstance3D:
	var i=MeshInstance3D.new(); var b=CylinderMesh.new(); b.top_radius=r; b.bottom_radius=r; b.height=h; b.radial_segments=16; b.rings=1; i.mesh=b; i.material_override=m; i.position=p; (par if par else netg).add_child(i); return i
func build():
	netg=Node3D.new(); add_child(netg); var steel=mat(Color(.32,.36,.40),.45,.6); var pad=mat(Color("0E7C86"),.7); padm=pad; steelm=steel
	for s in [-1,1]:
		cyl(.055,2.62,Vector3(s*5.45,1.31,0),steel); cyl(.13,1.7,Vector3(s*5.45,.95,0),pad); box(Vector3(.5,.04,.5),Vector3(s*5.45,.02,0),steel)
		for z in [-1,1]: # guy ropes
			var a=Vector3(s*5.45,2.4,0); var b=Vector3(s*6.9,.02,z*1.5); var r=cyl(.008,a.distance_to(b),(a+b)/2,mat(Color(.8,.78,.7),.9)); r.look_at_from_position((a+b)/2,b,Vector3.UP); r.rotate_object_local(Vector3.RIGHT,PI/2)
		# antenna
		for k in 9: cyl(.008,.2,Vector3(s*4.5,1.53+k*.2,0.03),mat(Color(.85,.1,.1) if k%2==0 else Color.WHITE,.5))
		box(Vector3(.05,1.0,.012),Vector3(s*4.5,1.93,0),mat(Color(.93,.93,.9),.8))
	var pm=PlaneMesh.new(); pm.size=Vector2(9.9,.93); pm.orientation=PlaneMesh.FACE_Z; pm.subdivide_width=60; pm.subdivide_depth=8
	var n=MeshInstance3D.new(); n.mesh=pm; n.position=Vector3(0,1.93,0); net_mat=ShaderMaterial.new(); net_mat.shader=load("res://shaders/net.gdshader"); net_mat.set_shader_parameter("tex",load("res://tex/net.png")); n.material_override=net_mat; n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; netg.add_child(n)
	pm=pm.duplicate(); n.mesh=ArrayMesh.new(); var ar=pm.get_mesh_arrays(); var uv=ar[Mesh.ARRAY_TEX_UV]
	for i in uv.size(): uv[i]=Vector2(uv[i].x*25.0,uv[i].y*2.35)
	ar[Mesh.ARRAY_TEX_UV]=uv; (n.mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar)
	var tape=mat(Color(.96,.95,.9),.75); tapem=tape; box(Vector3(9.9,.075,.022),Vector3(0,2.395,0),tape); box(Vector3(9.9,.05,.016),Vector3(0,1.46,0),tape)
	for s in [-1,1]: box(Vector3(.55,.015,.015),Vector3(s*5.2,2.40,0),steel); box(Vector3(.55,.015,.015),Vector3(s*5.2,1.46,0),steel)
	merge()
	# ball
	ballp=Node3D.new(); add_child(ballp); ball=MeshInstance3D.new(); var sm=SphereMesh.new(); sm.radius=.108; sm.height=.216; sm.radial_segments=28; sm.rings=14; ball.mesh=sm; bm=ShaderMaterial.new(); bm.shader=load("res://shaders/ball.gdshader"); bm.set_shader_parameter("tex",load("res://tex/ball.png")); bm.set_shader_parameter("nrm",load("res://tex/ball_n.png")); ball.material_override=bm; ballp.add_child(ball)
	# landing ring
	mark=MeshInstance3D.new(); var q=PlaneMesh.new(); q.size=Vector2(2.4,2.4); mark.mesh=q; mark_mat=ShaderMaterial.new(); mark_mat.shader=load("res://shaders/ring.gdshader"); mark.material_override=mark_mat; mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mark.visible=false; add_child(mark)
	aim=mark.duplicate(); aim.material_override=mark_mat.duplicate(); add_child(aim)
	trail=MeshInstance3D.new(); trail.mesh=ImmediateMesh.new(); trail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var tm=StandardMaterial3D.new(); tm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; tm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; tm.vertex_color_use_as_albedo=true; tm.cull_mode=BaseMaterial3D.CULL_DISABLED; tm.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; trail.material_override=tm; add_child(trail)
func merge(): # the net frame is fifty small parts: one draw for each colour instead of one for each part
	var S={}
	for c in netg.get_children():
		if not c is MeshInstance3D or c.material_override is ShaderMaterial: continue
		var m:StandardMaterial3D=c.material_override; var id=m.get_instance_id() if m in [padm,tapem,steelm] else m.albedo_color.to_html()
		if not S.has(id): var st=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); S[id]=[st,m]
		S[id][0].append_from(c.mesh,0,c.transform); c.free()
	for id in S: var i=MeshInstance3D.new(); i.mesh=S[id][0].commit(); i.material_override=S[id][1]; netg.add_child(i)
func size_to(net:float,hw:float): # lower net or narrower court: the whole net frame follows
	netg.scale=Vector3(1.0 if hw>4.4 else (hw+.95)/5.45,net/2.43,1.0)
func hit_net(p:Vector3,v:float): shake=clampf(v/14.0,0.25,1.0); net_mat.set_shader_parameter("at",Vector2(p.x,p.y-1.93))
func tick(dt:float,cam:Camera3D,speed:float):
	hue+=dt*.8; shake*=exp(-2.6*dt); net_mat.set_shader_parameter("shake",shake)
	tr_pts.push_front(ballp.position); if tr_pts.size()>14: tr_pts.pop_back()
	var im:ImmediateMesh=trail.mesh; im.clear_surfaces(); var a=clampf((speed-10.0)/10.0,0,1)
	if a>0.02 and tr_pts.size()>3 and cam:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in tr_pts.size():
			var p:Vector3=tr_pts[i]; var n:Vector3=tr_pts[mini(i+1,tr_pts.size()-1)]; var d=(p-n); if d.length()<0.0001: d=Vector3.UP
			var s=d.cross(cam.global_position-p).normalized()*0.10*(1.0-float(i)/tr_pts.size()); var c=Color(trailc if not rainbow else Color.from_hsv(fmod(hue+i*.07,1.0),.75,1.0),a*0.34*(1.0-float(i)/tr_pts.size())); im.surface_set_color(c); im.surface_add_vertex(p+s); im.surface_set_color(c); im.surface_add_vertex(p-s)
		im.surface_end()
