extends Node
var world:World; var court:Court; var mv:MatchView; var sim:Sim; var hud:Hud; var sfx:Sfx; var ui:CanvasLayer; var scr:Control; var show_n:Node3D; var show_cam:Camera3D; var state:="load"; var t:=0.0; var gate:=[]; var opp_i:=0; var fps_t:=0.0; var fps_n:=0; var scale3d:=1.0; var lo:=.5; var cap:=1.0; var slow_n:=0; var good_n:=0; var relight:=false; var seen_state:=""; var slot:=-1; var intro_t:=-1.0; var veil:ColorRect; var pending:=[]; var soc:Social; var guard:Gate; var crew:Crew; var filmer:Filmer; var ads:Ads; var fest:Fest
func _ready():
	Cfg.load_()
	if OS.has_feature("emu"): Cfg.d.wx=3
	get_window().content_scale_factor=1.0; Engine.max_fps=60; get_tree().quit_on_go_back=false
	ui=CanvasLayer.new(); ui.layer=5; add_child(ui); sfx=Sfx.new(); add_child(sfx); sfx.on=Cfg.d.snd
	Prog.P(); my_seed(); pg=Pages.new(); pg.m=self; add_child(pg); soc=Social.new(); soc.m=self; add_child(soc); pg.club=Club.new(); pg.club.m=self; pg.club.pg=pg; add_child(pg.club); guard=Gate.new(); guard.m=self; add_child(guard); Phone.front(true); filmer=Filmer.new(); filmer.m=self; add_child(filmer); media=Media.new(); media.m=self; add_child(media)
	splash(); await get_tree().create_timer(.4).timeout; first_scale()
	world=World.new(hour(),quality()); add_child(world); await get_tree().process_frame; step(.7); await get_tree().process_frame; court=Court.new(); add_child(court); court.build(); build_gate(); await get_tree().process_frame; sfx.attach(world); Style.apply(court,world); step(.8); await get_tree().process_frame; press(); step(.9); await get_tree().process_frame; showcase(); get_weather(); get_week(); await get_tree().create_timer(.5).timeout; await open_home()
	if OS.has_feature("emu") and not by_link: var tr=Tour.new(); tr.m=self; add_child(tr); tr.go()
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
func my_seed(): randomize()
func get_weather(): # what the sky over Surat is doing right now, free and without a key
	if not Cfg.d.get("realwx",true) or OS.has_feature("emu"): return
	var r=HTTPRequest.new(); r.timeout=8.0; add_child(r); r.request_completed.connect(func(res,code,head,body):
		r.queue_free()
		for q in head: # the server's own clock: the phone's date cannot be used to cheat the calendar
			if q.to_lower().begins_with("date:"): var u=http_time(q.substr(5).strip_edges()); if u>1.7e9: Prog.skew=clampf(u-Time.get_unix_time_from_system(),-4.0e8,4.0e8); if absf(Prog.skew)<90: Prog.skew=0.0
		if res!=0 or code!=200: return
		var j=JSON.parse_string(body.get_string_from_utf8()); if not j is Dictionary or not j.has("current"): return
		var c=int(j.current.get("weather_code",0)); var w=float(j.current.get("wind_speed_10m",0)); surat_wx=3 if c in [51,53,55,56,57,61,63,65,66,67,80,81,82,95,96,99] else 4 if c in [45,48] else 5 if w>22.0 else 2 if c==3 else 1
		if state=="home" and int(Cfg.d.time)==0: world.set_weather(surat_wx); sfx.weather(surat_wx))
	r.request("https://api.open-meteo.com/v1/forecast?latitude=21.23&longitude=72.86&current=weather_code,wind_speed_10m")
var week:={}
func get_week(): # match of the week, chosen by the store's owner in one small file on GitHub
	if OS.has_feature("emu"): return
	var r=HTTPRequest.new(); r.timeout=8.0; add_child(r); r.request_completed.connect(func(res,code,_h,body):
		r.queue_free(); var j=JSON.parse_string(body.get_string_from_utf8()) if res==0 and code==200 else null
		if j is Dictionary and j.get("on",false): week=j)
	r.request("https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/com.jk.volleyball/week.json")
static func http_time(x:String)->float: # "Thu, 31 Dec 2026 10:20:30 GMT"
	var p=x.split(" "); if p.size()<5: return 0.0
	var mo=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"].find(p[2])+1; return float(Time.get_unix_time_from_datetime_string("%s-%02d-%02dT%s"%[p[3],mo,int(p[1]),p[4]]))
func hour()->float: return [World.now_hour(),7.8,13.0,17.3,20.6][int(Cfg.d.time)]
func clear():
	if scr: scr.queue_free(); scr=null
func screen()->Control:
	clear(); scr=Control.new(); scr.set_anchors_preset(Control.PRESET_FULL_RECT); scr.theme=Theme.new(); ui.add_child(scr); return scr
func put(c:Control,l:float,tp:float,r:float,b:float,ol:=0.0,ot:=0.0,or_:=0.0,ob:=0.0): c.anchor_left=l; c.anchor_top=tp; c.anchor_right=r; c.anchor_bottom=b; c.offset_left=ol; c.offset_top=ot; c.offset_right=or_; c.offset_bottom=ob; scr.add_child(c)
var spl
func splash(): # boot.gd has already put the picture up; a test that starts here makes its own
	spl=Engine.get_meta("spl") if Engine.has_meta("spl") and is_instance_valid(Engine.get_meta("spl")) else null
	if spl==null: var c=CanvasLayer.new(); c.layer=20; add_child(c); spl=load("res://src/spl.gd").new(); c.add_child(spl)
	if sfx and sfx.on and OS.get_environment("NOLOGO")=="": sfx.sting("logo",-6)
	spl.ln=[Txt.t("gp"),Txt.p("વોલીબોલ","वॉलीबॉल")]; spl.foot=Txt.p("નિયમો  •  પ્રાઇવસી","नियम  •  प्राइवेसी"); spl.goal=.55
func step(k:float):
	if is_instance_valid(spl): spl.goal=k; spl.k=maxf(spl.k,k-.12)
# ---------- 3D front page
var show_view:=""; var show_first:=-1; var show_spin:=false; var show_a:Array[Athlete]=[]; var show_yaw:=0.0
func showcase(first:=-1):
	if show_n: show_n.queue_free()
	if hub_n and is_instance_valid(hub_n): hub_n.queue_free(); hub_n=null
	show_first=first; show_a.clear(); show_n=Node3D.new(); add_child(show_n); var L=Cfg.d.line; var me=int(Cfg.d.me) if first<0 else first; var ids=[me]
	for i in L:
		if i!=me and ids.size()<3: ids.append(i)
	for k in 3:
		var d=GD.ply(ids[k],"OP"); var a=Athlete.new(); show_n.add_child(a); a.setup("b0",d.head,GD.home_kit(),d.num,d.nm,d.h,d.look); a.position=[Vector3(1.25,0,5.6),Vector3(2.35,0,4.7),Vector3(.15,0,4.6)][k]; a.rotation.y=[.0,-.22,.2][k]; a.ap.play("idle"); a.ap.seek(k*1.7); show_a.append(a)
		if k==0: a.ik.look_w=.5; a.ik.look=Vector3(0,1.7,14)
		elif first>=0: a.visible=false
	var kl=OmniLight3D.new(); kl.position=Vector3(-1.2,2.6,8.4); kl.omni_range=9.0; kl.light_energy=lerpf(.55,2.0,world.night); kl.light_color=Color(1,.93,.84); kl.light_specular=.3; show_n.add_child(kl)
	show_cam=Camera3D.new(); show_cam.fov=38; show_cam.far=400; show_n.add_child(show_cam); show_cam.make_current(); court.ballp.position=Vector3(1.75,.108,6.3) if first>=0 or state!="load" and state!="home" else Vector3(.66,.108,5.05); court.mark.visible=false; court.aim.visible=false; world.excite(.2,.2); sfx.ambience(world.night>.5,false); Style.apply(court,world)
func show_play(c:String): # try a celebration on the player at the front
	if show_a.size() and is_instance_valid(show_a[0]): var a=show_a[0].ap; a.play(c,.2); a.queue("idle")
func show_look(dt:float): # where the front-page camera stands: the team, one player, the ball, the net, the whole court
	if state=="home" and hub and is_instance_valid(hub):
		if fly>=0.0:
			fly+=minf(dt,.05); ball_shot(fly)
			if fly>2.1: fly=-1.0
		else: var H=hub.cam(); show_cam.look_at_from_position(H[0],H[1]); show_cam.fov=H[2]
		cam_q=show_cam.position; cam_l=cam_q-show_cam.basis.z*4.0
		if hub_n.has_meta("me"): hub_n.get_meta("me").rotation.y=.55+sin(t*.5)*.7
		return
	if fly>=0.0: fly=-1.0; court.ballp.position=Vector3(.66,.108,5.05)
	var a=sin(t*.16)*.28; var p=Vector3(.35+a*2.2,1.42,9.0); var l=Vector3(.35+a*.3,1.18,4.4); var f=38.0
	match show_view:
		"player": p=Vector3(-.05,1.45,8.9); l=Vector3(.05,1.05,5.6); f=36.0; show_yaw+=dt*(4.2 if show_spin else 0.0)
		"ball": court.ballp.position=Vector3(1.75,.108,6.3); p=Vector3(1.40+a*.15,.50,7.75); l=Vector3(1.38+a*.15,.13,6.3); f=26.0
		"fest": p=Vector3(a*3.0,2.1,10.2); l=Vector3(a*2.0,5.2,-9.0); f=60.0
		"net": p=Vector3(-1.5+a,2.3,6.6); l=Vector3(-3.0,1.4,0); f=48.0
		"court": p=Vector3(-7.5+a*2,8.6,14.5); l=Vector3(-7.0,-1.0,0); f=52.0
	if show_view!="player": show_yaw=0.0
	if show_yaw>TAU+.05: show_yaw=0.0; show_spin=false
	if show_a.size() and is_instance_valid(show_a[0]): show_a[0].rotation.y=show_yaw+(.12 if show_view=="player" else 0.0)
	for k in show_a.size(): if is_instance_valid(show_a[k]): show_a[k].visible=(show_first<0 or k==0) and not show_view in ["net","court","ball","fest"]
	cam_l=cam_l.lerp(l,1.0-exp(-5.0*dt)) if cam_l!=Vector3.ZERO else l; cam_q=cam_q.lerp(p,1.0-exp(-5.0*dt)) if cam_q!=Vector3.ZERO else p; show_cam.look_at_from_position(cam_q,cam_l); show_cam.fov=lerpf(show_cam.fov,f,1.0-exp(-5.0*dt))
var cam_q:=Vector3.ZERO; var cam_l:=Vector3.ZERO; var pg:Pages; var media:Media; var surat_wx:=0
var hub:Hub; var hub_n:Node3D; var fly:=-1.0
func open_home(): # the painted ball turns into the real one, then the camera draws back to the court
	if guard.shut()!="":
		home()
		if is_instance_valid(spl): spl.done()
		return
	home(); hub.open_(); fly=0.0; ball_shot(0.0); await get_tree().process_frame; await get_tree().process_frame
	if is_instance_valid(spl): spl.done()
func ball_shot(k:float): # k 0: the ball fills the ring of the opening picture exactly; 1: it lies at the player's feet
	var f=38.0; var c=Vector3(1.02,1.62,7.35); var t=tan(deg_to_rad(f*.5)); var d=.108/(.170*2.0*t); var a=Vector3(.66,.108,5.05); var u=clampf((k-.62)/.85,0,1); var fall=u*u; var x=c.lerp(a,smoothstep(0.0,1.0,u)); x.y=lerpf(c.y,a.y,fall)
	if u>=1.0: var w=clampf((k-1.47)/.55,0,1); x=a+Vector3(0,.42*4.0*w*(1.0-w),0)
	court.ballp.position=x; court.ball.rotation=Vector3(.5,.7,.2)+Vector3(k*3.6,k*1.2,0)*clampf(1.6-k*.5,0,1); var e=smoothstep(.55,1.75,k); var H=hub.cam(); var p0=c+Vector3(0,0,d); var l0=p0+Vector3(0,-(.10*2.0*t)*d,-d); show_cam.look_at_from_position(p0.lerp(H[0],e),l0.lerp(H[1],e)); show_cam.fov=lerpf(f,H[2],e)
func stage(): # what stands round the court only while nobody is playing: the coach, the prize table, you on a small round stage
	hub_n=Node3D.new(); add_child(hub_n); var c=Athlete.new(); hub_n.add_child(c); c.setup_coach(int(Cfg.d.coach)); c.position=Vector3(6.7,0,3.35); c.rotation.y=-PI/2+.12; c.ap.play("talk"); Prizes.build(hub_n,Vector3(-6.5,0,6.6),PI/2)
	var me=int(Cfg.d.me); var d=GD.ply(me,"OP"); var a=Athlete.new(); hub_n.add_child(a); a.setup("b0",d.head,GD.home_kit(),d.num,d.nm,d.h,d.look); a.position=Vector3(-3.3,.10,1.2); a.rotation.y=.55; a.ap.play("idle"); var q=Prop.new(); q.c(Color("f7f3ea")).tube(Vector3(0,0,0),Vector3(0,.10,0),.62,.60,28).c(Color("0e7c86")).tube(Vector3(0,.0,0),Vector3(0,.06,0),.64,.64,28); q.node(hub_n,Vector3(-3.3,0,1.2)); hub_n.set_meta("me",a)
	for lq in [[Vector3(-4.6,2.5,6.3),5.5],[Vector3(-1.9,2.6,3.6),5.0],[Vector3(4.9,2.5,4.0),5.0]]: var l=OmniLight3D.new(); l.position=lq[0]; l.omni_range=lq[1]; l.light_energy=lerpf(.55,1.7,world.night); l.light_color=Color(1,.92,.80); l.light_specular=.4; hub_n.add_child(l)
func home():
	if guard.shut()!="": guard.page(); return
	state="home"; get_tree().paused=false; show_view=""
	if not show_n or show_first>=0: showcase()
	if not hub_n or not is_instance_valid(hub_n): stage()
	hub_n.visible=true; sfx.music(Cfg.d.mus); var s=screen(); hub=Hub.new(); hub.m=self; s.add_child(hub); var bd=pg.badge(); put(bd,1,0,1,0,-420,18,-22,100); bd.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	var top=HBoxContainer.new(); top.add_theme_constant_override("separation",10); put(top,0,0,0,0,24,18,300,84); var gb=pg.icon_btn("gear",func(): settings_screen(home)); top.add_child(gb); top.add_child(pg.icon_btn("horn",func(): settings_screen(home,1))); var j=HBoxContainer.new(); j.add_theme_constant_override("separation",8); var ic=TextureRect.new(); ic.texture=load("res://ui/jkstore.png"); ic.custom_minimum_size=Vector2(26,26); ic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; ic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; j.add_child(ic); j.add_child(UI.lab("JK Store",19,Color(1,1,1,.85))); top.add_child(j)
	var c=Prog.login()
	if c>0: pg.note(Txt.p("આજે આવ્યા એના %d સિક્કા","आज आने के %d सिक्के")%c); Cfg.save()
	pg.greet(); push_widget(); soc.card(); soc.touch("clan"); soc.touch("top"); if soc.ready_me(): soc.sync()
	pg.club.whats_new(); if Gate.boot(): Gate.boot().good()
	if not offered: offered=true; pg.offer_back()
	check_link()
func row(v:VBoxContainer,k:String,c:Control):
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",18); var l=UI.lab(Txt.t(k),24,Color(1,1,1,.78)); l.custom_minimum_size=Vector2(190,44); l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; h.add_child(l); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(c); v.add_child(h)
func card(title:String,back:Callable)->VBoxContainer: # every page: a sheet with the court's white lines on it, title on the left behind a slanted stripe
	pg.back_to=back; sfx.page()
	if hub_n and is_instance_valid(hub_n): hub_n.visible=false
	var s=screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.50); put(sh,0,0,1,1); var p=UI.sheet(); put(p,0,0,1,1,44,18,-44,-18); var o=VBoxContainer.new(); o.add_theme_constant_override("separation",12); p.add_child(o); o.add_child(head(title,back)); return o
func head(title:String,back:Callable,z:=36)->Control:
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",18); var b=UI.btn("‹  "+Txt.t("back"),func(): sfx.back(); back.call(),23,UI.TEAL)
	for k in ["normal","hover","pressed"]: (b.get_theme_stylebox(k) as StyleBoxFlat).skew=Vector2(.18,0)
	h.add_child(b); var st=UI.Stripe.new(); st.custom_minimum_size=Vector2(20,44); h.add_child(st); var l=UI.lab(title,z,UI.WHITE,800); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; l.clip_text=true; h.add_child(l); return h
var by_link:=false
func linked(cd:String):
	by_link=true; pg.stop_scan()
	if room: room.quit(); room=null # waiting in another room: the new invitation wins
	if OS.has_feature("emu"): print("LINK room ",cd)
	join_room.call_deferred(cd)
func check_link(): # opened from an invitation
	var lk=Phone.link()
	if lk.begins_with("jkvb://clan/"): invited.call_deferred("c",Social.fix(lk.get_slice("/",3)))
	if lk.begins_with("jkvb://friend/"): invited.call_deferred("f",Social.fix(lk.get_slice("/",3)))
	if lk.begins_with("jkvb://room/"): var cd=lk.get_slice("/",3).to_upper().substr(0,5); if cd.length()==5: linked(cd)
func invited(k:String,c:String): # a clan or friend link: ask first, then do it
	if c=="": return
	var C=pg.club; C.sure(Txt.p("ક્લાન માં જોડાવું છે?  %s","क्लान में जुड़ना है?  %s")%Social.show_code(c) if k=="c" else Txt.p("મિત્ર બનાવવા છે?  %s","दोस्त बनाना है?  %s")%Social.show_code(c),func(): soc.make_me(func():
		if k=="c": C.join(c)
		else: var r=soc.add(c); C.hub(1); pg.note(r if r!="" else Txt.p("વિનંતી મોકલી","अनुरोध भेजा"))),home)
func push_widget(): # last score on the phone's home screen
	var h=Cfg.d.hist; var a=h[0] if h.size() else {}; var d={"a":str(a.get("a",club())),"b":str(a.get("b","")),"s":" ".join(a.s.map(func(q): return "%d-%d"%[int(q[0]),int(q[1])])) if a.has("s") else "-","l":(Txt.p("જીત","जीत") if a.w else Txt.p("હાર","हार"))+"   "+str(a.d)+"   "+str(a.get("hero","")) if a.has("w") else Txt.p("પહેલી મેચ રમો","पहला मैच खेलो"),"h":"%s %d   %s   %s"%[Txt.p("લેવલ","लेवल"),Prog.level(),pg.tier_name(Prog.tier()),Txt.p("સળંગ જીત: %d","लगातार जीत: %d")%int(Prog.P().streak)]}; Phone.widget(d); pg.reminders()
func setup_screen():
	state="setup"; var v0=card(Txt.t("play"),home); var v=pg.scroll(v0); var n=[Txt.t("random")]
	for x in GD.TEAMS: n.append(Txt.t(x.k))
	row(v,"opp",UI.chips(n,int(Cfg.d.opp)+1,func(i): Cfg.d.opp=i-1; sfx.click())); row(v,"level",UI.chips([Txt.t("easy"),Txt.t("normal"),Txt.t("hard"),Txt.p("આપોઆપ","अपने आप")],int(Cfg.d.lev),func(i): Cfg.d.lev=i; sfx.click())); var h2=HBoxContainer.new(); h2.add_theme_constant_override("separation",14); v.add_child(h2); var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h2.add_child(a); var b2=VBoxContainer.new(); b2.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h2.add_child(b2); row(a,"points",stepper(Cfg.d,"pts",3,50,[7,15,25])); row(b2,"nsets",UI.chips(["1","3","5"],int(Cfg.d.best),func(i): Cfg.d.best=i; sfx.click()))
	row(v,"time",UI.chips([Txt.t("tnow"),Txt.t("morning"),Txt.t("noon"),Txt.t("evening"),Txt.t("night")],int(Cfg.d.time),func(i): Cfg.d.time=i; world.apply_time(hour()); sfx.ambience(world.night>.5,false); sfx.click())); row(v,"wx",UI.chips([Txt.t("auto"),Txt.t("wx1"),Txt.t("wx2"),Txt.t("wx3"),Txt.t("wx4"),Txt.t("wx5")],int(Cfg.d.wx),func(i): Cfg.d.wx=i; world.set_weather(maxi(1,i)); sfx.weather(maxi(1,i)); sfx.click())); row(v,"ctl",UI.chips([Txt.t("ctl_all"),Txt.t("ctl_one")],1 if Cfg.d.one else 0,func(i): Cfg.d.one=i==1; sfx.click())); var stk=[0]; var ST=[0,20,50,100,200].filter(func(x): return x<=int(Prog.P().coins)); pg.row(v,Txt.p("સિક્કા નો દાવ","सिक्कों का दाँव"),UI.chips(ST.map(func(x): return str(x) if x>0 else Txt.p("નહીં","नहीं")),0,func(i): stk[0]=ST[i]; sfx.click()))
	pg.onoff(v,Txt.p("આખી મેચ નો વિડિયો બનાવો (શરૂ થી અંત સુધી)","पूरे मैच का वीडियो बनाओ (शुरू से अंत तक)"),"recon")
	v=v0; var b=UI.btn(Txt.t("start"),func(): sfx.click(); Cfg.save(); start_match({"stake":stk[0]}),34,UI.RED); b.custom_minimum_size=Vector2(420,68); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(b)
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
var set_tab:=0
func settings_screen(back:Callable,tab:=-1):
	if tab>=0: set_tab=tab
	Setp.build(self,back,set_tab)
func led_live(): # live pictures on the big screen: only where the phone has power to spare
	if crew and crew.led: crew.led.go_live(Cfg.d.get("ledlive",true) and mv!=null and world.quality>=2 and int(Cfg.d.down)<1 and not OS.has_feature("emu"))
func showcase_if():
	if not mv: showcase()
func set_coach(i:int):
	if mv and mv.coach: mv.coach.queue_free(); mv.add_coach(i)
func credits(back:Callable):
	var v=card(Txt.t("credits"),func(): settings_screen(back,4)); var sc=ScrollContainer.new(); sc.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(sc); var l=UI.lab(FileAccess.get_file_as_string("res://res/credits.txt"),18,Color(1,1,1,.85),500); l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; sc.add_child(l)
func set_mv(k:String,v):
	if mv: mv.set(k,v)
func first_scale(): scale3d=res_scale(); cap=scale3d; lo=maxf(.36,scale3d*.62); slow_n=0; good_n=0; get_viewport().scaling_3d_scale=scale3d; get_viewport().msaa_3d=Viewport.MSAA_2X if quality()>0 else Viewport.MSAA_DISABLED
func regfx():
	if mv: return
	relight=false; first_scale()
	var h=world.hour; world.queue_free(); world=World.new(h,quality()); add_child(world); move_child(world,0); sfx.attach(world); Style.apply(court,world); Style.ground(world); world.set_teams(GD.home_kit(),GD.home_kit()); press()
func press(): # the people with cameras, the boards and banners
	if crew: crew.queue_free()
	if ads: ads.queue_free()
	if fest: fest.queue_free()
	fest=Fest.new(); fest.world=world; fest.m=self; add_child(fest); crew=Crew.new(); crew.world=world; crew.m=self; add_child(crew); crew.led.src=self; ads=Ads.new(); ads.m=self; ads.world=world; add_child(ads); get_tree().create_timer(4.0).timeout.connect(func(): if ads: ads.fetch())
# ---------- match
func stepper(d:Dictionary,k:String,lo_:int,hi_:int,quick:Array)->HBoxContainer: # any number the player likes
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",8); var l=UI.lab(str(int(d[k])),30,UI.AMB,800); l.custom_minimum_size=Vector2(54,44); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; var set_=func(x:int): d[k]=clampi(x,lo_,hi_); l.text=str(int(d[k])); sfx.click()
	var m=UI.btn("−",func(): set_.call(int(d[k])-1),28,Color(1,1,1,.14)); var p=UI.btn("+",func(): set_.call(int(d[k])+1),28,Color(1,1,1,.14)); m.custom_minimum_size=Vector2(56,44); p.custom_minimum_size=Vector2(56,44); h.add_child(m); h.add_child(l); h.add_child(p)
	for q in quick: h.add_child(UI.btn(str(q),func(): set_.call(q),21,Color(1,1,1,.10),UI.WHITE,12))
	return h
func ask_tutor(): # first time only
	state="ask"; var v=card(Txt.t("learn"),home); var z=Control.new(); z.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(z); var a=UI.lab(Txt.t("tq"),46,UI.AMB,800); a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a); var b=UI.lab(Txt.t("tq2"),26,Color(1,1,1,.85)); b.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(b); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",20); v.add_child(h)
	var y=UI.btn(Txt.t("tyes"),func(): sfx.click(); start_tutor(),32,UI.RED); y.custom_minimum_size=Vector2(300,78); h.add_child(y); var n=UI.btn(Txt.t("tno"),func(): sfx.click(); Cfg.d.tut=1; Cfg.save(); setup_screen(),28,Color(1,1,1,.12)); n.custom_minimum_size=Vector2(300,78); h.add_child(n); var z2=Control.new(); z2.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(z2)
var tutor:Tutor; var drill:Drill
func drop_match():
	if sfx.say: sfx.say.hush()
	if show_n: show_n.queue_free()
	if hub_n and is_instance_valid(hub_n): hub_n.queue_free()
	show_n=null; hub_n=null
	if hud and is_instance_valid(hud) and hud.wall: hud.wall.queue_free()
	for x in [tutor,drill,mv,hud]:
		if x and is_instance_valid(x): x.queue_free()
	tutor=null; drill=null; mv=null; hud=null; feel=null; paani=null; reset_rules()
	if crew and crew.led: crew.led.go_live(false)
var feel:Feel; var paani:Paani
func reset_rules(): Sim.NET=2.43; Sim.HW=4.5; Sim.HL=9.0; Sim.G=9.81; court.size_to(2.43,4.5); Style.ground(world)
func start_tutor():
	clear(); sfx.music(false); drop_match(); spec=base_spec(); clock=-1.0; sim=Sim.new(); sim.human=0; sim.windows=1.8; sim.stamina=false; sim.start(GD.home_team(GD.best_line()),GD.away_team(.4,5),{"seed":3}); var ak=Style.away_kit(GD.TEAMS[1].c)
	mv=MatchView.new(); add_child(mv); mv.setup(sim,GD.home_kit(),ak,court); mv.cam_mode=1; mv.slowmo=0.0; mv.blob_a=.62 if world.night>.4 and world.quality<2 else .34; hud=Hud.new(); ui.add_child(hud); hud.sim=sim; hud.mv=mv; hud.okit=ak; mv.event.connect(on_ev); state="tut"; world.set_teams(GD.home_kit(),GD.home_kit()); sfx.ambience(world.night>.5,false)
	tutor=Tutor.new(); ui.add_child(tutor); tutor.done.connect(func(play:bool):
		leave()
		if play: setup_screen()); tutor.begin(sim,mv,hud,sfx)
func start_drill(k:String): # serve, smash, receive: aim at the mark, against the clock
	clear(); sfx.music(false); drop_match(); spec=base_spec(); clock=-1.0; sim=Sim.new(); sim.human=0; sim.windows=1.3; sim.stamina=false; sim.start(GD.home_team(Cfg.d.line),GD.away_team(.4,5),{"seed":randi()}); var ak=Style.away_kit(GD.TEAMS[1].c); sim.auto_aim=not Cfg.d.joy
	mv=MatchView.new(); add_child(mv); mv.setup(sim,GD.home_kit(),ak,court); mv.cam_mode=1; mv.slowmo=0.0; mv.blob_a=.62 if world.night>.4 and world.quality<2 else .34; hud=Hud.new(); ui.add_child(hud); hud.sim=sim; hud.mv=mv; hud.okit=ak; mv.event.connect(on_ev); state="tut"; sfx.ambience(world.night>.5,false)
	drill=Drill.new(); ui.add_child(drill); drill.done.connect(func(ag:bool):
		var kk=k; leave()
		if ag: start_drill(kk)
		else: pg.drills()); drill.begin(k,sim,mv,hud,sfx)
# what kind of match this is: every mode fills in the same sheet
var spec:={}; var clock:=-1.0; var perfect_n:=0; var smax:=0.0; var vmax:=0.0; var jl:={}; var prog_out:=[]; var over_done:=false; var room:Room; var clips:=[]
func base_spec()->Dictionary: return {"mode":"vs","opp":int(Cfg.d.opp),"lev":int(Cfg.d.lev),"pts":int(Cfg.d.pts),"best":[1,3,5][int(Cfg.d.best)],"time":-1,"wx":int(Cfg.d.wx),"n":6,"n2":6,"grav":1.0,"net":2.43,"power":1.0,"jump":1.0,"smash2":false,"noblock":false,"wind":false,"clock":0.0,"goal":[],"stake":0,"rank":true,"casual":false,"watch":false}
func club()->String: return Txt.t("gp") if Cfg.d.club in ["","ગોવિંદ પાર્ક"] else str(Cfg.d.club)
func small_line(n:int)->Array: # you and the first of your line-up
	if n>=6: return Cfg.d.line
	var me=int(Cfg.d.me); var L=Cfg.d.line.filter(func(q): return q!=me).slice(0,n-1); L.insert(mini(1,L.size()),me); return L
func start_match(sp:={}):
	if filmer.on: filmer.stop()
	clear(); sfx.music(false); drop_match()
	if relight: regfx()
	spec=base_spec()
	for k in sp: spec[k]=sp[k]
	var hk1=GD.home_kit(); var S=spec; var few=maxi(S.n,S.n2)<=3; Sim.NET=S.net; Sim.G=9.81*S.grav
	if few: Sim.HW=4.0; Sim.HL=7.0; Sim.NET=minf(S.net,2.24)
	court.size_to(Sim.NET,Sim.HW); Style.apply(court,world); Style.ground(world)
	if int(S.time)>=0: world.apply_time([World.now_hour(),7.8,13.0,17.3,20.6][int(S.time)])
	opp_i=int(S.opp) if int(S.opp)>=0 else randi()%GD.TEAMS.size(); var T=GD.TEAMS[opp_i]; var lv=clampi(int(S.lev),0,3); sim=Sim.new(); sim.human=0; sim.windows=[1.6,1.2,.95,1.3][lv]; sim.skill=[[.60,.40],[.63,.70],[.66,.90],[.63,.56]][lv].duplicate(); sim.dyn=lv==3; var opts={"target":int(S.pts),"best_of":int(S.best),"last_target":mini(15,int(S.pts))}; var ak=Style.away_kit(T.c); var nb=Txt.t(T.k); var na=club()
	sim.stamina=Cfg.d.sta; sim.drs=Cfg.d.drs and not S.casual; sim.smash2=S.smash2; sim.no_block=S.noblock; sim.power_k=S.power; sim.jump_k=S.jump; sim.noscore=S.casual
	if S.has("gp2"): na=Txt.p("ગોવિંદ પાર્ક ૧","गोविंद पार्क 1"); nb=Txt.p("ગોવિંદ પાર્ક ૨","गोविंद पार्क 2")
	if room: # everybody plays only their own player
		opts["seed"]=int(S.seed); hk1=room.kit(0); ak=room.kit(1); S.watch=room.my_i<0; na=room.name_of(0); nb=room.name_of(1); sim.start(S.home,S.away,opts); room.begin(sim)
	else:
		var L=small_line(int(S.n)); var ht=GD.home_team(L)
		if L.size()<6:
			for i in L.size(): var d=GD.ply(L[i],GD.HOME[L[i]][4]); d.role=GD.ROLES[i]; ht[i]=d
		opts["bench"]=GD.bench(L) if int(S.n)>=6 and not S.watch else []; var aw=GD.home_team(S.gp2) if S.has("gp2") else GD.away_team([.25,.55,.85,.5][lv],randi()).slice(0,int(S.n2)); if S.has("gp2"): opts.bench=[]
		sim.start(ht,aw,opts); sim.coach=[1.25,1.0]
		if S.watch: sim.human=-1
		elif Cfg.d.one: var me=L.find(int(Cfg.d.me)); sim.lock_p=me if me>=0 else mini(3,L.size()-1); sim.ctl=sim.lock_p
	if S.clock>0.0: sim.target=999; sim.best_of=1; sim.dead_time=2.1
	var wk=int(S.wx) if int(S.wx)>0 else (surat_wx if surat_wx>0 and Cfg.d.get("realwx",true) and int(Cfg.d.time)==0 else World.auto_weather(world.hour,randf())); world.set_weather(wk); sfx.wx=wk; sim.wet=1.0 if wk==3 else 0.0; sim.auto_aim=not Cfg.d.joy and not room
	if S.wind or Cfg.d.windk and wk in [3,5]: sim.wind=Vector3.RIGHT.rotated(Vector3.UP,float(S.get("wdir",randf()*TAU)))*(2.2 if S.wind else 1.5 if wk==5 else .6)
	world.set_teams(hk1,ak,true); crowd0=World.crowd_base(world.hour,wk); world.crowd_set(crowd0); mpc=[0,0]; clock=float(S.clock) if S.clock>0.0 else -1.0; perfect_n=0; smax=0.0; vmax=0.0; jl={}; over_done=false; clips=[]
	mv=MatchView.new(); add_child(mv); mv.flip=sim.human==1; mv.setup(sim,hk1,ak,court); mv.rep_sel=int(Cfg.d.rcam); mv.night=world.night; mv.cam_mode=int(Cfg.d.cam); mv.replays=Cfg.d.rep and S.clock<=0.0 and not S.casual and not room; mv.blob_a=.62 if world.night>.4 and world.quality<2 else .34; mv.slowmo=1.0 if Cfg.d.slow and not room else 0.0; mv.event.connect(on_ev); mv.add_coach(int(Cfg.d.coach)); mv.show_marks=not S.watch; mv.drama=Drama.new(); mv.drama.mv=mv; mv.drama.m=self; mv.add_child(mv.drama); paani=null; sim.aches=Feel.on() and not S.casual
	if Cfg.d.get("paani",true) and S.clock<=0.0 and not S.casual: paani=Paani.new(); mv.add_child(paani); paani.setup(mv,self); mv.set_meta("paani",paani)
	hud=Hud.new(); ui.add_child(hud); hud.sim=sim; hud.mv=mv; hud.sayer=sfx.say; hud.wall=Wall.new(); hud.wall.mv=mv; ui.add_child(hud.wall); ui.move_child(hud.wall,hud.get_index()); hud.opp=T.k; hud.na=na; hud.nb=nb; hud.okit=ak; hud.watch=S.watch; hud.wind_on=sim.wind.length()>.1; hud.clock=clock; hud.goal=goal_text(); hud.pause.connect(pause_menu); hud.act.connect(on_act); hud.skip.connect(on_skip); hud.angle.connect(func(): mv.next_angle(); sfx.click()); hud.keep_it.connect(func(): var c=mv.cur_clip; c["score"]=hud.keep if hud.keep.size()==2 else sim.score.duplicate(); c["who"]=sim.pl[c.focus].name if c.focus>=0 else ""; media.keep(c); sfx.one(sfx.ui,"good",-8))
	feel=Feel.new(); mv.add_child(feel); feel.setup(mv,world,sfx,hud)
	if room: room.view(mv,hud)
	state="match"; hk=""; intro_t=0.0; mv.intro=1.0; hud.intro=true; sim.ph_t=sim.t+6.5; street.start(); led_live(); sfx.ambience(world.night>.5,true); sfx.cr("dhol_hit",-3); sfx.cr("chant",-5); world.excite(.9,.3); Cfg.d.played=int(Cfg.d.played)+1
	if S.get("quick",false): intro_t=99.0
	if Cfg.d.get("recon",false) and not OS.has_feature("emu") or S.get("film",false): filmer.begin_match.call_deferred()
	var sp0=ads.main_() if ads else {}
	if not sp0.is_empty() and ads.art.size(): hud.spon=sp0; hud.spon_tx=ads.art[0][0]; hud.spon_t=6.0
	get_tree().create_timer(1.2).timeout.connect(func():
		if state=="match": sfx.comm(0,true))
	if not sp0.is_empty(): get_tree().create_timer(4.6).timeout.connect(func():
		if state=="match": sfx.comm_k("spon"))
# ---------- rooms
func hook(r:Room): room=r; r.m=self; add_child(r); r.changed.connect(func(): if state=="lobby": pg.lobby()); r.closed.connect(room_closed); r.lost.connect(net_lost); r.bot_.connect(net_bot); r.go.connect(func(sp): start_match(sp))
func make_room(): var r=Room.new(); hook(r); r.create(); pg.lobby()
func join_room(c:String): var r=Room.new(); hook(r); r.enter(c); pg.lobby()
func leave_room():
	if room: room.quit(); room=null
	pg.room_page()
var offered:=false; var nl:CanvasLayer; var nb_:CanvasLayer
func net_lost(on:bool): # the net went away: a clear button, and it also keeps trying by itself; or the host closed the room
	if is_instance_valid(nl): nl.queue_free()
	if not on or room==null: return
	nl=CanvasLayer.new(); nl.layer=35; add_child(nl); var bg=ColorRect.new(); bg.color=Color(.02,.05,.07,.55); bg.set_anchors_preset(Control.PRESET_FULL_RECT); nl.add_child(bg); var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(Color(.03,.10,.13,.97),18,26,2,UI.AMB)); nl.add_child(p); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",14); v.custom_minimum_size=Vector2(620,0); p.add_child(v)
	var T=func(g,q): return Txt.p(g,q)
	var ended=room.rc.has("end"); var a=UI.lab(T.call("હોસ્ટ નથી","होस्ट नहीं है") if ended else T.call("ઇન્ટરનેટ જતું રહ્યું","इंटरनेट चला गया"),38,UI.AMB,800); a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a); var l=UI.lab("",22,Color(1,1,1,.86)); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size=Vector2(600,64); v.add_child(l); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",14); v.add_child(h); var inm=state!="lobby" and sim!=null and room.playing
	var say=func():
		if room==null: return
		if ended: l.text=str(room.rc.get("why",""))+("\n"+T.call("મેચ અહીં થી જ કોમ્પ્યુટર સાથે પૂરી કરી શકો.","मैच यहीं से कंप्यूटर के साथ पूरा कर सकते हो।") if inm else "")
		else: l.text=(T.call("તમારી જગ્યા કોમ્પ્યુટર રમે છે. ","आपकी जगह कंप्यूटर खेल रहा है। ") if inm and room.my_i>=0 else "")+T.call("ફરી જોડે છે... (%d)","फिर से जोड़ रहा है... (%d)")%maxi(1,int(room.rc.get("n",0)))
	say.call(); var tm=Timer.new(); tm.wait_time=.5; tm.autostart=true; tm.timeout.connect(say); nl.add_child(tm)
	if not ended:
		var b=UI.btn(T.call("ફરી જોડાઓ","फिर से जुड़ो"),func(): sfx.click(); if room and not room.rc.is_empty() and not room.rc.has("end"): room.knock(),28,UI.RED); b.custom_minimum_size=Vector2(230,62); h.add_child(b)
	if inm and room.my_i>=0: h.add_child(UI.btn(T.call("કોમ્પ્યુટર સાથે પૂરી કરો","कंप्यूटर के साथ पूरा करो"),func(): sfx.click(); alone(),23,UI.TEAL if not ended else UI.RED))
	h.add_child(UI.btn(Txt.t("exit"),func(): sfx.click(); net_lost(false); room_closed(""),23,Color(1,1,1,.12))); p.grow_horizontal=Control.GROW_DIRECTION_BOTH; p.grow_vertical=Control.GROW_DIRECTION_BOTH; p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
func net_bot(on:bool,_i:int): # the computer is playing in my place: one touch and it is mine again
	if is_instance_valid(nb_): nb_.queue_free()
	if not on: hud.banner(Txt.p("હવે તમે રમો","अब आप खेलो"),"",UI.TEAL,1.4); return
	nb_=CanvasLayer.new(); nb_.layer=34; add_child(nb_); var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(Color(.03,.10,.13,.92),14,12,2,UI.AMB)); nb_.add_child(p); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",14); p.add_child(h); h.add_child(UI.lab(Txt.p("તમારી જગ્યા કોમ્પ્યુટર રમે છે","आपकी जगह कंप्यूटर खेल रहा है"),21,UI.WHITE,800)); h.add_child(UI.btn(Txt.p("પાછા રમો","फिर खेलो"),func(): sfx.click(); if room: room.ask("back"),22,UI.RED)); p.grow_horizontal=Control.GROW_DIRECTION_BOTH; p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP,Control.PRESET_MODE_MINSIZE,84)
func alone(): # the host is gone for good: this phone takes over the rules, everybody else becomes the computer
	var r=room; net_lost(false); if is_instance_valid(nb_): nb_.queue_free()
	if r==null or sim==null: return
	room=null; var i=r.my_i; r.quit(); Cfg.d.erase("lastroom"); mv.ghost=Callable(); sim.seats.clear(); sim.human=maxi(0,i/6); sim.lock_p=i; sim.ctl=i; sim.me.clear(); sim.me.charge_t=-1.0; hud.netinfo=""; hud.talk=false; hud.who.clear(); hud.down=func(): sim.press(); hud.up=func(): sim.release(); hud.down2=func(): sim.press2()
	if sim.ph==Sim.BREAK: sim.brk["end"]=sim.t+4.0
	elif sim.ph!=Sim.OVER: sim.set_over=false; sim.to_setup()
	hud.banner(Txt.p("મેચ ચાલુ છે","मैच चालू है"),Txt.p("હવે બધા કોમ્પ્યુટર છે","अब सब कंप्यूटर हैं"),UI.TEAL,1.8)
func room_closed(why:String):
	if room==null: return
	var r=room; room=null; r.quit()
	if state in ["match","pause","ask2","sub"]: leave()
	pg.room_page()
	if why!="": pg.note(why)
func on_skip():
	if hud.intro:
		if not room: intro_t=99.0
	elif hud.cine: mv.stop_cine()
	elif hud.drama!="": mv.drama.skip()
	elif hud.rvk!="": 
		if not room: mv.rv.t=maxf(mv.rv.t,5.4 if mv.rv.t<5.4 else 99.0)
	else: mv.stop_replay()
# ---------- goals of special matches
func goal_have()->int:
	if spec.goal.is_empty(): return 0
	var k=spec.goal[0]; var n=0
	if k=="rally": return sim.longest
	if k=="spike": return int(vmax*3.6)
	if k=="win": return 1 if sim.sets[0]>sim.sets[1] else 0
	for i in sim.on[0]: n+=int(sim.pl[i].stats.get(k,0))
	return n
func goal_name(g:Array)->String: return {"win":Txt.p("મેચ જીતો","मैच जीतो"),"kill":Txt.p("%d સ્મેશ પોઇન્ટ","%d स्मैश पॉइंट"),"block":Txt.p("%d બ્લોક","%d ब्लॉक"),"dig":Txt.p("%d બચાવ","%d बचाव"),"ace":Txt.p("%d એસ","%d एस"),"rally":Txt.p("%d ની રૈલી","%d की रैली"),"spike":Txt.p("%d km/h નો સ્મેશ","%d km/h का स्मैश")}[g[0]]
func goal_text()->String:
	if spec.goal.is_empty(): return ""
	var n=goal_name(spec.goal); var s=(n%int(spec.goal[1])) if "%d" in n else n
	return s if spec.goal[0]=="win" else "%s  (%d)"%[s,goal_have()]
func goal_done()->bool: return not spec.goal.is_empty() and goal_have()>=int(spec.goal[1])
# ---------- small buttons during a match
func on_act(k:String,i:int):
	var tm=maxi(sim.human,0)
	match k:
		"emote":
			if room: room.act("emote",i)
			else: emote(sim.ctl if sim.ctl>=0 else sim.on[0][0],i)
		"words":
			var me_=sim.ctl if sim.ctl>=0 else sim.on[tm][0]
			if i<12:
				var code=100+Say.ST.find(Say.st())*100+i
				if room: room.act("emote",code)
				else: emote(me_,code)
			else: hud.bubble(me_,hud.wlist()[i],3.2); mv.emote(me_,"wave"); media.play_own(i-12)
		"tapli","pat":
			var D=mv.drama
			if D and D.bad>=0 and not D.on and sim.ctl>=0:
				D.used["btn%d"%int(D.bad_t)]=1; mv.stop_replay()
				if k=="tapli": D.tapli(sim.ctl,D.bad)
				else: D.praise(sim.ctl,D.bad)
		"review": review_pick()
		"timeout":
			if room: room.act("timeout",0)
			else: sim.timeout(tm)
		"sub": sub_screen()
		"view": mv.set_view(mv.view+1); hud.vname_t=2.0; hud.vd.clear(); sfx.click()
		"snap": media.quick()
		"watchcam": mv.cam_mode=(mv.cam_mode+1)%4; sfx.click()
		"mic":
			if room: room.mic(i==1)
func emote(p:int,i:int):
	if i>=100: # a ready line, in the speaker's own way of talking
		var st=clampi(i/100-1,0,5); var k="m_%d"%(i%100); hud.bubble(p,Say.tx(k,Say.ST[st]),3.0); mv.emote(p,["thumb","wave","fist","yes","flex","laugh","wave","shrug","salute","no","flex","namaste"][clampi(i%100,0,11)]); var a=Say.get_(Say.ST[st]+"/"+k); if a: sfx.play3(a,mv.ath[p].position+Vector3.UP*1.6,3.0,[1.0,.95,1.06][p%3])
		return
	mv.emote(p,Style.EMOTE[clampi(i,0,7)]); sfx.cr("cheer_mid",-16)
	if not room and sim.human==0 and randf()<.6: # somebody across the net answers
		var q=sim.on[1][randi()%sim.on[1].size()]; get_tree().create_timer(1.1).timeout.connect(func():
			if mv: mv.emote(q,["wave","clap","thumb","shrug","laugh"][randi()%5]))
func review_pick():
	var t0=sim.t; sim.wait_until=maxf(sim.wait_until,sim.t+6.0); if room: room.act("hold",0)
	else: mv.paused=true
	state="ask2"; var s=screen(); var p=UI.panel(); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",12); p.add_child(v); var l=UI.lab(Txt.t("rv_what"),30,UI.AMB,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",12); v.add_child(h)
	var go=func(k:String):
		clear(); state="match"; mv.paused=false; sfx.click()
		if k=="": sim.wait_until=0.0; return
		if room: room.act("review",["line","net","foot"].find(k))
		else: sim.review(maxi(sim.human,0),k)
	for k in ["line","net","foot"]:
		if k=="line" and sim.last_call.get("type","")!="line": continue
		var b=UI.btn(Txt.t("rv_"+k),func(): go.call(k),25,UI.TEAL); b.custom_minimum_size=Vector2(200,74); h.add_child(b)
	v.add_child(UI.btn(Txt.t("back"),func(): go.call(""),22,Color(1,1,1,.12))); put(p,.5,.5,.5,.5,-350,-120,350,120)
	if room: get_tree().create_timer(5.0).timeout.connect(func():
		if state=="ask2": go.call(""))
func sub_screen(sel:=-1):
	if not sim.ph in [Sim.DEAD,Sim.SETUP,Sim.BREAK]: return
	var tm=maxi(sim.human,0); mv.paused=true; state="sub"; hud.visible=false; var s=screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.6); put(sh,0,0,1,1); var p=UI.panel(); put(p,0,0,1,1,60,22,-60,-22); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",10); p.add_child(v); var l=UI.lab("%s   (%d)"%[Txt.p("ખેલાડી બદલો","खिलाड़ी बदलो"),sim.subs[tm]],32,UI.WHITE,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var tired=sim.tired_one(tm); var adv=sim.pl[tired].name+Txt.p(" થાકી ગયો છે. એને બેસાડો."," थक गया है। उसे बिठाओ।") if tired>=0 else Txt.p("બધા તાજા છે. બદલવાની જરૂર નથી.","सब ताज़ा हैं। बदलने की ज़रूरत नहीं।"); var al=UI.lab("%s: %s"%[Txt.t("coach"),adv],22,UI.AMB); al.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(al)
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",24); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(h); var a=VBoxContainer.new(); a.add_theme_constant_override("separation",6); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(a); a.add_child(UI.lab(Txt.p("મેદાન માં","मैदान में"),20,Color(1,1,1,.7)))
	for i in sim.on[tm]:
		var q=sim.pl[i]; var r=StaRow.new(); r.num=q.num; r.nm=q.name; r.role=q.role; r.sta=q.sta; r.on=i==sel or sel<0 and i==tired; r.custom_minimum_size=Vector2(0,62); a.add_child(r); r.pressed.connect(func(): sfx.click(); sub_screen(i))
	var sc=ScrollContainer.new(); sc.size_flags_horizontal=Control.SIZE_EXPAND_FILL; sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; h.add_child(sc); var b=VBoxContainer.new(); b.add_theme_constant_override("separation",6); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; sc.add_child(b); b.add_child(UI.lab(Txt.p("બહાર બેઠેલા: અડો એટલે અંદર આવે","बाहर बैठे: छुओ तो अंदर आए"),20,Color(1,1,1,.7)))
	var who_=sel if sel>=0 else tired
	for j in sim.bench[tm].size():
		var q=sim.bench[tm][j]; var r=StaRow.new(); r.num=q.num; r.nm=q.name; r.role=q.role; r.sta=q.get("sta",1.0); r.custom_minimum_size=Vector2(0,62); r.disabled=who_<0; b.add_child(r); r.pressed.connect(func():
			if sim.swap_in(who_,j): sfx.coach(int(Cfg.d.coach),6); get_tree().create_timer(2.2).timeout.connect(func(): sfx.comm(11,true))
			close_ov())
	var x=UI.btn(Txt.t("resume"),func(): sfx.click(); close_ov(),26,UI.RED); x.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; x.custom_minimum_size=Vector2(300,58); v.add_child(x)
func close_ov(): clear(); state="match"; mv.paused=false; hud.visible=true; if sim.ph==Sim.BREAK: break_screen()
class StaRow extends Button: # number, name, place, how fresh the legs are
	var num:=""; var nm:=""; var role:=""; var sta:=1.0; var on:=false
	func _ready():
		focus_mode=Control.FOCUS_NONE; size_flags_horizontal=Control.SIZE_EXPAND_FILL; mouse_filter=Control.MOUSE_FILTER_PASS
		for k in ["normal","hover","pressed","disabled"]: add_theme_stylebox_override(k,UI.sb(Color(UI.AMB,.28) if on else Color(1,1,1,.08),12,10,2 if on else 0,UI.AMB))
	func _draw():
		var f=UiFont.f(800); var g=UiFont.f(700); var y=size.y*.5+8; draw_string(f,Vector2(14,y),num,0,-1,26,UI.AMB); draw_string(f,Vector2(62,y),nm,0,-1,24,Color.WHITE); draw_string(g,Vector2(size.x*.50,y),Txt.t("r_"+role),0,-1,18,Color(1,1,1,.7)); var x=size.x-150; draw_style_box(UI.sb(Color(0,0,0,.4),5,0),Rect2(x,size.y*.5-6,130,12)); draw_style_box(UI.sb(Style.good() if sta>.55 else Color("ffd34d") if sta>.3 else Style.bad(),5,0),Rect2(x,size.y*.5-6,maxf(8,130*sta),12))
# ---------- time-out and set break: huddle on the court, countdown and advice at the side
func coach_tip()->String:
	var tm=maxi(sim.human,0); var out=0; var srv=0; var tired=sim.tired_one(tm); var d=sim.score[tm]-sim.score[1-tm]
	for i in sim.on[tm]: out+=int(sim.pl[i].stats.err)
	var k=0; var blk=0
	for i in sim.on[1-tm]: k+=int(sim.pl[i].stats.kill); blk+=int(sim.pl[i].stats.block)
	if tired>=0 and sim.bench[tm].size()>0: return sim.pl[tired].name+Txt.p(" ના પગ થાક્યા છે. બદલી કરી લો."," के पैर थक गए हैं। बदली कर लो।")
	if jl.get("early",0)>=4 and jl.get("early",0)>jl.get("late",0)*2: return Txt.p("તમે વહેલું દબાવો છો. રિંગ બટન ને અડે ત્યાં સુધી રાહ જુઓ.","आप जल्दी दबाते हो। रिंग बटन को छुए तब तक रुको।")
	if jl.get("late",0)>=4 and jl.get("late",0)>jl.get("early",0)*2: return Txt.p("થોડું વહેલું દબાવો. બોલ તમારી રાહ નહીં જુએ.","थोड़ा जल्दी दबाओ। बॉल इंतज़ार नहीं करेगी।")
	if blk>=4: return Txt.p("એ લોકો બ્લોક પકડે છે. ટિપ કે રોલ શોટ મારો.","वे ब्लॉक पकड़ रहे हैं। टिप या रोल शॉट मारो।")
	if out>=5: return Txt.p("બોલ બહાર જાય છે. નિશાન લાઇન થી થોડું અંદર રાખો.","बॉल बाहर जा रही है। निशाना लाइन से थोड़ा अंदर रखो।")
	if sim.wind.length()>1.0: return Txt.p("પવન જુઓ. પવન જાય એની સામે ની બાજુ નિશાન લો.","हवा देखो। हवा से उल्टी तरफ़ निशाना लो।")
	if d<=-4: return Txt.p("ઉતાવળ નહીં. પહેલો બોલ ઊંચો આપો, પછી સેટ, પછી સ્મેશ.","जल्दी नहीं। पहली बॉल ऊँची दो, फिर सेट, फिर स्मैश।")
	if k>=8: return Txt.p("સામેવાળો હાથ પાછળ લે ત્યારે કૂદો. બ્લોક મળશે.","सामने वाला हाथ पीछे ले तब कूदो। ब्लॉक मिलेगा।")
	return Txt.p("સરસ રમો છો. આમ જ ચાલુ રાખો.","बढ़िया खेल रहे हो। ऐसे ही जारी रखो।") if d>=0 else Txt.p("બે પોઇન્ટ ની જ વાત છે. ભેગા થઈ ને બોલો!","दो पॉइंट की बात है। मिलकर आवाज़ दो!")
var brk_n:=0
class Ref extends Button: # one thing to eat or drink
	var k:="water"; var on:=false; var off:=false
	func _ready():
		focus_mode=Control.FOCUS_NONE; custom_minimum_size=Vector2(0,92); size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for q in ["normal","hover","pressed","disabled"]: add_theme_stylebox_override(q,UI.sb(UI.TEAL if on else Color(1,1,1,.04 if off else .11),12,6,2 if on else 0,UI.AMB))
	func _draw():
		var c=Vector2(size.x*.5,28); var a=.35 if off else 1.0
		match k:
			"water": draw_style_box(UI.sb(Color("bfe6f5",a),5,0),Rect2(c.x-9,c.y-12,18,34)); draw_rect(Rect2(c.x-9,c.y-1,18,10),Color("2a7fd0",a)); draw_rect(Rect2(c.x-5,c.y-21,10,8),Color("1f5fbf",a))
			"glucose": draw_colored_polygon(PackedVector2Array([c+Vector2(-14,-16),c+Vector2(14,-16),c+Vector2(10,21),c+Vector2(-10,21)]),Color("fff1cf",a)); draw_colored_polygon(PackedVector2Array([c+Vector2(-12,-7),c+Vector2(12,-7),c+Vector2(10,21),c+Vector2(-10,21)]),Color("ffa51e",a))
			"snack": draw_arc(c+Vector2(0,-14),24,.35,PI-.35,18,Color("f4d21f",a),11,true); draw_circle(c+Vector2(-22,-5),4,Color("5a4318",a)); draw_circle(c+Vector2(22,-5),4,Color("5a4318",a))
		var f=UiFont.f(800); var s=Paani.names(k); draw_string(f,Vector2(size.x*.5-f.get_string_size(s,0,-1,20).x*.5,69),s,0,-1,20,Color(1,1,1,a)); var t=Paani.does(k); var z=13
		while f.get_string_size(t,0,-1,z).x>size.x-8 and z>9: z-=1
		draw_string(f,Vector2(size.x*.5-f.get_string_size(t,0,-1,z).x*.5,85),t,0,-1,z,Color(1,1,1,.7*a))
func take_ref(tm:int,k:String):
	sfx.click()
	if room and not room.host: room.ask("refresh",Paani.KIND.find(k))
	elif paani and not sim.brk.has("ref%d"%tm): paani.serve(tm,k)
	break_screen()
func break_screen():
	if state!="match" or sim.ph!=Sim.BREAK: return
	var tm=maxi(sim.human,0); var s=screen(); var p=UI.sheet(Color(.03,.10,.125,.93)); put(p,1,0,1,1,-470,78,-20,-12); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",7); p.add_child(v); var k=sim.brk.kind; var l=UI.lab(Txt.p("સેટ પૂરો","सेट पूरा") if k=="set" else Txt.p("ટાઇમ આઉટ","टाइम आउट"),32,UI.WHITE,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var c=UI.lab("",48,UI.AMB,800); c.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(c); var tick=Timer.new(); tick.wait_time=.1; tick.autostart=true; s.add_child(tick); tick.timeout.connect(func(): c.text=str(maxi(0,ceili(sim.brk.get("end",0.0)-sim.t))))
	var tp=UI.lab(Txt.t("coach")+": "+coach_tip(),21,UI.WHITE); tp.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; tp.custom_minimum_size=Vector2(380,0); v.add_child(tp); var z=Control.new(); z.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(z)
	if paani and is_instance_valid(paani): # what the team takes; nobody chooses: water
		var rf=HBoxContainer.new(); rf.add_theme_constant_override("separation",8); v.add_child(rf); var got=str(sim.brk.get("ref%d"%tm,""))
		for kk in Paani.KIND: var rb=Ref.new(); rb.k=kk; rb.on=got==kk; rb.off=got!="" and got!=kk; rb.disabled=got!=""; rb.pressed.connect(func(): take_ref(tm,kk)); rf.add_child(rb)
		if got=="": tick.timeout.connect(func(): if sim and sim.ph==Sim.BREAK and sim.brk.has("ref%d"%tm) and state=="match": break_screen())
	var ad=ads.pick(brk_n) if ads else []
	if ad.size()==2: # this break's sponsor
		var bx=PanelContainer.new(); bx.add_theme_stylebox_override("panel",UI.sb(Color("f7f3ea"),12,6)); put(bx,0,1,0,1,214,-226,214+342,-20); var bv=VBoxContainer.new(); bv.add_theme_constant_override("separation",3); bx.add_child(bv); bv.add_child(UI.lab(Txt.p("આ બ્રેક ના સ્પોન્સર","इस ब्रेक के स्पॉन्सर") if ad[0].get("real",false) else Txt.p("જાહેરાત","विज्ञापन"),16,UI.NAVY,800)); var bt=TextureRect.new(); bt.texture=ad[1]; bt.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; bt.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; bt.custom_minimum_size=Vector2(330,165); bv.add_child(bt)
	var gr=GridContainer.new(); gr.columns=2; gr.add_theme_constant_override("h_separation",18); gr.add_theme_constant_override("v_separation",5); v.add_child(gr); gr.visible=sim.stamina
	for i in sim.on[tm]: var q=sim.pl[i]; var r=VBoxContainer.new(); r.size_flags_horizontal=Control.SIZE_EXPAND_FILL; r.add_theme_constant_override("separation",0); var n=UI.lab(q.name+("  "+Txt.p("હાથ દુખે","हाथ में दर्द") if q.hand>.42 else "  "+Txt.p("ઘૂંટણ દુખે","घुटने में दर्द") if q.knee>.42 else ""),16,Color("ffb9a8") if maxf(q.hand,q.knee)>.42 else UI.WHITE); r.add_child(n); var b=ProgressBar.new(); b.show_percentage=false; b.value=q.sta*100; b.custom_minimum_size=Vector2(0,8); b.add_theme_stylebox_override("background",UI.sb(Color(0,0,0,.4),4,0)); b.add_theme_stylebox_override("fill",UI.sb(Style.good() if q.sta>.55 else Color("ffd34d") if q.sta>.3 else Style.bad(),4,0)); r.add_child(b); gr.add_child(r)
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",12); v.add_child(h)
	if sim.bench[tm].size()>0 and sim.subs[tm]>0 and not room: h.add_child(UI.btn(Txt.t("a_sub"),func(): sfx.click(); sub_screen(),25,UI.TEAL))
	if not room or room.host: var b=UI.btn(Txt.t("resume"),func(): sfx.click(); sim.brk.end=minf(sim.brk.end,sim.t+3.0),27,UI.RED); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(b)
func intro_cam(dt:float):
	intro_t+=dt; var k=intro_t
	if k>1.9 and k-get_process_delta_time()<=1.9: sfx.at("gate",Vector3(0,1.5,17.4),3.0)
	for i in 2: gate[i].rotation.y=(1.0 if i==0 else -1.0)*smoothstep(1.9,3.4,k)*1.75
	var P=[[0.0,Vector3(12.4,1.55,21.6),Vector3(4.6,1.05,18.3)],[1.7,Vector3(4.6,1.75,24.0),Vector3(-1.0,2.1,17.2)],[3.1,Vector3(0,1.8,21.2),Vector3(0,1.9,14)],[4.5,Vector3(-1.2,2.0,14.8),Vector3(0,1.6,4)],[5.7,Vector3(-3.2,2.4,11.8),Vector3(.6,1.5,0)],[6.9,Vector3(0,4.5,14.3),Vector3(0,1.25,-1.4)]]
	if k>=6.9:
		mv.intro=0.0; hud.intro=false; mv.cam_p=mv.fl(P[5][1]); mv.cam_t=mv.fl(P[5][2]); intro_t=-1.0
		for i in 2: gate[i].rotation.y=(1.0 if i==0 else -1.0)*1.75
	else:
		for i in 5:
			if k<P[i+1][0]:
				var u=(k-P[i][0])/(P[i+1][0]-P[i][0]); var a=P[maxi(i-1,0)]; var b=P[i]; var c=P[i+1]; var d=P[mini(i+2,5)]; mv.cam.look_at_from_position(b[1].cubic_interpolate(c[1],a[1],d[1],u),b[2].cubic_interpolate(c[2],a[2],d[2],u)); break
var street:Street; var gate_l:OmniLight3D
func build_gate():
	street=Street.new(); street.q=clampi(quality(),0,2); add_child(street); street.build(); street.hear(sfx); var g=Node3D.new(); add_child(g); g.position=Vector3(0,0,17.4); gate=street.gate_(g)
	var gl=OmniLight3D.new(); gl.position=Vector3(0,4.9,2.4); gl.omni_range=9.0; gl.light_energy=1.5; gl.light_color=Color(1,.86,.62); g.add_child(gl); gate_l=gl
func us()->int: return maxi(sim.human,0)
func on_ev(e:Dictionary):
	if not sim: return
	if room: room.on_sim(e)
	if feel and is_instance_valid(feel): feel.note(e)
	if paani and is_instance_valid(paani): paani.note(e)
	var U=us(); var ours=func(p): return sim.pl[p].team==U
	match e.e:
		"hit":
			var p:Vector3=e.pos; var q=e.get("q",.5); var v=e.get("v",6.0)
			if ours.call(e.p) and e.kind=="spike": vmax=maxf(vmax,v)
			elif ours.call(e.p) and e.kind=="serve": smax=maxf(smax,v)
			match e.kind:
				"spike":
					sfx.v("spike",p,2.0+clampf((v-14)*.35,-2,4)); sfx.heat=minf(1,sfx.heat+.25)
					if ours.call(e.p): world.excite(.55,.2)
				"serve": sfx.v("serve",p,1.0)
				"block": sfx.v("block",p,3.0); world.excite(.7,.7); sfx.heat=1.0
				"set": sfx.v("set",p,-3.0)
				"tip","roll": sfx.v("set",p,-1.0)
				_: sfx.v("bump",p,clampf(-3+v*.25,-3,3))
			if e.kind in ["dig","dive"] and v>11.0: sfx.cr("cheer_mid",-12); world.excite(.5,.5)
			if e.get("dv","")=="pancake":
				hud.pop(Txt.t("pancake"),UI.AMB,p+Vector3.UP*1.2,48); world.excite(.8,.8); sfx.cr("cheer_mid",-6)
				if state=="match" and randf()<.6: sfx.comm(6)
			if e.has("to") and ours.call(e.p):
				if randf()<.40: sfx.say.shout(sim.pl[e.to].name)
				elif randf()<.12: sfx.say.player("p_set",mv.ath[e.p].position,e.p,-4.0)
			if hud and e.p==sim.ctl: hud.buzz(22 if e.kind in ["spike","block"] else 10)
		"floor": sfx.v("floor",e.pos,clampf(-4+e.v*.4,-4,4))
		"net": sfx.at("net",e.pos,0.0)
		"dive": var p=sim.pl[e.p]; sfx.at("slide",Vector3(p.pos.x,.2,p.pos.y),-3)
		"wall": hud.pop(Txt.t("triple"),UI.AMB if e.team==U else Color("ff8a5c"),Vector3(sim.attack.pc.x,3.7,0),42)
		"cine":
			hud.cine=e.on
			if e.on: sfx.one(sfx.voice if not sfx.voice.playing else sfx.ui,"heart",0.0); sfx.heat=0.0
		"whistle": sfx.at("whistle",Vector3(-6.1,3,0),1.0)
		"judge":
			if e.p==sim.ctl:
				jl[e.lab]=int(jl.get(e.lab,0))+1
				if e.lab=="perfect": perfect_n+=1
			if (e.lab!="none" or e.kind!="block") and (not room or e.p==sim.ctl):
				var c={"perfect":Style.good(),"great":Color("ffd34d"),"ok":Color("ffffff"),"early":Color("ff8a5c"),"late":Color("ff8a5c"),"none":Color("c9d2d8")}[e.lab]; var p=sim.pl[e.p]; hud.pop(Txt.t(e.lab),c,Vector3(p.pos.x,p.y+2.5,p.pos.y),44 if e.lab=="perfect" else 36)
				if e.lab=="perfect": sfx.one(sfx.ui,"perfect",-10)
				elif e.lab=="great": sfx.one(sfx.ui,"good",-13)
		"point": on_point(e)
		"foul": sfx.at("whistle2",Vector3(-6.1,3,0),1.0); sfx.say.call_("net" if e.kind=="net" else "foot",func(): sfx.comm(17 if e.kind=="net" else 18,true))
		"review": sfx.at("whistle2",Vector3(-6.1,3,0),0.0); hud.banner(Txt.t("rv_ask"),hud.na if e.team==0 else hud.nb,UI.AMB.darkened(.2),1.4); sfx.say.hush(); sfx.say.call_("rev",func(): sfx.comm(12,true)); sfx.heat=.3
		"rv": hud.rvk=e.get("kind","") if e.on else ""; world.excite(.2,.2)
		"rvtick": if randi()%6==0: sfx.one(sfx.ui,"ui",-22)
		"verdict":
			var ok=e.res=="over"; var a=(Txt.t("in" if e["in"] else "out") if e.line and e.kind=="line" else Txt.t("rv_over" if ok else "rv_stands")); hud.banner(a,Txt.t("rv_"+e.res),UI.TEAL if (e["in"] if e.kind=="line" else ok) else UI.RED,2.2); sfx.say.umpire([Say.st()+"/u_"+("in" if e["in"] else "out")] if e.line and e.kind=="line" else [],"",Callable()); sfx.say.umpire([Say.st()+"/u_"+("rvok" if ok else "rvno")],Say.tx("u_"+("rvok" if ok else "rvno")),func(): sfx.comm(13 if ok else 15 if e.res=="umpire" else 14,true)); sfx.cr("cheer_big" if (ok and e.team==U) else "ohh",-4)
		"break":
			for i in 2: sfx.cr("whistle_long" if false else "cheer_mid",-12)
			if e.kind=="timeout": hud.banner(Txt.p("ટાઇમ આઉટ","टाइम आउट"),hud.na if e.team==0 else hud.nb,UI.TEAL,1.8); sfx.say.call_("tout",func(): sfx.comm(10,true))
			get_tree().create_timer(3.2 if e.kind=="timeout" else 1.6).timeout.connect(func():
				if mv and sim and sim.ph==Sim.BREAK: sfx.coach(int(Cfg.d.coach),randi()%2,1.0))
			brk_n+=1; if crew and crew.led: crew.led.turn=brk_n
			if not spec.watch: break_screen()
		"resume":
			if state in ["match","sub"]: clear(); state="match"; mv.paused=false; hud.visible=true
			sfx.at("whistle",Vector3(-6.1,3,0),0.0)
		"sub": hud.banner(Txt.p("બદલી","बदली"),"%s  →  %s"%[e.out,e.name],UI.TEAL,2.0); sfx.say.call_("sub")
		"time": hud.banner(Txt.p("સમય પૂરો!","समय पूरा!"),"%d - %d"%[sim.score[0],sim.score[1]],UI.AMB.darkened(.15),2.4); sfx.at("whistle_long",Vector3(-6.1,3,0),2.0); sfx.say.call_("timeup"); sim.sets=[1,0] if e.win==0 else [0,1]; sim.set_scores=[sim.score.duplicate()]; over_wait()
		"firework": sfx.fire()
		"clip":
			var c=e.c; c["score"]=(hud.keep if hud.keep.size()==2 else sim.score).duplicate(); c["who"]=sim.pl[c.focus].name if c.focus>=0 else ""; clips.append(c); if clips.size()>12: clips.pop_front()
		"setup":
			hud.keep=[]; hud.goal=goal_text()
			if sim.noscore: return
			var xt=""; var sc0:int=sim.score[sim.serving]; var sc1:int=sim.score[1-sim.serving]
			if clock>=0.0:
				if sc0+sc1>0: sfx.say.score(sc0,sc1)
				return
			for h in 2:
				var tg=sim.set_target(); var s=sim.score
				if s[h]>=tg-1 and s[h]>s[1-h]:
					var mp=sim.sets[h]==sim.best_of/2
					if mp and state=="match" and Cfg.d.rep and mpc[h]<2 and not room: mpc[h]+=1; mv.start_cine(sim.server)
					hud.banner(Txt.t("matchpt" if mp else "setpt"),hud.na if h==0 else hud.nb,UI.AMB.darkened(.15),2.9 if mp else 1.5)
					xt="matchp" if mp else "setp"; sfx.sting("s_setpt",-9)
			if e.get("first",false) or sc0+sc1==0: sfx.say.umpire([Say.st()+"/u_play"],Say.tx("u_play"))
			elif not sfx.say.busy(): sfx.say.score(sc0,sc1,xt)
			if xt=="matchp" and randf()<.6: get_tree().create_timer(3.4).timeout.connect(func(): sfx.comm(19))
		"replay":
			hud.replay=e.on; hud.kept=false; hud.can_keep=state=="match"
			if e.on: sfx.heat=.6
			if state!="load": sfx.cr("wipe",-9,1.0 if e.on else 1.25)
func on_point(e:Dictionary):
	var U=us(); var w=e.win==U
	if sim.noscore: hud.banner(Txt.t(e.why),"",UI.TEAL if w else UI.RED,1.2); sfx.cr("cheer_mid",-8); return
	if not e.get("late",false): sfx.at("whistle2" if not e.match_end else "whistle_long",Vector3(-6.1,3,0),1.0)
	var who=sim.pl[e.p].name if e.p>=0 and e.why in ["kill","ace","block","tool"] else ""; var plus="  +2" if e.get("pts",1)>1 else ""
	hud.banner(Txt.t(e.why)+plus,(who if who!="" else (Txt.t("point")+": "+(hud.na if e.win==0 else hud.nb))),UI.TEAL if w else UI.RED,2.1)
	if e.set_end or e.match_end: hud.keep=e.score; get_tree().create_timer(1.1).timeout.connect(func(): sfx.sting("s_win" if e.match_end and w else "s_lose" if e.match_end else "s_set" if w else "s_lose",-5))
	fest.point(w); crew.shoot(5 if w else 3); crew.led.say({"ace":"ACE!","block":"BLOCK!","kill":"SMASH!","out":"OUT","serve_out":"OUT"}.get(e.why,Txt.t("point")),1.5)
	if w:
		sfx.cr("cheer_big",0.0 if sfx.pack()<2 else -9.0); sfx.cr("claps%d"%(randi()%3),-8); world.excite(1.0,.15); sfx.heat=1.0
		if (e.rally>8 or randf()<[.25,.85,.0][sfx.pack()]) and sfx.pack()<2: sfx.cr("dhol_hit",-4)
	else:
		sfx.cr("ohh",-3); sfx.cr("cheer_big",-5,.93); world.excite(.12,1.0)
	if mv.coach: mv.coach_do((["clap","fist","thumb"] if w else ["think","no","shrug"])[randi()%3],2.4)
	var cm=-1; var s=sim.score; var lead=s[0]-s[1]
	if e.rally>=14: cm=1
	elif e.why=="kill": cm=2+randi()%2
	elif e.why=="block": cm=4
	elif e.why=="ace": cm=5
	elif s[0]==s[1] and s[0]>=5: cm=9
	elif absi(lead)>=4 and randf()<.4: cm=7 if lead>0 else 8
	if e.match_end: cm=16
	var m=mv; var uk={"out":"out","serve_out":"out","tool":"tool","ace":"ace"}.get(e.why,"point"); var tk=("gp" if club()==Txt.t("gp") or spec.has("gp2") else "") if e.win==0 else str(GD.TEAMS[opp_i].k) if not spec.has("gp2") else ""
	var K=[] if e.get("late",false) or e.why in ["net","foot"] else [Say.st()+"/u_"+uk]
	if tk!="" and not room and (uk!="point" or randf()<.7): K.append(Say.team(tk))
	if e.match_end: K.append(Say.st()+"/u_over")
	elif e.set_end: K.append(Say.st()+"/u_setover")
	get_tree().create_timer(.55).timeout.connect(func():
		if m!=mv or not mv: return
		sfx.say.umpire(K,(Say.tx("u_"+uk)+"  "+(hud.na if e.win==0 else hud.nb)) if K.size() else "",func():
			if m==mv and mv and cm>=0 and randf()<(1.0 if e.match_end else .72): sfx.comm(cm,e.match_end,who if cm in [2,3,4,5] else "")))
	if randf()<.45: get_tree().create_timer(2.0).timeout.connect(func():
		if m==mv and mv: sfx.coach(int(Cfg.d.coach),(2 if w else 4)+randi()%2,-4.0))
	elif randf()<.5: get_tree().create_timer(1.9).timeout.connect(func(): sfx.say.crowd([0,1,2,4][randi()%4] if w else 3,-7))
	var pr=float(maxi(e.score[0],e.score[1]))/maxf(1.0,minf(25,sim.set_target())); world.crowd_set(crowd0+(1.0-crowd0)*clampf(pr*.7+.18*(sim.sets[0]+sim.sets[1]),0,1)*(.45 if sim.wet>0 else 1.0)); hud.goal=goal_text()
	if Cfg.d.tips and not e.set_end and not e.match_end and not spec.watch and randf()<.33: hud.say_tip(coach_tip())
	if e.match_end:
		if w: mv.party(world.night)
		over_wait()
	elif e.set_end: get_tree().create_timer(2.2).timeout.connect(func():
		if m==mv and mv and sim.set_scores.size(): hud.banner(Txt.t("setwon" if w else "setlost"),"%d - %d"%[sim.set_scores[-1][0],sim.set_scores[-1][1]],UI.TEAL if w else UI.RED,2.2); sfx.cr("cheer_mid",-6))
func over_wait(): # let the last replay and the winners' moment play out
	if over_done: return
	over_done=true; var m=mv; await get_tree().create_timer(4.6).timeout
	while mv==m and state in ["match","ask2"] and hud and (hud.replay or hud.rvk!="" or state=="ask2"): await get_tree().create_timer(.2).timeout
	if mv==m and sim and sim.ph!=Sim.OVER: over_done=false; return # the review gave the point back: play on
	if mv==m and mv.replays: await get_tree().create_timer(2.6).timeout
	if mv==m and sim.ph==Sim.OVER: result()
	elif mv==m: over_done=false
func pause_menu():
	if state!="match" or not mv: return
	if room: return room_pause()
	state="pause"; mv.paused=true; hud.visible=false; var s=screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.6); put(sh,0,0,1,1); var p=UI.panel(); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",12); p.add_child(v); var l=UI.lab(Txt.t("pause"),34,UI.WHITE,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	for x in [["resume",resume,UI.RED],["photo",media.photo,UI.TEAL],["film",func(): resume(); filmer.toggle(),UI.RED.darkened(.25) if filmer.on else UI.TEAL],["settings",func(): settings_screen(func(): state="match"; pause_menu()),UI.TEAL],["restart",func(): start_match(spec_again()),Color(1,1,1,.12)],["exit",func(): leave(),Color(1,1,1,.12)]]:
		var c:Callable=x[1]; var b=UI.btn(Txt.t(x[0]) if not x[0] in ["photo","film"] else Txt.p("ફોટો પાડો","फ़ोटो खींचो") if x[0]=="photo" else (Txt.p("વિડિયો પૂરો કરો","वीडियो ख़त्म करो") if filmer.on else Txt.p("વિડિયો રેકોર્ડ કરો","वीडियो रिकॉर्ड करो")),func(): sfx.click(); c.call(),28,x[2]); b.custom_minimum_size=Vector2(380,58); b.visible=x[0]!="film" or Filmer.able(); v.add_child(b)
	put(p,.5,.5,.5,.5,-216,-262,216,262)
func spec_again()->Dictionary:
	var s=spec.duplicate(true); s.erase("quick"); if s.mode=="vs": s.erase("opp")
	return s
func room_pause(): # the others keep playing
	var s=screen(); var p=UI.panel(); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",12); p.add_child(v); var l=UI.lab(Txt.p("મેચ ચાલુ જ છે","मैच चल ही रहा है"),28,UI.WHITE,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	for x in [["resume",func(): clear(),UI.RED],["exit",func(): leave(); pg.room_page(),Color(1,1,1,.12)]]: var c:Callable=x[1]; var b=UI.btn(Txt.t(x[0]),func(): sfx.click(); c.call(),28,x[2]); b.custom_minimum_size=Vector2(380,62); v.add_child(b)
	put(p,.5,.5,.5,.5,-216,-130,216,130)
func resume(): clear(); state="match"; mv.paused=false; hud.visible=true; if sim.ph==Sim.BREAK: break_screen()
func leave():
	if is_instance_valid(nl): nl.queue_free()
	if is_instance_valid(nb_): nb_.queue_free()
	if filmer.on and filmer.st!="end": filmer.finish()
	clear()
	if room: room.quit(); room=null
	drop_match(); sim=null; Cfg.save(); world.apply_time(hour()); world.set_weather(1); world.set_teams(GD.home_kit(),GD.home_kit()); world.crowd_set(World.crowd_base(world.hour,1)); sfx.wx=1; showcase(); home()
func result():
	if not sim or state not in ["match","pause","ask2"]: return
	state="result"; mv.stop_replay(); hud.visible=false; var U=us(); var w=sim.sets[U]>sim.sets[1-U]; if w: Cfg.d.wins=int(Cfg.d.wins)+1
	var best=0; var br=-1.0
	for p in sim.pl:
		if p.off: continue
		var rt=GD.rate(p.stats,(p.team==U)==w)
		if (p.team==U)==w and rt>br: br=rt; best=p.i
	prog_out=[]; var extra=""
	if not spec.watch:
		prog_out=Prog.report(sim,{"won":w,"lev":spec.lev,"points":(sim.score[0]+sim.score[1])/2.0 if spec.clock>0 else float(spec.pts)*sim.set_scores.size(),"perfect":perfect_n,"vmax":vmax,"smax":smax,"rank":spec.rank and not room,"stake":int(spec.stake),"mode":spec.mode,"na":hud.na,"nb":hud.nb,"hero":sim.pl[best].name})
		if spec.mode=="daily" and goal_done() and not Prog.P().day.ch: Prog.P().day.ch=true; Prog.P().xp+=150; Prog.P().coins+=60; prog_out.push_front(["challenge","",150])
		elif not spec.goal.is_empty(): prog_out.push_front(["goal" if goal_done() else "goalno","",0])
		if spec.mode=="time" and Prog.record("time",sim.score[0]): prog_out.push_front(["record","time",0])
		if spec.mode=="cup":
			var r=Prog.cup_result(w,int(sim.set_scores[-1][U]),int(sim.set_scores[-1][1-U])); extra={"champion":Txt.p("ચેમ્પિયન! કપ તમારો!","चैंपियन! कप आपका!"),"out":Txt.p("ટુર્નામેન્ટ પૂરી","टूर्नामेंट ख़त्म"),"next":Txt.p("આગળ ના રાઉન્ડ માં","अगले राउंड में")}[r]
			if r=="champion": mv.party(1.0)
		if spec.mode=="cup" and extra!="": prog_out.push_front(["text",extra,0])
	if room: prog_out.append_array(room.finished(w))
	Cfg.save(); sfx.say.crowd(1 if w else 3,-4.0); sfx.cr("cheer_big" if w else "cheer_mid",-2)
	if w: sfx.cr("chant",-6)
	media.autokeep(best); sfx.music(Cfg.d.mus); result_page(w,best,br)
	if Cfg.d.note and not Cfg.d.askn: Cfg.d.askn=true; Cfg.save(); Phone.ask_notify() # once, after the first match
func result_page(w:bool,best:int,br:float):
	filmer.result(); var U=us(); var s=screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.45); put(sh,0,0,1,1); var p=UI.sheet(); put(p,0,0,1,1,44,12,-44,-12); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",6); p.add_child(v); var top=HBoxContainer.new(); top.alignment=BoxContainer.ALIGNMENT_CENTER; top.add_theme_constant_override("separation",16); v.add_child(top); top.add_child(Style.emb_node(Cfg.d.emb,58)); var l=UI.lab(Txt.t("won" if w else "lost"),44,UI.AMB if w else UI.WHITE,800); top.add_child(l); var ss=""
	for q in sim.set_scores: ss+="%d-%d   "%[q[0],q[1]]
	var m=UI.lab("%s  %d - %d  %s     (%s)"%[hud.na,sim.sets[0],sim.sets[1],hud.nb,ss.strip_edges()],24); m.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; m.size_flags_vertical=Control.SIZE_EXPAND_FILL; top.add_child(m)
	var two=HBoxContainer.new(); two.add_theme_constant_override("separation",22); two.alignment=BoxContainer.ALIGNMENT_CENTER; v.add_child(two); var vl=UI.lab(Txt.t("vote"),19,UI.AMB); vl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for tm in 2:
		var c=VBoxContainer.new(); c.add_theme_constant_override("separation",4); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; two.add_child(c)
		for i in sim.on[tm]:
			var r2=RateRow.new(); r2.p=sim.pl[i]; r2.r=GD.rate(sim.pl[i].stats,(tm==U)==w); r2.hero=i==best; r2.custom_minimum_size=Vector2(0,44); c.add_child(r2); r2.tapped.connect(func():
				if voted: return
				voted=true; r2.mine=true; var nm=r2.p.name
				if r2.p.team==0 or room: Cfg.d.votes[nm]=int(Cfg.d.votes.get(nm,0))+1; Cfg.save()
				vl.text="%s: %s"%[Txt.t("voted"),nm]; sfx.one(sfx.ui,"perfect",-8); r2.queue_redraw())
	voted=false; v.add_child(vl)
	var pc=HFlowContainer.new(); pc.alignment=FlowContainer.ALIGNMENT_CENTER; pc.add_theme_constant_override("h_separation",8); pc.add_theme_constant_override("v_separation",6); v.add_child(pc)
	pc.add_child(pg.pill("%s: %s  %.1f"%[Txt.t("mvp"),sim.pl[best].name,br],UI.AMB)); pc.add_child(pg.pill("%s: %d"%[Txt.t("longest"),sim.longest],Color(1,1,1,.14)))
	for o in prog_out.slice(0,9): var t=pg.prog_line(o); if t!="": pc.add_child(pg.pill(t,Color(.10,.45,.36) if o[0] in ["xp","level","trophy","season","challenge","record","goal"] else Color(1,1,1,.14)))
	var z=Control.new(); z.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(z); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",14); v.add_child(h)
	var B=[]
	if room: B.append([Txt.p("રૂમ માં પાછા","रूम में वापस"),func(): var r=room; room=null; leave(); room=r; pg.lobby(),UI.RED,250])
	elif spec.mode=="cup": B.append([Txt.p("આગળ","आगे"),func(): leave(); pg.cup(),UI.RED,230])
	else: B.append([Txt.t("again"),func(): start_match(spec_again()),UI.RED,230])
	B.append([Txt.t("home"),func(): leave(),UI.TEAL,150])
	if clips.size(): B.append([Txt.p("હાઇલાઇટ","हाइलाइट"),func(): media.reel(w,best,br),UI.TEAL,170]); B.append([Txt.p("વિડિયો શેર","वीडियो शेयर"),func(): media.reel_film(w,best,br),UI.TEAL,190])
	B.append([Txt.p("રિઝલ્ટ શેર","रिज़ल्ट शेयर"),func(): media.scorecard(w,best,br),UI.TEAL,190])
	for b in B: var c:Callable=b[1]; var x=UI.btn(b[0],func(): sfx.click(); c.call(),26,b[2]); x.custom_minimum_size=Vector2(b[3],58); h.add_child(x)
var voted:=false; var hk:=""; var crowd0:=1.0; var mpc:=[0,0]
func _process(dt:float):
	if OS.has_feature("emu") and state!=seen_state: seen_state=state; print("screen ",state)
	t+=dt
	if show_n and is_instance_valid(show_n) and is_instance_valid(show_cam): show_look(dt)
	if clock>=0.0 and state=="match" and mv and not hud.intro and not mv.paused and hud.rvk=="" and sim.ph!=Sim.OVER and sim.ph!=Sim.BREAK:
		clock=maxf(0.0,clock-dt); hud.clock=clock
		if clock<=0.0 and sim.ph in [Sim.DEAD,Sim.SETUP,Sim.AIM]: sim.finish_now() # the last rally is played to the end
	if intro_t>=0.0 and mv: intro_cam(dt)
	if hud and sim and state in ["match","tut"] and not hud.intro and not hud.replay:
		var c=sim.context()[0]; var k={"b_serve":"h_serve","b_recv":"h_recv","b_over":"h_recv","b_set":"h_set","b_smash":"h_smash","b_block":"h_block","b_dig":"h_dig"}.get(c,"")
		if c!=hk and state=="match":
			hk=c
			if k!="" and sim.ph!=Sim.SETUP: hud.say_hint(k)
			elif k!="": hk=""
		if sim.ph==Sim.RALLY and not sim.plan.is_empty() and sim.plan.get("p",-1)==sim.ctl and sim.plan.type=="spike":
			var ax=-sim.mv.x*4.0; var az=6.6+sim.mv.y*(1.9 if sim.mv.y>0 else 3.4); var w=sim.w(1,ax,az); court.aim.visible=true; court.aim.position=Vector3(w.x,.03,w.y); court.aim.material_override.set_shader_parameter("col",Color(1,.3,.2)); court.aim.material_override.set_shader_parameter("k",.25)
	if street and int(t*2)!=int((t-dt)*2): street.look(world.night,1.0 if sfx.wx==3 else 0.0); gate_l.visible=world.night>.15; gate_l.light_energy=1.7*world.night
	adapt(dt)
func adapt(dt:float): # keep it smooth: lower the 3D resolution first, then the detail; never the text
	if state!="match" or get_tree().paused or hud.intro or hud.replay: fps_t=0; fps_n=0; return
	fps_t+=dt; fps_n+=1
	if fps_t<2.0: return
	var f=fps_n/fps_t; fps_t=0; fps_n=0
	if OS.has_feature("emu"): print("fps %.1f scale %.2f score %s phase %d"%[f,scale3d,str(sim.score),sim.ph]); return
	if f<50:
		slow_n+=1; good_n=0
		if crew and crew.led.live: crew.led.go_live(false); return # the first thing to let go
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
			"page","settings","lobby": pg.go_back()
			"sub": close_ov()
			"photo": media.end_photo()
			"vault": mv.stop_replay()
			"reel": mv.done_clip=Callable(); mv.stop_replay(); state="result"; hud.visible=false; leave()
			"result": leave()
			"home","shut": get_tree().quit()
	elif w==NOTIFICATION_APPLICATION_RESUMED and Phone.front_(true) and state in ["home","page","setup","team","lobby","ask"] and pg: check_link()
	elif w==NOTIFICATION_APPLICATION_PAUSED and Phone.front_(false) and state=="match" and mv and not hud.intro and not room: pause_menu()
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
