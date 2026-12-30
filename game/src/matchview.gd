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
	while acc>=Sim.DT and n<6 and not stopped:
		acc-=Sim.DT; n+=1; prev=cur
		if sim.ph!=Sim.OVER: sim.step()
		else: sim.t+=Sim.DT; sim.bounce(); sim.move_players()
		for e in sim.ev: on_ev(e)
		sim.ev.clear(); contacts(); cur=snap(); buf.append(cur); stepped.emit()
		if buf.size()>300: buf.pop_front()
	if stopped: acc=0.0; ts=0.0
	draw(prev,cur,clampf(acc/Sim.DT,0,1),dt*ts); camera(dt); marks()
	court.tick(dt*ts,cam,sim.bv.length() if sim.ph in [Sim.RALLY,Sim.TOSS] else 0.0)
	if want_rep and sim.ph in [Sim.DEAD,Sim.OVER] and sim.t-sim.ph_t>1.15: want_rep=false; start_replay()
func contacts(): # where the hands should be
	var pn=sim.plan
	if not pn.is_empty() and pn.get("started",false) and pn.has("p"):
		cp[pn.p]={"pc":pn.pc if sim.t<pn.tc-0.03 else sim.bp,"tc":pn.tc,"ty":pn.type,"dv":pn.get("dv","")}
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
			hl.append({"t":e.t,"p":e.p,"pos":e.pos,"k":e.kind}); if hl.size()>14: hl.pop_front()
			bspin=Vector3(randf_range(-3,3),randf_range(-3,3),randf_range(-3,3)) if not e.kind in ["spike","roll"] else Vector3(-26.0*sim.side(sim.pl[e.p].team),2,0)
		"net": court.hit_net(e.pos,e.v)
		"point":
			var ld=line_d(court.ballp.position); var good=e.why in ["ace","block"] or e.rally>=9 or (ld<0.40 and e.why in ["kill","out","serve_out","tool"]) or (e.why=="kill" and randf()<0.45) or e.match_end; want_rep=replays and good
			rep_focus=e.p; rep_why=e.why; mpt=false; ump_act="u_left" if e.win==0 else "u_right"; ump_go()
			cheer(e.win,e.p)
		"whistle": ump_act="u_serve"; ump_go()
		"setup": celebrate={}; ts_goal=1.0; hl.clear()
	event.emit(e)
func slow(s:float,h:float):
	if slowmo<=0.0: return
	ts_goal=lerpf(1.0,s,slowmo); ts=ts_goal; ts_hold=h
func ump_go(): ump.ap.play(ump_act,0.2); ump.ap.queue("u_idle")
func cheer(win:int,st:int):
	star=st if st>=0 and sim.pl[st].team==win else win*6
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
				x.ap.play(clip,0.09 if clip in ["block","dive","pancake","sprawl","dig","tip"] else 0.13); x.ap.seek(maxf(want,0.0)); an.c=clip; an.t0=B[3]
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
func camera(dt:float):
	var b=court.ballp.position; var foc=b
	if intro>0.0: return
	if cine>=0.0: do_cine(dt); return
	if sim.ph==Sim.OVER and rep_focus>=0 and sim.t-sim.ph_t>1.3 and celebrate.size()>0: # walk around the hero of the last point
		var st=ath[star]; var an=sim.t*0.45; var hp=st.position+Vector3.UP*1.25; cam_p=cam_p.lerp(hp+Vector3(sin(an)*3.5,0.55,cos(an)*3.5),1.0-exp(-3.0*dt)); cam_t=cam_t.lerp(hp,1.0-exp(-5.0*dt)); cam.look_at_from_position(cam_p,cam_t,Vector3.UP); cam.fov=lerpf(cam.fov,40.0,1.0-exp(-3*dt)); return
	var m=[{"h":3.1,"z":12.0,"f":47.0},{"h":4.5,"z":14.3,"f":44.5},{"h":6.8,"z":17.0,"f":43.0},{"side":true}][cam_mode]
	var want:Vector3; var look:Vector3; var px=0.0
	if sim.ctl>=0: px=ath[sim.ctl].position.x
	if m.has("side"): want=Vector3(13.8,5.2,clampf(b.z*0.35,-3,3)); look=Vector3(0,1.4+clampf(b.y,0,6)*0.12,b.z*0.45); m["f"]=46.0
	else:
		var sv=sim.server>=0 and sim.pl[sim.server].team==0 and sim.ph in [Sim.AIM,Sim.TOSS]
		want=Vector3(px*0.42+b.x*0.18,m.h+clampf(b.y-4.0,0,4)*0.12,m.z+(1.6 if sv else 0.0)); look=Vector3(px*0.24+b.x*0.30,1.25+clampf(b.y-2.0,0,5)*0.26,-1.4)
	cam_p=cam_p.lerp(want,1.0-exp(-3.2*dt)); cam_t=cam_t.lerp(look,1.0-exp(-5.0*dt)); shake*=exp(-7.0*dt)
	var s=Vector3(randf()-0.5,randf()-0.5,0)*shake*0.16; cam.look_at_from_position(cam_p+s,cam_t+s*0.5,Vector3.UP); cam.fov=lerpf(cam.fov,m.f*(0.93 if mpt else 1.0)-(2.0 if ts<0.7 else 0.0),1.0-exp(-6*dt))
func marks():
	var k=court.mark; k.visible=false; court.aim.visible=false
	if not show_marks or sim.human<0: return
	var h=sim.human
	if cine>=0.0: return
	if sim.ph==Sim.AIM and sim.is_h(sim.server):
		var a=sim.w(1-h,sim.serve_aim.x,sim.serve_aim.y); court.aim.visible=true; court.aim.position=Vector3(a.x,0.03,a.y); court.aim.material_override.set_shader_parameter("col",Color(1,.75,.2)); court.aim.material_override.set_shader_parameter("k",0.35)
	if sim.ph!=Sim.RALLY: return
	var pn=sim.plan
	if not pn.is_empty() and pn.get("team",-1)==h and pn.has("tc") and pn.type!="none":
		var c:Vector3=pn.pc; k.visible=true; k.position=Vector3(c.x,0.03,c.z); var r=clampf((pn.tc-sim.t)/0.9,0,1); k.material_override.set_shader_parameter("k",r); k.material_override.set_shader_parameter("col",Color(.2,1,.55) if r<0.12 else Color(1,.82,.25)); k.material_override.set_shader_parameter("a",0.95)
	elif sim.path.size()>0 and sim.land.z*sim.side(h)>0:
		k.visible=true; k.position=Vector3(sim.land.x,0.03,sim.land.z); k.material_override.set_shader_parameter("k",clampf((sim.land_t-sim.t)/1.0,0,1)); k.material_override.set_shader_parameter("col",Color(1,.35,.25)); k.material_override.set_shader_parameter("a",0.8)
# ---------- match point: the server's face, then the whole court through the net
var night:=0.0; var fill:OmniLight3D
func start_cine(p:int):
	if night>.3: fill=OmniLight3D.new(); fill.omni_range=6.0; fill.light_energy=1.5*night; fill.light_color=Color(1,.93,.84); fill.light_specular=.3; add_child(fill)
	cine=0.0; cine_p=p; mpt=true; sim.hold=sim.t+3.1; sim.pl[p].fast=1.15; event.emit({"e":"cine","on":true})
func stop_cine():
	if cine<0.0: return
	if fill: fill.queue_free(); fill=null
	cine=-1.0; sim.hold=0.0; cam_p=Vector3(0,5,16.0); cam_t=Vector3(0,1.25,-1.4); event.emit({"e":"cine","on":false})
func do_cine(dt:float):
	cine+=dt; var a=ath[cine_p]; var s=sim.side(sim.pl[cine_p].team); var h=a.position+Vector3.UP*(1.60*a.height)
	if cine<1.45:
		var u=cine/1.45; cam.look_at_from_position(Vector3(lerpf(-5.6,-4.6,u),lerpf(0.75,1.35,u),-s*lerpf(4.6,3.6,u)),Vector3(0.6,1.5,s*4.0),Vector3.UP); cam.fov=46.0
	elif cine<3.2:
		var u=(cine-1.45)/1.75; cam.look_at_from_position(h+Vector3(lerpf(0.85,-0.30,u),lerpf(-0.10,0.04,u),-s*lerpf(2.7,1.9,u)),h+Vector3(0,-0.10,0),Vector3.UP); cam.fov=30.0
	else: stop_cine()
	if fill: fill.global_position=cam.global_position+Vector3(0.5,0.7,0)
# ---------- replay
static func line_d(p:Vector3)->float: # how close to a line the ball landed
	return minf(absf(absf(p.x)-Sim.HW),absf(absf(p.z)-Sim.HL)) if absf(p.x)<Sim.HW+0.6 and absf(p.z)<Sim.HL+0.6 else 9.0
func start_replay():
	var last=-1
	for i in range(buf.size()-1,-1,-1):
		if buf[i].ph==Sim.RALLY: last=i; break
	if last<60: return
	var hit=null
	for q in hl:
		if q.k in ["spike","tip","roll","serve","block"]: hit=q
	var from=maxi(0,last-105); rep=buf.slice(from,mini(buf.size(),last+40)); rep_land=last-from; rep_hi=maxi(20,rep_land-40)
	if hit!=null:
		for i in rep.size():
			if rep[i].t>=hit.t-0.001: rep_hi=i; break
		if rep_focus<0 or sim.pl[rep_focus].team!=sim.pl[hit.p].team or rep_why in ["out","serve_out"]: rep_focus=hit.p
	rep_L=rep[mini(rep_land+1,rep.size()-1)].b; rep_in=absf(rep_L.x)<=Sim.HW+Sim.R and absf(rep_L.z)<=Sim.HL+Sim.R
	pick_angle(rep_sel); event.emit({"e":"replay","on":true})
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
	rep=[]; court.mark.scale=Vector3.ONE; event.emit({"e":"replay","on":false}); cam_p=Vector3(0,5,15.6)
	for an in anims: an.c="_"
	if sim.ph==Sim.DEAD: sim.ph_t=sim.t-sim.dead_time+0.3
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
