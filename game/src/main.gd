extends Node
var world:World; var court:Court; var mv:MatchView; var sim:Sim; var hud:Hud; var sfx:Sfx; var ui:CanvasLayer; var scr:Control; var show_n:Node3D; var show_cam:Camera3D; var state:="load"; var t:=0.0; var gate:=[]; var opp_i:=0; var fps_t:=0.0; var fps_n:=0; var scale3d:=1.0; var lo:=.5; var cap:=1.0; var slow_n:=0; var good_n:=0; var relight:=false; var seen_state:=""; var slot:=-1; var intro_t:=-1.0; var veil:ColorRect; var pending:=[]
func _ready():
	Cfg.load_()
	if OS.has_feature("emu"): Cfg.d.wx=3
	get_window().content_scale_factor=1.0; Engine.max_fps=60; get_tree().quit_on_go_back=false
	ui=CanvasLayer.new(); ui.layer=5; add_child(ui); sfx=Sfx.new(); add_child(sfx); sfx.on=Cfg.d.snd
	splash(); await get_tree().create_timer(.4).timeout; first_scale()
	world=World.new(hour(),quality()); add_child(world); await get_tree().process_frame; court=Court.new(); add_child(court); court.build(); build_gate(); await get_tree().process_frame; sfx.attach(world); showcase(); await get_tree().create_timer(.6).timeout; home()
func quality()->int:
	if OS.has_feature("emu"): return 0
	if Cfg.d.gfx>=0: return int(Cfg.d.gfx)
	return clampi(chip(RenderingServer.get_video_adapter_name())-int(Cfg.d.down),0,2)
static func chip(name:String)->int: # 0 light, 1 medium, 2 full - from the phone's graphics chip
	var n=name.to_lower(); var num=0; var r=RegEx.new(); r.compile("(\\d{2,4})"); var m=r.search(n)
	if m: num=int(m.get_string(1))
	if "adreno" in n: return 2 if (num>=640 and num<700 and not num in [642,643,644]) or num>=720 else (1 if num>=616 else 0)
	if "immortalis" in n or "xclipse" in n: return 2
	if "mali-g" in n: return 2 if num in [76,77,78,610,615,710,715,720,725] or num>=700 else (1 if num in [57,68,71,72] else 0)
	if "mali" in n or "powervr" in n or "sgx" in n: return 0
	return 1 if OS.get_name()=="Android" else 2
func res_scale()->float: # height of the 3D picture; text and buttons always stay full size
	if OS.has_feature("emu"): return .3
	var px=float(mini(get_window().size.x,get_window().size.y)); return clampf([620.0,780.0,1000.0][quality()]/maxf(px,1.0),.4,1.0)
func hour()->float: return [World.now_hour(),7.8,13.0,17.3,20.6][int(Cfg.d.time)]
func clear():
	if scr: scr.queue_free(); scr=null
func screen()->Control:
	clear(); scr=Control.new(); scr.set_anchors_preset(Control.PRESET_FULL_RECT); scr.theme=Theme.new(); ui.add_child(scr); return scr
func put(c:Control,l:float,tp:float,r:float,b:float,ol:=0.0,ot:=0.0,or_:=0.0,ob:=0.0): c.anchor_left=l; c.anchor_top=tp; c.anchor_right=r; c.anchor_bottom=b; c.offset_left=ol; c.offset_top=ot; c.offset_right=or_; c.offset_bottom=ob; scr.add_child(c)
func splash():
	var s=screen(); var bg=ColorRect.new(); bg.color=Color("0b2f36"); put(bg,0,0,1,1); var g=TextureRect.new(); g.texture=load("res://ui/splash.png"); g.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; g.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; put(g,0,0,1,1)
	var l=UI.lab(Txt.t("loading"),24,Color(1,1,1,.85)); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; put(l,0,1,1,1,0,-118,0,-80); var j=HBoxContainer.new(); j.alignment=BoxContainer.ALIGNMENT_CENTER; j.add_theme_constant_override("separation",10); var ic=TextureRect.new(); ic.texture=load("res://ui/jkstore.png"); ic.custom_minimum_size=Vector2(34,34); ic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; j.add_child(ic); j.add_child(UI.lab("JK Store",24)); put(j,0,1,1,1,0,-66,0,-22)
# ---------- 3D front page
func showcase():
	if show_n: show_n.queue_free()
	show_n=Node3D.new(); add_child(show_n); var L=Cfg.d.line; var me=int(Cfg.d.me); var ids=[me]
	for i in L:
		if i!=me and ids.size()<3: ids.append(i)
	for k in 3:
		var d=GD.ply(ids[k],"OP"); var a=Athlete.new(); show_n.add_child(a); a.setup("b0",d.head,GD.home_kit(),d.num,d.name,d.h); a.position=[Vector3(1.25,0,5.6),Vector3(2.35,0,4.7),Vector3(.15,0,4.6)][k]; a.rotation.y=[.0,-.22,.2][k]; a.ap.play("idle"); a.ap.seek(k*1.7)
		if k==0: a.ik.look_w=.5; a.ik.look=Vector3(0,1.7,14)
	var kl=OmniLight3D.new(); kl.position=Vector3(-1.2,2.6,8.4); kl.omni_range=9.0; kl.light_energy=lerpf(.55,2.0,world.night); kl.light_color=Color(1,.93,.84); kl.light_specular=.3; show_n.add_child(kl)
	show_cam=Camera3D.new(); show_cam.fov=38; show_cam.far=400; show_n.add_child(show_cam); show_cam.make_current(); court.ballp.position=Vector3(1.75,.108,6.3); court.mark.visible=false; court.aim.visible=false; world.excite(.2,.2); sfx.ambience(world.night>.5,false)
func home():
	state="home"; get_tree().paused=false
	if not show_n: showcase()
	sfx.music(Cfg.d.mus); var s=screen(); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",14); var a=UI.lab(Txt.t("gp"),66,UI.WHITE,800); a.add_theme_constant_override("outline_size",14); a.add_theme_color_override("font_outline_color",Color(0,0,0,.45)); a.add_theme_constant_override("line_spacing",-18); a.custom_minimum_size=Vector2(0,78); a.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM; a.clip_text=false; v.add_child(a); var b=UI.lab("વોલીબોલ" if Txt.lang=="gu" else "वॉलीबॉल",46,UI.AMB,800); b.add_theme_constant_override("outline_size",12); b.add_theme_color_override("font_outline_color",Color(0,0,0,.45)); v.add_child(b); var sp=Control.new(); sp.custom_minimum_size=Vector2(0,10); v.add_child(sp)
	var p=UI.btn(Txt.t("play"),func(): sfx.click(); setup_screen() if int(Cfg.d.tut)>0 else ask_tutor(),40,UI.RED); p.custom_minimum_size=Vector2(330,84); v.add_child(p); var tm=UI.btn(Txt.t("team"),func(): sfx.click(); team_screen(),28); tm.custom_minimum_size=Vector2(330,60); v.add_child(tm); var st=UI.btn(Txt.t("settings"),func(): sfx.click(); settings_screen(home),28,Color(.09,.15,.20,.92)); st.custom_minimum_size=Vector2(330,60); v.add_child(st); var le=UI.btn(Txt.t("learn"),func(): sfx.click(); start_tutor(),28,Color(.09,.15,.20,.92)); le.custom_minimum_size=Vector2(330,60); v.add_child(le); put(v,0,0,0,1,64,70,460,0)
	var j=HBoxContainer.new(); j.add_theme_constant_override("separation",8); var ic=TextureRect.new(); ic.texture=load("res://ui/jkstore.png"); ic.custom_minimum_size=Vector2(28,28); ic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; j.add_child(ic); j.add_child(UI.lab("JK Store",20,Color(1,1,1,.85))); put(j,0,1,0,1,66,-48,300,-16)
func row(v:VBoxContainer,k:String,c:Control):
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",18); var l=UI.lab(Txt.t(k),24,Color(1,1,1,.78)); l.custom_minimum_size=Vector2(190,44); l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; h.add_child(l); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(c); v.add_child(h)
func card(title:String,back:Callable)->VBoxContainer:
	var s=screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.55); put(sh,0,0,1,1); var p=UI.panel(); put(p,0,0,1,1,60,26,-60,-26); var o=VBoxContainer.new(); o.add_theme_constant_override("separation",12); p.add_child(o); var h=HBoxContainer.new(); var b=UI.btn("‹  "+Txt.t("back"),func(): sfx.click(); back.call(),24,Color(1,1,1,.10)); h.add_child(b); var l=UI.lab(title,34,UI.WHITE,800); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; h.add_child(l); var z=Control.new(); z.custom_minimum_size=Vector2(130,0); h.add_child(z); o.add_child(h); return o
func setup_screen():
	state="setup"; var v=card(Txt.t("play"),home); var n=[Txt.t("random")]
	for x in GD.TEAMS: n.append(Txt.t(x.k))
	row(v,"opp",UI.chips(n,int(Cfg.d.opp)+1,func(i): Cfg.d.opp=i-1; sfx.click())); row(v,"level",UI.chips([Txt.t("easy"),Txt.t("normal"),Txt.t("hard")],int(Cfg.d.lev),func(i): Cfg.d.lev=i; sfx.click())); var h2=HBoxContainer.new(); h2.add_theme_constant_override("separation",14); v.add_child(h2); var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h2.add_child(a); var b2=VBoxContainer.new(); b2.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h2.add_child(b2); row(a,"points",stepper(Cfg.d,"pts",3,50,[7,15,25])); row(b2,"nsets",UI.chips(["1","3","5"],int(Cfg.d.best),func(i): Cfg.d.best=i; sfx.click()))
	row(v,"time",UI.chips([Txt.t("tnow"),Txt.t("morning"),Txt.t("noon"),Txt.t("evening"),Txt.t("night")],int(Cfg.d.time),func(i): Cfg.d.time=i; world.apply_time(hour()); sfx.ambience(world.night>.5,false); sfx.click())); row(v,"wx",UI.chips([Txt.t("auto"),Txt.t("wx1"),Txt.t("wx2"),Txt.t("wx3"),Txt.t("wx4"),Txt.t("wx5")],int(Cfg.d.wx),func(i): Cfg.d.wx=i; world.set_weather(maxi(1,i)); sfx.weather(maxi(1,i)); sfx.click())); row(v,"ctl",UI.chips([Txt.t("ctl_all"),Txt.t("ctl_one")],1 if Cfg.d.one else 0,func(i): Cfg.d.one=i==1; sfx.click()))
	var g=Control.new(); g.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(g); var b=UI.btn(Txt.t("start"),func(): sfx.click(); Cfg.save(); start_match(),36,UI.RED); b.custom_minimum_size=Vector2(420,78); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(b)
func team_screen():
	state="team"; var v=card(Txt.t("team"),func(): Cfg.save(); showcase(); home()); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",24); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(h); var cb=CourtPick.new(); cb.custom_minimum_size=Vector2(430,0); cb.sel=slot; cb.pick.connect(func(i): slot=i; sfx.click(); team_screen()); h.add_child(cb)
	var r=VBoxContainer.new(); r.size_flags_horizontal=Control.SIZE_EXPAND_FILL; r.add_theme_constant_override("separation",10); h.add_child(r); r.add_child(UI.lab(Txt.t("pick"),21,Color(1,1,1,.75))); var sc=ScrollContainer.new(); sc.size_flags_vertical=Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; r.add_child(sc); var gr=GridContainer.new(); gr.columns=2; gr.size_flags_horizontal=Control.SIZE_EXPAND_FILL; gr.add_theme_constant_override("h_separation",10); gr.add_theme_constant_override("v_separation",10); sc.add_child(gr)
	for i in GD.HOME.size():
		var p=GD.HOME[i]; var inl=Cfg.d.line.find(i); var c=PlayerCard.new(); c.idx=i; c.on=inl>=0; c.me=int(Cfg.d.me)==i; c.custom_minimum_size=Vector2(0,92); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; gr.add_child(c); c.tapped.connect(func(): choose(i))
	var f=HBoxContainer.new(); f.add_theme_constant_override("separation",12); r.add_child(f); f.add_child(UI.btn(Txt.t("best"),func(): Cfg.d.line=GD.best_line(); slot=-1; sfx.click(); team_screen(),22,Color(1,1,1,.12))); f.add_child(UI.btn(Txt.t("random"),func():
		var a=range(14); a.shuffle(); Cfg.d.line=a.slice(0,6); slot=-1; sfx.click(); team_screen(),22,Color(1,1,1,.12))); f.add_child(UI.btn(Txt.t("mine"),func():
		if slot>=0: Cfg.d.me=Cfg.d.line[slot]
		sfx.click(); team_screen(),22,UI.AMB,UI.NAVY))
func choose(i:int):
	sfx.click(); var L=Cfg.d.line
	if slot<0: 
		var k=L.find(i)
		if k>=0: slot=k
		team_screen(); return
	var o=L.find(i)
	if o>=0: L[o]=L[slot]
	L[slot]=i; slot=-1; team_screen()
func settings_screen(back:Callable):
	var v=card(Txt.t("settings"),func(): Cfg.save(); back.call()); var oo=[Txt.t("off"),Txt.t("on")]
	row(v,"lang",UI.chips(["ગુજરાતી","हिन्दी"],0 if Cfg.d.lang=="gu" else 1,func(i): Cfg.d.lang="gu" if i==0 else "hi"; Txt.lang=Cfg.d.lang; sfx.click(); settings_screen(back)))
	row(v,"gfx",UI.chips([Txt.t("auto"),Txt.t("low"),Txt.t("med"),Txt.t("high")],int(Cfg.d.gfx)+1,func(i): Cfg.d.gfx=i-1; sfx.click(); regfx())); row(v,"cam",UI.chips([Txt.t("near"),Txt.t("mid"),Txt.t("far"),Txt.t("side")],int(Cfg.d.cam),func(i): Cfg.d.cam=i; sfx.click(); set_mv("cam_mode",i)))
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",30); v.add_child(h); var a=VBoxContainer.new(); var b=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; a.add_theme_constant_override("separation",12); b.add_theme_constant_override("separation",12); h.add_child(a); h.add_child(b)
	row(a,"sound",UI.chips(oo,1 if Cfg.d.snd else 0,func(i): Cfg.d.snd=i==1; sfx.on=Cfg.d.snd; sfx.ambience(world.night>.5,mv!=null); sfx.click(); sfx.music(Cfg.d.mus and Cfg.d.snd and mv==null))); row(b,"music",UI.chips(oo,1 if Cfg.d.mus else 0,func(i): Cfg.d.mus=i==1; sfx.click(); sfx.music(Cfg.d.mus and mv==null))); row(a,"rep",UI.chips(oo,1 if Cfg.d.rep else 0,func(i): Cfg.d.rep=i==1; sfx.click(); set_mv("replays",Cfg.d.rep))); row(b,"slow",UI.chips(oo,1 if Cfg.d.slow else 0,func(i): Cfg.d.slow=i==1; sfx.click(); set_mv("slowmo",1.0 if Cfg.d.slow else 0.0))); row(a,"vib",UI.chips(oo,1 if Cfg.d.vib else 0,func(i): Cfg.d.vib=i==1; sfx.click()))
	row(v,"rcam",UI.chips([Txt.t("auto"),Txt.t("c_corner"),Txt.t("c_spider"),Txt.t("c_orbit"),Txt.t("c_line"),Txt.t("c_hero"),Txt.t("c_net"),Txt.t("c_back")],int(Cfg.d.rcam),func(i): Cfg.d.rcam=i; sfx.click(); set_mv("rep_sel",i),19))
	var f=HBoxContainer.new(); f.add_theme_constant_override("separation",14); b.add_child(f); f.add_child(UI.btn(Txt.t("controls"),func(): sfx.click(); control_screen(back),26,UI.TEAL)); f.add_child(UI.btn(Txt.t("credits"),func(): sfx.click(); credits(back),22,Color(1,1,1,.10)))
func control_screen(back:Callable):
	var v=card(Txt.t("controls"),func(): Cfg.save(); settings_screen(back)); var oo=[Txt.t("off"),Txt.t("on")]
	row(v,"sens",UI.chips([Txt.t("slowv"),Txt.t("midv"),Txt.t("fastv")],int(Cfg.d.sens),func(i): Cfg.d.sens=i; sfx.click()))
	row(v,"joy",UI.chips([Txt.t("on"),Txt.t("joy_off")],0 if Cfg.d.joy else 1,func(i): Cfg.d.joy=i==0; sfx.click(); if sim: sim.auto_aim=not Cfg.d.joy))
	row(v,"b2",UI.chips([Txt.t("on"),Txt.t("b2_off")],0 if Cfg.d.b2 else 1,func(i): Cfg.d.b2=i==0; sfx.click()))
	row(v,"swap",UI.chips([Txt.t("left"),Txt.t("right")],1 if Cfg.d.swap else 0,func(i): Cfg.d.swap=i==1; sfx.click()))
	row(v,"bsz",UI.chips([Txt.t("small"),Txt.t("midv"),Txt.t("big")],int(Cfg.d.bsz),func(i): Cfg.d.bsz=i; sfx.click()))
	row(v,"ring",UI.chips(oo,1 if Cfg.d.ring else 0,func(i): Cfg.d.ring=i==1; sfx.click()))
	row(v,"hints",UI.chips(oo,1 if Cfg.d.hints else 0,func(i): Cfg.d.hints=i==1; sfx.click()))
func credits(back:Callable):
	var v=card(Txt.t("credits"),func(): settings_screen(back)); var sc=ScrollContainer.new(); sc.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(sc); var l=UI.lab(FileAccess.get_file_as_string("res://res/credits.txt"),18,Color(1,1,1,.85),500); l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; sc.add_child(l)
func set_mv(k:String,v):
	if mv: mv.set(k,v)
func first_scale(): scale3d=res_scale(); cap=scale3d; lo=maxf(.36,scale3d*.62); slow_n=0; good_n=0; get_viewport().scaling_3d_scale=scale3d; get_viewport().msaa_3d=Viewport.MSAA_2X if quality()>0 else Viewport.MSAA_DISABLED
func regfx():
	if mv: return
	relight=false; first_scale()
	var h=world.hour; world.queue_free(); world=World.new(h,quality()); add_child(world); move_child(world,0); sfx.attach(world)
# ---------- match
func stepper(d:Dictionary,k:String,lo_:int,hi_:int,quick:Array)->HBoxContainer: # any number the player likes
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",8); var l=UI.lab(str(int(d[k])),30,UI.AMB,800); l.custom_minimum_size=Vector2(54,44); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; var set_=func(x:int): d[k]=clampi(x,lo_,hi_); l.text=str(int(d[k])); sfx.click()
	var m=UI.btn("−",func(): set_.call(int(d[k])-1),28,Color(1,1,1,.14)); var p=UI.btn("+",func(): set_.call(int(d[k])+1),28,Color(1,1,1,.14)); m.custom_minimum_size=Vector2(56,44); p.custom_minimum_size=Vector2(56,44); h.add_child(m); h.add_child(l); h.add_child(p)
	for q in quick: h.add_child(UI.btn(str(q),func(): set_.call(q),21,Color(1,1,1,.10),UI.WHITE,12))
	return h
func ask_tutor(): # first time only
	state="ask"; var v=card(Txt.t("learn"),home); var z=Control.new(); z.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(z); var a=UI.lab(Txt.t("tq"),46,UI.AMB,800); a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a); var b=UI.lab(Txt.t("tq2"),26,Color(1,1,1,.85)); b.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(b); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",20); v.add_child(h)
	var y=UI.btn(Txt.t("tyes"),func(): sfx.click(); start_tutor(),32,UI.RED); y.custom_minimum_size=Vector2(300,78); h.add_child(y); var n=UI.btn(Txt.t("tno"),func(): sfx.click(); Cfg.d.tut=1; Cfg.save(); setup_screen(),28,Color(1,1,1,.12)); n.custom_minimum_size=Vector2(300,78); h.add_child(n); var z2=Control.new(); z2.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(z2)
var tutor:Tutor
func drop_match():
	if show_n: show_n.queue_free()
	show_n=null
	if tutor: tutor.queue_free()
	tutor=null
	if mv: mv.queue_free()
	if hud: hud.queue_free()
	mv=null; hud=null
func start_tutor():
	clear(); sfx.music(false); drop_match(); sim=Sim.new(); sim.human=0; sim.windows=1.8; sim.start(GD.home_team(GD.best_line()),GD.away_team(.4,5),{"seed":3})
	mv=MatchView.new(); add_child(mv); mv.setup(sim,GD.home_kit(),GD.kit(GD.TEAMS[1].c),court); mv.cam_mode=1; mv.slowmo=0.0; mv.blob_a=.62 if world.night>.4 and world.quality<2 else .34; hud=Hud.new(); ui.add_child(hud); hud.sim=sim; hud.mv=mv; hud.okit=GD.kit(GD.TEAMS[1].c); mv.event.connect(on_ev); state="tut"; world.set_teams(GD.home_kit(),GD.home_kit()); sfx.ambience(world.night>.5,false)
	tutor=Tutor.new(); ui.add_child(tutor); tutor.done.connect(func(play:bool):
		leave()
		if play: setup_screen()); tutor.begin(sim,mv,hud,sfx)
func start_match():
	clear(); sfx.music(false)
	drop_match()
	if relight: regfx()
	opp_i=int(Cfg.d.opp) if Cfg.d.opp>=0 else randi()%GD.TEAMS.size(); var T=GD.TEAMS[opp_i]; var lv=[.25,.55,.85][int(Cfg.d.lev)]; sim=Sim.new(); sim.human=0; sim.windows=[1.6,1.2,.95][int(Cfg.d.lev)]; sim.skill=[[.60,.40],[.63,.70],[.66,.90]][int(Cfg.d.lev)]
	sim.start(GD.home_team(Cfg.d.line),GD.away_team(lv,randi()),{"target":int(Cfg.d.pts),"best_of":[1,3,5][int(Cfg.d.best)],"last_target":mini(15,int(Cfg.d.pts))}); var me=Cfg.d.line.find(int(Cfg.d.me))
	if Cfg.d.one:
		sim.lock_p=me if me>=0 else 3; sim.ctl=sim.lock_p
	var wk=int(Cfg.d.wx) if int(Cfg.d.wx)>0 else World.auto_weather(world.hour,randf()); world.set_weather(wk); sfx.wx=wk; sim.wet=1.0 if wk==3 else 0.0; sim.auto_aim=not Cfg.d.joy; world.set_teams(GD.home_kit(),GD.kit(T.c),true); crowd0=World.crowd_base(world.hour,wk); world.crowd_set(crowd0); mpc=[0,0]
	mv=MatchView.new(); add_child(mv); mv.setup(sim,GD.home_kit(),GD.kit(T.c),court); mv.rep_sel=int(Cfg.d.rcam); mv.night=world.night; mv.cam_mode=int(Cfg.d.cam); mv.replays=Cfg.d.rep; mv.blob_a=.62 if world.night>.4 and world.quality<2 else .34; mv.slowmo=1.0 if Cfg.d.slow else 0.0; mv.event.connect(on_ev); hud=Hud.new(); ui.add_child(hud); hud.sim=sim; hud.mv=mv; hud.opp=T.k; hud.okit=GD.kit(T.c); hud.pause.connect(pause_menu); hud.skip.connect(func():
		if hud.intro: intro_t=99.0
		elif hud.cine: mv.stop_cine()
		else: mv.stop_replay()); hud.angle.connect(func(): mv.next_angle(); sfx.click())
	state="match"; intro_t=0.0; mv.intro=1.0; hud.intro=true; sim.ph_t=sim.t+5.2; sfx.ambience(world.night>.5,true); sfx.cr("dhol_hit",-3); sfx.cr("chant",-5); world.excite(.9,.3); Cfg.d.played=int(Cfg.d.played)+1
func intro_cam(dt:float):
	intro_t+=dt; var k=intro_t
	for i in 2: gate[i].rotation.y=(1.0 if i==0 else -1.0)*smoothstep(.5,2.0,k)*1.75
	var P=[[0.0,Vector3(0,1.7,24.5),Vector3(0,2.2,17)],[1.6,Vector3(0,1.8,21.2),Vector3(0,1.9,14)],[3.1,Vector3(-1.2,2.0,14.8),Vector3(0,1.6,4)],[4.4,Vector3(-3.2,2.4,11.8),Vector3(.6,1.5,0)],[5.6,mv.cam_p*0+Vector3(0,4.5,14.3),Vector3(0,1.25,-1.4)]]
	if k>=5.6:
		mv.intro=0.0; hud.intro=false; mv.cam_p=P[4][1]; mv.cam_t=P[4][2]; intro_t=-1.0
		for i in 2: gate[i].rotation.y=(1.0 if i==0 else -1.0)*1.75
	else:
		for i in 4:
			if k<P[i+1][0]:
				var u=(k-P[i][0])/(P[i+1][0]-P[i][0]); var a=P[maxi(i-1,0)]; var b=P[i]; var c=P[i+1]; var d=P[mini(i+2,4)]; mv.cam.look_at_from_position(b[1].cubic_interpolate(c[1],a[1],d[1],u),b[2].cubic_interpolate(c[2],a[2],d[2],u)); break
func build_gate():
	var pil=Court.mat(Color("d9b98c"),.85); var red=Court.mat(Color("8f3b22"),.8); var ir=Court.mat(Color("26333b"),.5,.5); var g=Node3D.new(); add_child(g); g.position=Vector3(0,0,17.4)
	for s in [-1,1]: court.box(Vector3(.62,3.5,.62),Vector3(s*3.5,1.75,0),pil,g); court.box(Vector3(.8,.16,.8),Vector3(s*3.5,3.55,0),red,g); court.box(Vector3(.72,.35,.72),Vector3(s*3.5,.17,0),red,g)
	court.box(Vector3(7.6,.85,.30),Vector3(0,3.95,0),red,g)
	for sd in [1,-1]:
		var l=Label3D.new(); l.text="ગોવિંદ પાર્ક"; l.font=UiFont.f(800); l.font_size=120; l.pixel_size=.0052; l.modulate=Color("fff3d6"); l.outline_size=10; l.position=Vector3(0,3.96,sd*.17); l.rotation.y=0.0 if sd>0 else PI; l.shaded=false; g.add_child(l)
	var gl=OmniLight3D.new(); gl.position=Vector3(0,4.4,2.6); gl.omni_range=9.0; gl.light_energy=1.5; gl.light_color=Color(1,.86,.62); g.add_child(gl)
	for i in 2:
		var h=Node3D.new(); var s=-1.0 if i==0 else 1.0; h.position=Vector3(s*3.16,0,0); g.add_child(h); gate.append(h)
		for y in [.25,1.2,2.15]: court.box(Vector3(3.1,.06,.05),Vector3(-s*1.57,y,0),ir,h)
		for k in 13: court.box(Vector3(.035,2.1,.035),Vector3(-s*(.06+k*.252),1.22,0),ir,h)
func on_ev(e:Dictionary):
	var home=func(p): return sim.pl[p].team==0
	match e.e:
		"hit":
			var p:Vector3=e.pos; var q=e.get("q",.5); var v=e.get("v",6.0)
			match e.kind:
				"spike":
					sfx.v("spike",p,2.0+clampf((v-14)*.35,-2,4)); sfx.heat=minf(1,sfx.heat+.25)
					if home.call(e.p): world.excite(.55,.2)
				"serve": sfx.v("serve",p,1.0)
				"block": sfx.v("block",p,3.0); world.excite(.7,.7); sfx.heat=1.0
				"set": sfx.v("set",p,-3.0)
				"tip","roll": sfx.v("set",p,-1.0)
				_: sfx.v("bump",p,clampf(-3+v*.25,-3,3))
			if e.kind in ["dig","dive"] and v>11.0: sfx.cr("cheer_mid",-12); world.excite(.5,.5)
			if e.get("dv","")=="pancake": hud.pop(Txt.t("pancake"),UI.AMB,p+Vector3.UP*1.2,48); world.excite(.8,.8); sfx.cr("cheer_mid",-6)
			if e.has("to") and home.call(e.p):
				var nm=sim.pl[e.to].name
				for i in 14:
					if GD.HOME[i][0]==nm and randf()<.45: sfx.cr("call%d"%i,-7)
			if hud and e.p==sim.ctl: hud.buzz(22 if e.kind in ["spike","block"] else 10)
		"floor": sfx.v("floor",e.pos,clampf(-4+e.v*.4,-4,4))
		"net": sfx.at("net",e.pos,0.0)
		"dive": var p=sim.pl[e.p]; sfx.at("slide",Vector3(p.pos.x,.2,p.pos.y),-3)
		"jump": pass
		"wall": hud.pop(Txt.t("triple"),UI.AMB if e.team==0 else Color("ff8a5c"),Vector3(sim.attack.pc.x,3.7,0),42)
		"cine":
			hud.cine=e.on
			if e.on: sfx.one(sfx.voice if not sfx.voice.playing else sfx.ui,"heart",0.0); sfx.heat=0.0
		"whistle": sfx.at("whistle",Vector3(-6.1,3,0),1.0)
		"judge":
			if e.lab!="none" or e.kind!="block":
				var c={"perfect":Color("35f08a"),"great":Color("ffd34d"),"ok":Color("ffffff"),"early":Color("ff8a5c"),"late":Color("ff8a5c"),"none":Color("c9d2d8")}[e.lab]; var p=sim.pl[e.p]; hud.pop(Txt.t(e.lab),c,Vector3(p.pos.x,p.y+2.5,p.pos.y),44 if e.lab=="perfect" else 36)
				if e.lab=="perfect": sfx.one(sfx.ui,"perfect",-10)
				elif e.lab=="great": sfx.one(sfx.ui,"good",-13)
		"point": on_point(e)
		"setup":
			for h in 2:
				var tg=sim.set_target(); var s=sim.score
				if s[h]>=tg-1 and s[h]>s[1-h]:
					var mp=sim.sets[h]==sim.best_of/2
					if mp and state=="match" and Cfg.d.rep and mpc[h]<2: mpc[h]+=1; mv.start_cine(sim.server)
					hud.banner(Txt.t("matchpt" if mp else "setpt"),Txt.t("gp") if h==0 else Txt.t(hud.opp),UI.AMB.darkened(.15),2.9 if mp else 1.5); sfx.one(sfx.voice,"v_matchpoint" if mp else "v_setpoint",-5)
		"replay":
			hud.replay=e.on
			if e.on: sfx.heat=.6
func on_point(e:Dictionary):
	var w=e.win==0; sfx.at("whistle2" if not e.match_end else "whistle_long",Vector3(-6.1,3,0),1.0); var who=sim.pl[e.p].name if e.p>=0 and e.why in ["kill","ace","block","tool"] else ""
	hud.banner(Txt.t(e.why),(who if who!="" else (Txt.t("point")+": "+(Txt.t("gp") if w else Txt.t(hud.opp)))),UI.TEAL if w else UI.RED,2.1)
	if w:
		sfx.cr("cheer_big",0.0); world.excite(1.0,.15); sfx.heat=1.0
		if e.rally>8 or randf()<.25: sfx.cr("dhol_hit",-4)
	else:
		sfx.cr("ohh",-3); sfx.cr("cheer_big",-5,.93); world.excite(.12,1.0)
	var vv={"ace":"v_ace","block":"v_block","kill":"v_kill","out":"v_out","serve_out":"v_out"}.get(e.why,""); if e.rally>=12: vv="v_rally"
	if vv!="" and (w or vv in ["v_out","v_rally"]) and randf()<.7: get_tree().create_timer(.75).timeout.connect(func(): sfx.one(sfx.voice,vv,-5))
	if w and randf()<.35: get_tree().create_timer(1.9).timeout.connect(func(): sfx.cr("chant",-8))
	var pr=float(maxi(e.score[0],e.score[1]))/maxf(1.0,sim.set_target()); world.crowd_set(crowd0+(1.0-crowd0)*clampf(pr*.7+.18*(sim.sets[0]+sim.sets[1]),0,1)*(.45 if sim.wet>0 else 1.0))
	if e.match_end: over_wait()
	elif e.set_end: get_tree().create_timer(2.2).timeout.connect(func(): hud.banner(Txt.t("setwon" if w else "setlost"),"%d - %d"%[sim.set_scores[-1][0],sim.set_scores[-1][1]],UI.TEAL if w else UI.RED,2.2); sfx.one(sfx.voice,"v_set",-5))
func over_wait(): # let the last replay and the winners' moment play out
	var m=mv; await get_tree().create_timer(4.6).timeout
	while mv==m and state=="match" and hud and hud.replay: await get_tree().create_timer(.2).timeout
	if mv==m and mv.replays: await get_tree().create_timer(2.6).timeout
	if mv==m: result()
func pause_menu():
	if state!="match": return
	state="pause"; mv.paused=true; hud.visible=false; var s=screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.6); put(sh,0,0,1,1); var p=UI.panel(); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",12); p.add_child(v); var l=UI.lab(Txt.t("pause"),34,UI.WHITE,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	for x in [["resume",resume,UI.RED],["settings",func(): settings_screen(func(): state="match"; pause_menu()),UI.TEAL],["restart",func(): start_match(),Color(1,1,1,.12)],["exit",func(): leave(),Color(1,1,1,.12)]]:
		var c:Callable=x[1]; var b=UI.btn(Txt.t(x[0]),func(): sfx.click(); c.call(),28,x[2]); b.custom_minimum_size=Vector2(380,62); v.add_child(b)
	put(p,.5,.5,.5,.5,-216,-195,216,195)
func resume(): clear(); state="match"; mv.paused=false; hud.visible=true
func leave():
	clear()
	if mv: mv.queue_free()
	if hud: hud.queue_free()
	if tutor: tutor.queue_free()
	tutor=null; mv=null; hud=null; sim=null; Cfg.save(); world.set_weather(1); world.set_teams(GD.home_kit(),GD.home_kit()); world.crowd_set(World.crowd_base(world.hour,1)); sfx.wx=1; showcase(); home()
func result():
	if not sim or state not in ["match","pause"]: return
	state="result"; mv.stop_replay(); hud.visible=false; var w=sim.sets[0]>sim.sets[1]; if w: Cfg.d.wins=int(Cfg.d.wins)+1
	Cfg.save(); sfx.one(sfx.voice,"v_win" if w else "v_lose",-3); sfx.cr("cheer_big" if w else "cheer_mid",-2)
	if w: sfx.cr("chant",-6)
	sfx.music(Cfg.d.mus); var s=screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.45); put(sh,0,0,1,1); var p=UI.panel(); put(p,0,0,1,1,70,18,-70,-18); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",8); p.add_child(v); var l=UI.lab(Txt.t("won" if w else "lost"),50,UI.AMB if w else UI.WHITE,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); var ss=""
	for q in sim.set_scores: ss+="%d-%d    "%[q[0],q[1]]
	var m=UI.lab("%s  %d - %d  %s"%[Txt.t("gp"),sim.sets[0],sim.sets[1],Txt.t(hud.opp)],28); m.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(m); var n=UI.lab(ss.strip_edges(),24,Color(1,1,1,.75)); n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(n)
	var best=0; var br=-1.0
	for i in 12:
		var q=sim.pl[i]; var rt=GD.rate(q.stats,(q.team==0)==w)
		if (q.team==0)==w and rt>br: br=rt; best=i
	var two=HBoxContainer.new(); two.add_theme_constant_override("separation",22); two.alignment=BoxContainer.ALIGNMENT_CENTER; v.add_child(two); var vl=UI.lab(Txt.t("vote"),22,UI.AMB); vl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for tm in 2:
		var c=VBoxContainer.new(); c.add_theme_constant_override("separation",4); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; two.add_child(c)
		for i in range(tm*6,tm*6+6):
			var r2=RateRow.new(); r2.p=sim.pl[i]; r2.r=GD.rate(sim.pl[i].stats,(tm==0)==w); r2.hero=i==best; r2.custom_minimum_size=Vector2(0,46); c.add_child(r2); r2.tapped.connect(func():
				if voted: return
				voted=true; r2.mine=true; var nm=r2.p.name
				if r2.p.team==0: Cfg.d.votes[nm]=int(Cfg.d.votes.get(nm,0))+1; Cfg.save()
				vl.text="%s: %s"%[Txt.t("voted"),nm]; sfx.one(sfx.ui,"perfect",-8); r2.queue_redraw())
	voted=false; v.add_child(vl)
	var mv_=UI.lab("%s: %s  %.1f     %s: %d"%[Txt.t("mvp"),sim.pl[best].name,br,Txt.t("longest"),sim.longest],24,UI.WHITE); mv_.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(mv_); var z=Control.new(); z.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(z); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",18); v.add_child(h); var a=UI.btn(Txt.t("again"),func(): sfx.click(); start_match(),30,UI.RED); a.custom_minimum_size=Vector2(260,64); h.add_child(a); var b=UI.btn(Txt.t("home"),func(): sfx.click(); leave(),30); b.custom_minimum_size=Vector2(200,64); h.add_child(b)
var voted:=false; var hk:=""; var crowd0:=1.0; var mpc:=[0,0]
func _process(dt:float):
	if OS.has_feature("emu") and state!=seen_state: seen_state=state; print("screen ",state)
	t+=dt
	if show_n and is_instance_valid(show_n) and is_instance_valid(show_cam):
		var a=sin(t*.16)*.28; show_cam.look_at_from_position(Vector3(.35+a*2.2,1.42,9.0),Vector3(.35+a*.3,1.18,4.4))
	if intro_t>=0.0 and mv: intro_cam(dt)
	if hud and sim and state in ["match","tut"] and not hud.intro and not hud.replay:
		var c=sim.context()[0]; var k={"b_serve":"h_serve","b_recv":"h_recv","b_over":"h_recv","b_set":"h_set","b_smash":"h_smash","b_block":"h_block","b_dig":"h_dig"}.get(c,"")
		if c!=hk and state=="match":
			hk=c
			if k!="" and sim.ph!=Sim.SETUP: hud.say_hint(k)
			elif k!="": hk=""
		if sim.ph==Sim.RALLY and not sim.plan.is_empty() and sim.plan.get("p",-1)==sim.ctl and sim.plan.type=="spike":
			var ax=-sim.mv.x*4.0; var az=6.6+sim.mv.y*(1.9 if sim.mv.y>0 else 3.4); var w=sim.w(1,ax,az); court.aim.visible=true; court.aim.position=Vector3(w.x,.03,w.y); court.aim.material_override.set_shader_parameter("col",Color(1,.3,.2)); court.aim.material_override.set_shader_parameter("k",.25)
	adapt(dt)
func adapt(dt:float): # keep it smooth: lower the 3D resolution first, then the detail; never the text
	if state!="match" or get_tree().paused or hud.intro or hud.replay: fps_t=0; fps_n=0; return
	fps_t+=dt; fps_n+=1
	if fps_t<2.0: return
	var f=fps_n/fps_t; fps_t=0; fps_n=0
	if OS.has_feature("emu"): print("fps %.1f scale %.2f score %s phase %d"%[f,scale3d,str(sim.score),sim.ph]); return
	if f<50:
		slow_n+=1; good_n=0
		if slow_n<2 and f>40: return
		if scale3d>lo+.01: cap=scale3d-.04; scale3d=maxf(lo,scale3d*clampf(f/56.0,.72,.93)); slow_n=0
		elif slow_n>3 and f<44 and int(Cfg.d.gfx)<0 and int(Cfg.d.down)<2: Cfg.d.down=int(Cfg.d.down)+1; Cfg.save(); slow_n=-999; relight=true
	else:
		slow_n=mini(slow_n,0); good_n+=1
		if f>58 and good_n>5 and scale3d+.05<=cap: scale3d+=.05; good_n=0
	get_viewport().scaling_3d_scale=scale3d
func _notification(w:int):
	if w==NOTIFICATION_WM_GO_BACK_REQUEST:
		match state:
			"match":
				if hud and hud.replay: mv.stop_replay()
				elif hud and hud.cine: mv.stop_cine()
				else: pause_menu()
			"tut": tutor.finish(false)
			"pause": resume()
			"setup","team","ask": home()
			"home": get_tree().quit()
	elif w==NOTIFICATION_APPLICATION_PAUSED and state=="match" and mv and not hud.intro: pause_menu()
class CourtPick extends Control:
	signal pick(i:int)
	var sel:=-1
	func spots()->Array:
		var w=size.x; var h=size.y; var o=[]
		for q in [Vector2(.80,.80),Vector2(.80,.36),Vector2(.5,.26),Vector2(.20,.36),Vector2(.20,.80),Vector2(.5,.70)]: o.append(Vector2(q.x*w,q.y*h))
		return o
	func _draw():
		var w=size.x; var h=size.y; draw_style_box(UI.sb(Color("b98a58"),16,0),Rect2(0,h*.06,w,h*.94)); draw_rect(Rect2(14,h*.10,w-28,h*.86),Color(1,1,1,.9),false,3); draw_line(Vector2(14,h*.46),Vector2(w-14,h*.46),Color(1,1,1,.7),2); draw_rect(Rect2(0,h*.045,w,12),Color("20303a")); var S=spots(); var f=UiFont.f(800)
		for i in 6:
			var p=GD.HOME[Cfg.d.line[i]]; var c=S[i]; draw_circle(c+Vector2(0,3),38,Color(0,0,0,.3)); draw_circle(c,38,UI.AMB if i==sel else UI.TEAL); draw_arc(c,38,0,TAU,40,Color.WHITE,3,true); var z=f.get_string_size(p[1],0,-1,34).x; draw_string(f,c+Vector2(-z/2,12),p[1],0,-1,34,UI.NAVY if i==sel else Color.WHITE); var n=p[0]+(" ★" if false else ""); var u=f.get_string_size(n,0,-1,21).x; draw_string_outline(f,c+Vector2(-u/2,60),n,0,-1,21,6,Color(0,0,0,.6)); draw_string(f,c+Vector2(-u/2,60),n,0,-1,21,Color.WHITE); var r=Txt.t("r_"+GD.ROLES[i]); var rw=f.get_string_size(r,0,-1,16).x; draw_string(f,c+Vector2(-rw/2,79),r,0,-1,16,Color(1,1,1,.85))
	func _gui_input(e:InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index==1:
			var S=spots()
			for i in 6:
				if e.position.distance_to(S[i])<52: pick.emit(i); return
class PlayerCard extends Button:
	signal tapped
	var idx:=0; var on:=false; var me:=false
	func _ready():
		focus_mode=Control.FOCUS_NONE; mouse_filter=Control.MOUSE_FILTER_PASS; pressed.connect(func(): tapped.emit())
		for k in ["normal","hover","pressed"]: add_theme_stylebox_override(k,UI.sb(Color(.055,.49,.525,.55) if on else Color(1,1,1,.08),14,10,2 if me else 0,UI.AMB))
	func _draw():
		var vt=int(Cfg.d.votes.get(GD.HOME[idx][0],0))
		if vt>0: RateRow.heart(self,Vector2(20,68),6.0,UI.RED); draw_string(UiFont.f(700),Vector2(32,74),str(vt),0,-1,16,Color(1,1,1,.85))
		var p=GD.HOME[idx]; var f=UiFont.f(800); var g=UiFont.f(700); draw_string(f,Vector2(14,48),p[1],0,-1,38,UI.AMB); draw_string(f,Vector2(72,34),p[0],0,-1,24,Color.WHITE); draw_string(g,Vector2(72,58),Txt.t("r_"+p[4]),0,-1,17,Color(1,1,1,.7)); var A=[["a_pw",7],["a_jmp",6],["a_spd",5],["a_rec",8],["a_st",9],["a_blk",10]]; var x0=size.x*.50; var cw=(size.x*.5-14)/3
		for i in 6:
			var q=Vector2(x0+(i%3)*cw,10+(i/3)*40); draw_string(g,q+Vector2(0,15),Txt.t(A[i][0]),0,-1,14,Color(1,1,1,.7)); draw_rect(Rect2(q+Vector2(0,21),Vector2(cw-10,6)),Color(0,0,0,.35)); draw_rect(Rect2(q+Vector2(0,21),Vector2((cw-10)*p[A[i][1]],6)),UI.AMB if p[A[i][1]]>.8 else Color(.4,.9,.75))
class RateRow extends Button: # one line of the result: number, name, what they did, marks out of ten, vote
	signal tapped
	var p:Ply; var r:=6.0; var hero:=false; var mine:=false
	func _ready():
		focus_mode=Control.FOCUS_NONE; pressed.connect(func(): tapped.emit())
		for k in ["normal","hover","pressed"]: add_theme_stylebox_override(k,UI.sb(Color(1,1,1,.13 if hero else .07),12,10,2 if hero else 0,UI.AMB))
	static func heart(c:CanvasItem,q:Vector2,s:float,col:Color): c.draw_circle(q+Vector2(-s*.48,-s*.3),s*.55,col); c.draw_circle(q+Vector2(s*.48,-s*.3),s*.55,col); c.draw_colored_polygon(PackedVector2Array([q+Vector2(-s*.98,-s*.08),q+Vector2(s*.98,-s*.08),q+Vector2(0,s*1.05)]),col)
	func _draw():
		var f=UiFont.f(800); var g=UiFont.f(700); draw_string(f,Vector2(14,31),p.num,0,-1,24,UI.AMB); draw_string(f,Vector2(58,31),p.name,0,-1,23,Color.WHITE); var x=size.x-318; var st=p.stats
		for k in [["s_kill",st.kill],["s_block",st.block],["s_ace",st.ace],["s_dig",st.dig]]:
			var w=g.get_string_size(Txt.t(k[0]),0,-1,13).x; draw_string(g,Vector2(x+25-w*.5,17),Txt.t(k[0]),0,-1,13,Color(1,1,1,.6)); var n=str(k[1]); draw_string(f,Vector2(x+25-f.get_string_size(n,0,-1,20).x*.5,38),n,0,-1,20,Color.WHITE if k[1]>0 else Color(1,1,1,.35)); x+=52
		var c=Color("2fae6a") if r>=8.0 else UI.TEAL if r>=6.5 else Color("8a7a3a") if r>=5.0 else Color("8a3a30"); draw_style_box(UI.sb(c,9,0),Rect2(size.x-104,8,56,30)); var t="%.1f"%r; draw_string(f,Vector2(size.x-76-f.get_string_size(t,0,-1,22).x*.5,31),t,0,-1,22,Color.WHITE)
		heart(self,Vector2(size.x-24,23),9.0,UI.RED if mine else Color(.36,.42,.47))
