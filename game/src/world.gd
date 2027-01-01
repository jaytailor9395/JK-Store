class_name World extends Node3D
signal lit(k:float)
# Govind Park common plot: ground, homes, trees, people, light for any hour of the day
var sun:DirectionalLight3D; var env:Environment; var sky:ShaderMaterial; var mats:={}; var crowd_m:=[]; var spots:=[]; var bulbs:MultiMeshInstance3D; var ex:=Vector3.ZERO; var ex_t:=Vector3.ZERO; var hour:=17.0; var night:=0.0; var tm:=0.0; var quality:=2; var lamp_mat:StandardMaterial3D; var crowd_n:=0; var bulb_mat:StandardMaterial3D
static var _noon:=12.7
func _init(h:=17.0,q:=2): hour=h; quality=q
signal built
var soft:=false # built in small steps, one a frame, while the opening picture moves
func _ready(): build()
func rest(): if soft: await get_tree().process_frame
static func sun_pos(h:float,doy:int)->Vector2: # elevation / azimuth in degrees for Surat, Indian time
	var lat=deg_to_rad(21.2); var dec=deg_to_rad(-23.44*cos(TAU*(doy+10)/365.0)); var b=TAU*(doy-81)/364.0; var eq=9.87*sin(2*b)-7.53*cos(b)-1.5*sin(b); var sol=h+(4.0*(72.85-82.5)+eq)/60.0; var ha=deg_to_rad(15.0*(sol-12.0))
	var el=asin(sin(lat)*sin(dec)+cos(lat)*cos(dec)*cos(ha)); var az=atan2(-sin(ha),tan(dec)*cos(lat)-sin(lat)*cos(ha)); return Vector2(rad_to_deg(el),rad_to_deg(az))
static func now_hour()->float: # India time from the clock, independent of the phone's own zone
	var u=Time.get_unix_time_from_system()+Prog.skew+19800.0; return fmod(u,86400.0)/3600.0
static func doy()->int:
	var d=Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_system()+Prog.skew+19800)); return int((d.month-1)*30.4+d.day)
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
	await rest(); lamp_mat=StandardMaterial3D.new(); lamp_mat.albedo_color=Color(.8,.82,.85); lamp_mat.emission_enabled=true; lamp_mat.emission=Color(1,.97,.88); lamp_mat.emission_energy_multiplier=0.0; mats["lamp"]=lamp_mat
	for k in ["paver","concrete","plaster","facade","bark","banner","metal","rail","cloth","sand","lamp","leaf_neem","leaf_mango","leaf_asop"]:
		await rest()
		for r in 6:
			var p="res://res/env_%s_%d.res"%[k,r]
			if not ResourceLoader.exists(p): continue
			var m=MeshInstance3D.new(); m.mesh=load(p); m.material_override=mats[k]; add_child(m)
			if k in ["sand","paver","banner","lamp"] or r==5 or (quality<2 and k in ["metal","rail","cloth"]) or (quality<1 and r!=4): m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/env.json")); spots=J.spots
	await rest(); env=Environment.new(); env.background_mode=Environment.BG_SKY; var s=Sky.new(); sky=ShaderMaterial.new(); sky.shader=load("res://shaders/sky.gdshader"); sky.set_shader_parameter("cl",load("res://tex/env/cloud.png")); s.sky_material=sky; s.radiance_size=Sky.RADIANCE_SIZE_64 if quality<1 else Sky.RADIANCE_SIZE_128; s.process_mode=Sky.PROCESS_MODE_QUALITY; env.sky=s
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC; env.tonemap_white=4.0; env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; env.adjustment_enabled=true; env.adjustment_contrast=1.06; env.adjustment_saturation=1.08; env.fog_enabled=true; env.fog_density=0.0014; env.fog_sky_affect=0.0
	if quality>0: env.glow_enabled=true; env.glow_intensity=.35; env.glow_bloom=.0; env.glow_hdr_threshold=1.5
	var we=WorldEnvironment.new(); we.environment=env; add_child(we)
	sun=DirectionalLight3D.new(); sun.shadow_enabled=quality>=0; sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if quality>1 else DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance=44; sun.directional_shadow_split_1=.36; sun.shadow_blur=1.2; sun.shadow_bias=.04; sun.shadow_normal_bias=1.2; add_child(sun)
	await rest(); lights(J); await rest(); await crowd(); await rest(); apply_time(hour); soft=false; built.emit()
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
	var dim=1.0; var cov=.42; var gry=0.0; env.fog_density=.0014; env.fog_sky_affect=0.0
	match wx:
		2: dim=.42; cov=.90; gry=.55
		3: dim=.16; cov=1.25; gry=.88; env.fog_density=.0032; env.fog_sky_affect=.15
		4: dim=.20; cov=.55; gry=.92; env.fog_density=.017; env.fog_sky_affect=.92
		5: cov=.55; gry=.10
	if gry>0.0:
		var g1=Color(.60,.64,.68).lerp(Color(.62,.55,.52),gold*.6).lerp(Color(.035,.04,.055),night); var g2=Color(.78,.80,.82).lerp(Color(.88,.80,.72),gold*.4).lerp(Color(.075,.08,.10),night); S.top=S.top.lerp(g1,gry); S.hor=S.hor.lerp(g2,gry); hor=S.hor; S.cloud_lit=S.cloud_lit.lerp(Color(.80,.82,.85).lerp(Color(.10,.11,.13),night),gry); S.cloud_dark=S.cloud_dark.lerp(Color(.46,.49,.54).lerp(Color(.04,.045,.06),night),gry); S.glow=day*(1.0-gry); S.stars=night*(1.0-gry)
	S.cover=cov; sun.light_energy*=lerpf(dim,1.0,night); sun.shadow_opacity=[1.0,1.0,.55,.25,.35,1.0][wx]
	for k in S: sky.set_shader_parameter(k,S[k])
	env.ambient_light_energy=lerpf(1.2,2.05,gold)*lerpf(1.0,3.2,night); env.tonemap_exposure=lerpf(1.02,1.16,gold)*lerpf(1.0,1.1,night)*(1.0+(.16 if wx in [2,3] else 0.0)*(1.0-night)); env.fog_light_color=hor; env.fog_light_energy=lerpf(.9,.6,night)
	for s in spotsl: s.visible=night>.25; s.light_energy=lerpf(0.0,3.5 if quality>1 else 4.9,night)
	lit.emit(night); lamp_mat.emission_energy_multiplier=lerpf(.2,9.0,night); bulb_mat.albedo_color=Color(1,1,1)*lerpf(.9,3.2,night); mats.facade.set_shader_parameter("night",night)
func crowd():
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/crowd.json")); var n=J.c.size(); var by=[]; by.resize(n); var plain=[]; var sits=[]; var eats=[]; var seats=[]
	for i in n:
		by[i]=[]; var c=J.c[i]
		if i in [10,11,24]: continue # (their arms and collar are too thin for so few triangles: from close they look broken)
		if c.get("sit",false): sits.append(i)
		elif c.get("food","")!="": eats.append(i)
		else: plain.append(i)
	var r=RandomNumberGenerator.new(); r.seed=77; var keep=[.52,.78,1.0][clampi(quality,0,2)]; var r2=RandomNumberGenerator.new(); r2.seed=11
	for s in spots:
		if r.randf()>keep: continue
		s=s.duplicate(); s.append(r.randf())
		if s[1]<.1 and absf(s[0])<8.98 and absf(s[0])>8.0 and (s[2]<-5.0 and s[2]>-10.9 or s[2]>2.2 and s[2]<11.0): s[0]=signf(s[0])*8.98 # knees and shoes stay behind the boards
		var k=plain[r.randi()%plain.size()]
		if J.c[k].kid and s[4]<2 and r.randf()<.5: k=r.randi()%8
		var gr=s[1]<.1; var front=gr and (absf(s[0])<9.05 and absf(s[2])<10.2 or s[2]<-12.4 and s[2]>-13.5) # the first row has chairs; behind it people stand
		if front and r2.randf()<.74: k=sits[r2.randi()%sits.size()]; s.append(1); seats.append([s,J.c[k].kid])
		elif gr and r2.randf()<.20: k=eats[r2.randi()%eats.size()]
		by[k].append(s); crowd_n+=1
	for q in Thela.market(self): # sellers and buyers at the carts
		var k=[0,5,7,3][r2.randi()%4] if q[3]=="sell" else (eats.filter(func(e): return J.c[e].food==q[3])+eats)[0]; by[k].append([q[0],0.0,q[1],q[2],2,r2.randf()*.2])
	for i in n: by[i].sort_custom(func(a,b): return a[5]<b[5])
	for i in n:
		if by[i].is_empty(): continue
		await rest(); var c=J.c[i]; var nv=int(c.n); var m:Mesh=load("res://res/c%d%s.res"%[i,"" if quality>1 else "l"]); var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/crowd.gdshader"); var fr=int(J.fr)*3; var im=Image.create_from_data(nv,fr,false,Image.FORMAT_RGBAH,FileAccess.get_file_as_bytes("res://res/c%d_p.bin"%i)); mt.set_shader_parameter("vp",ImageTexture.create_from_image(im)); mt.set_shader_parameter("vn",load("res://tex/crowd/c%d_n.png"%i)); mt.set_shader_parameter("tex",load("res://tex/crowd/c%d.png"%i)); mt.set_shader_parameter("fr",float(J.fr)); mt.set_shader_parameter("fps",float(J.fps)); crowd_m.append(mt); var sit=c.get("sit",false)
		var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.mesh=m; mm.instance_count=by[i].size(); counts.append([mm,by[i].map(func(q): return q[5])])
		for j in by[i].size():
			var s=by[i][j]; var sc=r.randf_range(.94,1.05) if not sit else 1.0; mm.set_instance_transform(j,Transform3D(Basis(Vector3.UP,s[3]+(r.randf_range(-.25,.25) if not sit else 0.0)).scaled(Vector3.ONE*sc),Vector3(s[0],s[1],s[2]))); mm.set_instance_custom_data(j,Color(r.randf(),s[4],r.randf_range(.12,.95),r.randf()*(.49 if sit else 1.0))) # below .5: does not jump
		var mi=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.layers=2; add_child(mi)
	chairs(seats)
	await rest(); var bm=MultiMesh.new(); bm.transform_format=MultiMesh.TRANSFORM_3D; var q=PlaneMesh.new(); q.size=Vector2(1.05,.8); bm.mesh=q; var al=[]
	for i in n:
		for s in by[i]: al.append(s)
	al.sort_custom(func(a,b): return a[5]<b[5]); blob_r=al; blob_mm=bm; build_flags(al)
	bm.instance_count=al.size()
	for i in al.size(): bm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,al[i][3]),Vector3(al[i][0],al[i][1]+.022,al[i][2])))
	var bs=StandardMaterial3D.new(); bs.albedo_texture=load("res://tex/blob.png"); bs.albedo_color=Color(1,1,1,.62); bs.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; bs.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; var bi=MultiMeshInstance3D.new(); bi.multimesh=bm; bi.material_override=bs; bi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(bi)
func chairs(L:Array): # plastic chairs, the kind every society has
	if L.is_empty(): return
	var a=Prop.new(); a.c(Color.WHITE).box(Vector3(.44,.03,.42),Vector3(0,.425,-.02)).box(Vector3(.42,.36,.03),Vector3(0,.69,-.235)).box(Vector3(.44,.05,.04),Vector3(0,.88,-.24))
	for x in [-1.0,1.0]: a.box(Vector3(.035,.43,.035),Vector3(x*.20,.21,.17)).box(Vector3(.035,.88,.035),Vector3(x*.20,.44,-.235)).box(Vector3(.045,.03,.40),Vector3(x*.225,.62,-.03)).box(Vector3(.03,.20,.03),Vector3(x*.225,.52,.16))
	var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_colors=true; mm.mesh=a.st.commit(); mm.instance_count=L.size(); var C=[Color("b32318"),Color("1c4fa0"),Color("e8e6df"),Color("b32318"),Color("1f7a4a"),Color("1c4fa0")]
	for i in L.size(): var s=L[i][0]; mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,s[3]).scaled(Vector3.ONE*(.66 if L[i][1] else 1.0)),Vector3(s[0],s[1],s[2])-Vector3(sin(s[3]),0,cos(s[3]))*.05)); mm.set_instance_color(i,C[(i*7+3)%C.size()].srgb_to_linear())
	var mt=StandardMaterial3D.new(); mt.vertex_color_use_as_albedo=true; mt.roughness=.5; mt.cull_mode=BaseMaterial3D.CULL_DISABLED; var mi=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
# ---------- supporters' flags: ours in kit colours on the near side, the visitors' on theirs
var flags:=[]; var flag_m:=[]; var brollies:MultiMeshInstance3D; var fall:MeshInstance3D; var fall_m:ShaderMaterial; var wx:=0; var crowd_k:=1.0; var counts:=[]; var blob_mm:MultiMesh; var blob_r:=[]
static func flag_mesh()->ArrayMesh:
	var P=PackedVector3Array(); var N=PackedVector3Array(); var U=PackedVector2Array(); var C=PackedColorArray(); var I=PackedInt32Array()
	for k in 2: # pole
		var b=P.size(); var d=Vector3(.017,0,0) if k==0 else Vector3(0,0,.017)
		for v in [-d,d,Vector3(0,2.35,0)-d,Vector3(0,2.35,0)+d]: P.append(v); N.append(Vector3(0,0,1) if k==0 else Vector3(1,0,0)); U.append(Vector2(-1,0)); C.append(Color(1,1,1,0))
		I.append_array([b,b+1,b+2,b+1,b+3,b+2])
	var b0=P.size()
	for j in 5:
		for i in 10: P.append(Vector3(1.32*i/9.0,2.32-.88*j/4.0,0)); N.append(Vector3(0,0,1)); U.append(Vector2(i/9.0,j/4.0)); C.append(Color(1,1,1,1))
	for j in 4:
		for i in 9: var a=b0+j*10+i; I.append_array([a,a+1,a+10,a+1,a+11,a+10])
	var A=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=P; A[Mesh.ARRAY_NORMAL]=N; A[Mesh.ARRAY_TEX_UV]=U; A[Mesh.ARRAY_COLOR]=C; A[Mesh.ARRAY_INDEX]=I; var m=ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); return m
func build_flags(all:Array):
	var m=flag_mesh(); var r=RandomNumberGenerator.new(); r.seed=5
	for sd in 2:
		var g=[]
		for s in all:
			if s[4]==sd and s[1]<.6 and s[5]<.42 and s.size()<7: g.append(s)
		var want=mini(g.size(),[7,11,16][clampi(quality,0,2)]); var step=maxf(1.0,float(g.size())/maxi(want,1)); var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/flag.gdshader"); flag_m.append(mt)
		var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.mesh=m; mm.instance_count=want
		for i in want:
			var s=g[int(i*step)]; var yw=s[3]; var f=Vector3(sin(yw),0,cos(yw)); var sc=r.randf_range(.88,1.12); mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yw+r.randf_range(-.5,.5)+(PI if r.randf()<.5 else 0.0)).scaled(Vector3.ONE*sc),Vector3(s[0],s[1]+1.08,s[2])+f*.20)); mm.set_instance_custom_data(i,Color(r.randf(),r.randf(),r.randf(),1))
		var mi=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin=2.0; add_child(mi); flags.append(mi)
	set_teams(GD.home_kit(),GD.kit(GD.TEAMS[0].c)); flags[1].visible=false
func set_teams(a:Array,b:Array,away:=false):
	for i in 2:
		var k=[a,b][i]; flag_m[i].set_shader_parameter("c1",k[0]); flag_m[i].set_shader_parameter("c2",k[2] if k[2]!=Color.WHITE and k[2]!=Color("ffffff") else k[1]); flag_m[i].set_shader_parameter("c3",Color("fff4dc"))
	flags[1].visible=away; var e=Cfg.d.emb; var k0=JSON.stringify(e)
	if k0!=emb_k: # the club's own sign on our supporters' flags
		emb_k=k0
		if emb_vp and is_instance_valid(emb_vp): emb_vp.queue_free()
		var own=not (int(e.sh)==0 and int(e.sy)==0 and e.c1=="0e7c86" and e.c2=="f5a524"); flag_m[0].set_shader_parameter("useemb",1.0 if own else 0.0)
		if own: var tx=Style.emb_tex(self,e.duplicate()); emb_vp=get_child(get_child_count()-1); flag_m[0].set_shader_parameter("emb",tx)
var emb_k:=""; var emb_vp:Node
# ---------- weather: 1 clear, 2 cloud, 3 rain, 4 fog, 5 wind
static func auto_weather(h:float,rn:float)->int:
	var d=doy(); var mon=int(d/30.45)+1
	if mon>=6 and mon<=9: return 3 if rn<.45 else 2 if rn<.75 else 1
	if (mon>=12 or mon<=2) and h<9.5: return 4 if rn<.40 else 1
	if mon>=3 and mon<=5: return 5 if rn<.30 else 1
	return 2 if rn<.22 else 5 if rn<.32 else 1
func set_weather(k:int):
	wx=k; apply_time(hour)
	if fall: fall.queue_free(); fall=null; fall_m=null
	if brollies: brollies.queue_free(); brollies=null
	var wet=1.0 if k==3 else 0.0; var wn={1:1.0,2:1.2,3:1.5,4:.5,5:3.2}[k]
	mats.sand.set_shader_parameter("wet",wet)
	for m in ["paver","concrete","plaster","facade","bark"]: mats[m].set_shader_parameter("wet",wet)
	for m in ["leaf_neem","leaf_mango","leaf_asop","cloth"]: mats[m].set_shader_parameter("wind",wn)
	for m in flag_m: m.set_shader_parameter("wind",minf(wn,2.0))
	if k==3 or k==5:
		var P=PackedVector3Array(); var U=PackedVector2Array(); var C=PackedColorArray(); var I=PackedInt32Array(); var r=RandomNumberGenerator.new(); r.seed=3
		for i in ([320,700,1200][clampi(quality,0,2)] if k==3 else 110):
			var c=Color(r.randf(),r.randf(),r.randf(),r.randf()); var b=P.size()
			for u in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]: P.append(Vector3.ZERO); U.append(u); C.append(c)
			I.append_array([b,b+1,b+2,b+1,b+3,b+2])
		var A=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=P; A[Mesh.ARRAY_TEX_UV]=U; A[Mesh.ARRAY_COLOR]=C; A[Mesh.ARRAY_INDEX]=I; var am=ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A,[],{},Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS*0); am.custom_aabb=AABB(Vector3(-200,-20,-200),Vector3(400,80,400))
		fall_m=ShaderMaterial.new(); fall_m.shader=load("res://shaders/rain.gdshader"); fall_m.set_shader_parameter("mode",0.0 if k==3 else 1.0); fall_m.set_shader_parameter("col",Color(.80,.86,.94,lerpf(.52,.36,night)) if k==3 else Color(.62,.52,.30,.85)); fall=MeshInstance3D.new(); fall.mesh=am; fall.material_override=fall_m; fall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(fall)
	if k==3: umbrellas(); rain(.7,.35)
	elif rk>0.0: rain(0.0,0.0)
var rk:=0.0; var rl:=-1.0
func rain(k:float,lvl:float): # how hard it falls and how much water stands on the ground
	if absf(k-rk)<.004 and absf(lvl-rl)<.004 and k>0.0: return
	rk=k; rl=lvl; var w=smoothstep(0.0,.22,lvl); var g=mats.sand; g.set_shader_parameter("wet",w); g.set_shader_parameter("pool",lvl); g.set_shader_parameter("dropk",k)
	for m in ["paver","concrete","plaster","facade","bark"]: mats[m].set_shader_parameter("wet",w)
	if fall_m and wx==3: fall_m.set_shader_parameter("amt",lerpf(.12,1.0,k) if k>0.01 else 0.0)
func umbrellas():
	if brollies: return
	var m=ArrayMesh.new(); var P=PackedVector3Array(); var N=PackedVector3Array(); var C=PackedColorArray(); var I=PackedInt32Array(); P.append(Vector3(0,.30,0)); N.append(Vector3.UP); C.append(Color.WHITE)
	for q in 2:
		for i in 9: var a=TAU*i/8.0; var rr=[.36,.60][q]; P.append(Vector3(cos(a)*rr,[.22,.02][q]+(.05 if q==1 and i%2==1 else 0.0),sin(a)*rr)); N.append(Vector3(cos(a)*[.35,.7][q],1,sin(a)*[.35,.7][q]).normalized()); C.append(Color(1,1,1) if i%2==0 else Color(.82,.82,.82))
	for i in 8: I.append_array([0,i+1,i+2]); I.append_array([i+1,i+10,i+2,i+2,i+10,i+11])
	var A=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=P; A[Mesh.ARRAY_NORMAL]=N; A[Mesh.ARRAY_COLOR]=C; A[Mesh.ARRAY_INDEX]=I; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A)
	var L=[]
	for s in blob_r:
		if s[1]<.6 and s[5]<.75 and fmod(s[5]*97.0,1.0)<.62: L.append(s)
	var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_colors=true; mm.mesh=m; mm.instance_count=L.size(); var cs=[Color("1d2733"),Color("1d2733"),Color("7a1f2b"),Color("1f5a8a"),Color("2b6b45"),Color("c8a02a"),Color("6a3f7a")]
	for i in L.size(): var s=L[i]; var u=fmod(s[5]*313.0,1.0); mm.set_instance_transform(i,Transform3D(Basis(Vector3(1,0,0),(u-.5)*.35)*Basis(Vector3.UP,u*6.0),Vector3(s[0],s[1]+(1.80 if s.size()<7 else 1.36)+u*.08,s[2])+Vector3(sin(s[3]),0,cos(s[3]))*.10)); mm.set_instance_color(i,cs[int(u*6.99)].srgb_to_linear())
	var mt=StandardMaterial3D.new(); mt.vertex_color_use_as_albedo=true; mt.cull_mode=BaseMaterial3D.CULL_DISABLED; mt.roughness=.45; brollies=MultiMeshInstance3D.new(); brollies.multimesh=mm; brollies.material_override=mt; brollies.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(brollies)
func crowd_set(k:float): # 0..1: more people come as the match heats up, fewer in rain or at noon
	crowd_k=clampf(k,.2,1.0)
	for c in counts:
		var n=0
		for u in c[1]:
			if u<crowd_k: n+=1
		c[0].visible_instance_count=n
	var n2=0
	for s in blob_r:
		if s[5]<crowd_k: n2+=1
	blob_mm.visible_instance_count=n2
static func crowd_base(h:float,k:int)->float: return clampf((.62 if h<9.5 else .52 if h<15.5 else .84 if h<18.8 else .78)*{1:1.0,2:1.0,3:.74,4:.80,5:.95}[k],.25,1.0)
var wv:=-1.0; var wv_n:=0
func wave(_k:=1.0): # the crowd's wave: up and down, once round the ground and back
	if wv<0.0: wv=0.0; wv_n=2
func excite(home:float,away:float): ex_t=Vector3(maxf(ex_t.x,home),maxf(ex_t.y,away),maxf(ex_t.z,(home+away)*.5))
func _process(dt:float):
	if wv>=0.0:
		wv+=dt/2.6
		if wv>1.15: wv_n-=1; wv=0.0 if wv_n>0 else -1.0
	tm+=dt; ex=ex.lerp(ex_t,1.0-exp(-5.0*dt)); ex_t=ex_t.lerp(Vector3(.16,.13,.05),1.0-exp(-.55*dt))
	for m in crowd_m: m.set_shader_parameter("ex",Vector4(ex.x,ex.y,ex.z,wv)); m.set_shader_parameter("tm",tm)
	for i in flag_m.size(): flag_m[i].set_shader_parameter("ex",ex.x if i==0 else ex.y); flag_m[i].set_shader_parameter("tm",tm)
	if fall_m: fall_m.set_shader_parameter("tm",tm)
	if wx==3: mats.sand.set_shader_parameter("tm",tm)
