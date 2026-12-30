extends "res://tools/apptest.gd"
# args: name startT everyFrames count hour cam [seed] [level] [quality]
# Drawing is switched off while waiting (needs --fixed-fps); remove that if GPU particles are ever added
var A; var t0:=0.0; var ev:=0; var cnt:=0; var got:=0; var k:=0
func _init():
	super(); A=OS.get_cmdline_user_args(); t0=float(A[1]); ev=int(A[2]); cnt=int(A[3]); limit=60*60*12; seed(int(A[6]) if A.size()>6 else 3)
func run():
	if m.state=="home" and st==0:
		st=1; Cfg.d.time=[0,1,2,3,4][int(A[4])]; Cfg.d.cam=int(A[5]); Cfg.d.lev=int(A[7]) if A.size()>7 else 1; Cfg.d.rep=OS.has_environment("REP"); m.world.apply_time(m.hour()); m.start_match(); m.hud.intro=false; m.intro_t=-1; m.mv.intro=0.0; m.intro_t=-1.0; m.sim.ph_t=-9; auto=true; k=0
	if st==1:
		k+=1
		if k==12: RenderingServer.render_loop_enabled=false; st=2
	if st==2 and m.sim and m.sim.t>=t0-.08: RenderingServer.render_loop_enabled=true; st=3; k=0
	if st==3:
		k+=1; var r=(k-5)%ev
		RenderingServer.render_loop_enabled=k<5 or r==0 or r>=ev-3
		if k>=5 and r==0:
			save("%s%02d"%[A[0],got]); log_.append("%.2f"%m.sim.t); got+=1
			if got>=cnt: print("times ",log_," score ",m.sim.score," ph ",m.sim.ph); quit()
