extends SceneTree
# how long the start takes and every stop longer than 40 ms. env GFX
var t0:=Time.get_ticks_usec(); var last:=0; var m; var n:=0; var tot:=0.0; var home:=0; var hs:=[]; var ph:="boot"; var fr:=0
func _init(): root.size=Vector2i(1280,720); RenderingServer.render_loop_enabled=false
func _process(_d):
	var now=Time.get_ticks_usec(); var d=(now-last)/1000.0; fr+=1
	if last>0 and d>12.0: hs.append("%d ms at %.2f s (%s)"%[int(d),(now-t0)/1e6,ph])
	last=now
	if fr==1: Cfg.d.gfx=int(OS.get_environment("GFX")) if OS.has_environment("GFX") else -1; var b=load("res://src/boot.tscn").instantiate(); root.add_child(b); last=Time.get_ticks_usec()
	for c in root.get_children():
		if c.get("world")!=null or c.get("state")!=null: m=c
	if m: ph=str(m.state)+" "+str(m.spl.goal if is_instance_valid(m.spl) else "")
	if m and m.state=="home" and home==0: home=now; print("home at %.2f s"%((now-t0)/1e6))
	if home>0 and now-home>1500000: print("stops:\n  "+"\n  ".join(hs)); quit()
	if now-t0>60000000: print("too long ",ph); quit()
