extends SceneTree
var list=[]; var fr=0; var out="/home/claude/g/p.png"; var cam:Camera3D
func _init():
	var a=OS.get_cmdline_user_args(); out=a[0]
	var root3=Node3D.new(); root.add_child(root3)
	root.size=Vector2i(1600,900)
	var env=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_SKY; var sk=Sky.new(); var pm=ProceduralSkyMaterial.new(); pm.sky_top_color=Color(.25,.45,.8); pm.sky_horizon_color=Color(.75,.82,.9); pm.ground_bottom_color=Color(.45,.36,.26); pm.ground_horizon_color=Color(.7,.62,.5); sk.sky_material=pm; e.sky=sk; e.tonemap_mode=Environment.TONE_MAPPER_FILMIC; e.tonemap_exposure=0.8; e.tonemap_white=3.0; e.ambient_light_sky_contribution=1.0; e.ambient_light_energy=0.55; env.environment=e; root3.add_child(env)
	var l=DirectionalLight3D.new(); l.rotation_degrees=Vector3(-42,35,0); l.light_energy=1.15; l.light_color=Color(1,.94,.84); l.shadow_enabled=true; l.directional_shadow_max_distance=30; root3.add_child(l)
	var g=MeshInstance3D.new(); var p=PlaneMesh.new(); p.size=Vector2(60,60); g.mesh=p; var gm=StandardMaterial3D.new(); gm.albedo_color=Color(.72,.55,.38); g.material_override=gm; root3.add_child(g)
	cam=Camera3D.new(); root3.add_child(cam); cam.fov=float(a[3]) if a.size()>3 else 32
	var cp=a[1].split_floats(","); var ct=a[2].split_floats(","); cam.position=Vector3(cp[0],cp[1],cp[2]); cam.look_at_from_position(cam.position,Vector3(ct[0],ct[1],ct[2]))
	var K1=[Color("0E7C86"),Color("26324A"),Color("F5A524"),Color.WHITE]; var K2=[Color("C8321A"),Color("26324A"),Color("ffffff"),Color.WHITE]
	var i=0
	for s in a.slice(4): # clip:time:x:z:yaw:head:body:jump
		var q=s.split(":"); var at=Athlete.new(); root3.add_child(at)
		if q[6][0]=="k": at.setup_coach(int(q[6].substr(1)))
		else: at.setup(q[6],int(q[5]),K1 if q[6]=="b0" else K2,str(26+i),["JAY","Dhruv","Parth","Mohit","Asli","Meet","Harshil","Sunny","Neel","Ankit","Hiren","Krish","Montu","Pratik"][i%14])
		at.position=Vector3(float(q[2]),float(q[7]) if q.size()>7 else 0.0,float(q[3])); at.rotation_degrees.y=float(q[4]); at.ap.play(q[0]); at.ap.seek(float(q[1]),true); at.ap.speed_scale=0; i+=1
func _process(_d):
	fr+=1
	if fr==9:
		root.get_texture().get_image().save_png(out); root.find_children('*','SubViewport',true,false)[0].get_texture().get_image().save_png('/home/claude/g/n.png'); quit()
	return false
