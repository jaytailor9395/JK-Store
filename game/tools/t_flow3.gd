extends "res://tools/apptest.gd"
# a whole match in one language: intro with a sponsor, play, words sheet, replay with boxes, review, break, result. args: lang hour
var A; var k:=0; var got:={}
func _init(): super(); A=OS.get_cmdline_user_args(); limit=99999; root.disable_3d=true; seed(11)
func want(n:String)->bool: return not got.has(n)
func take(n:String): got[n]=1; root.disable_3d=false; k=0; st=9; set_meta("n",n)
func run():
	if st==0 and m.state in ["home","ask"]:
		k+=1; if k<100: return
		st=1; Cfg.d.lang=A[0]; Txt.lang=A[0]; Cfg.d.time=int(A[1]); Cfg.d.tut=1; Cfg.d.pts=5; Cfg.d.best=1; Cfg.d.lev=1; Cfg.d.wx=1; Cfg.d.masti=1; Cfg.d.rep=true; Cfg.d.vst=-1; auto=true
		m.ads.real=[{"name":"Test Shop","line":"example","real":true}]; m.ads.list=[m.ads.real[0]]+m.ads.house().slice(0,3); await m.ads.build(); m.home(); m.start_match()
	if st==9:
		k+=1
		if k>=7: snap("fl_"+get_meta("n")+"_"+A[0]); root.disable_3d=true; st=1
		return
	if st!=1 or m.hud==null: return
	if m.state=="result": 
		if want("result"): take("result")
		else: print("got ",got.keys()); quit()
		return
	if m.hud.intro and m.intro_t>2.0 and want("intro"): take("intro"); return
	if not m.hud.intro and m.sim.ph==Sim.SETUP and m.sfx.say.cap_t>1.0 and want("umpire"): take("umpire"); return
	if m.sim.ph==Sim.SETUP and want("words") and got.has("umpire"): m.hud.words=true; take("words"); return
	m.hud.words=false
	if m.hud.replay and m.mv.rep_i>m.mv.rep_hi-4 and want("replay"): take("replay"); return
	if m.hud.rvk!="" and m.mv.rv.get("t",0.0)>3.6 and want("review"): take("review"); return
	if m.sim.ph==Sim.DEAD and m.sim.t-m.sim.ph_t>1.3 and want("review") and m.sim.score[0]+m.sim.score[1]>2 and m.sim.last_call.get("type","")=="line" and not m.mv.drama.on and not m.hud.replay and m.sim.drs: m.sim.review(0,"line")
	if m.sim.ph==Sim.BREAK and m.sim.t-m.sim.ph_t>2.0 and want("break"): take("break"); return
	if m.sim.ph==Sim.SETUP and want("break") and m.sim.score[0]+m.sim.score[1]>4: m.sim.timeout(0)
