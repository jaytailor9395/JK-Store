class_name Megh extends Node3D
# Rain on the plot. It falls harder and softer, the water collects, the ground turns to mud, and when the court stands under water
# the match is stopped, two men push the water off, and play goes on. The host's phone decides; the others only see it.
var m; var k:=.5; var base:=.6; var lvl:=0.0; var stops:=0; var t:=0.0; var men:=[]; var stop:=false; var gone:=false
const S:=[.34,.62,1.0] # drizzle, rain, downpour
func setup(main,force:float): m=main; base=force; k=force; lvl=[.12,.24,.40][2 if force>.85 else 1 if force>.5 else 0]; t=randf()*50.0; paint()
static func force(mm:float,code:int)->float: # what the weather station says -> how hard it falls here
	if code in [65,67,82,95,96,99] or mm>=4.0: return 1.0
	if code in [63,81] or mm>=1.2: return .62
	return .34
func paint(): m.world.rain(k,lvl)
func host()->bool: return m.room==null or m.room.host
func _process(dt:float):
	if m==null or m.sim==null or m.mv==null or not is_instance_valid(m.mv): return
	var s:Sim=m.sim; if m.mv.paused: return
	t+=dt; var f=base*(.86+.22*sin(t*.11)+.10*sin(t*.37+2.0)); if stop: f=.10
	if gone: f=0.0
	k=move_toward(k,clampf(f,0.0,1.0),dt*.25)
	if host():
		var goal=k*1.16 if not stop else .30; lvl=clampf(lvl+(goal-lvl)*dt/(85.0 if goal>lvl else 150.0) if not stop else move_toward(lvl,.30,dt*.030),0.0,1.0); s.wet=lvl
		if lvl>=.985 and stops<2 and s.ph in [Sim.DEAD,Sim.SETUP] and not s.set_over and not s.noscore and m.mv.rep.is_empty() and m.mv.rv.is_empty() and not (m.mv.drama and m.mv.drama.on): stops+=1; s.start_break("rain",0,27.0)
	else: lvl=s.wet
	m.mv.wetness=lvl; var was=stop; stop=s.ph==Sim.BREAK and s.brk.get("kind","")=="rain"
	if stop and not was: call_men()
	if was and not stop: base*=.5; send_men()
	work(dt,s); paint()
	if gone and k<=.001 and lvl<.05: queue_free()
# ---------- two men with long rubber wipers
func call_men():
	if men.is_empty():
		for i in 2:
			var a=Athlete.new(); add_child(a); a.setup("b0",[9,6][i],[Color("e6c01c"),Color("2a3340"),Color("2a3340"),Color(0,0,0,0)],"","",[1.0,.97][i]); var w=Node3D.new(); add_child(w); var st=Court.mat(Color("b8bcc0"),.4,.6); var rb=Court.mat(Color("16181a"),.8)
			for q in [[Vector3(.03,1.62,.03),Vector3(0,.81,0),st],[Vector3(.95,.05,.05),Vector3(0,.05,0),st],[Vector3(.95,.06,.018),Vector3(0,.02,.03),rb]]: var b=MeshInstance3D.new(); var bm=BoxMesh.new(); bm.size=q[0]; b.mesh=bm; b.position=q[1]; b.material_override=q[2]; w.add_child(b)
			men.append({"a":a,"w":w,"lane":0,"dir":1.0,"on":false,"tk":0.0})
	for i in 2: var q=men[i]; q.on=true; q.lane=0; q.dir=1.0; q.a.visible=true; q.w.visible=true; q.a.position=Vector3(-Sim.HW-1.5,0,(1.2 if i==0 else -8.4)); q.a.ap.play("walk"); q.a.ap.speed_scale=1.25
func send_men(): for q in men: q.on=false
func work(dt:float,_s:Sim):
	for q in men:
		if not q.a.visible: continue
		var a:Athlete=q.a; var g=a.position+Vector3(q.dir,0,0) if q.on else Vector3(-Sim.HW-3.2,0,a.position.z); var d=g-a.position; d.y=0.0
		if d.length()<.15 and not q.on: a.visible=false; q.w.visible=false; continue
		a.position+=d.normalized()*(1.75 if q.on else 2.6)*dt; a.rotation.y=lerp_angle(a.rotation.y,atan2(d.x,d.z),1.0-exp(-8.0*dt))
		if q.on and a.position.x*q.dir>Sim.HW+.9: q.dir=-q.dir; q.lane+=1; a.position.z=clampf(a.position.z+1.15,-Sim.HL-.4,Sim.HL+.4)
		var f=Vector3(sin(a.rotation.y),0,cos(a.rotation.y)); var r=Vector3(-f.z,0,f.x); var foot=a.position+f*1.25; var top=a.position+f*.30+Vector3.UP*1.18; var up=(top-foot).normalized(); q.w.global_transform=Transform3D(Basis(r,up,r.cross(up)),foot+Vector3.UP*.02); a.ik.lt=foot.lerp(top,.96)-r*.02; a.ik.rt=foot.lerp(top,.70)+r*.02; a.ik.lw=.9; a.ik.rw=.9
		q.tk-=dt
		if q.on and q.tk<=0.0: q.tk=.34; m.mv.fx.splash(foot+r*randf_range(-.4,.4)+f*.15,.55)
