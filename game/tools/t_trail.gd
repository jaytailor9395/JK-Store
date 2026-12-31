extends "res://tools/apptest.gd"
# Records the store trailer from the real game (run with --write-movie). args: scene seconds time weather seed
var a; var t0:=0; var cap:Label; var lay:CanvasLayer; var pg_:=0; var last:=""
func _init(): super(); a=OS.get_cmdline_user_args(); limit=100000
func say(t:String,z:=46):
	if lay==null: lay=CanvasLayer.new(); lay.layer=50; root.add_child(lay); cap=Label.new(); cap.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); cap.grow_horizontal=Control.GROW_DIRECTION_BOTH; cap.grow_vertical=Control.GROW_DIRECTION_BEGIN; cap.offset_bottom=-46; cap.add_theme_font_override("font",UiFont.f(800)); cap.add_theme_color_override("font_outline_color",Color(0,0,0,.75)); cap.add_theme_constant_override("outline_size",16); lay.add_child(cap)
	cap.add_theme_font_size_override("font_size",z); cap.text=t; cap.modulate.a=0.0; var tw=cap.create_tween(); tw.tween_property(cap,"modulate:a",1.0,.25)
func mark(k:String): if k!=last: last=k; print("MARK %d %s"%[fr-t0,k])
func run():
	if m.state=="load": return
	if st==0:
		st=1; t0=fr; seed(int(a[4])); Cfg.d.lang="gu"; Txt.lang="gu"; Cfg.d.tut=1; Cfg.d.time=int(a[2]); Cfg.d.wx=int(a[3]); Cfg.d.pts=15; Cfg.d.lev=1; Cfg.d.hints=false; Cfg.d.comm=true; Cfg.d.nick="JAY"; Prog.P().xp=9000; Prog.P().coins=1240; Prog.P().rp=420; m.world.apply_time(m.hour()); m.world.set_weather(maxi(1,int(a[3]))); print("MARK 0 start frame ",fr)
		if a[0]=="intro": m.start_match({})
		elif a[0]=="play": auto=true; human_q=.012; m.start_match({"quick":true})
		else: root.gui_disable_input=true
	var f=fr-t0; var sec=int(a[1])
	root.disable_3d=a[0]=="play" and f<int(a[5]) if a.size()>5 else false
	if a[0]=="play":
		var s=m.sim; mark("replay" if m.hud and m.hud.replay else "%s %s rally %d"%[str(s.score),["","",""][0]+str(s.ph),s.rally_len] if s else "?")
	if a[0]=="menu":
		var fps=30; var L=[["home",func(): m.home()],["modes",m.pg.modes],["kit",func(): m.pg.locker(1)],["cup",func(): m.pg.cup("ko")],["pass",func(): m.pg.jkpass(1)],["clan",func(): fake(); m.pg.club.hub(0)],["friends",func(): m.pg.club.hub(1)],["home2",func(): m.home()]]
		if f%int(1.9*fps)==0 and pg_<L.size(): mark(L[pg_][0]); L[pg_][1].call(); pg_+=1
	if f>=sec*30: print("MARK %d end"%f); quit()
func fake(): var t=load("res://tools/t_pages.gd").new(); t.m=m; t.fake(); t.free()
