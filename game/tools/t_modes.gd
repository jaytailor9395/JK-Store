extends "res://tools/apptest.gd"
# every mode is started once, played for a while by the bot, and must reach its result or keep going without an error
var L=[]; var i=0; var t0:=0; var evs:={}
func _init(): super(); limit=1<<30; fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if L.is_empty():
		Cfg.d.tut=1; Cfg.d.pts=3; Cfg.d.best=0; Cfg.d.lev=0; Cfg.d.wx=0; auto=true; Prog.new_cup("ko"); var c=[]
		for k in Prog.CH.size(): c.append(["daily%d"%k,func(): var s=m.pg.chal_spec(Prog.CH[k]); s["pts"]=3; s["quick"]=true; m.start_match(s)])
		L=[["time",func(): m.start_match({"mode":"time","clock":25.0,"rank":false,"quick":true})],["mini1",func(): m.start_match({"mode":"mix","n":1,"n2":1,"quick":true})],["mix36",func(): m.start_match({"mode":"mix","n":3,"n2":6,"grav":.45,"jump":1.25,"quick":true})],["beat",func(): m.start_match({"mode":"beat","goal":["rally",8],"quick":true})],["cup",func(): m.start_match({"mode":"cup","opp":3,"pts":3,"best":1,"quick":true})],["gp12",func(): m.start_match({"mode":"gp12","gp2":[6,7,8,9,10,11],"quick":true})],["watch",func(): m.start_match({"mode":"watch","watch":true,"quick":true})],["casual",func(): m.start_match({"mode":"casual","casual":true,"quick":true})],["dserve",func(): m.start_drill("serve")],["dsmash",func(): m.start_drill("smash")],["drecv",func(): m.start_drill("recv")],["dblock",func(): m.start_drill("block")]]+c
		var only=OS.get_cmdline_user_args(); if only.size(): L=L.filter(func(q): return q[0] in only)
	if st==0:
		if i>=L.size(): quit(); return
		st=1; t0=fr; L[i][1].call(); m.court.ballp.visible=true; return
	var s=m.sim; var tt=(fr-t0)/60.0
	if fr==t0+260: save("mo_"+L[i][0])
	var fin=m.state=="result" or m.drill and m.drill.card
	if fin and st==1: st=2; print("%-8s done %.0fs  sets %s  goal %s  xp %d coins %d  prog %s"%[L[i][0],tt,s.set_scores,m.goal_text(),Prog.P().xp,Prog.P().coins,m.prog_out.map(func(o): return m.pg.prog_line(o)) if not m.drill else [m.drill.pts]]); t0=fr
	elif st==1 and tt>(60.0 if L[i][0]=="casual" else 420.0): print("%-8s still on after %.0fs score %s ph %d state %s"%[L[i][0],tt,s.score,s.ph,m.state]); st=2; t0=fr
	elif st==2 and fr>t0+8: 
		if L[i][0]=="cup": print("cup next ",Prog.cup_next()," round ",Prog.P().cup.round)
		m.leave(); i+=1; st=3; t0=fr
	elif st==3 and fr>t0+6: st=0
