extends "res://tools/apptest.gd"
func _init():
	super(); fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="home" and st==0: st=1; wait=fr+10
	if st==1 and fr==wait: tap(Txt.t("settings")); wait=fr+8; st=2
	if pend!="": return
	if st==2 and fr==wait: save("settings"); wait=fr+12; st=21
	if st==21 and fr==wait: Cfg.d.votes={"JAY":3,"Dhruv":1}; tap(Txt.t("back")); wait=fr+8; st=3
	if st==3 and fr==wait: tap(Txt.t("team")); wait=fr+8; st=4
	if st==4 and fr==wait: save("team"); st=5
	if st==5 and pend=="": quit()
