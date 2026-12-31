extends "res://tools/apptest.gd"
# the whole match as a film (REC=1: nothing is encoded here) and the camera button
var k:=0; var pn:=""; var got:={}; var vi:=0; var vt:=0.0; var rt:=0.0; var endt:=-1.0
func _init(): super(); limit=99999; seed(5); root.disable_3d=true
func shot(n:String):
	if got.has(n) or k>0: return
	got[n]=1; pn=n; k=4; root.disable_3d=false
func run():
	if k>0:
		k-=1
		if k==0: snap("rc_"+pn); root.disable_3d=true
		return
	if m.state=="home" and st==0 and fr>30: st=1; auto=true; human_q=.02; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.paani=false; Cfg.d.s_kit=1; Cfg.d.pts=3; Cfg.d.best=0; m.start_match({"opp":1,"film":true})
	if st==1 and OS.has_environment("SHORT"): vi=9
	if st==1:
		rt+=1.0/60.0
		if m.filmer.st=="open" and rt>.8: shot("a_open")
		if rt>2.6 and m.hud.intro: shot("b_iris")
		if rt>3.6 and m.hud.intro: shot("c_gate")
		if rt>5.2 and m.hud.intro: shot("d_gate")
		if m.state=="match" and not m.hud.intro and m.sim.ph==Sim.RALLY and m.sim.rally_len>=2:
			vt+=1.0/60.0
			if vi==0: vi=1; vt=0.0; m.on_act("view",0)
			elif vt>1.3 and vi<=5:
				if not got.has("v%d"%vi): shot("v%d"%vi); return
				vi+=1; vt=0.0; m.on_act("view",0)
				if m.mv.view==5: m.mv.vc.yaw=2.1; m.mv.vc.pitch=.16; m.mv.vc.d=17.0
		if OS.has_environment("SHORT") and m.state=="match" and not m.hud.intro and m.sim.ph==Sim.RALLY and not got.has("cutshort"): got["cutshort"]=1; m.sim.score=[2,0]; m.sim.end_rally(0,"kill",3)
		if m.state=="result":
			if endt<0: endt=rt
			if rt>endt+2.0: shot("x_result")
			if m.filmer.st=="end" and m.filmer.ct<1.2: shot("y_end")
			if not m.filmer.on and rt>endt+9.0: shot("z_done")
			if got.has("z_done"): print("frames ",m.filmer.n); quit()
	if fr%600==0: print(fr," ",m.state," ",m.filmer.st," ",snappedf(m.filmer.ct,.1))
	if fr>30000: print("long ",m.state," ",m.filmer.st); quit()
