extends "res://tools/apptest.gd"
# script and animation time of one picture without drawing it, part by part. env GFX=0..2
var last:=0; var acc_:=0.0; var cnt:=0; var stage:=-1; var S:=[]; var names_:=[]
func _init(): super(); limit=99999; seed(3); fast=true; RenderingServer.render_loop_enabled=false
func run():
	var t=Time.get_ticks_usec(); var d=(t-last)/1000.0; last=t
	if m.state=="load": return
	if st==0: st=1; auto=true; human_q=.02; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; m.start_match({"opp":1,"quick":true}); return
	if st==1 and m.sim.ph==Sim.RALLY: st=2; names_=["all on","hud off","wall/feel off","crew+paani off","led off","street off","athletes' animation off","ik off","world off","court off","view off"]; stage=0; cnt=-20
	if st!=2: return
	cnt+=1
	if cnt>0: acc_+=d
	if cnt>=220:
		print("%-26s %.2f ms a picture"%[names_[stage],acc_/cnt]); acc_=0.0; cnt=-10; stage+=1
		if stage>=names_.size(): quit(); return
		var off=func(x): if x and is_instance_valid(x): x.process_mode=Node.PROCESS_MODE_DISABLED
		match stage:
			1: off.call(m.hud); m.hud.visible=false
			2: off.call(m.feel)
			3: off.call(m.crew); off.call(m.paani)
			4: if m.crew: off.call(m.crew.led)
			5: off.call(m.street)
			6: for a in m.mv.ath: a.ap.active=false
			7: for a in m.mv.ath: a.ik.active=false
			8: off.call(m.world)
			9: off.call(m.court)
			10: off.call(m.mv)
