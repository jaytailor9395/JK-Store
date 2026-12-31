class_name Crew extends Node3D
# The press around the court: photographers, television cameras, line cameras, the doctor, the big screen
const SPOT=[[0,-7.55,-11.0],[1,7.7,-11.1],[2,-7.95,2.3],[3,7.95,-2.2],[0,7.75,11.3],[1,-7.75,11.5]] # outside the court and its free zone, just inside the boards
var world:World; var mats:=[]; var tm:=0.0; var doc:Athlete; var bag:MeshInstance3D; var fl:=[]; var fq:=0.0; var clap:=0.0; var clap_t:=0.0; var led:Led; var m; var doc_home:=Vector3(7.35,0,2.5)
func _ready():
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/crew.json")); var M={}; var q=world.quality; var n=[3,5,6][clampi(q,0,2)]
	for k in n:
		var s=SPOT[k]; var i=int(s[0]); if not M.has(i): M[i]=mesh(i,J.c[i])
		var p=Vector3(s[1],0,s[2]); var ry=atan2(-p.x*.9,-p.z*.62+(0.0 if absf(p.z)>8 else p.z*.3)); var g=Node3D.new(); g.position=p; g.rotation.y=ry; add_child(g)
		var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/crew.gdshader"); mt.set_shader_parameter("vp",M[i][1]); mt.set_shader_parameter("vn",load("res://tex/crowd/w%d_n.png"%i)); mt.set_shader_parameter("tex",load("res://tex/crowd/w%d.png"%i)); mt.set_shader_parameter("fr",float(J.fr)); mt.set_shader_parameter("fps",float(J.fps)); mt.set_shader_parameter("off",k*6.3); mt.set_shader_parameter("vest",Color("ff7a1a") if i<2 else Color("c6e22a")); mats.append(mt)
		var mi=MeshInstance3D.new(); mi.mesh=M[i][0]; mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q>1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(mi)
		if i<2: Prop.dslr(g,Vector3(-.02,1.19 if i==0 else 1.60,.29 if i==0 else .27),0.0,k%2==0); fl.append(flash(g,Vector3(-.02,1.32 if i==0 else 1.73,.36)))
		else: Prop.tvcam(g)
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]: Prop.linecam(self,Vector3(x*5.95,0,z*10.15),atan2(-x*.35,-z))
	doc=Athlete.new(); add_child(doc); doc.setup_coach(3); doc.position=doc_home; doc.rotation.y=-PI/2; doc.ap.play("idle"); bag=Prop.kit(self,doc_home+Vector3(.1,0,.42)); if q<1: doc.visible=false
	led=Led.new(); led.crew=self; add_child(led)
func mesh(i:int,c:Dictionary)->Array:
	var nv=int(c.n); var f=FileAccess.open("res://res/w%d.bin"%i,FileAccess.READ); var a=[]; a.resize(Mesh.ARRAY_MAX); var p=f.get_buffer(nv*12).to_float32_array(); var q=f.get_buffer(nv*12).to_float32_array(); var u=f.get_buffer(nv*8).to_float32_array(); var v=f.get_buffer(nv*4).to_float32_array(); var ix=f.get_buffer(int(c.i)*4).to_int32_array(); var P=PackedVector3Array(); var N=PackedVector3Array(); var U=PackedVector2Array(); var C=PackedColorArray()
	for j in nv: P.append(Vector3(p[j*3],p[j*3+1],p[j*3+2])); N.append(Vector3(q[j*3],q[j*3+1],q[j*3+2])); U.append(Vector2(u[j*2],u[j*2+1])); C.append(Color(v[j],0,0))
	a[Mesh.ARRAY_VERTEX]=P; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_COLOR]=C; a[Mesh.ARRAY_INDEX]=ix; var me=ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); me.custom_aabb=AABB(Vector3(-1,-.1,-1),Vector3(2,2.7,2)); return [me,ImageTexture.create_from_image(Image.create_from_data(nv,40,false,Image.FORMAT_RGBAH,FileAccess.get_file_as_bytes("res://res/w%d_p.bin"%i)))]
func flash(g:Node3D,p:Vector3)->MeshInstance3D:
	var i=MeshInstance3D.new(); var q=QuadMesh.new(); q.size=Vector2(1.5,1.5); i.mesh=q; var t=StandardMaterial3D.new(); var gr=Gradient.new(); gr.set_color(0,Color(1,1,1,1)); gr.set_color(1,Color(1,1,1,0)); gr.add_point(.18,Color(.9,.95,1,.55)); var tx=GradientTexture2D.new(); tx.gradient=gr; tx.fill=GradientTexture2D.FILL_RADIAL; tx.fill_from=Vector2(.5,.5); tx.fill_to=Vector2(1,.5); t.albedo_texture=tx; t.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; t.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; t.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; t.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED; i.material_override=t; i.position=p; i.visible=false; i.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(i); return i
func shoot(n:=4): fq=maxf(fq,n*.16) # everybody takes the picture
func cheer(): clap_t=3.0
func _process(dt:float):
	tm+=dt; clap_t-=dt; clap=move_toward(clap,1.0 if clap_t>0.0 else 0.0,dt*3.0); fq-=dt
	for i in mats.size(): mats[i].set_shader_parameter("tm",tm); mats[i].set_shader_parameter("clap",0.0 if i%3==2 else 0.0)
	for f in fl:
		if f.visible: f.visible=false
		elif randf()<(.16 if fq>0.0 else .0022): f.visible=true; f.scale=Vector3.ONE*randf_range(.7,1.25)
