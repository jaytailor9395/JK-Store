class_name World extends Node3D
# Govind Park common plot: ground, homes, trees, people, light for any hour of the day
var sun:DirectionalLight3D; var env:Environment; var sky:ShaderMaterial; var mats:={}; var crowd_m:=[]; var spots:=[]; var bulbs:MultiMeshInstance3D; var ex:=Vector3.ZERO; var ex_t:=Vector3.ZERO; var hour:=17.0; var night:=0.0; var tm:=0.0; var quality:=2; var lamp_mat:StandardMaterial3D; var crowd_n:=0; var bulb_mat:StandardMaterial3D
static var _noon:=12.7
func _init(h:=17.0,q:=2): hour=h; quality=q
func _ready(): build()
static func sun_pos(h:float,doy:int)->Vector2: # elevation / azimuth in degrees for Surat, Indian time
	var lat=deg_to_rad(21.2); var dec=deg_to_rad(-23.44*cos(TAU*(doy+10)/365.0)); var b=TAU*(doy-81)/364.0; var eq=9.87*sin(2*b)-7.53*cos(b)-1.5*sin(b); var sol=h+(4.0*(72.85-82.5)+eq)/60.0; var ha=deg_to_rad(15.0*(sol-12.0))
	var el=asin(sin(lat)*sin(dec)+cos(lat)*cos(dec)*cos(ha)); var az=atan2(-sin(ha),tan(dec)*cos(lat)-sin(lat)*cos(ha)); return Vector2(rad_to_deg(el),rad_to_deg(az))
static func now_hour()->float: # India time from the clock, independent of the phone's own zone
	var u=Time.get_unix_time_from_system()+19800.0; return fmod(u,86400.0)/3600.0
static func doy()->int:
	var d=Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_system()+19800)); return int((d.month-1)*30.4+d.day)
func smat(k:String,p:={})->ShaderMaterial:
	var m=ShaderMaterial.new(); m.shader=load("res://shaders/%s.gdshader"%p.get("sh","env")); m.set_shader_parameter("lm",load("res://tex/env/lm.png")); var t=p.get("t",k)
	if ResourceLoader.exists("res://tex/env/%s.png"%t): m.set_shader_parameter("tex",load("res://tex/env/%s.png"%t))
	if ResourceLoader.exists("res://tex/env/%s_n.png"%t): m.set_shader_parameter("nrm",load("res://tex/env/%s_n.png"%t))
	for i in p:
		if i not in ["sh","t"]: m.set_shader_parameter(i,p[i])
	mats[k]=m; return m
func build():
	smat("sand",{"sh":"ground"}); smat("plaster",{"grime":1.0,"nd":0.8}); smat("concrete",{"grime":.4}); smat("paver",{}); smat("facade",{"nd":1.4,"rough":.6,"spec":.4,"is_facade":1.0}); smat("bark",{}); smat("banner",{"nd":0.0,"rough":.8}); smat("metal",{"t":"white","nd":0.0,"rough":.55,"spec":.4}); mats.metal.set_shader_parameter("tex",_white())
	for k in ["leaf_neem","leaf_mango","leaf_asop"]: smat(k,{"sh":"leaf"})
	smat("cloth",{"sh":"cloth"})
	var rl=StandardMaterial3D.new(); rl.albedo_texture=load("res://tex/env/rail.png"); rl.vertex_color_use_as_albedo=true; rl.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; rl.alpha_scissor_threshold=0.35; rl.cull_mode=BaseMaterial3D.CULL_DISABLED; rl.roughness=.6; mats["rail"]=rl
	lamp_mat=StandardMaterial3D.new(); lamp_mat.albedo_color=Color(.8,.82,.85); lamp_mat.emission_enabled=true; lamp_mat.emission=Color(1,.97,.88); lamp_mat.emission_energy_multiplier=0.0; mats["lamp"]=lamp_mat
	for k in ["paver","concrete","plaster","facade","bark","banner","metal","rail","cloth","sand","lamp","leaf_neem","leaf_mango","leaf_asop"]:
		for r in 6:
			var p="res://res/env_%s_%d.res"%[k,r]
			if not ResourceLoader.exists(p): continue
			var m=MeshInstance3D.new(); m.mesh=load(p); m.material_override=mats[k]; add_child(m)
			if k in ["sand","paver","banner","lamp"] or r==5 or (quality<2 and k in ["metal","rail","cloth"]) or (quality<1 and r!=4): m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/env.json")); spots=J.spots
	env=Environment.new(); env.background_mode=Environment.BG_SKY; var s=Sky.new(); sky=ShaderMaterial.new(); sky.shader=load("res://shaders/sky.gdshader"); sky.set_shader_parameter("cl",load("res://tex/env/cloud.png")); s.sky_material=sky; s.radiance_size=Sky.RADIANCE_SIZE_64 if quality<1 else Sky.RADIANCE_SIZE_128; s.process_mode=Sky.PROCESS_MODE_QUALITY; env.sky=s
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC; env.tonemap_white=4.0; env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; env.adjustment_enabled=true; env.adjustment_contrast=1.06; env.adjustment_saturation=1.08; env.fog_enabled=true; env.fog_density=0.0014; env.fog_sky_affect=0.0
	if quality>0: env.glow_enabled=true; env.glow_intensity=.35; env.glow_bloom=.0; env.glow_hdr_threshold=1.5
	var we=WorldEnvironment.new(); we.environment=env; add_child(we)
	sun=DirectionalLight3D.new(); sun.shadow_enabled=quality>=0; sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if quality>1 else DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance=44; sun.directional_shadow_split_1=.36; sun.shadow_blur=1.2; sun.shadow_bias=.04; sun.shadow_normal_bias=1.2; add_child(sun)
	lights(J); crowd(); apply_time(hour)
func _white()->ImageTexture:
	var i=Image.create(4,4,false,Image.FORMAT_RGB8); i.fill(Color.WHITE); return ImageTexture.create_from_image(i)
var spotsl:=[]
func lights(J:Dictionary):
	for l in J.lamps:
		var s=SpotLight3D.new(); s.position=Vector3(l[0],l[1],l[2]); add_child(s); s.look_at(Vector3(l[0]*-.10,0,l[2]*.30)); s.spot_angle=56; s.spot_range=40; s.spot_attenuation=.7; s.spot_angle_attenuation=.8; s.light_color=Color(1,.96,.88); s.light_specular=.5; s.shadow_enabled=quality>1 and spotsl.size() in [0,3]; s.shadow_blur=1.4; s.shadow_bias=.12; s.shadow_normal_bias=2.5; s.visible=false; spotsl.append(s)
	var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_colors=true; var sp=SphereMesh.new(); sp.radius=.05; sp.height=.1; sp.radial_segments=8; sp.rings=4; mm.mesh=sp; mm.instance_count=J.bulbs.size()
	var C=[Color(1,.72,.32),Color(1,.42,.30),Color(.5,.85,.75),Color(1,.85,.55)]
	for i in J.bulbs.size(): mm.set_instance_transform(i,Transform3D(Basis(),Vector3(J.bulbs[i][0],J.bulbs[i][1]-.05,J.bulbs[i][2]))); mm.set_instance_color(i,C[i%4])
	bulb_mat=StandardMaterial3D.new(); bulb_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; bulb_mat.vertex_color_use_as_albedo=true; bulbs=MultiMeshInstance3D.new(); bulbs.multimesh=mm; bulbs.material_override=bulb_mat; bulbs.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(bulbs)
func apply_time(h:float):
	hour=h; var p=sun_pos(h,doy()); var el=p.x; var az=deg_to_rad(p.y)
	# north is the far side of the court, east is to the right
	var day=smoothstep(-4.0,9.0,el); var gold=smoothstep(26.0,3.0,el)*smoothstep(-6.0,1.0,el); night=1.0-smoothstep(-5.0,5.0,el); var e=deg_to_rad(clampf(el*1.1,31.0,62.0)); var a=az
	var d=Vector3(sin(a)*cos(e),sin(e),-cos(a)*cos(e)).normalized(); sun.look_at_from_position(d*30,Vector3.ZERO); sun.light_color=Color(1,.955,.88).lerp(Color(1,.74,.48),gold); sun.light_energy=lerpf(0.0,1.75,day)*lerpf(1.0,.95,gold)+night*.05
	if night>.6: sun.look_at_from_position(Vector3(-8,20,9),Vector3.ZERO); sun.light_color=Color(.55,.65,.95); sun.light_energy=.10
	sun.visible=true; sun.shadow_enabled=night<.6
	var top=Color(.16,.34,.66).lerp(Color(.20,.27,.50),gold).lerp(Color(.012,.020,.055),night); var hor=Color(.66,.76,.86).lerp(Color(.95,.72,.54),gold).lerp(Color(.055,.065,.11),night); var S={"top":top,"hor":hor,"gnd":Color(.50,.42,.33).lerp(Color(.42,.30,.22),gold).lerp(Color(.03,.03,.035),night),"sun_col":sun.light_color,"cloud_lit":Color(1,.99,.96).lerp(Color(1,.74,.52),gold).lerp(Color(.09,.10,.15),night),"cloud_dark":Color(.70,.74,.80).lerp(Color(.55,.42,.46),gold).lerp(Color(.03,.035,.06),night),"sun_dir":d,"cover":.42,"stars":night,"glow":day}
	for k in S: sky.set_shader_parameter(k,S[k])
	env.ambient_light_energy=lerpf(1.2,2.05,gold)*lerpf(1.0,3.2,night); env.tonemap_exposure=lerpf(1.02,1.16,gold)*lerpf(1.0,1.1,night); env.fog_light_color=hor; env.fog_light_energy=lerpf(.9,.6,night)
	for s in spotsl: s.visible=night>.25; s.light_energy=lerpf(0.0,3.5 if quality>1 else 4.9,night)
	lamp_mat.emission_energy_multiplier=lerpf(.2,9.0,night); bulb_mat.albedo_color=Color(1,1,1)*lerpf(.9,3.2,night); mats.facade.set_shader_parameter("night",night)
func crowd():
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/crowd.json")); var n=J.c.size(); var by=[]; by.resize(n)
	for i in n: by[i]=[]
	var r=RandomNumberGenerator.new(); r.seed=77; var keep=[.35,.7,1.0][clampi(quality,0,2)]
	for s in spots:
		if r.randf()>keep: continue
		var k=r.randi()%n
		if J.c[k].kid and s[4]<2 and r.randf()<.5: k=r.randi()%8
		by[k].append(s); crowd_n+=1
	for i in n:
		if by[i].is_empty(): continue
		var c=J.c[i]; var nv=int(c.n); var f=FileAccess.open("res://res/c%d.bin"%i,FileAccess.READ); var a=[]; a.resize(Mesh.ARRAY_MAX); var p=f.get_buffer(nv*12).to_float32_array(); var q=f.get_buffer(nv*12).to_float32_array(); var u=f.get_buffer(nv*8).to_float32_array(); var ix=f.get_buffer(int(c.i)*4).to_int32_array(); var P=PackedVector3Array(); var N=PackedVector3Array(); var U=PackedVector2Array()
		for j in nv: P.append(Vector3(p[j*3],p[j*3+1],p[j*3+2])); N.append(Vector3(q[j*3],q[j*3+1],q[j*3+2])); U.append(Vector2(u[j*2],u[j*2+1]))
		a[Mesh.ARRAY_VERTEX]=P; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_INDEX]=ix; var m=ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); m.custom_aabb=AABB(Vector3(-1,-.1,-1),Vector3(2,2.7,2))
		var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/crowd.gdshader"); var fr=int(J.fr)*3; var im=Image.create_from_data(nv,fr,false,Image.FORMAT_RGBAH,FileAccess.get_file_as_bytes("res://res/c%d_p.bin"%i)); mt.set_shader_parameter("vp",ImageTexture.create_from_image(im)); mt.set_shader_parameter("vn",load("res://tex/crowd/c%d_n.png"%i)); mt.set_shader_parameter("tex",load("res://tex/crowd/c%d.png"%i)); mt.set_shader_parameter("fr",float(J.fr)); mt.set_shader_parameter("fps",float(J.fps)); crowd_m.append(mt)
		var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.mesh=m; mm.instance_count=by[i].size()
		for j in by[i].size():
			var s=by[i][j]; var sc=r.randf_range(.94,1.05); mm.set_instance_transform(j,Transform3D(Basis(Vector3.UP,s[3]+r.randf_range(-.25,.25)).scaled(Vector3.ONE*sc),Vector3(s[0],s[1],s[2]))); mm.set_instance_custom_data(j,Color(r.randf(),s[4],r.randf_range(.12,.95),r.randf()))
		var mi=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	var bm=MultiMesh.new(); bm.transform_format=MultiMesh.TRANSFORM_3D; var q=PlaneMesh.new(); q.size=Vector2(1.05,.8); bm.mesh=q; var al=[]
	for i in n:
		for s in by[i]: al.append(s)
	bm.instance_count=al.size()
	for i in al.size(): bm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,al[i][3]),Vector3(al[i][0],al[i][1]+.022,al[i][2])))
	var bs=StandardMaterial3D.new(); bs.albedo_texture=load("res://tex/blob.png"); bs.albedo_color=Color(1,1,1,.62); bs.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; bs.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; var bi=MultiMeshInstance3D.new(); bi.multimesh=bm; bi.material_override=bs; bi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(bi)
func excite(home:float,away:float): ex_t=Vector3(maxf(ex_t.x,home),maxf(ex_t.y,away),maxf(ex_t.z,(home+away)*.5))
func _process(dt:float):
	tm+=dt; ex=ex.lerp(ex_t,1.0-exp(-5.0*dt)); ex_t=ex_t.lerp(Vector3(.16,.13,.05),1.0-exp(-.55*dt))
	for m in crowd_m: m.set_shader_parameter("ex",Vector4(ex.x,ex.y,ex.z,0)); m.set_shader_parameter("tm",tm)
