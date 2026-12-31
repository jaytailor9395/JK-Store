extends "res://tools/apptest.gd"
var L=[5,60,110,160,220,300]; var i=0; var t0:=0
func _init(): super(); limit=9000; fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if st==0: var a=OS.get_cmdline_user_args(); Cfg.d.time=int(a[0]); Cfg.d.wx=int(a[1]); Cfg.d.tut=1; m.world.apply_time(m.hour()); m.start_match({}); st=1; t0=fr; return
	if i<L.size() and fr==t0+L[i]: save("in%d"%i); i+=1
	if i>=L.size() and fr>t0+L[-1]+20: quit()
