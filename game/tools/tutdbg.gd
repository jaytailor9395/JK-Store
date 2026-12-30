extends SceneTree
# the trainer without drawing: presses at the right time, prints what happens
var m; var fr:=0; var ls:=""; var miss:=OS.get_cmdline_user_args().size()>0
func _process(_d):
	fr+=1
	if fr==1: m=load("res://src/main.tscn").instantiate(); root.add_child(m); return false
	if m.state=="home": Cfg.d.tut=0; m.start_tutor(); m.mv.event.connect(func(e): if e.e in ["fed","miss","hit","jump","dive","nochance"]: print("   ",e.e," ",e.get("kind","")," p",e.get("p",-1)," ",e.get("why","")," w",e.get("win",-1)," t %.2f"%m.sim.t)); return false
	if m.state!="tut": return false
	var T=m.tutor; var s=m.sim
	if T.card: print("END at frame ",fr); quit(); return false
	var k="%d/%d"%[T.step,T.tryn]
	if k!=ls: ls=k; print("lesson ",k," frame ",fr)
	if fr>9000: print("stuck: ph ",s.ph," plan ",s.plan," fin ",T.fin_t," t ",s.t," stopped ",m.mv.stopped," want ",T.want()); quit()
	if T.step==1: var d=T.goal-s.pl[s.ctl].pos; m.hud.stick=Vector2(d.x,-d.y).limit_length(1); return false
	m.hud.stick=Vector2(.7,.6) if T.step in [5,8] else Vector2.ZERO
	if T.step==2:
		if s.ph==Sim.AIM:
			if s.charge_t<0 and s.t-s.ph_t>0.4: s.press()
			elif s.charge_t>0 and s.power_now()>0.74: s.release()
		return false
	var w=T.want()
	if not w.is_empty() and (m.mv.stopped or (T.tryn>0 and s.t>=w.t)):
		if w.b=="second": s.press2()
		else: s.press()
	return false
