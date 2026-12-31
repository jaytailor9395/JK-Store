class_name Fest extends Node3D
# The festivals of Surat on the ground: it turns on by itself on the day, and can be seen before in the JK Pass page
const F=[["uttarayan","2027-01-10","2027-01-16","ઉત્તરાયણ","उत्तरायण","આકાશ માં પતંગ, અગાસી પર થી બૂમો","आसमान में पतंगें, छतों से आवाज़ें","up"],["republic","2027-01-24","2027-01-27","પ્રજાસત્તાક દિવસ","गणतंत्र दिवस","કેસરી, સફેદ, લીલા ફુગ્ગા","केसरी, सफ़ेद, हरे गुब्बारे","star"],["holi","2027-03-20","2027-03-23","હોળી, ધુળેટી","होली, धुलेटी","દરેક પોઇન્ટ પર ગુલાલ ઊડે","हर पॉइंट पर गुलाल उड़े","mix"],["indep","2027-08-13","2027-08-16","સ્વતંત્રતા દિવસ","स्वतंत्रता दिवस","કેસરી, સફેદ, લીલા ફુગ્ગા","केसरी, सफ़ेद, हरे गुब्बारे","star"],["navratri","2027-09-30","2027-10-09","નવરાત્રિ","नवरात्रि","જીતો એટલે ગરબા, રંગીન લાઇટ, ઢોલ","जीतो तो गरबा, रंगीन लाइट, ढोल","hands"],["diwali","2027-10-26","2027-11-02","દિવાળી","दिवाली","મેદાન ફરતે દીવા, પોઇન્ટ પર ફટાકડા","मैदान के चारों ओर दीये, पॉइंट पर पटाखे","bolt"]]
static var look:="" # chosen by hand for a look
var world:World; var key:=""; var mt:ShaderMaterial; var tm:=0.0; var m
static func now()->String:
	if look!="": return look
	if OS.has_environment("FEST"): return OS.get_environment("FEST")
	var t=Prog.dkey()
	for f in F:
		if f[1]<=t and t<=f[2]: return f[0]
	return ""
static func info(k:String)->Array:
	for f in F:
		if f[0]==k: return f
	return []
func _process(dt:float):
	if key!=now(): build(now())
	tm+=dt
	if mt: mt.set_shader_parameter("tm",tm)
	if key=="navratri" and is_instance_valid(world) and world.bulb_mat: world.bulb_mat.albedo_color=Color.from_hsv(fmod(tm*.12,1.0),.55,1.0)*lerpf(1.0,3.4,world.night)
func build(k:String):
	key=k
	for c in get_children(): c.queue_free()
	mt=null; var r=RandomNumberGenerator.new(); r.seed=9; var P=[]; var C=[]; var a=Prop.new(); var mode=0.0; var pal=[Color("ff3b2a"),Color("ffc21f"),Color("1f7ae0"),Color("1fa650"),Color("e0359a"),Color("ff7a1a"),Color("8a3ad6")]
	match k:
		"uttarayan": # diamond, two spars, a small tail
			a.c(Color.WHITE); a.quad(Vector3(0,.62,0),Vector3(.52,0,0),Vector3(0,-.62,0),Vector3(-.52,0,0)); a.c(Color(.25,.18,.10)).box(Vector3(.02,1.2,.01),Vector3(0,0,.01)); a.c(Color(1,1,1)).box(Vector3(.05,.62,.005),Vector3(0,-.95,0))
			for i in [18,30,44][clampi(world.quality,0,2)]: P.append(Vector3(r.randf_range(-34,34),r.randf_range(15,33),r.randf_range(-58,-14))); C.append(pal[r.randi()%7])
		"republic","indep":
			mode=1.0; a.c(Color.WHITE).tube(Vector3(0,.0,0),Vector3(0,1.25,0),.004,.004,4,false); ball(a,Vector3(0,1.46,0),.17,.21)
			for i in 60:
				var s=world.blob_r[(i*5+3)%world.blob_r.size()]
				if s[1]<.6: P.append(Vector3(s[0],s[1]+1.15,s[2])+Vector3(sin(s[3]),0,cos(s[3]))*.18); C.append([Color("ff9933"),Color("ffffff"),Color("138808")][i%3])
		"diwali":
			mode=2.0; a.c(Color("9a4a22")).tube(Vector3.ZERO,Vector3(0,.035,0),.035,.065,10); a.c(Color("ffb52e")).tube(Vector3(0,.055,0),Vector3(0,.15,0),.018,.001,6)
			for i in 26: P.append(Vector3(-6.3+i*.504,0,-11.1)); C.append(Color.WHITE)
			for sd in [-1.0,1.0]:
				for i in 40: P.append(Vector3(sd*7.0 if absf(-10.0+i*.52)<4.6 else sd*6.9,0,-10.6+i*.54)); C.append(Color.WHITE)
	if P.is_empty(): return
	var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.use_colors=true; mm.mesh=a.st.commit(); mm.instance_count=P.size()
	for i in P.size(): mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,r.randf_range(-.5,.5)).scaled(Vector3.ONE*r.randf_range(.85,1.3)),P[i])); mm.set_instance_custom_data(i,Color(r.randf(),r.randf(),0,0)); mm.set_instance_color(i,C[i].srgb_to_linear())
	mt=ShaderMaterial.new(); mt.shader=load("res://shaders/fest.gdshader"); mt.set_shader_parameter("mode",mode); var i2=MultiMeshInstance3D.new(); i2.multimesh=mm; i2.material_override=mt; i2.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i2.extra_cull_margin=8.0; add_child(i2)
static func ball(a:Prop,c:Vector3,rx:float,ry:float):
	for i in 6:
		for j in 10:
			var f=func(u,v): return c+Vector3(sin(PI*u/6.0)*cos(TAU*v/10.0)*rx,cos(PI*u/6.0)*ry,sin(PI*u/6.0)*sin(TAU*v/10.0)*rx)
			a.quad(f.call(i,j),f.call(i+1,j),f.call(i+1,j+1),f.call(i,j+1))
static var _s:Texture2D
static func soft()->Texture2D: # a soft white puff
	if _s==null: var g=Gradient.new(); g.set_color(0,Color(1,1,1,1)); g.set_color(1,Color(1,1,1,0)); g.add_point(.5,Color(1,1,1,.5)); var t=GradientTexture2D.new(); t.gradient=g; t.fill=GradientTexture2D.FILL_RADIAL; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); _s=t
	return _s
func point(ours:bool): # what the day adds to a point
	match key:
		"holi":
			for k in 4: var p=CPUParticles3D.new(); p.position=Vector3([-8.8,8.8,-3.5,3.5][k],1.4,[-2.0,2.0,-13.2,-13.2][k]); p.amount=46; p.one_shot=true; p.lifetime=2.2; p.explosiveness=.92; p.direction=Vector3(0,1,.1); p.spread=48; p.gravity=Vector3(0,-1.1,0); p.initial_velocity_min=1.6; p.initial_velocity_max=3.8; p.damping_min=1.2; p.damping_max=1.8; p.scale_amount_min=.7; p.scale_amount_max=1.7; var q=QuadMesh.new(); q.size=Vector2(.75,.75); var t=StandardMaterial3D.new(); t.albedo_texture=soft(); t.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; t.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; t.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED; t.vertex_color_use_as_albedo=true; q.material=t; p.mesh=q; var c=[Color("ff2f8e"),Color("ffc21f"),Color("22b8ff"),Color("38d65a")][(k+randi())%4]; var g=Gradient.new(); g.set_color(0,Color(c,.62)); g.set_color(1,Color(c,0)); p.color_ramp=g; add_child(p); p.emitting=true; get_tree().create_timer(3.0).timeout.connect(p.queue_free)
		"diwali": if ours or m.mv==null: MatchView.sparks(self,5 if m.mv else 3)
		"navratri": if ours: m.sfx.cr("dhol_hit",-3)
