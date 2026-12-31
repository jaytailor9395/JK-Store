extends "res://tools/apptest.gd"
# rain from the first drops to a stopped match and back. env GFX, TM
var w:=0; var i:=0
func _init(): super(); limit=99999; seed(4); fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if w>0: w-=1; return
	match st:
		0: auto=true; human_q=.03; Cfg.d.lang="gu"; Txt.lang="gu"; Cfg.d.time=int(OS.get_environment("TM")) if OS.has_environment("TM") else 3; Cfg.d.wx=3; Cfg.d["rainy"]=2; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.best=1; Cfg.d.pts=9; Cfg.d.rep=false; m.start_match({"opp":1,"quick":true}); st=1
		1:
			if m.sim.ph!=Sim.RALLY or m.sim.rally_len<3: return
			var L=[.12,.45,.75,.95]; if i>=L.size(): st=2; return
			m.megh.lvl=L[i]; m.sim.wet=L[i]; m.megh.paint(); save("rn%d"%i); i+=1; w=12
		2:
			if m.sim.ph==Sim.RALLY: m.megh.lvl=.99
			if m.sim.ph==Sim.BREAK and m.sim.brk.kind=="rain" and m.sim.t-m.sim.ph_t>5.0+(i-4)*9.0:
				save("rn%d"%i); print("break ",i," lvl %.2f k %.2f"%[m.megh.lvl,m.megh.k]); i+=1; w=12; if i>6: st=3
		3: if m.sim.ph==Sim.RALLY: save("rn%d"%i); print("again lvl %.2f stops %d"%[m.megh.lvl,m.megh.stops]); st=4; w=20
		4: quit()
	if fr>40000: print("stuck ",m.sim.ph," ",m.state," lvl ",m.megh.lvl); quit()
