extends "res://tools/apptest.gd"
var V=[{"s_court":1,"s_kit":1,"s_ball":1,"s_net":1,"time":2},{"s_court":2,"s_kit":3,"s_ball":3,"s_net":2,"time":1},{"s_court":6,"s_kit":7,"s_ball":8,"s_net":5,"s_light":3,"s_trail":6,"time":4},{"s_court":5,"s_kit":9,"s_ball":9,"s_net":4,"time":3,"cb":true},{"s_court":4,"s_kit":12,"s_ball":10,"s_net":3,"s_light":1,"s_trail":7,"time":4},{"s_court":3,"s_kit":5,"s_ball":4,"s_net":0,"time":3}]; var i=0; var t0:=0
func _init(): super(); limit=1<<30; fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if st==0:
		if i>=(1 if OS.get_cmdline_user_args().size() else V.size()): quit(); return
		Cfg.d.tut=1; Cfg.d.cb=false; Cfg.d.s_light=0; for k in V[i]: Cfg.d[k]=V[i][k]
		Cfg.d.looks={"3":{"head":17,"skin":3,"hair":3,"band":2,"nm":"BOSS","num":"99"},"2":{"band":1,"skin":4},"1":{"hair":6}}; Cfg.d.emb={"sh":2,"sy":1,"c1":"5a2a82","c2":"f2c21b","tx":"GP"}; m.world.apply_time(m.hour()); auto=true; m.start_match({"quick":true}); st=1; t0=fr; return
	if st==1 and m.sim.ph==Sim.RALLY and m.sim.rally_len>=2: save("lo%d"%i); st=2; t0=fr
	if st==2 and fr>t0+14: m.leave(); i+=1; st=0
