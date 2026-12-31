extends "res://tools/apptest.gd"
# args: prefix hour(0-4) simtime  then x,y,z,tx,ty,tz,fov ... ("cam" = the game's own camera)
var A; var k:=0; var shots_:=[]; var c:Camera3D; var i:=0
func _init():
	super(); A=OS.get_cmdline_user_args(); shots_=Array(A.slice(3)); limit=99999; seed(5); root.disable_3d=true
func run():
	if m.state in ["home","ask"] and st==0:
		k+=1
		if k<14: return
		st=1; k=0; Cfg.d.time=int(A[1]); Cfg.d.cam=1; Cfg.d.lev=1; Cfg.d.lang=OS.get_environment("LG") if OS.has_environment("LG") else "gu"; Txt.lang=Cfg.d.lang; Cfg.d.rep=false; m.world.apply_time(m.hour()); m.start_match(); m.intro_t=-1.0; m.hud.intro=false; m.mv.intro=0.0; m.sim.ph_t=-9; auto=true; c=Camera3D.new(); m.add_child(c); c.far=400
		if OS.has_environment("LIVE"): m.crew.led.go_live(true)
	if st==1:
		k+=1
		if m.sim.t>=float(A[2]): st=2; k=0; root.disable_3d=false
	if st==2:
		k+=1
		if k==1:
			if shots_[i]=="cam": m.mv.cam.make_current()
			else: var q=shots_[i].split(","); c.make_current(); c.fov=float(q[6]); c.look_at_from_position(Vector3(float(q[0]),float(q[1]),float(q[2])),Vector3(float(q[3]),float(q[4]),float(q[5])))
			m.hud.visible=shots_[i]=="cam"
		if k==(14 if i==0 else 5): snap(A[0]+str(i)); k=0; i+=1; if i>=shots_.size(): quit()
