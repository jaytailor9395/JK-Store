extends SceneTree
# Drives the real app like a person would: taps menus, plays, saves screens
var m; var fr:=0; var st:=0; var steps:=[]; var wait:=0; var out:="/home/claude/g/s_"; var auto:=false; var stop_at:=0.0; var n:=0; var shot_every:=0; var shots:=0; var log_:=[]; var human_q:=0.03; var tapw:=-1.0; var limit:=900
func _init():
	root.size=Vector2i(1280,720)
func click(p:Vector2):
	for d in [true,false]:
		var e=InputEventMouseButton.new(); e.button_index=1; e.pressed=d; e.position=p; e.global_position=p; root.push_input(e)
func find(t:String,nd=null):
	for b in m.scr.find_children("*","Button",true,false):
		if b.text==t or b.text.ends_with(t): return b
	return null
func tap(t:String):
	var b=find(t); if b==null: print("no button ",t); return
	click(b.get_global_rect().get_center())
var fast:=false; var pend:="" ; var pf:=0 # fast: draw only the frames before a picture (needs --fixed-fps)
func save(k:String):
	if fast: pend=k; pf=fr+5; RenderingServer.render_loop_enabled=true
	else: snap(k)
func snap(k:String): root.get_texture().get_image().save_png(out+k+".png")
func bot():
	var s=m.sim
	if s==null or m.hud==null or m.hud.intro or m.hud.replay: return
	if s.ph==Sim.AIM and s.is_h(s.server):
		if s.charge_t<0 and s.t-s.ph_t>0.5: s.press()
		elif s.charge_t>0 and s.power_now()>0.72+randf()*.06: s.release()
	var i=s.ideal()
	if i>0 and s.tap_t<0:
		if tapw<0: tapw=randfn(0,human_q)
		if s.t>=i+tapw: s.press(); tapw=-1.0
	elif i<0: tapw=-1.0
	if s.ph==Sim.RALLY and not s.plan.is_empty() and s.plan.get("p",-1)==s.ctl and s.plan.type in ["spike","set"]: m.hud.stick=Vector2(sin(s.plan.tc*7.0),cos(s.plan.tc*5.0)*.6)
	else: m.hud.stick=Vector2.ZERO
func _process(_d):
	fr+=1
	if OS.has_environment("GFX") and fr>1: Cfg.d.gfx=int(OS.get_environment("GFX")); m.fps_t=0.0; m.fps_n=0; root.scaling_3d_scale=1.0
	if fr==1: m=load("res://src/main.tscn").instantiate(); root.add_child(m); return false
	if pend!="" and fr>=pf: snap(pend); pend=""; RenderingServer.render_loop_enabled=false
	if auto: bot()
	if fr>limit: print("limit reached, state ",m.state," step ",st); quit(); return false
	run(); return false
func run(): pass
