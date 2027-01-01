class_name MatchView extends Node3D
# Draws the simulation: bodies, ball, camera, slow motion, replays. Reads Sim, never changes the rules.
signal event(e:Dictionary)
signal finished
signal stepped
var sim:Sim; var ath:Array[Athlete]=[]; var court:Court; var cam:Camera3D; var acc:=0.0
var prev:={}; var cur:={}; var cp:=[] # contact targets per athlete
var ts:=1.0; var ts_goal:=1.0; var ts_hold:=0.0; var paused:=false; var froze:=false
var cam_mode:=1; var cam_p:=Vector3(0,5,16); var cam_t:=Vector3(0,1,0); var shake:=0.0; var fov:=50.0
var buf:=[]; var rep:=[]; var rep_i:=0.0; var rep_cam:=0; var rep_focus:=-1; var want_rep:=false; var rep_t0:=0.0; var rep_hit:=0.0
var anims:=[]; var kits:=[]; var ump:Athlete; var star:=0; var ump_act:="u_idle"; var intro:=0.0; var intro_len:=0.0
var show_marks:=true; var replays:=true; var slowmo:=1.0; var celebrate:={}
var bspin:=Vector3.ZERO
var stopped:=false # the trainer holds the moment until the player presses
var cine:=-1.0; var cine_p:=-1; var mpt:=false # match-point close-up
var hl:=[]; var rep_why:=""; var rep_sel:=0; var rep_hi:=0; var rep_land:=0; var rep_mode:=""; var rep_L:=Vector3.ZERO; var rep_a0:=0.0; var orb:=0.0; var rep_in:=true
const CAMS:=["corner","spider","orbit","line","hero","net","back"]
func setup(s:Sim,home_kit:Array,away_kit:Array,c:Court):
	sim=s; court=c; kits=[home_kit,away_kit]
	for p in sim.pl:
		ath.append(body(p)); anims.append({"c":"","t0":-1.0}); cp.append({})
	cam=Camera3D.new(); cam.fov=fov; cam.near=0.08; cam.far=400; add_child(cam); cam.make_current()
	ump=Athlete.new(); add_child(ump); ump.setup("b0",21,[Color("e9eef2"),Color("1d2733"),Color("1d2733"),Color(0,0,0,0)],"","",0.98); ump.position=Vector3(-6.15,1.32,0); ump.rotation.y=PI/2
	prev=snap(); cur=prev; blobs(); fx=Fx.new(); add_child(fx); my_end(); stash=[null,null]
	for tm in 2: # the libero waits on the side line
		if sim.lib[tm].is_empty() or sim.cnt(tm)<6: continue
		var q=Ply.new(); q.team=tm; q.body="b0" if tm==0 else "b1"
		for k in sim.lib[tm]: q.set(k,sim.lib[tm][k])
		stash[tm]=body(q); stash[tm].position=side_spot(tm); stash[tm].rotation.y=-PI/2; stash[tm].ap.play("idle")
var fx:Fx; var stash:=[null,null]; var walkers:=[]
static func lib_kit(k:Array)->Array: # the libero's shirt must be plainly another colour
	var warm=k[0].h<.17 or k[0].h>.92 or k[0].s<.25; return [Color("1d7fd6"),Color("10233a"),Color("fff4dc"),Color("ffffff")] if warm else [Color("f2b81f"),Color("2a2118"),Color("ffffff"),Color("1b1b1b")]
func side_spot(tm:int)->Vector3: return Vector3(Sim.HW+2.0,0,sim.side(tm)*Sim.HL*(.62 if tm==0 else .60))
func my_end(): flip=sim.human>=0 and sim.side(sim.human)<0.0
func walk_off(a:Athlete,tm:int,keep:bool): walkers.append({"a":a,"g":side_spot(tm)+Vector3(.3 if keep else 3.4,0,0),"keep":keep}); a.ap.play("walk",.2); a.ap.speed_scale=1.7; a.ik.lw=0.0; a.ik.rw=0.0; a.ik.look_w=0.0
func do_walkers(dt:float): # the one who leaves goes over the side line on his own feet
	for w in walkers.duplicate():
		if not is_instance_valid(w.a): walkers.erase(w); continue
		var d:Vector3=w.g-w.a.position; d.y=0.0
		if d.length()<.12:
			walkers.erase(w)
			if w.keep: w.a.ap.play("idle",.25); w.a.ap.speed_scale=1.0; w.a.rotation.y=-PI/2
			else: w.a.queue_free()
			continue
		w.a.position+=d.normalized()*minf(2.4*dt,d.length()); w.a.position.y=0.0; w.a.rotation.y=lerp_angle(w.a.rotation.y,atan2(d.x,d.z),1.0-exp(-9.0*dt))
func body(p:Ply)->Athlete:
	var a=Athlete.new(); add_child(a); a.setup(p.body,p.head,kits[p.team] if p.role!="L" else lib_kit(kits[p.team]),p.num,p.nm if p.nm!="" else p.name,p.h,p.look)
	if p.off: a.visible=false; a.ap.active=false
	return a
# ---------- coach, emotes, breaks
var coach:Athlete; var coach_i:=0; var co_clip:=""; var co_t:=0.0; var emo:={}; var brk_cam:=0.0
func add_coach(i:int): coach_i=i; coach=Athlete.new(); add_child(coach); coach.setup_coach(i); coach.position=coach_home(); coach.rotation.y=-PI/2
func coach_home()->Vector3: return Vector3(Sim.HW+2.35,0,Sim.HL*0.46*sim.side(0))
func coach_do(c:String,t:=2.6): 
	if coach: co_clip=c; co_t=t; coach.ap.play(c,0.25)
func emote(i:int,c:String):
	if i>=0 and i<ath.size(): emo[i]={"l":true,"c":c,"t":ath[i].ap.get_animation(c).length if ath[i].ap.get_animation(c).loop_mode==Animation.LOOP_NONE else 4.0}
func do_coach(dt:float):
	if not coach: return
	var goal=coach_home(); var n=sim.cnt(0)
	if sim.ph==Sim.BREAK: var a=TAU*(n+0.5)/(n+1)+PI*0.5; var g=sim.w(0,sin(a)*1.0,Sim.HL*0.55+cos(a)*1.0); goal=Vector3(g.x,0,g.y)
	var d=goal-coach.position; d.y=0.0; co_t-=dt
	if d.length()>0.12:
		var sp=minf(3.2 if d.length()>2.0 else 1.5,d.length()*3.0+0.3); coach.position+=d.normalized()*sp*dt; coach.rotation.y=lerp_angle(coach.rotation.y,atan2(d.x,d.z),1.0-exp(-8.0*dt)); var c="run" if sp>2.0 else "walk"
		if co_clip!=c: co_clip=c; coach.ap.play(c,0.2)
		return
	var lk=Vector3(0,0,0)
	if sim.ph==Sim.BREAK: var h=sim.huddle(0); lk=Vector3(h.x,0,h.y)-coach.position
	else: lk=court.ballp.position-coach.position
	coach.rotation.y=lerp_angle(coach.rotation.y,atan2(lk.x,lk.z),1.0-exp(-4.0*dt))
	if sim.ph==Sim.BREAK:
		var c=["talk","shout","talk2"][coach_i]
		if co_clip!=c: co_clip=c; coach.ap.play(c,0.3)
	elif co_t<=0.0 and not co_clip in ["idle","think"]: co_clip="idle" if randf()<.6 else "think"; coach.ap.play(co_clip,0.35)
var drama:Drama
var blob:MultiMesh; var blob_a:=.32
func blobs(): # soft contact shadow under every player and the ball
	var g=Gradient.new(); g.set_color(0,Color(0,0,0,1)); g.set_color(1,Color(0,0,0,0)); g.add_point(.45,Color(0,0,0,.55)); var tx=GradientTexture2D.new(); tx.gradient=g; tx.fill=GradientTexture2D.FILL_RADIAL; tx.fill_from=Vector2(.5,.5); tx.fill_to=Vector2(1.0,.5); tx.width=64; tx.height=64
	var m=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture=tx; m.vertex_color_use_as_albedo=true; m.disable_fog=true; m.render_priority=-1
	var q=PlaneMesh.new(); q.size=Vector2.ONE; blob=MultiMesh.new(); blob.transform_format=MultiMesh.TRANSFORM_3D; blob.use_colors=true; blob.mesh=q; blob.instance_count=ath.size()+1; var i=MultiMeshInstance3D.new(); i.multimesh=blob; i.material_override=m; i.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb=AABB(Vector3(-20,-1,-20),Vector3(40,3,40)); add_child(i)
func snap()->Dictionary:
	var a=[]
	for p in sim.pl: a.append([Vector3(p.pos.x,p.y,p.pos.y),p.yaw,p.act,p.act_t0,p.act_sp,p.vel,p.stance])
	return {"t":sim.t,"a":a,"b":sim.bp,"v":sim.bv,"h":sim.held,"cp":cp.duplicate(true),"ph":sim.ph}
func _process(dt:float):
	if not sim or not sim.pl.size(): return
	if paused:
		if not froze:
			froze=true
			for x in ath: x.ap.speed_scale=0.0
			if coach: coach.ap.speed_scale=0.0
		if free_cam: photo_cam()
		return
	if froze and coach: coach.ap.speed_scale=1.0
	froze=false
	dt=minf(dt,0.05)
	if rep_hold: return
	if rep.size()>0: do_replay(dt); near_(); return
	ts_hold-=dt
	if ts_hold<=0.0: ts_goal=1.0
	ts=lerpf(ts,ts_goal,1.0-exp(-14.0*dt)); acc+=dt*ts
	var n=0
	while acc>=Sim.DT and n<6 and not stopped:
		acc-=Sim.DT; n+=1; prev=cur
		if ghost.is_valid(): ghost.call()
		elif sim.ph!=Sim.OVER: sim.step()
		else: sim.t+=Sim.DT; sim.bounce(); sim.move_players()
		for e in sim.ev: on_ev(e)
		sim.ev.clear(); contacts(); cur=snap(); buf.append(cur); stepped.emit()
		if buf.size()>300: buf.pop_front()
	if stopped: acc=0.0; ts=0.0
	for k in emo.keys():
		emo[k].t-=dt
		if emo[k].t<=0.0: emo.erase(k)
	draw(prev,cur,clampf(acc/Sim.DT,0,1),dt*ts); do_walkers(dt*maxf(ts,.2)); do_cup(); do_coach(dt*maxf(ts,.2)); camera(dt); near_(); clear_view(); marks()
	court.tick(dt*ts,cam,sim.bv.length() if sim.ph in [Sim.RALLY,Sim.TOSS] else 0.0)
	if want_rep and rv.is_empty() and sim.ph in [Sim.DEAD,Sim.OVER] and sim.t-sim.ph_t>1.7: want_rep=false; start_replay()
	if clip_t>0.0 and sim.t>=clip_t: keep_last()
var last_clip:={}; var clip_good:=false; var wetness:=0.0
func keep_last(): # the last rally, for "watch again"; a good one also goes to the highlights
	clip_t=-1.0; last_clip=grab()
	if clip_good and not last_clip.is_empty(): clip_n+=1; event.emit({"e":"clip","c":last_clip})
func can_again()->bool: return replays and not last_clip.is_empty() and rv.is_empty() and rep.is_empty() and not (drama and drama.on)
func again():
	if rep.size()>0: start_angle(); return
	if can_again(): want_rep=false; play_clip(last_clip)
func contacts(): # where the hands should be
	var pn=sim.plan
	if not pn.is_empty() and pn.get("started",false) and pn.has("p"):
		cp[pn.p]={"pc":pn.pc if sim.t<pn.tc-0.03 else sim.bp,"tc":pn.tc,"ty":pn.type,"dv":pn.get("dv","")}
	if sim.ph==Sim.TOSS and sim.toss_info.has("c"): cp[sim.server]={"pc":sim.toss_info.c,"tc":sim.toss_info.hit,"ty":"spike"}
	for b in sim.blockers:
		var p=sim.pl[b.p]
		if p.act=="block": cp[b.p]={"pc":Vector3(clampf(sim.bp.x,p.pos.x-0.35,p.pos.x+0.35),p.reach()+p.y+0.02,-0.12*sim.side(p.team)),"tc":p.act_t0+0.62,"ty":"block"}
func on_ev(e:Dictionary):
	if drama: drama.note(e)
	match e.e:
		"hit":
			var v=e.get("v",5.0)
			if e.kind in ["spike","block"] or e.kind=="serve" and e.jump: fx.hit(e.pos,e.kind,v)
			if e.kind=="spike": shake=clampf((v-13.0)/14.0,0.1,0.6); slow(0.32 if e.get("h",false) else 0.62,0.20 if e.get("h",false) else 0.16)
			elif e.kind=="block" and e.get("stuff",false): shake=0.5; slow(0.35,0.25)
			elif e.kind=="serve" and e.jump: shake=0.2
			hl.append({"t":e.t,"p":e.p,"pos":e.pos,"k":e.kind}); if hl.size()>14: hl.pop_front()
			bspin=Vector3(randf_range(-3,3),randf_range(-3,3),randf_range(-3,3)) if not e.kind in ["spike","roll"] else Vector3(-26.0*sim.side(sim.pl[e.p].team),2,0)
		"net": court.hit_net(e.pos,e.v)
		"floor":
			if e.v>5.0: fx.land(e.pos,e.v,Color(.35,1,.62) if e["in"] else Color(1,.42,.30))
			if wetness>.35: fx.splash(e.pos,clampf(e.v/16.0,.3,1.0))
		"foul": var q=ath[e.p].position; fx.fault(Vector3(q.x,2.25,signf(q.z)*.06) if e.kind=="net" else Vector3(q.x,.12,signf(q.z)*Sim.HL))
		"sub": var o=ath[e.p]; ath[e.p]=body(sim.pl[e.p]); var sp=sim.pl[e.p].pos; ath[e.p].position=Vector3(sp.x,0,sp.y); ath[e.p].rotation=o.rotation; walk_off(o,sim.pl[e.p].team,false); anims[e.p]={"c":"_","t0":-1.0}; prev=snap(); cur=prev
		"lib":
			var o=ath[e.p]; var i=stash[e.team]
			if i==null: i=body(sim.pl[e.p])
			walkers=walkers.filter(func(w): return w.a!=i); ath[e.p]=i; stash[e.team]=o; walk_off(o,e.team,true); anims[e.p]={"c":"_","t0":-1.0}; prev=snap(); cur=prev
		"review": want_rep=false; stop_replay(); start_rv(e)
		"break": celebrate={}; want_rep=false; stop_replay(); brk_cam=0.0; if e.get("turn",false): my_end()
		"point":
			if e.get("redo",false): redo=e; event.emit(e); return
			var ld=line_d(court.ballp.position); var good=e.why in ["ace","block"] or e.rally>=9 or (ld<0.40 and e.why in ["kill","out","serve_out","tool"]) or (e.why=="kill" and randf()<0.45) or e.match_end; want_rep=replays and good and not (sim.last_call.get("type","")!="line" and e.why in ["net","foot"])
			clip_t=sim.t+0.7 if not e.get("redo",false) else -1.0; clip_good=good; clip_rally=e.rally; rep_focus=e.p; rep_why=e.why; mpt=false; ump_act="u_left" if e.win==0 else "u_right"; ump_go()
			cheer(e.win,e.p)
			if drama and not e.get("late",false) and drama.after(e): want_rep=false
		"whistle": ump_act="u_serve"; ump_go()
		"setup": celebrate={}; ts_goal=1.0; hl.clear(); my_end()
	event.emit(e)
func slow(s:float,h:float):
	if slowmo<=0.0: return
	ts_goal=lerpf(1.0,s,slowmo); ts=ts_goal; ts_hold=h
func ump_go(): ump.ap.play(ump_act,0.2); ump.ap.queue("u_idle")
func cheer(win:int,st:int):
	star=st if st>=0 and sim.pl[st].team==win else sim.on[win][0]
	for i in 12:
		var tm=sim.pl[i].team; celebrate[i]=(["fist","cheer1","cheer2","clap","fist","cheer3"][randi()%6] if tm==win else ["sad","angry","shake","idle"][randi()%4])
		if tm==win and Fest.now()=="navratri" and randf()<.7: celebrate[i]="garba"
		if i==star and tm==win and Fest.now()!="navratri": celebrate[i]=sim.pl[i].cele if ath[i].ap.has_animation(sim.pl[i].cele) else "fist"
func draw(a:Dictionary,b:Dictionary,k:float,dt:float):
	var t=lerpf(a.t,b.t,k); var bp:Vector3=a.b.lerp(b.b,k); if a.b.distance_to(b.b)>2.0: bp=b.b
	for i in ath.size():
		if not ath[i].visible: continue
		var x=ath[i]; var A=a.a[i]; var B=b.a[i]; var ps:Vector3=A[0].lerp(B[0],k); x.position=ps; x.rotation.y=lerp_angle(A[1],B[1],k) if not (B[2] in ["dive","pancake","sprawl"] and dt>0) else lerp_angle(x.rotation.y,B[1],1.0-exp(-26.0*dt))
		var an=anims[i]; var clip:String=B[2]; var ph=b.ph
		if clip!="":
			var want=(t-B[3])*B[4]
			if an.c!=clip or an.t0!=B[3]:
				x.ap.play(clip,0.09 if clip in ["block","dive","pancake","sprawl","dig","tip"] else 0.13); x.ap.seek(maxf(want,0.0)); an.c=clip; an.t0=B[3]
			x.ap.speed_scale=B[4]*(dt/maxf(get_process_delta_time(),0.0001)) if dt>0 else 0.0
			if absf(x.ap.current_animation_position-want)>0.05 and want<x.ap.current_animation_length: x.ap.seek(want)
		else:
			var v:Vector2=B[5]; var sp=v.length(); var yaw=B[1]; var f=Vector2(sin(yaw),cos(yaw)); var fw=v.dot(f); var rt=v.dot(Vector2(-f.y,f.x)); var c="idle"; var s=1.0
			if sp<0.35:
				c=B[6] if ph in [Sim.RALLY,Sim.TOSS,Sim.AIM] else "idle"
				if ph in [Sim.DEAD,Sim.OVER]: c=str(celebrate.get(i,"idle")).replace("cup","idle")
				elif ph==Sim.BREAK: c="handsin" if sim.brk.get("end",0.0)-sim.t<2.9 else "huddle"
				if emo.has(i) and not ph in [Sim.RALLY,Sim.TOSS]: c=emo[i].c
				if b.h==i: c="serve_hold"
			elif fw>=absf(rt)*0.9:
				c="sprint" if sp>4.3 else "run" if sp>2.0 else "walk"; s=sp/{"sprint":5.8,"run":3.08,"walk":1.4}[c]
			elif fw<-absf(rt)*1.1: c="back"; s=sp/1.31
			else: c="shuf_r" if rt>0 else "shuf_l"; s=sp/2.87
			if an.c!=c: x.ap.play(c,0.18); an.c=c; an.t0=-1.0; if c in ["idle","ready","netready"]: x.ap.seek(randf()*1.5)
			x.ap.speed_scale=clampf(s,0.55,1.9)*(dt/maxf(get_process_delta_time(),0.0001)) if dt>0 else 0.0
		hands(x,b.cp[i],t,B,bp,b)
		x.ik.look=bp; x.ik.look_w=move_toward(x.ik.look_w,0.9 if ph in [Sim.RALLY,Sim.TOSS,Sim.AIM] and clip!="spike" else 0.0,dt*4.0)
	if b.h>=0: # ball rests in the server's hands
		var x=ath[b.h]; var l=x.bone_pos("L Finger2"); var r=x.bone_pos("R Finger2"); var m=(l+r)*0.5; bp=m+Vector3(sin(x.rotation.y),0,cos(x.rotation.y))*0.03+Vector3.UP*0.02
	for i in ath.size():
		if not ath[i].visible: blob.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ONE*.001),Vector3(0,-3,0))); continue
		var o=ath[i].position; var hp=ath[i].bone_pos("Pelvis") if ath[i].has_method("bone_pos") else o; var h=clampf(1.0-o.y*.55,.35,1.0); var w=1.05+o.y*.5
		blob.set_instance_transform(i,Transform3D(Basis().scaled(Vector3(w,1,w)),Vector3(lerpf(o.x,hp.x,.6),.014,lerpf(o.z,hp.z,.6)))); blob.set_instance_color(i,Color(1,1,1,blob_a*h))
	var bh=clampf(1.0-bp.y*.15,.14,1.0); var bw=.34+bp.y*.05; blob.set_instance_transform(ath.size(),Transform3D(Basis().scaled(Vector3(bw,1,bw)),Vector3(bp.x,.016,bp.z))); blob.set_instance_color(ath.size(),Color(1,1,1,maxf(blob_a,.42)*bh))
	court.ballp.position=bp; court.ball.rotate(bspin.normalized() if bspin.length()>0.1 else Vector3.RIGHT,bspin.length()*dt)
	if b.v.length()<0.6 and bp.y<0.2: bspin=bspin.lerp(Vector3.ZERO,dt*3)
func hands(x:Athlete,c:Dictionary,t:float,B:Array,bp:Vector3,_s:Dictionary):
	x.ik.lw=0.0; x.ik.rw=0.0
	if c.is_empty() or B[2]=="": return
	var d=t-c.tc; var ty=c.ty; var f=Vector3(sin(B[1]),0,cos(B[1])); var r=Vector3(-f.z,0,f.x); var p:Vector3=c.pc
	if ty=="dive" and c.get("dv","")=="pancake": # flat hand slides under the ball
		var w=smoothstep(-0.20,-0.05,d)*(1.0-smoothstep(0.05,0.22,d)); x.ik.rt=Vector3(p.x,0.045,p.z)-f*0.12; x.ik.rw=w*0.9
	elif ty in ["bump","dig","dive"]:
		var w=smoothstep(-0.22,-0.04,d)*(1.0-smoothstep(0.02,0.18,d)); var o=p-Vector3.UP*0.13+f*0.10; x.ik.lt=o-r*0.035; x.ik.rt=o+r*0.035; x.ik.lw=w*0.9; x.ik.rw=w*0.9
	elif ty=="set":
		var w=smoothstep(-0.20,-0.03,d)*(1.0-smoothstep(0.02,0.14,d)); var o=p-Vector3.UP*0.11-f*0.03; x.ik.lt=o-r*0.125; x.ik.rt=o+r*0.125; x.ik.lw=w*0.9; x.ik.rw=w*0.9
	elif ty in ["spike","tip"]:
		var w=smoothstep(-0.07,-0.005,d)*(1.0-smoothstep(0.005,0.07,d)); x.ik.rt=p-f*0.13-Vector3.UP*0.13; x.ik.rw=w*0.92
	elif ty=="block":
		var w=smoothstep(-0.26,-0.08,d)*(1.0-smoothstep(0.12,0.30,d)); x.ik.lt=p-r*0.16-Vector3.UP*0.10; x.ik.rt=p+r*0.16-Vector3.UP*0.10; x.ik.lw=w*0.85; x.ik.rw=w*0.85
# ---------- camera
var rep_hold:=false # the GIF maker moves the replay by itself
var flip:=false # playing for the far side in a room: everything is seen from there
var free_cam:=false; var fc:={"yaw":0.6,"pitch":0.25,"d":6.0,"c":Vector3(0,1.3,0)} # photo mode
var view:=0; var vc:={"yaw":0.0,"pitch":.34,"d":13.0,"c":Vector3(0,1.2,0)}; var vt:=0.0; var vp_:=Vector3.ZERO; var vl_:=Vector3.ZERO
const VIEWS:=["", "photo","tv","hand","top","free"]
func set_view(i:int):
	view=posmod(i,VIEWS.size()); vt=0.0
	if view==0: cam_p=fl(Vector3(0,5,15.6)); cam_t=fl(Vector3(0,1.25,-1.4))
	elif view==5: vc.yaw=PI if flip else 0.0
func keep_in(p:Vector3)->Vector3: # the camera stays over the plot and the road, never inside a house
	if p.y<9.0: p.x=clampf(p.x,-13.2,13.2); p.z=clampf(p.z,-16.2,24.2)
	p.y=maxf(p.y,.15); return p
func view_cam(dt:float): # the same match through somebody else's eyes, from outside the lines
	vt+=dt; var b:Vector3=court.ballp.position; var s=-1.0 if flip else 1.0; var f=46.0; var p:Vector3; var l:Vector3; var ks=5.0; var foc=Vector3(b.x*.75,clampf(b.y*.72,.9,3.4),b.z*.85)
	match VIEWS[view]:
		"photo": # kneeling beyond the corner with a long lens
			var h=ath[clampi(sim.plan.get("p",sim.ctl if sim.ctl>=0 else sim.on[0][0]) if sim.ph==Sim.RALLY else star,0,11)].position; p=Vector3(-7.75,1.12+sin(vt*1.3)*.012,11.5*s); l=Vector3(h.x,1.25+h.y,h.z).lerp(foc,.35); f=24.0+clampf(8.0-p.distance_to(l)*.45,0,8); ks=4.2
		"tv": p=Vector3(-7.95,1.95,3.4*s); l=foc; f=50.0; ks=3.4
		"hand": p=Vector3(clampf(b.x*.5+5.8,3.0,7.8),1.62+sin(vt*5.2)*.018,(clampf(absf(b.z)*.35,0,3)+10.6)*s); l=foc+Vector3(sin(vt*2.1)*.05,cos(vt*2.6)*.04,0); f=46.0; ks=4.0
		"top": p=Vector3(b.x*.2,15.5,b.z*.15+7.6*s); l=Vector3(b.x*.25,0,b.z*.2+.4*s); f=48.0; ks=2.6
		"free": var q=Vector3(sin(vc.yaw)*cos(vc.pitch),sin(vc.pitch),cos(vc.yaw)*cos(vc.pitch))*vc.d; l=vc.c; p=l+q; f=46.0; ks=14.0
	p=keep_in(p)
	if vt<=dt*1.5: vp_=p; vl_=l; cam.fov=f
	vp_=vp_.lerp(p,1.0-exp(-ks*dt)); vl_=vl_.lerp(l,1.0-exp(-ks*1.3*dt)); shake*=exp(-7.0*dt); var j=Vector3(randf()-.5,randf()-.5,0)*shake*(.05 if view!=4 else .0); cam_p=vp_; cam_t=vl_; cam.look_at_from_position(vp_+j,vl_+j,Vector3.UP if absf((vp_-vl_).normalized().y)<.99 else Vector3(0,0,-s)); cam.fov=lerpf(cam.fov,f,1.0-exp(-4.0*dt))
func near_(): # nobody is looked at from inside his own body: who stands right at the lens is left out of the picture
	var p=cam.global_position
	for x in ath:
		if not is_instance_valid(x) or x.skel==null: continue
		var far_=p.y>x.position.y+2.15 or Vector2(p.x-x.position.x,p.z-x.position.z).length()>.95
		if x.skel.visible!=far_: x.skel.visible=far_
func clear_view(): # what stands in front of the camera is told to every leaf and wall
	var a=cam.global_position; var b=fc.c if paused and free_cam else cam_t; RenderingServer.global_shader_parameter_set("cut_a",a); RenderingServer.global_shader_parameter_set("cut_b",b); RenderingServer.global_shader_parameter_set("cut_k",0.0 if intro>0.0 else 2.0 if view==5 or (paused and free_cam) else 1.0)
func _exit_tree(): RenderingServer.global_shader_parameter_set("cut_k",0.0)
func fl(v:Vector3)->Vector3: return Vector3(-v.x,v.y,-v.z) if flip else v
func photo_cam(): var q=Vector3(sin(fc.yaw)*cos(fc.pitch),sin(fc.pitch),cos(fc.yaw)*cos(fc.pitch))*fc.d; var p=keep_in(fc.c+q); cam.look_at_from_position(p,fc.c,Vector3.UP); clear_view()
func camera(dt:float):
	var b=fl(court.ballp.position)
	if intro>0.0: return
	if cine>=0.0: do_cine(dt); return
	if not rv.is_empty(): do_rv(dt); return
	if drama and drama.on:
		var kz=1.0-exp(-4.0*dt); cam_p=cam_p.lerp(drama.cam_p,kz); cam_t=cam_t.lerp(drama.cam_t,1.0-exp(-6.0*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,38.0,kz); return
	if sim.ph==Sim.BREAK and sim.brk.get("turn",false) and sim.pl.any(func(p): return not p.off and p.via.size()>0): # both teams walk round the posts to the other half
		brk_cam+=dt; cam_p=cam_p.lerp(fl(Vector3(-1.6+brk_cam*.35,7.4,14.2)),1.0-exp(-1.8*dt)); cam_t=cam_t.lerp(fl(Vector3(1.6,.4,.6)),1.0-exp(-2.4*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,52.0,1.0-exp(-3*dt)); return
	if sim.ph==Sim.BREAK and sim.brk.get("kind","")=="rain": # the water, and the men who push it away
		brk_cam+=dt; var a=.5+brk_cam*.05; cam_p=cam_p.lerp(fl(Vector3(sin(a)*8.6-2.0,2.3,cos(a)*9.4+1.0)),1.0-exp(-1.6*dt)); cam_t=cam_t.lerp(fl(Vector3(-1.6,.5,1.0)),1.0-exp(-2.0*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,50.0,1.0-exp(-3*dt)); return
	if sim.ph==Sim.BREAK: # slow walk around our huddle
		brk_cam+=dt; var hc=sim.huddle(maxi(sim.human,0)); var an=(PI if flip else 0.0)+0.5+brk_cam*0.16; var hp=Vector3(hc.x,1.12,hc.y)+Vector3(cos(an),0,-sin(an))*1.35; cam_p=cam_p.lerp(hp+Vector3(sin(an)*4.0,0.9,cos(an)*4.0),1.0-exp(-3.0*dt)); cam_t=cam_t.lerp(hp,1.0-exp(-5.0*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,42.0,1.0-exp(-3*dt)); return
	if sim.ph==Sim.OVER and rep_focus>=0 and sim.t-sim.ph_t>1.3 and celebrate.size()>0: # walk around the hero of the last point
		var st=ath[star]; var an=sim.t*0.45; var hp=st.position+Vector3.UP*1.25; cam_p=cam_p.lerp(hp+Vector3(sin(an)*3.5,0.55,cos(an)*3.5),1.0-exp(-3.0*dt)); cam_t=cam_t.lerp(hp,1.0-exp(-5.0*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,40.0,1.0-exp(-3*dt)); return
	if view>0: view_cam(dt); return
	var m=[{"h":3.1,"z":12.0,"f":47.0},{"h":4.5,"z":14.3,"f":44.5},{"h":6.8,"z":17.0,"f":43.0},{"side":true}][cam_mode]
	var want:Vector3; var look:Vector3; var px=0.0
	if sim.ctl>=0: px=fl(ath[sim.ctl].position).x
	if m.has("side"): want=Vector3(13.8,5.2,clampf(b.z*0.35,-3,3)); look=Vector3(0,1.4+clampf(b.y,0,6)*0.12,b.z*0.45); m["f"]=46.0
	else:
		var sv=sim.server>=0 and sim.pl[sim.server].team==maxi(sim.human,0) and sim.ph in [Sim.AIM,Sim.TOSS]
		want=Vector3(px*0.42+b.x*0.18,m.h+clampf(b.y-4.0,0,4)*0.12,m.z-(9.0-Sim.HL)*1.15+(1.6 if sv else 0.0)); look=Vector3(px*0.24+b.x*0.30,1.25+clampf(b.y-2.0,0,5)*0.26,-1.4)
	want=fl(want); look=fl(look); cam_p=cam_p.lerp(want,1.0-exp(-3.2*dt)); cam_t=cam_t.lerp(look,1.0-exp(-5.0*dt)); shake*=exp(-7.0*dt)
	if not m.has("side") and not flip: cam_p.z=minf(cam_p.z,m.z+1.6)
	var s=Vector3(randf()-0.5,randf()-0.5,0)*shake*0.16; cam.look_at_from_position(cam_p+s,cam_t+s*0.5,Vector3.UP); cam.fov=lerpf(cam.fov,m.f*(0.93 if mpt else 1.0)-(2.0 if ts<0.7 else 0.0),1.0-exp(-6*dt))
func marks():
	var k=court.mark; k.visible=false; court.aim.visible=false
	if not show_marks or sim.human<0 or not rv.is_empty(): return
	var h=sim.human
	if cine>=0.0: return
	if sim.ph==Sim.AIM and sim.is_h(sim.server):
		var a=sim.w(1-h,sim.serve_aim.x,sim.serve_aim.y); court.aim.visible=true; court.aim.position=Vector3(a.x,0.03,a.y); court.aim.material_override.set_shader_parameter("col",Color(1,.75,.2)); court.aim.material_override.set_shader_parameter("k",0.35)
	if sim.ph!=Sim.RALLY: return
	var pn=sim.plan
	if not pn.is_empty() and pn.get("team",-1)==h and pn.has("tc") and pn.type!="none":
		var c:Vector3=pn.pc; k.visible=true; k.position=Vector3(c.x,0.03,c.z); var r=clampf((pn.tc-sim.t)/0.9,0,1); k.material_override.set_shader_parameter("k",r); k.material_override.set_shader_parameter("col",Style.good() if r<0.12 else Color(1,.82,.25)); k.material_override.set_shader_parameter("a",0.95)
	elif sim.path.size()>0 and sim.land.z*sim.side(h)>0:
		k.visible=true; k.position=Vector3(sim.land.x,0.03,sim.land.z); k.material_override.set_shader_parameter("k",clampf((sim.land_t-sim.t)/1.0,0,1)); k.material_override.set_shader_parameter("col",Style.bad()); k.material_override.set_shader_parameter("a",0.8)
# ---------- match point: the server's face, then the whole court through the net
var night:=0.0; var fill:OmniLight3D
func start_cine(p:int):
	if night>.3: fill=OmniLight3D.new(); fill.omni_range=6.0; fill.light_energy=1.5*night; fill.light_color=Color(1,.93,.84); fill.light_specular=.3; add_child(fill)
	cine=0.0; cine_p=p; mpt=true; sim.hold=sim.t+3.1; sim.pl[p].fast=1.15; event.emit({"e":"cine","on":true})
func stop_cine():
	if cine<0.0: return
	if fill: fill.queue_free(); fill=null
	cine=-1.0; sim.hold=0.0; cam_p=fl(Vector3(0,5,16.0)); cam_t=fl(Vector3(0,1.25,-1.4)); event.emit({"e":"cine","on":false})
func do_cine(dt:float):
	cine+=dt; var a=ath[cine_p]; var s=sim.side(sim.pl[cine_p].team); var h=a.position+Vector3.UP*(1.60*a.height)
	if cine<1.45:
		var u=cine/1.45; cam.look_at_from_position(Vector3(lerpf(-5.6,-4.6,u),lerpf(0.75,1.35,u),-s*lerpf(4.6,3.6,u)),Vector3(0.6,1.5,s*4.0),Vector3.UP); cam.fov=46.0
	elif cine<3.2:
		var u=(cine-1.45)/1.75; cam.look_at_from_position(h+Vector3(lerpf(0.85,-0.30,u),lerpf(-0.10,0.04,u),-s*lerpf(2.7,1.9,u)),h+Vector3(0,-0.10,0),Vector3.UP); cam.fov=30.0
	else: stop_cine()
	if fill: fill.global_position=cam.global_position+Vector3(0.5,0.7,0)
# ---------- review: the recorded flight of the ball, frame by frame, down to the mark on the ground
var rv_until:=7.6; var rv_stay:=false; var rv:={}; var redo:={}; var rv_line:MeshInstance3D; var rv_spot:MeshInstance3D; var ghost:=Callable()
func start_rv(e:Dictionary):
	var P:PackedVector3Array=e.path; rv={"t":0.0,"e":e,"P":P.slice(maxi(0,P.size()-46)),"i":0.0,"f":0,"said":false,"res":""}; rv_until=13.0 if rv_stay else 7.6; if rv_stay: sim.wait_until=sim.t+15.0
	rv_line=MeshInstance3D.new(); rv_line.mesh=ImmediateMesh.new(); var m=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo=true; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode=BaseMaterial3D.CULL_DISABLED; m.no_depth_test=true; rv_line.material_override=m; rv_line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(rv_line)
	rv_spot=MeshInstance3D.new(); var c=CylinderMesh.new(); c.top_radius=.108; c.bottom_radius=.108; c.height=.004; c.radial_segments=32; rv_spot.mesh=c; var s=StandardMaterial3D.new(); s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color=Style.good() if e["in"] else Style.bad(); s.albedo_color.a=.85; s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; rv_spot.material_override=s; rv_spot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(rv_spot); rv_spot.visible=false
	event.emit({"e":"rv","on":true,"kind":e.kind})
func end_rv():
	if rv.is_empty(): return
	rv={}; rv_line.queue_free(); rv_spot.queue_free(); cam_p=fl(Vector3(0,5,15.0)); cam_t=fl(Vector3(0,1.2,-1.4)); event.emit({"e":"rv","on":false})
	if not redo.is_empty(): var e=redo; redo={}; cheer(e.win,e.p); e=e.duplicate(); e["redo"]=false; e["late"]=true; event.emit(e)
	sim.wait_until=0.0; sim.ph_t=maxf(sim.t-sim.dead_time+1.6,sim.ph_t-6.0) if sim.ph==Sim.DEAD else sim.ph_t
func rv_frame()->String: return "%d / %d"%[int(rv.i)+1,rv.P.size()] if not rv.is_empty() and rv.e.line and rv.t>0.9 else ""
func do_rv(dt:float):
	rv.t+=dt; var e=rv.e; var P=rv.P; var L:Vector3=e.pos; var u=clampf((rv.t-0.8)/4.2,0.0,1.0)
	if e.kind=="line" or e.line and e.kind=="line":
		var n=P.size()-1; var g=u*u*(3.0-2.0*u); rv.i=clampf(floorf(lerpf(0.0,n,minf(1.0,g*1.15))),0,n) # whole frames only
		var f=int(rv.i)
		if f!=rv.f: rv.f=f; event.emit({"e":"rvtick"})
		var b:Vector3=P[f] if n>=0 else L; court.ballp.position=b; court.tr_pts.clear(); var im:ImmediateMesh=rv_line.mesh; im.clear_surfaces()
		if f>1:
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for i in f+1:
				var q:Vector3=P[i]; var d=(P[mini(i+1,n)]-P[maxi(i-1,0)]); var s=d.cross(cam.global_position-q).normalized()*clampf(cam.global_position.distance_to(q)*0.014,0.012,0.055); var c=Color(1,.86,.25,.25+.65*i/f); im.surface_set_color(c); im.surface_add_vertex(q+s); im.surface_set_color(c); im.surface_add_vertex(q-s)
			im.surface_end()
		rv_spot.visible=f>=n; rv_spot.position=Vector3(L.x,0.012,L.z); var sx=absf(absf(L.x)-Sim.HW)<absf(absf(L.z)-Sim.HL); var out=Vector3(signf(L.x),0,0) if sx else Vector3(0,0,signf(L.z)); var al=Vector3(0,0,signf(L.z+.01)) if sx else Vector3(signf(L.x+.01),0,0)
		var gap=clampf(absf(float(e.m)),0.0,3.0); var far=L+out*1.2+al*3.4+Vector3.UP*1.5; var near=L+out*(0.10+gap*0.55)+al*(0.62+gap*0.7)+Vector3.UP*(0.95+gap*0.85); var z=smoothstep(0.55,0.95,u); var cp=far.lerp(near,z); cam.look_at_from_position(cp,b.lerp(Vector3(L.x,0.0,L.z)+out*minf(gap*0.5,1.4)*signf(float(e.m)+.001),maxf(z,0.35)),Vector3.UP); cam.fov=lerpf(40.0,34.0,z)
	else: # net touch or a foot on the line: go close to that player
		var q=ath[clampi(e.p,0,11)].position; var sz=signf(q.z+.01); var a=0.5+u*1.1; var c=Vector3(q.x,1.9,0) if e.kind=="net" else Vector3(q.x,0.25,sz*Sim.HL); cam.look_at_from_position(c+Vector3(cos(a)*2.6,0.35 if e.kind=="net" else 0.5,sz*sin(a)*2.6),c,Vector3.UP); cam.fov=40.0; rv.i=0.0
	if rv.t>5.4: rv.res=e.res
	if rv.t>5.4 and not rv.said: rv.said=true; event.emit({"e":"verdict","res":e.res,"in":e["in"],"kind":e.kind,"m":e.m,"team":e.team,"line":e.line})
	if rv.t>rv_until: end_rv()
func rv_again(): # the whole check once more
	if rv.is_empty() or not rv_stay: return
	rv.t=0.35; rv.f=0; rv.i=0.0; rv.res=""; rv_spot.visible=false; sim.wait_until=sim.t+15.0
# ---------- the cup goes up
var cup_:Node3D; var cup_p:=-1
func lift_cup(win:int):
	if cup_ or not rep.is_empty(): return
	cup_p=star if star>=0 and sim.pl[star].team==win else sim.on[win][0]; cup_=Node3D.new(); add_child(cup_); var g=StandardMaterial3D.new(); g.albedo_color=Color("f2b531"); g.metallic=.85; g.roughness=.24; Prizes.cup(cup_,Vector3.ZERO,.72,g); celebrate[cup_p]="cup"
func do_cup(): # held high between both hands
	if cup_==null: return
	if star!=cup_p and star>=0 and sim.pl[star].team==sim.pl[cup_p].team: celebrate[cup_p]="clap"; ath[cup_p].ik.lw=0.0; ath[cup_p].ik.rw=0.0; cup_p=star; celebrate[star]="cup" # handed to the best player
	var a=ath[cup_p]; var f=Vector3(sin(a.rotation.y),0,cos(a.rotation.y)); var u=smoothstep(0.0,1.2,sim.t-sim.ph_t-1.9); var sway=sin(sim.t*3.4)*.05; var h=a.position+f*lerpf(.36,.20,u)+Vector3.UP*(lerpf(1.05,1.86,u)+absf(sway))*a.height; var r=Vector3(-f.z,0,f.x); cup_.position=h+r*sway*.6; cup_.rotation=Vector3(0,a.rotation.y,sway*.8); a.ik.lt=h-r*.125+Vector3.UP*.10; a.ik.rt=h+r*.125+Vector3.UP*.10; a.ik.lw=.95; a.ik.rw=.95; cup_.visible=rep.is_empty()
# ---------- winning side: confetti by day, fireworks after dark
func party(night_:float):
	for k in 3:
		var p=CPUParticles3D.new(); p.position=Vector3([-3.5,0,3.5][k],5.5,1.5); p.amount=90; p.lifetime=5.0; p.explosiveness=.35; p.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents=Vector3(2.2,.4,2.5); p.direction=Vector3.DOWN; p.spread=40; p.gravity=Vector3(0,-.9,0); p.initial_velocity_min=.3; p.initial_velocity_max=1.4; p.angular_velocity_min=-240; p.angular_velocity_max=240; p.angle_max=360; var q=QuadMesh.new(); q.size=Vector2(.075,.045); p.mesh=q; var g=Gradient.new(); g.colors=PackedColorArray([Color("f5a524"),Color("c8321a"),Color("0e7c86"),Color("fff4dc"),Color("ff4f9a")]); g.offsets=PackedFloat32Array([0,.25,.5,.75,1]); g.interpolation_mode=Gradient.GRADIENT_INTERPOLATE_CONSTANT; p.color_initial_ramp=g; var m=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.cull_mode=BaseMaterial3D.CULL_DISABLED; m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; q.material=m; add_child(p)
	if night_>=.35: sparks(self)
static func sparks(host:Node3D,n:=7):
	for k in n:
		if not is_instance_valid(host) or not host.is_inside_tree(): return
		await host.get_tree().create_timer(.25+randf()*.55).timeout
		if not is_instance_valid(host) or not host.is_inside_tree(): return
		var p=CPUParticles3D.new(); p.position=Vector3(randf_range(-9,9),randf_range(10,15),randf_range(-24,-14)); p.amount=110; p.one_shot=true; p.lifetime=1.7; p.explosiveness=1.0; p.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius=.1; p.direction=Vector3.UP; p.spread=180; p.gravity=Vector3(0,-2.6,0); p.initial_velocity_min=5.0; p.initial_velocity_max=6.6; p.damping_min=2.2; p.damping_max=2.8; var s=SphereMesh.new(); s.radius=.07; s.height=.14; s.radial_segments=6; s.rings=3; var m=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo=true; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; s.material=m; p.mesh=s; var c=Color.from_hsv(randf(),.65,1.0); var g=Gradient.new(); g.set_color(0,c*2.2); g.set_color(1,Color(c,0.0)); p.color_ramp=g; host.add_child(p); p.emitting=true; if host.has_signal("event"): host.emit_signal("event",{"e":"firework"}); p.finished.connect(p.queue_free)
# ---------- replay
static func line_d(p:Vector3)->float: # how close to a line the ball landed
	return minf(absf(absf(p.x)-Sim.HW),absf(absf(p.z)-Sim.HL)) if absf(p.x)<Sim.HW+0.6 and absf(p.z)<Sim.HL+0.6 else 9.0
var clip_t:=-1.0; var clip_n:=0; var clip_rally:=0; var cur_clip:={}; var done_clip:=Callable()
func grab()->Dictionary: # the last rally as one piece that can be played, kept or shared
	var last=-1
	for i in range(buf.size()-1,-1,-1):
		if buf[i].ph==Sim.RALLY: last=i; break
	if last<60: return {}
	var hit=null
	for q in hl:
		if q.k in ["spike","tip","roll","serve","block"]: hit=q
	var from=maxi(0,last-105); var f=buf.slice(from,mini(buf.size(),last+40)); var ld=last-from; var hi=maxi(20,ld-40); var fo=rep_focus
	if hit!=null:
		for i in f.size():
			if f[i].t>=hit.t-0.001: hi=i; break
		if fo<0 or sim.pl[fo].team!=sim.pl[hit.p].team or rep_why in ["out","serve_out"]: fo=hit.p
	var L:Vector3=f[mini(ld+1,f.size()-1)].b
	return {"f":f,"land":ld,"hi":hi,"why":rep_why,"focus":fo,"rally":clip_rally,"L":L,"in":absf(L.x)<=Sim.HW+Sim.R and absf(L.z)<=Sim.HL+Sim.R}
func start_replay():
	var c=grab()
	if not c.is_empty(): play_clip(c)
func play_clip(c:Dictionary):
	cur_clip=c; rep=c.f; rep_land=int(c.land); rep_hi=int(c.hi); rep_why=c.why; rep_focus=int(c.focus); rep_L=c.L; rep_in=c["in"]; pick_angle(rep_sel); event.emit({"e":"replay","on":true})
	for an in anims: an.c="_"
func pick_angle(sel:int):
	var ld=line_d(rep_L)
	if sel>0: rep_mode=CAMS[sel-1]
	elif ld<0.45 and rep_why in ["kill","out","serve_out","ace","tool"]: rep_mode="line"
	elif rep_why=="block": rep_mode=["orbit","net","hero"][randi()%3]
	elif rep_why in ["kill","ace"]: rep_mode=["orbit","hero","spider","corner","orbit"][randi()%5]
	else: rep_mode=["corner","back","spider"][randi()%3]
	start_angle()
func start_angle():
	rep_i=float(maxi(0,(rep_hi-46) if rep_mode in ["orbit","hero"] else (rep_land-62) if rep_mode=="line" else 0)); orb=0.0; court.mark.scale=Vector3.ONE; var p=rep_view(); cam_p=p[0]; cam_t=p[1]; cam.fov=p[2]; court.tr_pts.clear()
	var f=ath[maxi(rep_focus,0)].position; rep_a0=atan2(signf(f.x+0.01)*1.0,signf(f.z+0.01)*0.6)
	for an in anims: an.c="_"
func next_angle()->String:
	rep_mode=CAMS[(CAMS.find(rep_mode)+1)%CAMS.size()]; start_angle(); return rep_mode
func stop_replay():
	if rep.is_empty(): return
	rep=[]; court.mark.scale=Vector3.ONE; event.emit({"e":"replay","on":false}); cam_p=fl(Vector3(0,5,15.6))
	for an in anims: an.c="_"
	if sim.ph==Sim.DEAD: sim.ph_t=sim.t-sim.dead_time+0.3
	if done_clip.is_valid(): var f=done_clip; done_clip=Callable(); f.call()
func rep_view()->Array: # where this angle wants the camera, what it looks at, lens
	var i=clampi(int(rep_i),0,rep.size()-1); var b:Vector3=rep[i].b; var fi=maxi(rep_focus,0); var fp:Vector3=rep[i].a[fi][0]; var c=b.lerp(Vector3(fp.x,1.5+fp.y,fp.z),0.55); c.y=clampf(c.y,1.1,2.35); var sd=signf(fp.x+0.01); var sz=signf(fp.z+0.01)
	match rep_mode:
		"spider": return [Vector3(c.x*0.55,8.4,c.z*0.5+sz*3.4),Vector3(c.x*0.8,0.9,c.z*0.75),46.0]
		"orbit":
			var hp:Vector3=rep[clampi(rep_hi,0,rep.size()-1)].a[fi][0]; var o=Vector3(hp.x,1.75+hp.y*0.6,hp.z); var an=rep_a0+orb*TAU*0.92; return [o+Vector3(sin(an)*3.7,0.55+0.4*sin(orb*PI),cos(an)*3.7),o.lerp(b,0.22 if i<=rep_hi+3 else 0.5),44.0]
		"line":
			var L=rep_L; var sideline=absf(absf(L.x)-Sim.HW)<absf(absf(L.z)-Sim.HL); var q:Vector3
			if sideline: q=Vector3(signf(L.x)*Sim.HW,0.24,L.z+(signf(L.z)*2.9 if absf(L.z)<6.0 else -signf(L.z)*2.9))
			else: q=Vector3(L.x-signf(L.x+0.01)*2.9,0.24,signf(L.z)*Sim.HL)
			return [q,Vector3(L.x,0.20,L.z).lerp(b,0.35 if b.y<1.6 else 0.12),34.0]
		"hero":
			var yw:float=rep[i].a[fi][1]; var f=Vector3(sin(yw),0,cos(yw)); var rt=Vector3(-f.z,0,f.x); return [fp+f*2.5+rt*1.5+Vector3.UP*1.35,fp+Vector3.UP*(1.55),40.0]
		"net": return [Vector3(-sd*3.2,3.1,-sz*7.6),c,42.0]
		"back": return [Vector3(sd*2.0,2.0,sz*8.6),c,42.0]
	return [Vector3(-sd*7.6,2.3,sz*6.2),c,42.0]
func do_replay(dt:float):
	var sp=0.42 if rep_i>40 else 0.7
	if rep_mode=="orbit":
		if rep_i>=rep_hi-1 and orb<1.0: sp=0.03; orb=minf(1.0,orb+dt/2.3) # time almost stops while the camera goes round
		else: sp=0.45
	elif rep_mode=="hero": sp=0.34
	elif rep_mode=="line": sp=0.5 if rep_i<rep_land-9 else 0.10 if rep_i<rep_land+4 else 0.35
	rep_i+=dt*sp*60.0
	if rep_i>=rep.size()-2: stop_replay(); return
	var i=int(rep_i); draw(rep[i],rep[i+1],rep_i-i,dt*sp); var V=rep_view(); var kp=9.0 if rep_mode=="orbit" else 3.2; cam_p=cam_p.lerp(V[0],1.0-exp(-kp*dt)); cam_t=cam_t.lerp(V[1],1.0-exp(-7.0*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,V[2],1.0-exp(-3*dt))
	court.mark.visible=rep_i>=rep_land and rep_mode in ["line","spider"]; court.aim.visible=false
	if court.mark.visible: court.mark.scale=Vector3.ONE*0.26; court.mark.position=Vector3(rep_L.x,0.032,rep_L.z); court.mark.material_override.set_shader_parameter("k",0.0); court.mark.material_override.set_shader_parameter("a",1.0); court.mark.material_override.set_shader_parameter("col",Color(.2,1,.5) if rep_in else Color(1,.25,.2))
	court.tick(dt*sp,cam,rep[i].v.length())
func verdict()->String: return "" if rep.is_empty() or rep_mode!="line" or rep_i<rep_land+1 else "in" if rep_in else "out"
