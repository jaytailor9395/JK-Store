class_name MatchView extends Node3D
# Draws the simulation: bodies, ball, camera, slow motion, replays. Reads Sim, never changes the rules.
signal event(e:Dictionary)
signal finished
var sim:Sim; var ath:Array[Athlete]=[]; var court:Court; var cam:Camera3D; var acc:=0.0
var prev:={}; var cur:={}; var cp:=[] # contact targets per athlete
var ts:=1.0; var ts_goal:=1.0; var ts_hold:=0.0; var paused:=false; var froze:=false
var cam_mode:=1; var cam_p:=Vector3(0,5,16); var cam_t:=Vector3(0,1,0); var shake:=0.0; var fov:=50.0
var buf:=[]; var rep:=[]; var rep_i:=0.0; var rep_cam:=0; var rep_focus:=-1; var want_rep:=false; var rep_t0:=0.0; var rep_hit:=0.0
var anims:=[]; var kits:=[]; var ump:Athlete; var ump_act:="u_idle"; var intro:=0.0; var intro_len:=0.0
var show_marks:=true; var replays:=true; var slowmo:=1.0; var celebrate:={}
var bspin:=Vector3.ZERO
func setup(s:Sim,home_kit:Array,away_kit:Array,c:Court):
	sim=s; court=c; kits=[home_kit,away_kit]
	for p in sim.pl:
		var a=Athlete.new(); add_child(a); a.setup(p.body,p.head,kits[p.team],p.num,p.name,p.h); ath.append(a); anims.append({"c":"","t0":-1.0}); cp.append({})
	cam=Camera3D.new(); cam.fov=fov; cam.near=0.08; cam.far=400; add_child(cam); cam.make_current()
	ump=Athlete.new(); add_child(ump); ump.setup("b0",21,[Color("e9eef2"),Color("1d2733"),Color("1d2733"),Color(0,0,0,0)],"","",0.98); ump.position=Vector3(-6.15,1.32,0); ump.rotation.y=PI/2
	prev=snap(); cur=prev; blobs()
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
	if not sim: return
	if paused:
		if not froze:
			froze=true
			for x in ath: x.ap.speed_scale=0.0
		return
	froze=false
	dt=minf(dt,0.05)
	if rep.size()>0: do_replay(dt); return
	ts_hold-=dt
	if ts_hold<=0.0: ts_goal=1.0
	ts=lerpf(ts,ts_goal,1.0-exp(-14.0*dt)); acc+=dt*ts
	var n=0
	while acc>=Sim.DT and n<6:
		acc-=Sim.DT; n+=1; prev=cur
		if sim.ph!=Sim.OVER: sim.step()
		else: sim.t+=Sim.DT; sim.bounce(); sim.move_players()
		for e in sim.ev: on_ev(e)
		sim.ev.clear(); contacts(); cur=snap(); buf.append(cur)
		if buf.size()>300: buf.pop_front()
	draw(prev,cur,clampf(acc/Sim.DT,0,1),dt*ts); camera(dt); marks()
	court.tick(dt*ts,cam,sim.bv.length() if sim.ph in [Sim.RALLY,Sim.TOSS] else 0.0)
	if want_rep and sim.ph in [Sim.DEAD,Sim.OVER] and sim.t-sim.ph_t>1.15: want_rep=false; start_replay()
func contacts(): # where the hands should be
	var pn=sim.plan
	if not pn.is_empty() and pn.get("started",false) and pn.has("p"):
		cp[pn.p]={"pc":pn.pc if sim.t<pn.tc-0.03 else sim.bp,"tc":pn.tc,"ty":pn.type}
	if sim.ph==Sim.TOSS and sim.toss_info.has("c"): cp[sim.server]={"pc":sim.toss_info.c,"tc":sim.toss_info.hit,"ty":"spike"}
	for b in sim.blockers:
		var p=sim.pl[b.p]
		if p.act=="block": cp[b.p]={"pc":Vector3(clampf(sim.bp.x,p.pos.x-0.35,p.pos.x+0.35),p.reach()+p.y+0.02,-0.12*sim.side(p.team)),"tc":p.act_t0+0.62,"ty":"block"}
func on_ev(e:Dictionary):
	match e.e:
		"hit":
			var v=e.get("v",5.0)
			if e.kind=="spike": shake=clampf((v-13.0)/14.0,0.1,0.6); slow(0.32 if e.get("h",false) else 0.62,0.20 if e.get("h",false) else 0.16)
			elif e.kind=="block" and e.get("stuff",false): shake=0.5; slow(0.35,0.25)
			elif e.kind=="serve" and e.jump: shake=0.2
			bspin=Vector3(randf_range(-3,3),randf_range(-3,3),randf_range(-3,3)) if e.kind!="spike" else Vector3(-26.0*sim.side(sim.pl[e.p].team),2,0)
		"net": court.hit_net(e.pos,e.v)
		"point":
			var good=e.why in ["ace","block"] or e.rally>=9 or (e.why=="kill" and randf()<0.45); want_rep=replays and good
			rep_focus=e.p; ump_act="u_left" if e.win==0 else "u_right"; ump_go()
			cheer(e.win,e.p)
		"whistle": ump_act="u_serve"; ump_go()
		"setup": celebrate={}; ts_goal=1.0
	event.emit(e)
func slow(s:float,h:float):
	if slowmo<=0.0: return
	ts_goal=lerpf(1.0,s,slowmo); ts=ts_goal; ts_hold=h
func ump_go(): ump.ap.play(ump_act,0.2); ump.ap.queue("u_idle")
func cheer(win:int,star:int):
	for i in 12:
		var tm=sim.pl[i].team; celebrate[i]=(["fist","cheer1","cheer2","clap","fist","cheer3"][randi()%6] if tm==win else ["sad","angry","shake","idle"][randi()%4])
		if i==star and tm==win: celebrate[i]="fist"
func draw(a:Dictionary,b:Dictionary,k:float,dt:float):
	var t=lerpf(a.t,b.t,k); var bp:Vector3=a.b.lerp(b.b,k); if a.b.distance_to(b.b)>2.0: bp=b.b
	for i in ath.size():
		var x=ath[i]; var A=a.a[i]; var B=b.a[i]; var ps:Vector3=A[0].lerp(B[0],k); x.position=ps; x.rotation.y=lerp_angle(A[1],B[1],k)
		var an=anims[i]; var clip:String=B[2]; var ph=b.ph
		if clip!="":
			var want=(t-B[3])*B[4]
			if an.c!=clip or an.t0!=B[3]:
				x.ap.play(clip,0.09 if clip in ["block","dive","dig"] else 0.13); x.ap.seek(maxf(want,0.0)); an.c=clip; an.t0=B[3]
			x.ap.speed_scale=B[4]*(dt/maxf(get_process_delta_time(),0.0001)) if dt>0 else 0.0
			if absf(x.ap.current_animation_position-want)>0.05 and want<x.ap.current_animation_length: x.ap.seek(want)
		else:
			var v:Vector2=B[5]; var sp=v.length(); var yaw=B[1]; var f=Vector2(sin(yaw),cos(yaw)); var fw=v.dot(f); var rt=v.dot(Vector2(-f.y,f.x)); var c="idle"; var s=1.0
			if sp<0.35:
				c=B[6] if ph in [Sim.RALLY,Sim.TOSS,Sim.AIM] else "idle"
				if ph in [Sim.DEAD,Sim.OVER]: c=celebrate.get(i,"idle")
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
		var o=ath[i].position; var hp=ath[i].bone_pos("Pelvis") if ath[i].has_method("bone_pos") else o; var h=clampf(1.0-o.y*.55,.35,1.0); var w=1.05+o.y*.5
		blob.set_instance_transform(i,Transform3D(Basis().scaled(Vector3(w,1,w)),Vector3(lerpf(o.x,hp.x,.6),.014,lerpf(o.z,hp.z,.6)))); blob.set_instance_color(i,Color(1,1,1,blob_a*h))
	var bh=clampf(1.0-bp.y*.10,.25,1.0); var bw=.34+bp.y*.05; blob.set_instance_transform(ath.size(),Transform3D(Basis().scaled(Vector3(bw,1,bw)),Vector3(bp.x,.016,bp.z))); blob.set_instance_color(ath.size(),Color(1,1,1,maxf(blob_a,.42)*bh))
	court.ballp.position=bp; court.ball.rotate(bspin.normalized() if bspin.length()>0.1 else Vector3.RIGHT,bspin.length()*dt)
	if b.v.length()<0.6 and bp.y<0.2: bspin=bspin.lerp(Vector3.ZERO,dt*3)
func hands(x:Athlete,c:Dictionary,t:float,B:Array,bp:Vector3,_s:Dictionary):
	x.ik.lw=0.0; x.ik.rw=0.0
	if c.is_empty() or B[2]=="": return
	var d=t-c.tc; var ty=c.ty; var f=Vector3(sin(B[1]),0,cos(B[1])); var r=Vector3(-f.z,0,f.x); var p:Vector3=c.pc
	if ty in ["bump","dig","dive"]:
		var w=smoothstep(-0.22,-0.04,d)*(1.0-smoothstep(0.02,0.18,d)); var o=p-Vector3.UP*0.13+f*0.10; x.ik.lt=o-r*0.035; x.ik.rt=o+r*0.035; x.ik.lw=w*0.9; x.ik.rw=w*0.9
	elif ty=="set":
		var w=smoothstep(-0.20,-0.03,d)*(1.0-smoothstep(0.02,0.14,d)); var o=p-Vector3.UP*0.11-f*0.03; x.ik.lt=o-r*0.125; x.ik.rt=o+r*0.125; x.ik.lw=w*0.9; x.ik.rw=w*0.9
	elif ty in ["spike","tip"]:
		var w=smoothstep(-0.07,-0.005,d)*(1.0-smoothstep(0.005,0.07,d)); x.ik.rt=p-f*0.13-Vector3.UP*0.13; x.ik.rw=w*0.92
	elif ty=="block":
		var w=smoothstep(-0.26,-0.08,d)*(1.0-smoothstep(0.12,0.30,d)); x.ik.lt=p-r*0.16-Vector3.UP*0.10; x.ik.rt=p+r*0.16-Vector3.UP*0.10; x.ik.lw=w*0.85; x.ik.rw=w*0.85
# ---------- camera
func camera(dt:float):
	var b=court.ballp.position; var foc=b
	if intro>0.0: return
	var m=[{"h":3.1,"z":12.0,"f":47.0},{"h":4.5,"z":14.3,"f":44.5},{"h":6.8,"z":17.0,"f":43.0},{"side":true}][cam_mode]
	var want:Vector3; var look:Vector3; var px=0.0
	if sim.ctl>=0: px=ath[sim.ctl].position.x
	if m.has("side"): want=Vector3(13.8,5.2,clampf(b.z*0.35,-3,3)); look=Vector3(0,1.4+clampf(b.y,0,6)*0.12,b.z*0.45); m["f"]=46.0
	else:
		var sv=sim.server>=0 and sim.pl[sim.server].team==0 and sim.ph in [Sim.AIM,Sim.TOSS]
		want=Vector3(px*0.42+b.x*0.18,m.h+clampf(b.y-4.0,0,4)*0.12,m.z+(1.6 if sv else 0.0)); look=Vector3(px*0.24+b.x*0.30,1.25+clampf(b.y-2.0,0,5)*0.26,-1.4)
	cam_p=cam_p.lerp(want,1.0-exp(-3.2*dt)); cam_t=cam_t.lerp(look,1.0-exp(-5.0*dt)); shake*=exp(-7.0*dt)
	var s=Vector3(randf()-0.5,randf()-0.5,0)*shake*0.16; cam.look_at_from_position(cam_p+s,cam_t+s*0.5,Vector3.UP); cam.fov=lerpf(cam.fov,m.f-(2.0 if ts<0.7 else 0.0),1.0-exp(-6*dt))
func marks():
	var k=court.mark; k.visible=false; court.aim.visible=false
	if not show_marks or sim.human<0: return
	var h=sim.human
	if sim.ph==Sim.AIM and sim.is_h(sim.server):
		var a=sim.w(1-h,sim.serve_aim.x,sim.serve_aim.y); court.aim.visible=true; court.aim.position=Vector3(a.x,0.03,a.y); court.aim.material_override.set_shader_parameter("col",Color(1,.75,.2)); court.aim.material_override.set_shader_parameter("k",0.35)
	if sim.ph!=Sim.RALLY: return
	var pn=sim.plan
	if not pn.is_empty() and pn.get("team",-1)==h and pn.has("tc") and pn.type!="none":
		var c:Vector3=pn.pc; k.visible=true; k.position=Vector3(c.x,0.03,c.z); var r=clampf((pn.tc-sim.t)/0.9,0,1); k.material_override.set_shader_parameter("k",r); k.material_override.set_shader_parameter("col",Color(.2,1,.55) if r<0.12 else Color(1,.82,.25)); k.material_override.set_shader_parameter("a",0.95)
	elif sim.path.size()>0 and sim.land.z*sim.side(h)>0:
		k.visible=true; k.position=Vector3(sim.land.x,0.03,sim.land.z); k.material_override.set_shader_parameter("k",clampf((sim.land_t-sim.t)/1.0,0,1)); k.material_override.set_shader_parameter("col",Color(1,.35,.25)); k.material_override.set_shader_parameter("a",0.8)
# ---------- replay
func start_replay():
	var last=-1
	for i in range(buf.size()-1,-1,-1):
		if buf[i].ph==Sim.RALLY: last=i; break
	if last<60: return
	rep=buf.slice(maxi(0,last-105),mini(buf.size(),last+40)); rep_i=0.0; rep_cam=randi()%3; rep_hit=105.0; event.emit({"e":"replay","on":true}); var b=rep[0].b; cam_p=Vector3(-signf(b.x+.01)*7.5,2.6,signf(b.z+.01)*6.5); cam_t=Vector3(b.x,1.6,b.z)
	for an in anims: an.c="_"
func stop_replay():
	if rep.is_empty(): return
	rep=[]; event.emit({"e":"replay","on":false}); cam_p=Vector3(0,5,15.6)
	for an in anims: an.c="_"
	if sim.ph==Sim.DEAD: sim.ph_t=sim.t-sim.dead_time+0.3
func do_replay(dt:float):
	var sp=0.42 if rep_i>40 else 0.7; rep_i+=dt*sp*60.0
	if rep_i>=rep.size()-2: stop_replay(); return
	var i=int(rep_i); draw(rep[i],rep[i+1],rep_i-i,dt*sp); var b=court.ballp.position; var fp=ath[rep_focus].position if rep_focus>=0 else b
	var want:Vector3; var c=b.lerp(Vector3(fp.x,1.5+fp.y,fp.z),0.55); c.y=clampf(c.y,1.1,2.35); var sd=signf(fp.x+0.01); var sz=signf(fp.z+0.01)
	match rep_cam:
		0: want=Vector3(-sd*7.6,2.3,sz*6.2)
		1: want=Vector3(-sd*3.2,3.1,-sz*7.6)
		_: want=Vector3(sd*2.0,2.0,sz*8.6)
	cam_p=cam_p.lerp(want,1.0-exp(-3.0*dt)); cam_t=cam_t.lerp(c,1.0-exp(-7.0*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,42.0,1.0-exp(-3*dt)); court.mark.visible=false; court.tick(dt*sp,cam,rep[i].v.length())
