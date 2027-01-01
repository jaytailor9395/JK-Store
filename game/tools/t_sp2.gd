extends "res://tools/apptest.gd"
# the sponsor inside a match: on the way in, in a replay, in a time-out, on the result page; and two pictures of the boards while they turn
var w:=0; var k:=0
func _init(): super(); limit=99999; seed(7); fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load" or m.ads==null or m.ads.art.is_empty(): RenderingServer.render_loop_enabled=true; return
	if w>0: w-=1; return
	match st:
		0: RenderingServer.render_loop_enabled=false; auto=true; human_q=.03; Cfg.d.lang="gu"; Txt.lang="gu"; Cfg.d.time=int(OS.get_environment("TM")) if OS.has_environment("TM") else 2; Cfg.d.wx=1; Cfg.d.best=0; Cfg.d.pts=5; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.s_kit=1; m.start_match({"opp":1}); st=1
		1: if m.intro_t>1.5: save("p2_start"); st=2; w=10
		2: if not m.hud.intro and m.sim.ph==Sim.RALLY and m.sim.rally_len>=2: st=3
		3: # wait for a change, then three pictures of it
			var n=m.ads.now(); if n[2]>.15+k*.3 and n[2]<.95: save("p2_turn%d"%k); k+=1; w=6; if k==2: st=12
		4: if m.hud.replay: st=5; w=40
		5: save("p2_replay"); st=6; w=8
		6: if m.sim.ph==Sim.DEAD and not m.hud.replay: m.sim.timeout(0); st=7; w=150
		7: save("p2_break"); st=8; w=8
		8: m.sim.brk.end=m.sim.t; st=9
		9: if m.sim.ph==Sim.DEAD: m.sim.score=[4,2]; m.sim.end_rally(0,"kill",m.sim.on[0][3]) if false else null; st=10
		10: if m.state=="result": st=11; w=60
		11: save("p2_result"); st=12; w=8
		12: quit()
