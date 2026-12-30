extends "res://tools/apptest.gd"
# replay, night, result, pause, intro stills. Drawing is off while waiting (needs --fixed-fps); remove that if GPU particles are ever added
var k:=0; var rp:=0; var hold:=0; var nm:=""; var nxt:=""
func _init(): super(); limit=60*60*30; seed(9)
func shoot(n:String): nm=n; hold=5; RenderingServer.render_loop_enabled=true
func run():
	if hold>0:
		hold-=1
		if hold==0: save(nm); print("saved ",nm," t%.1f"%(m.sim.t if m.sim else 0.0)," ",m.sim.score if m.sim else ""); RenderingServer.render_loop_enabled=false
		return
	k+=1
	if m.state=="home" and st==0: st=1; k=0
	if st==1 and k==14: Cfg.d.time=4; Cfg.d.lev=0; Cfg.d.len=0; m.world.apply_time(m.hour()); m.start_match(); st=2; k=0
	if st==2 and k==30: shoot("i1")
	if st==2 and k==125: shoot("i2")
	if st==2 and k==215: shoot("i3")
	if st==2 and k==290: shoot("i4"); auto=true; st=3; m.sim.target=4
	if st==3 and m.hud.replay:
		rp+=1
		if rp in [45,110,170,230]: shoot("r%d"%rp)
		if rp>240: st=4
	if st>=3 and st<6 and m.sim.ph==Sim.AIM and m.sim.is_h(m.sim.server) and m.sim.charge_t>0 and nxt=="" and m.sim.power_now()>.6: nxt="x"; shoot("serve")
	if m.state=="result" and st<7: st=7; k=0
	if st==7 and k==70: shoot("result"); st=8
	if st==8 and k>80: quit()
