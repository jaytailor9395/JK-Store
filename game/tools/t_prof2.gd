extends SceneTree
# where the time of every long picture goes, by class: calls each piece itself
var m; var fr:=0
func _init(): RenderingServer.render_loop_enabled=false; root.size=Vector2i(1280,720); go.call_deferred()
func t(n:String,f:Callable): var a=Time.get_ticks_usec(); f.call(); print("%-22s %7.1f ms"%[n,(Time.get_ticks_usec()-a)/1000.0])
func go():
	Cfg.load_(); Cfg.d.gfx=0; m=load("res://src/main.tscn").instantiate(); root.add_child(m)
	while m.state!="home": await process_frame
	for i in 400: await process_frame
	var E=OS.get_cmdline_user_args(); m.start_match({"quick":true,"opp":1})
	if "ap" in E: for a in root.find_children("*","AnimationPlayer",true,false): a.active=false
	if "hud" in E: m.hud.visible=false
	if "sfx" in E: for a in m.sfx.find_children("*","AudioStreamPlayer",true,false)+m.sfx.find_children("*","AudioStreamPlayer3D",true,false): a.stop()
	if "ath" in E: for a in m.mv.ath: a.visible=false
	if "ui" in E: m.ui.visible=false
	if "vp" in E: for v in root.find_children("*","SubViewport",true,false): v.render_target_update_mode=0
	if "proc" in E: m.process_mode=Node.PROCESS_MODE_DISABLED
	var c0=Time.get_ticks_usec(); await process_frame; var c1=Time.get_ticks_usec(); await process_frame; print("%s first %.1f second %.1f"%[str(E),(c1-c0)/1000.0,(Time.get_ticks_usec()-c1)/1000.0]); quit()
