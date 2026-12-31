extends "res://tools/apptest.gd"
# store pictures of a match with its buttons: hit, block, serve, and the result page. GFX=2 for full quality
var got:={}; var k:=0
func _init(): super(); limit=60000; seed(8); root.disable_3d=true
func grab(n:String):
	if got.has(n) or k>0: return
	got[n]=true; k=6; root.disable_3d=false; pn=n
var pn:=""
func run():
	if k>0:
		k-=1
		if k==0: snap("sh_"+pn); root.disable_3d=true
		return
	if m.state=="home" and st==0 and fr>40:
		st=1; auto=true; human_q=.015; Cfg.d.lang="gu"; Txt.lang="gu"; Cfg.d.s_kit=1; Cfg.d.s_court=1; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.pts=5; Cfg.d.best=0; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.lev=1; Cfg.d.cam=0
		m.start_match({"opp":1}); m.intro_t=-1.0; m.hud.intro=false; m.mv.intro=0.0
	if st==0: return
	var s=m.sim
	if m.state=="match" and s:
		if s.ph==Sim.AIM and s.is_h(s.server) and s.charge_t>.3: grab("serve")
		if s.ph==Sim.RALLY and not s.plan.is_empty() and s.plan.get("p",-1)==s.ctl and s.plan.type=="spike" and s.tap_t<0 and s.t>s.plan.tc-.22: grab("hit")
		if s.ph==Sim.RALLY and s.rally_len>=3 and s.last_team==1: grab("rally")
		if s.ph==Sim.DEAD and s.t-s.ph_t>.45: grab("point")
	elif m.state!="match" and got.size()>=2: 
		st+=1
		if st==160: root.disable_3d=false; grab("result")
		if st>200: quit()
