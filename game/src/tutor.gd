class_name Tutor extends Control
# Two-minute training: one skill at a time. The first try freezes at the right moment, the second is in real time.
signal done(play:bool)
var sim:Sim; var mv:MatchView; var hud:Hud; var sfx:Sfx; var step:=0; var tryn:=0; var wait_k:=""; var fin_t:=-1.0; var fin_ok:=false; var note:=""; var note_t:=0.0; var ring:MeshInstance3D; var goal:=Vector2.ZERO; var goals:=0; var fb:Font; var fm:Font; var card:Control; var tapped:=false; var good:=false; var diver:=-1
const N:=8
func begin(s:Sim,m:MatchView,h:Hud,sf:Sfx):
	sim=s; mv=m; hud=h; sfx=sf; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; fb=UiFont.f(800); fm=UiFont.f(700); mv.replays=false; hud.tut=true; sim.tut=true; sim.skill=[.8,.5]
	mv.event.connect(on_ev); mv.stepped.connect(tick)
	ring=MeshInstance3D.new(); ring.mesh=mv.court.mark.mesh; ring.material_override=mv.court.mark_mat.duplicate(); ring.material_override.set_shader_parameter("col",Color(1,.8,.2)); ring.material_override.set_shader_parameter("k",.25); ring.material_override.set_shader_parameter("a",1.0); mv.add_child(ring); ring.visible=false
	var b=UI.btn(Txt.t("tskip"),func(): finish(false),24,Color(.035,.075,.11,.85)); b.anchor_left=1; b.anchor_right=1; b.offset_left=-150; b.offset_right=-24; b.offset_top=20; b.offset_bottom=72; add_child(b); go(1)
func finish(play:bool):
	mv.stopped=false; Cfg.d.tut=1; Cfg.save(); done.emit(play)
func go(n:int):
	step=n; tryn=0; feed()
func home(mode:String):
	for p in sim.pl:
		p.act=""; p.busy=0.0; p.t_jump=-1.0; p.y=0.0; p.vy=0.0; p.lunge_t=0.0; p.fast=1.0; p.react=0.0; p.vel=Vector2.ZERO; p.pos=sim.base_pos(p.i,mode if p.team==0 else "def"); p.tgt=p.pos
	sim.plan={}; sim.attack={}; sim.blockers=[]; sim.touches=0; sim.held=-1; sim.tap_t=-9.0; sim.tap2=false; sim.rally_len=0; sim.free_move=false; sim.idle_team=1; sim.poss=0; sim.netted=false
func feed():
	wait_k=""; fin_t=-1.0; good=false; tapped=false; mv.stopped=false; ring.visible=false; hud.focus=""
	match step:
		1:
			home("def"); sim.ph=Sim.IDLE; sim.bp=Vector3(3.2,Sim.R,-1.6); sim.bv=Vector3.ZERO; sim.ctl=sim.rot[0][5]; sim.free_move=true; goals=0; next_goal(); hud.focus="stick"
		2:
			home("serve"); sim.serving=0; sim.to_setup(); sim.idle_team=1; hud.focus="main"
		3,4,5,8:
			home("recv"); sim.serving=1; sim.server=sim.rot[1][0]; sim.ph=Sim.RALLY; sim.last_team=1; sim.last_p=sim.server; sim.last_kind="free"; sim.bp=Vector3(randf_range(-1.5,1.5),1.6,-7.0); var to=Vector3(randf_range(-1.6,1.6),1.0,6.8)
			for i in 6: # the back row takes this one, the hitters stay free
				if sim.front(i): sim.pl[i].busy=sim.t+1.6
			sim.launch(sim.solve(sim.bp,to,1.75)); sim.assign(0)
		6:
			home("def"); sim.ph=Sim.RALLY; sim.last_team=1; sim.touches=2; sim.poss=1; sim.idle_team=-1; var st=-1
			for i in range(6,12):
				if sim.pl[i].role=="S": st=i
			for i in range(6,12): sim.pl[i].pos=sim.base_pos(i,"att"); sim.pl[i].tgt=sim.pl[i].pos
			sim.last_p=st; sim.last_kind="set"; sim.bp=Vector3(sim.pl[st].pos.x,2.25,-1.0); sim.do_set(sim.pl[st],.95,"set",sim.bp)
		7:
			home("def"); sim.ph=Sim.RALLY; sim.last_team=1; sim.last_p=6; sim.last_kind="free"; diver=sim.rot[0][5]; sim.ctl=diver; var d=sim.pl[diver]; d.pos=Vector2(0,6.4); d.tgt=d.pos
			for i in 6:
				if i!=diver: sim.pl[i].busy=sim.t+9.0
			var sx=1.0 if tryn%2==0 else -1.0; sim.bp=Vector3(0,2.0,-5.5); sim.launch(sim.solve(sim.bp,Vector3(sx*2.25,.15,6.0),1.55)); sim.plan={"p":diver,"type":"none","tc":sim.land_t+9.0,"pc":sim.land,"stand":d.pos,"team":0}
	for k in ["cur","prev"]: mv.set(k,mv.snap())
	for an in mv.anims: an.c="_"
func next_goal(): goal=[Vector2(-2.6,3.4),Vector2(2.8,5.2)][goals%2]; ring.visible=true; ring.position=Vector3(goal.x,.03,goal.y)
func say(k:String,t:=1.4): note=Txt.t(k); note_t=t
func want()->Dictionary: # the press this step is teaching right now: moment and button
	if step==6:
		if sim.attack.has("tc") and not sim.attack.get("done",false) and sim.blockers.size() and sim.tap_t<0: return {"t":sim.attack.tc-0.27,"b":"main"}
	elif step==7:
		if sim.ph==Sim.RALLY and not sim.pl[diver].down() and sim.plan.get("type","")=="none": return {"t":sim.land_t-0.46,"b":"second"}
	elif step in [3,4,5,8] and sim.ph==Sim.RALLY and sim.plan.get("p",-1)==sim.ctl and sim.plan.get("type","none")!="none" and sim.tap_t<0:
		var ty=sim.plan.type; var k={"bump":3,"dig":3,"set":4,"spike":5}.get(ty,0)
		if k>0: return {"t":sim.plan.tc-0.006,"b":"second" if step==8 and ty=="spike" else "main","k":k}
	return {}
func tick(): # after every rules step
	if step==1:
		var p=sim.pl[sim.ctl]; p.tgt=p.pos
		if p.pos.distance_to(goal)<.75: goals+=1; sfx.one(sfx.ui,"good",-9); if goals>=2: go(2) 
		else: next_goal()
		return
	var w=want()
	if w.has("k") and step in [3,4,5]: step=maxi(step,w.k)
	if not w.is_empty():
		hud.focus=w.b if (tryn==0 or w.t-sim.t<.5) else ""
		if tryn==0 and sim.t>=w.t and not mv.stopped: mv.stopped=true; say("now",99.0)
	elif step!=2: hud.focus=""
	if fin_t>0 and sim.t>=fin_t: next()
func _process(dt:float):
	if not sim or card: return
	note_t-=dt; queue_redraw()
	if mv.stopped:
		var w=want()
		if w.is_empty(): mv.stopped=false; note_t=0.0 # pressed: time runs again
		elif w.b=="second" and sim.tap_t>0 and not sim.tap2: sim.tap_t=-9.0
func end(ok:bool,t:=1.0):
	if fin_t>0: return
	fin_ok=ok; fin_t=sim.t+t
func next():
	fin_t=-1.0
	if not fin_ok: say("again2"); tryn+=1; if tryn>3: tryn=0
	if not fin_ok: var s=step; step=3 if s in [3,4,5] else s; feed(); return
	sfx.one(sfx.ui,"perfect",-8); var last=step if not step in [3,4] else 5
	if step in [3,4,5,6,7] and tryn==0: # once more, without stopping the clock
		tryn=1; step=3 if last==5 else step; say("again2"); feed(); return
	if last==7: ending(); return
	go({5:8,8:6,6:7}.get(last,last+1))
func on_ev(e:Dictionary):
	match e.e:
		"fed":
			if step==2: end(e.win==0,1.2)
			elif step in [3,4,5]: end(e.win==0 and good,1.3)
			elif step==8: end(good,1.3)
			elif step==6: end(tapped,.9)
			elif step==7: end(good,.9)
		"hit":
			if e.p<6 and e.kind=="spike" and step==5: good=true
			if step==8 and e.kind in ["tip","roll"] and e.p<6: good=true
			if step==7 and e.p<6: good=true; end(true,1.1)
			if step==6 and e.kind in ["spike","tip","roll"]: end(tapped,1.1)
		"jump":
			if step==6 and e.p==sim.ctl: tapped=true
		"miss":
			if step in [3,4,5,8] and e.p<6: end(false,.8)
func ending():
	mv.stopped=false; sim.ph=Sim.IDLE; hud.visible=false; queue_redraw(); card=UI.panel(); add_child(card); card.set_anchors_and_offsets_preset(PRESET_CENTER); card.offset_left=-330; card.offset_right=330; card.offset_top=-130; card.offset_bottom=130; var v=VBoxContainer.new(); v.add_theme_constant_override("separation",22); card.add_child(v); var l=UI.lab(Txt.t("tdone"),34,UI.AMB,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",18); v.add_child(h); sfx.cr("cheer_mid",-4)
	var a=UI.btn(Txt.t("tplay"),func(): finish(true),30,UI.RED); a.custom_minimum_size=Vector2(270,70); h.add_child(a); var b=UI.btn(Txt.t("tagain"),func(): card.queue_free(); card=null; hud.visible=true; go(1),28); b.custom_minimum_size=Vector2(230,70); h.add_child(b)
func _draw():
	if not sim or card: return
	var c=size.x/2; var a=Txt.t("t%d"%step); var b=Txt.t("t%db"%step); var w=maxf(fm.get_string_size(b,0,-1,26).x,320.0)+70; draw_style_box(UI.sb(Color(.03,.07,.10,.86),20,0,1,Color(1,1,1,.14)),Rect2(c-w/2,16,w,118)); T(Vector2(c,60),a,38,UI.AMB,fb); T(Vector2(c,98),b,26,Color.WHITE,fm)
	var ord=[1,2,3,4,5,8,6,7]; var at=ord.find(step)
	for i in N: draw_circle(Vector2(c+(i-(N-1)*.5)*22,118),5.5,UI.AMB if i<=at else Color(1,1,1,.25))
	if note_t>0.0: var o=clampf(note_t*3,0,1); var pu=1.0+.05*sin(Time.get_ticks_msec()*.012); var s=int(54*pu); T(Vector2(c,size.y*.40),note,s,Color(1,.86,.3,o),fb,12)
func T(p:Vector2,s:String,z:int,c:Color,f:Font,ol:=0):
	var q=p-Vector2(f.get_string_size(s,0,-1,z).x*.5,0)
	if ol>0: draw_string_outline(f,q,s,0,-1,z,ol,Color(0,0,0,.7*c.a))
	draw_string(f,q,s,0,-1,z,c)
