class_name Drill extends Control
# Practice against a target: ten balls, points for how close, best score kept
signal done(again:bool)
var sim:Sim; var mv:MatchView; var hud:Hud; var sfx:Sfx; var kind:="serve"; var n:=0; var pts:=0; var ring:MeshInstance3D; var goal:=Vector2.ZERO; var wait:=-1.0; var fb:Font; var fm:Font; var card:Control; var last:=""; var last_t:=0.0; var got:=false; const N:=10
func begin(k:String,s:Sim,m:MatchView,h:Hud,sf:Sfx):
	kind=k; sim=s; mv=m; hud=h; sfx=sf; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; fb=UiFont.f(800); fm=UiFont.f(700); mv.replays=false; hud.tut=true; sim.tut=true; sim.skill=[.9,.6]; mv.event.connect(on_ev); mv.stepped.connect(tick)
	ring=MeshInstance3D.new(); ring.mesh=mv.court.mark.mesh; ring.material_override=mv.court.mark_mat.duplicate(); ring.material_override.set_shader_parameter("col",Color(1,.8,.2)); ring.material_override.set_shader_parameter("k",.35); ring.material_override.set_shader_parameter("a",1.0); mv.add_child(ring); ring.scale=Vector3.ONE*1.1; sim.no_block=kind=="smash"
	var bm=MeshInstance3D.new(); var cm=CylinderMesh.new(); cm.top_radius=.62; cm.bottom_radius=.62; cm.height=1.6; cm.cap_top=false; cm.cap_bottom=false; bm.mesh=cm; bm.position.y=.8; var mt=StandardMaterial3D.new(); mt.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; mt.cull_mode=BaseMaterial3D.CULL_DISABLED; mt.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; var g=Gradient.new(); g.set_color(0,Color(1,.75,.15,0)); g.set_color(1,Color(1,.75,.15,.62)); var gt=GradientTexture2D.new(); gt.gradient=g; gt.fill_from=Vector2(0,0); gt.fill_to=Vector2(0,.5); mt.albedo_texture=gt; bm.material_override=mt; bm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ring.add_child(bm)
	var b=UI.btn(Txt.t("back"),func(): done.emit(false),24,Color(.035,.075,.11,.85)); b.anchor_left=1; b.anchor_right=1; b.offset_left=-150; b.offset_right=-24; b.offset_top=20; b.offset_bottom=72; add_child(b); feed()
func feed():
	wait=-1.0; got=false
	for p in sim.pl: p.act=""; p.busy=0.0; p.t_jump=-1.0; p.y=0.0; p.vy=0.0; p.lunge_t=0.0; p.fast=1.0; p.react=0.0; p.vel=Vector2.ZERO; p.pos=sim.base_pos(p.i,{"serve":"serve","smash":"att","recv":"recv","block":"def"}[kind] if p.team==0 else ("att" if kind=="block" else "def")); p.tgt=p.pos
	sim.plan={}; sim.attack={}; sim.blockers=[]; sim.touches=0; sim.held=-1; sim.me.clear(); sim.me.charge_t=-1.0; sim.rally_len=0; sim.idle_team=1; sim.poss=0; sim.netted=false; ring.visible=kind in ["serve","smash","recv"]
	match kind:
		"serve": sim.serving=0; sim.to_setup(); goal=Vector2(randf_range(-3.6,3.6),-randf_range(3.6,8.2))
		"smash":
			goal=Vector2(randf_range(-3.6,3.6),-randf_range(3.4,8.2)); var st=setter(0); sim.ph=Sim.RALLY; sim.last_team=0; sim.touches=2; sim.poss=0; var q=sim.pl[st]; q.pos=Vector2(.7,1.1); q.tgt=q.pos; sim.last_p=st; sim.last_kind="set"; sim.bp=Vector3(.7,2.25,1.0); sim.do_set(q,.95,"set",sim.bp)
		"recv":
			goal=Vector2(.7,1.15); sim.serving=1; sim.server=sim.rot[1][0]; sim.ph=Sim.RALLY; sim.last_team=1; sim.last_p=sim.server; sim.last_kind="serve"; sim.bp=Vector3(randf_range(-2.5,2.5),2.6,-8.6); sim.launch(sim.clear_net(sim.bp,Vector3(randf_range(-3.2,3.2),.1,randf_range(5.0,8.2)),randf_range(1.05,1.45),.25)); sim.assign(0)
		"block":
			var st=setter(1); sim.ph=Sim.RALLY; sim.last_team=1; sim.touches=2; sim.poss=1; sim.idle_team=-1; var q=sim.pl[st]; q.pos=Vector2(-.7,-1.1); q.tgt=q.pos; sim.last_p=st; sim.last_kind="set"; sim.bp=Vector3(-.7,2.25,-1.0); sim.do_set(q,.95,"set",sim.bp)
	ring.position=Vector3(goal.x,.03,goal.y)
	for k in ["cur","prev"]: mv.set(k,mv.snap())
	for an in mv.anims: an.c="_"
func setter(tm:int)->int:
	for i in sim.on[tm]: if sim.pl[i].role=="S": return i
	return sim.on[tm][0]
func score(v:int,why:=""):
	if got: return
	got=true; pts+=v; n+=1; last="+%d"%v if v>0 else (why if why!="" else "0"); last_t=1.4; wait=sim.t+1.5; hud.pop(last,Style.good() if v>=6 else Color("ffd34d") if v>0 else Style.bad(),Vector3(goal.x,1.2,goal.y) if ring.visible else mv.court.ballp.position,52); sfx.one(sfx.ui,"perfect" if v>=8 else "good" if v>0 else "ui",-8)
	if v>=8: sfx.cr("cheer_mid",-6)
func near(p:Vector3)->int: var d=Vector2(p.x,p.z).distance_to(goal); return 10 if d<.7 else 7 if d<1.4 else 4 if d<2.4 else 2
func on_ev(e:Dictionary):
	match e.e:
		"floor":
			if kind in ["serve","smash"]: score(near(e.pos) if e["in"] and e.pos.z<0 else 0,Txt.t("out") if e.pos.z<0 else Txt.t("net"))
			elif kind=="block": score(10 if sim.last_kind=="block" and e.pos.z<0 else 5 if sim.last_kind=="block" else 0)
			else: score(0)
		"hit":
			if kind=="recv" and e.p<6 and not got: goal=Vector2(.7,1.15); score(clampi(roundi(e.get("q",0.0)*10.0),1,10))
			elif kind=="block" and e.kind=="block": score(10 if e.get("stuff",false) else 6)
		"fed":
			if not got: score(0)
func tick():
	if wait>0.0 and sim.t>wait:
		if n>=N: finish()
		else: feed()
	elif wait<0.0 and sim.ph==Sim.DEAD and not got: score(0)
	hud.focus=""
func finish():
	wait=-1.0; mv.paused=true; hud.visible=false; var nr=Prog.record("d_"+kind,pts); var x=pts/2; Prog.P().xp+=x; Prog.season(); Prog.P().season.xp+=x; if pts>=70: Prog.trophy("drill")
	Prog.settle(); Cfg.save(); card=UI.panel(); add_child(card); card.set_anchors_and_offsets_preset(PRESET_CENTER); card.offset_left=-330; card.offset_right=330; card.offset_top=-150; card.offset_bottom=150; var v=VBoxContainer.new(); v.add_theme_constant_override("separation",14); card.add_child(v)
	for a in [["%d / 100"%pts,56,UI.AMB],[Txt.p("નવો રેકોર્ડ!","नया रिकॉर्ड!") if nr else "%s: %d"%[Txt.p("તમારો રેકોર્ડ","आपका रिकॉर्ड"),int(Prog.P().rec.get("d_"+kind,pts))],26,UI.WHITE],["XP +%d"%x,22,Color(1,1,1,.75)]]: var l=UI.lab(a[0],a[1],a[2],800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",18); v.add_child(h); sfx.cr("cheer_big" if pts>=60 else "cheer_mid",-4); var a2=UI.btn(Txt.t("again"),func(): done.emit(true),28,UI.RED); a2.custom_minimum_size=Vector2(250,66); h.add_child(a2); var b=UI.btn(Txt.t("back"),func(): done.emit(false),26); b.custom_minimum_size=Vector2(200,66); h.add_child(b)
func _process(dt:float): last_t-=dt; queue_redraw()
func _draw():
	if card or not sim: return
	var a={"serve":Txt.p("સર્વ નું નિશાન","सर्व का निशाना"),"smash":Txt.p("સ્મેશ નું નિશાન","स्मैश का निशाना"),"recv":Txt.p("રિસીવ","रिसीव"),"block":Txt.p("બ્લોક નો સમય","ब्लॉक का समय")}[kind]; var c=size.x/2; draw_style_box(UI.sb(Color(.03,.07,.10,.86),18,0,1,Color(1,1,1,.14)),Rect2(c-230,14,460,76)); T(Vector2(c,46),a,27,UI.AMB,fb); T(Vector2(c-110,78),"%d / %d"%[mini(n+1,N),N],24,Color.WHITE,fm); T(Vector2(c+110,78),"%s %d"%[Txt.p("ગુણ","अंक"),pts],24,Color.WHITE,fm)
func T(p:Vector2,s:String,z:int,c:Color,f:Font): draw_string(f,p-Vector2(f.get_string_size(s,0,-1,z).x*.5,0),s,0,-1,z,c)
