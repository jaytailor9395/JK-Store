extends "res://tools/apptest.gd"
# args: scene hour then times (seconds into the scene) - pictures of a scene between the rallies
var A; var k:=0; var i:=0
func _init():
	super(); A=OS.get_cmdline_user_args(); limit=99999; seed(5); root.disable_3d=true
func run():
	if m.state in ["home","ask"] and st==0:
		k+=1
		if k<14: return
		st=1; k=0; Cfg.d.time=int(A[1]); Cfg.d.lev=1; Cfg.d.rep=false; Cfg.d.lang=OS.get_environment("LG") if OS.has_environment("LG") else "gu"; Txt.lang=Cfg.d.lang; if OS.has_environment("VST"): Cfg.d.vst=int(OS.get_environment("VST"))
		m.world.apply_time(m.hour()); m.start_match(); m.intro_t=-1.0; m.hud.intro=false; m.mv.intro=0.0; m.sim.ph_t=-9; auto=true; m.mv.drama.used={"x":1}; Cfg.d.masti=0; Cfg.d.medi=false
	if st==1 and m.sim.ph==Sim.DEAD and m.sim.t-m.sim.ph_t>.6:
		var D=m.mv.drama; m.mv.want_rep=false; var on=m.sim.on[0]; var b=on[4]; Cfg.d.masti=1
		match A[0]:
			"scold": D.scold(D.mate(b),b,true)
			"push": D.push(D.mate(b),b)
			"stare": D.stare(on[2],m.sim.on[1][2])
			"medical": D.medical(b)
			"tapli": D.tapli(D.mate(b),b)
		st=2
	if st==2 and i<A.size()-2 and m.mv.drama.t>=float(A[2+i])-.12:
		if root.disable_3d: root.disable_3d=false; k=0
		k+=1
		if k>=7: snap(A[0]+str(i)); i+=1; root.disable_3d=true
	if st==2 and (i>=A.size()-2 or not m.mv.drama.on): print("done ",i," on ",m.mv.drama.on); quit()
