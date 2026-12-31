extends "res://tools/apptest.gd"
var f:FileAccess; var on:=false
func _init(): super(); limit=1<<30; fast=true; RenderingServer.render_loop_enabled=false; f=FileAccess.open("/tmp/crash.log",FileAccess.WRITE)
func lg(t:String): f.store_line(t); f.flush()
func run():
	if m.state=="load": return
	if st==0:
		Cfg.d.tut=1; Cfg.d.pts=3; Cfg.d.best=0; Cfg.d.lev=0; Cfg.d.wx=0; Cfg.d.rep=true; auto=true; st=1; m.start_match({"quick":true,"watch":OS.get_environment("W")=="1","mode":"mix"}); m.mv.event.connect(func(e): lg("  ev %s %s"%[e.e,str(e.get("kind",e.get("why","")))])); return
	var s=m.sim
	if s==null: return
	lg("fr %d t %.2f ph %d rep %s rv %s cine %.1f gx %s drama %s wall %s wx %d state %s walkers %d"%[fr,s.t,s.ph,str(m.hud.replay),m.hud.rvk,m.mv.cine,str(m.hud.gx.a.get("k","")),m.hud.drama,m.hud.wall.mode,m.sfx.wx,m.state,m.mv.walkers.size()])
	if fr%400==0: save("cr")
	if m.state=="result": print("result ok"); quit()
