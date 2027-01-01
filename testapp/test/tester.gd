extends CanvasLayer
# JK Volleyball Test: freeze the game anywhere, circle what is wrong, and the app itself writes down what it is. Never part of the real game.
const Err=preload("res://test/errlog.gd"); const Pick=preload("res://test/pick.gd"); const Orbit=preload("res://test/orbit.gd"); const D="user://test/"; const RED=Color("e5341d"); const OKC=Color("1f9d55"); const INK=Color("10161c")
const KIND=[["tex","ટેક્સચર ખરાબ"],["blur","ઝાંખું દેખાય"],["pose","શરીર કે હાથ ખોટા"],["face","મોઢું ખરાબ"],["fake","નકલી લાગે"],["ball","બોલ ખોટો જાય"],["text","લખાણ ખોટું કે કપાય"],["place","ખોટી જગ્યાએ છે"],["inside","એકબીજામાં ઘૂસે છે"],["color","રંગ કે લાઇટ ખોટી"],["cam","કેમેરો ખોટો"],["rule","નિયમ ખોટો"],["sound","અવાજ ખોટો"],["slow","અટકે કે ધીમું"],["btn","બટન નથી ચાલતું"],["other","બીજું"]]
var err; var m; var bar:Bar; var page:Control; var frozen:=false; var keep:={}; var marks:=[]; var look; var auto; var jump; var rep; var man:={}; var start_:=""; var was:={}; var perf:=[]; var ft:={"n":0,"t":0.0,"worst":0.0,"slow":0}; var alive_t:=0.0; var away:=false; var gap:=0; var hang:=0
func _init(): layer=120; process_mode=Node.PROCESS_MODE_ALWAYS
func _ready():
	DirAccess.make_dir_recursive_absolute(D+"m"); err=Err.new(); err.load_(); err.where=ctx; OS.add_logger(err); was=rd("alive.json"); marks=rd("marks.json").get("L",[]); man=rd("man.json"); start_=Time.get_datetime_string_from_system()
	if not was.is_empty() and not bool(was.get("bg",false)): err.add("crash","ગેમ અચાનક બંધ થઈ ગઈ હતી (છેલ્લે: %s)"%was.get("ctx","?"),str(was.get("at","")))
	look=preload("res://test/look.gd").new(); auto=preload("res://test/auto.gd").new(); jump=preload("res://test/jump.gd").new(); rep=preload("res://test/report.gd").new()
	for x in [look,auto,jump,rep]: x.o=self; add_child(x)
	bar=Bar.new(); bar.o=self; bar.visible=false; add_child(bar); beat()
	if OS.has_feature("emu"): var e=preload("res://test/emu.gd").new(); e.o=self; add_child(e); e.go()
func rd(f:String)->Dictionary: var h=FileAccess.open(D+f,FileAccess.READ); var j=JSON.parse_string(h.get_as_text()) if h else null; return j if j is Dictionary else {}
func wr(f:String,d): var h=FileAccess.open(D+f,FileAccess.WRITE); if h: h.store_string(JSON.stringify(d)); h.close()
func beat(bg:=false): wr("alive.json",{"ctx":ctx(),"at":Time.get_datetime_string_from_system(),"bg":bg})
func _exit_tree(): DirAccess.remove_absolute(D+"alive.json")
func _notification(w:int):
	if w==NOTIFICATION_APPLICATION_PAUSED: away=true; beat(true)
	elif w==NOTIFICATION_APPLICATION_RESUMED: away=false; gap=Time.get_ticks_msec(); beat()
	elif w==NOTIFICATION_WM_GO_BACK_REQUEST and page and page.has_meta("back"): (page.get_meta("back") as Callable).call_deferred()
func ctx()->String: # where we are, in a few words
	if m==null or not is_instance_valid(m): return "opening"
	var s=keep.get("st",m.state) if frozen else m.state; var t=s
	if auto and auto.on: t="auto:"+auto.now_+" "+t
	if s in ["match","pause","result","replay"] and m.sim: t+=" %s %s-%s set %d ph %d"%[m.spec.get("mode","?"),m.sim.score[0],m.sim.score[1],m.sim.set_no,m.sim.ph]
	return t
var last_ms:=0; var min_t:=0.0
func _process(_d):
	if m==null:
		var b=Engine.get_meta("boot") if Engine.has_meta("boot") else null
		if b and b.get("main") and is_instance_valid(b.main): m=b.main
	elif not bar.visible and m.state!="load" and page==null and not hidden: bar.visible=true; get_tree().root.move_child.call_deferred(self,-1)
	var n=Time.get_ticks_msec(); var dt=n-last_ms; last_ms=n
	if dt>5000 or away or n-gap<4000: return
	if m and not frozen and page==null and m.state!="load": # how smooth is it, minute by minute
		ft.n+=1; ft.t+=dt; ft.worst=maxf(ft.worst,dt); if dt>50: ft.slow+=1
		if dt>1200: hang+=1; err.add("warning","ગેમ %.1f સેકન્ડ અટકી"%(dt/1000.0),ctx())
		if ft.t>=60000.0: lap()
	alive_t+=dt
	if alive_t>5000: alive_t=0; beat()
func lap():
	if ft.n>10: perf.append({"at":Time.get_time_string_from_system(),"c":ctx(),"fps":snappedf(ft.n*1000.0/ft.t,.1),"worst":int(ft.worst),"slow":ft.slow,"mem":int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576),"vmem":int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576),"scale":snappedf(m.scale3d,.01),"g":m.world.quality if m.world else -1}); perf=perf.slice(-240); wr("perf.json",{"L":perf})
	ft={"n":0,"t":0.0,"worst":0.0,"slow":0}
var hidden:=false
func ms()->int: return int(Engine.get_process_frames()*1000/60) if OS.has_environment("TFAST") else Time.get_ticks_msec() # (on a computer the test runs faster than the clock)
# ---------- stopping the game where it stands
func freeze():
	if frozen: return
	frozen=true; keep={"ts":Engine.time_scale,"p":get_tree().paused,"mute":AudioServer.is_bus_mute(0),"st":m.state if m else ""}; Engine.time_scale=0.0; get_tree().paused=true; AudioServer.set_bus_mute(0,true); if m: m.state="test"
func thaw(st_:=true):
	if not frozen: return
	frozen=false; Engine.time_scale=keep.ts if keep.ts>0 else 1.0; get_tree().paused=keep.p; AudioServer.set_bus_mute(0,keep.mute); if m and st_ and m.state=="test": m.state=keep.st
func photo()->Image: # the picture without our own buttons
	var v=visible; visible=false; var r=RenderingServer.render_loop_enabled; RenderingServer.render_loop_enabled=true; await get_tree().process_frame; await RenderingServer.frame_post_draw; var i=get_tree().root.get_texture().get_image(); RenderingServer.render_loop_enabled=r; visible=v; return i
func tell(n:String,c:Control): # (the emulator script presses with a real touch and has to know where)
	if not OS.has_feature("emu"): return
	await get_tree().process_frame; await get_tree().process_frame; var q=c.get_global_rect().get_center()*DisplayServer.window_get_size().x/c.get_viewport_rect().size.x; print("TT btn %s %d %d"%[n,q.x,q.y])
# ---------- pages of our own
func shut():
	if page: page.queue_free(); page=null
func close(): shut(); thaw(); bar.visible=not hidden
func blank(back:=Callable(),dim:=0.0)->Control:
	shut(); bar.visible=false; page=Control.new(); page.set_anchors_preset(Control.PRESET_FULL_RECT); page.mouse_filter=Control.MOUSE_FILTER_STOP; page.set_meta("back",back if back.is_valid() else close); add_child(page)
	if dim>0: var c=ColorRect.new(); c.color=Color(INK,dim); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter=Control.MOUSE_FILTER_IGNORE; page.add_child(c)
	return page
func b(t:String,cb:Callable,c:=Color("2c3843"),z:=24,w:=0.0)->Button: var q=UI.btn(t,cb,z,c,Color.WHITE,10); q.custom_minimum_size=Vector2(w,58); return q
func sheet(title:String,back:Callable)->VBoxContainer: # head, way back, and a list that scrolls
	var p=blank(back,.97); var v=VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,0); v.offset_left=44; v.offset_right=-44; v.offset_top=14; v.offset_bottom=-10; v.add_theme_constant_override("separation",10); p.add_child(v)
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",16); h.add_child(b("‹ પાછા",back)); var l=UI.lab(title,30,Color.WHITE,800); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(l); v.add_child(h); page.set_meta("head",h)
	var s=ScrollContainer.new(); s.size_flags_vertical=Control.SIZE_EXPAND_FILL; s.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s); var w=VBoxContainer.new(); w.size_flags_horizontal=Control.SIZE_EXPAND_FILL; w.add_theme_constant_override("separation",8); s.add_child(w); page.set_meta("scroll",s); return w
func para(t:String,z:=20,c:=Color(1,1,1,.78))->Label: var l=UI.lab(t,z,c,500); l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; return l
func menu():
	freeze(); var w=sheet("ટેસ્ટ મેનુ",close); var bad=err.bad().size(); var g=GridContainer.new(); g.columns=2; g.add_theme_constant_override("h_separation",12); g.add_theme_constant_override("v_separation",12); g.size_flags_horizontal=Control.SIZE_EXPAND_FILL; w.add_child(g)
	for q in [["ટેક્સચર અને વસ્તુ જુઓ","દરેક વસ્તુ નજીકથી: બરાબર કે ખોટું. %d માંથી %d જોઈ"%[look.L.size(),look.done()],look.open],["સીધું ત્યાં જાઓ","સેટ પોઇન્ટ, ટ્રોફી, રિવ્યુ, વરસાદ, તહેવાર, રાત",jump.open],["ઓટો ટેસ્ટ","ફોન જાતે બધું ચલાવીને ચેક કરે. %s"%auto.sum_(),auto.open],["હાથથી ચેક કરવાની યાદી","બે ફોન, કોલ, ઇન્ટરનેટ બંધ... %d માંથી %d થયા"%[MAN.size(),man.size()],manual],["મારી ભૂલો","%d લખી છે, %d હજી મોકલી નથી"%[marks.size(),marks.filter(func(x): return not x.get("sent",false)).size()],mine],["ગેમમાં પકડાયેલી એરર","%d એરર જાતે પકડાઈ"%bad,errors_]]:
		var c=m.pg.card(q[0],q[1],"",q[2],96.0); g.add_child(c)
	var r=b("રિપોર્ટ બનાવો અને મોકલો",rep.make,RED,28); r.custom_minimum_size.y=74; w.add_child(r); w.add_child(para("ગેમમાં કંઈ પણ ખોટું દેખાય ત્યારે લાલ \"ભૂલ\" બટન દબાવો: ગેમ ત્યાં જ થંભી જશે, પછી આંગળીથી ગોળ કરો.  •  આ ટેસ્ટ એપ થોડી ધીમી છે, કારણ કે દરેક એરરની ફાઇલ અને લાઇન પકડે છે.",18))
func errors_():
	var w=sheet("જાતે પકડાયેલી એરર",menu); var L=err.all.duplicate(); L.reverse()
	if L.is_empty(): w.add_child(para("હજી એક પણ નથી."))
	for e in L: w.add_child(para("%s ×%d  •  %s\n%s"%[{"error":"એરર","script":"કોડની ભૂલ","shader":"શેડરની ભૂલ","crash":"બંધ થઈ","warning":"ધ્યાન"}.get(e.kind,e.kind),e.n,e.ctx,e.t.left(220)],18,Color("ffb3a6") if e.kind!="warning" else Color(1,1,1,.7)))
func mine():
	var w=sheet("મારી ભૂલો",menu)
	if marks.is_empty(): w.add_child(para("હજી એક પણ લખી નથી."))
	for i in range(marks.size()-1,-1,-1):
		var e=marks[i]; var h=HBoxContainer.new(); h.add_theme_constant_override("separation",14); var t=TextureRect.new(); t.custom_minimum_size=Vector2(200,112); t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; var im=Image.load_from_file(D+"m/%d.jpg"%int(e.id)) if FileAccess.file_exists(D+"m/%d.jpg"%int(e.id)) else null
		if im: im.resize(400,int(400.0*im.get_height()/im.get_width())); t.texture=ImageTexture.create_from_image(im)
		h.add_child(t); h.add_child(para("#%d  %s%s\n%s\n%s"%[e.id,", ".join(e.kind.map(kname)),"  (મોકલી)" if e.get("sent",false) else "",e.name,e.note],20)); h.add_child(b("કાઢો",func(): DirAccess.remove_absolute(D+"m/%d.jpg"%int(e.id)); DirAccess.remove_absolute(D+"m/%d_z.jpg"%int(e.id)); DirAccess.remove_absolute(D+"m/%d.clip"%int(e.id)); marks.erase(e); wr("marks.json",{"L":marks}); mine(),RED.darkened(.3),20)); w.add_child(h)
static func kname(k)->String:
	for q in KIND: if q[0]==str(k): return q[1]
	return str(k)
# ---------- things only a person can try
const MAN=[["a1","એપ કાઢીને ફરી ઇન્સ્ટોલ કરો અને ખોલો"],["a2","પહેલી વાર ખૂલે ત્યારે કેટલી વાર લાગે, જુઓ"],["d1","સર્વ, સ્મેશ, બ્લોક, ડાઇવ: બટન તરત ચાલે છે"],["d2","સેટિંગ: ડાબા હાથે અને બટન મોટા-નાના કરીને રમો"],["e1","બોલ લાઇન પર પડે ત્યારે નિર્ણય સાચો છે"],["f1","રિવ્યુ લો: દેખાય એ જ નિર્ણય આવે છે"],["g1","15 પોઇન્ટની આખી મેચ રમો"],["g2","3 સેટની મેચ રમો"],["i1","રિપ્લેમાં હાથ અને ગળું જુઓ"],["j1","બોલ નેટ, જમીન કે શરીરમાંથી આરપાર જાય છે?"],["q1","અવાજ: કોમેન્ટરી, અમ્પાયર, સંગીત, પબ્લિક"],["q2","હેડફોન લગાવીને અને કાઢીને અવાજ જુઓ"],["r1","રૂમ: બીજા ફોન સાથે, એક જ વાઇફાઇ"],["r2","રૂમ: બીજા ફોન સાથે, મોબાઇલ નેટ"],["r3","રૂમમાં એક ફોનનું નેટ બંધ કરો, પછી ચાલુ"],["s1","ક્લબ બનાવો, મેસેજ મોકલો, મિત્ર ઉમેરો"],["t1","મેચની વિડિયો બનાવો અને જુઓ"],["t2","4K માં વિડિયો બનાવો"],["t3","ફોટો, GIF અને સ્કોર કાર્ડ WhatsApp પર મોકલો"],["v1","લોકરમાં કપડાં, બોલ, નેટ બદલીને મેચ જુઓ"],["v2","બેકઅપ બનાવો અને પાછો લો"],["w1","30 મિનિટ સળંગ રમો: ફોન ગરમ કે ગેમ ધીમી થાય છે?"],["w2","ગ્રાફિક્સ ઓછું, મધ્યમ, ઊંચું: ત્રણેય રમો"],["x1","મેચ વચ્ચે કોલ આવે, પછી પાછા આવો"],["x2","મેચ વચ્ચે સ્ક્રીન બંધ કરો, પછી ચાલુ"],["x3","બીજી એપ ખોલો, 5 મિનિટ પછી પાછા આવો"],["x4","ઇન્ટરનેટ બંધ કરીને ગેમ ખોલો અને રમો"],["x5","બેટરી સેવરમાં રમો"],["z1","ફોન ઊંધો ફેરવો (બીજી બાજુ આડો)"],["z2","બીજા નાના કે જૂના ફોનમાં ચલાવો"]]
func manual():
	var w=sheet("હાથથી ચેક કરવાની યાદી",menu)
	for q in MAN:
		var h=HBoxContainer.new(); h.add_theme_constant_override("separation",10); var l=para(q[1],22,Color.WHITE); l.size_flags_vertical=Control.SIZE_SHRINK_CENTER; h.add_child(l); var v=str(man.get(q[0],""))
		var y=b("બરાબર",Callable(),OKC if v=="ok" else Color("2c3843"),21,120); var x=b("ખોટું",Callable(),RED if v=="bad" else Color("2c3843"),21,120); h.add_child(y); h.add_child(x); w.add_child(h)
		y.pressed.connect(func(): set_man(q[0],"ok"); tint(y,OKC); tint(x,Color("2c3843")))
		x.pressed.connect(func(): set_man(q[0],"bad"); tint(x,RED); tint(y,Color("2c3843")); note_for(q[1],manual))
func tint(q:Button,c:Color): for k in ["normal","hover"]: q.add_theme_stylebox_override(k,UI.sb(c,10,22))
func set_man(k:String,v:String): man[k]=v; wr("man.json",man)
func note_for(t:String,back:Callable): # what was wrong, in his own words
	var p=blank(back,.97); var v=VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); v.offset_left=80; v.offset_right=-80; v.offset_top=30; v.add_theme_constant_override("separation",12); p.add_child(v); v.add_child(para(t,26,Color.WHITE)); v.add_child(para("શું થયું? ટૂંકમાં લખો.",20)); var e=field(""); v.add_child(e); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",12); v.add_child(h); h.add_child(b("સાચવો",func(): add({"kind":["other"],"note":e.text,"name":t,"hits":[],"ui":{},"state":facts()},null,null,[]); back.call(),RED,26,220)); h.add_child(b("લખ્યા વગર પાછા",back)); e.grab_focus.call_deferred()
func field(t:String)->LineEdit: var e=LineEdit.new(); e.text=t; e.placeholder_text="ઇચ્છા હોય તો લખો"; e.max_length=300; e.custom_minimum_size.y=60; e.add_theme_font_override("font",UiFont.f(700)); e.add_theme_font_size_override("font_size",24); e.add_theme_stylebox_override("normal",UI.sb(Color(1,1,1,.10),10,16,2,Color(1,1,1,.35))); e.add_theme_stylebox_override("focus",UI.sb(Color(1,1,1,.14),10,16,2,Color("ffd23f"))); return e
# ---------- mark a mistake
func mark(back:=Callable(),what:=""): # freeze, picture, draw on it
	freeze(); var cam=get_viewport().get_camera_3d(); var im=await photo(); ink(im,cam,back if back.is_valid() else close,what,[])
func ink(im:Image,cam:Camera3D,back:Callable,what:String,S:Array):
	var p=blank(back); var t=TextureRect.new(); t.texture=ImageTexture.create_from_image(im); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode=TextureRect.STRETCH_SCALE; t.mouse_filter=Control.MOUSE_FILTER_IGNORE; p.add_child(t); var k=Ink.new(); k.S=S; k.set_anchors_preset(Control.PRESET_FULL_RECT); p.add_child(k)
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",10); h.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); h.offset_top=-76; h.offset_bottom=-14; h.offset_left=36; h.offset_right=-36; p.add_child(h); var l=UI.lab("જ્યાં ભૂલ છે ત્યાં આંગળીથી ગોળ કરો",26,Color.WHITE,800); l.add_theme_stylebox_override("normal",UI.sb(Color(INK,.88),10,18)); l.position=Vector2(36,10); p.add_child(l)
	h.add_child(b("‹ બંધ",back)); h.add_child(b("ભૂંસો",func(): k.S.pop_back(); k.queue_redraw()))
	if cam and not what.begins_with("auto"): h.add_child(b("ફરીને જુઓ",func(): roam(cam,back,what)))
	var sp=Control.new(); sp.size_flags_horizontal=Control.SIZE_EXPAND_FILL; sp.mouse_filter=Control.MOUSE_FILTER_IGNORE; h.add_child(sp); h.add_child(b("આગળ ›",func(): detail(im,cam,back,what,k.S),RED,28,190))
	k.done.connect(func(): var H=hits(cam,k.S); l.text="મળ્યું: "+H[0] if H[0]!="" else "ગોળ થયું. આગળ દબાવો")
func middle(S:Array)->Array: # points inside what was circled: [place, weight]
	if S.is_empty(): return []
	var r=Rect2(S[-1][0],Vector2.ZERO)
	for q in S[-1]: r=r.expand(q)
	var c=r.get_center(); var o=[[c,2.0]]
	for k in 4: o.append([c+Vector2.from_angle(TAU*k/4.0)*r.size*.17,1.5])
	for k in 8: o.append([c+Vector2.from_angle(TAU*(k+.5)/8.0)*r.size*.35,1.0])
	return o
func name_all(): # whose body is it
	if m.mv and is_instance_valid(m.mv) and m.sim:
		for p in m.sim.pl: if p.i<m.mv.ath.size() and is_instance_valid(m.mv.ath[p.i]): m.mv.ath[p.i].set_meta("who","%s (%s)"%[p.name,p.num])
func hits(cam:Camera3D,S:Array)->Array: # [friendly name, things in the world with the likeliest first, thing of the page]
	var P=middle(S); var K={}; var w={}
	if P.is_empty(): return ["",[],{}]
	name_all()
	if m and m.ui.visible: w=Pick.words(m.ui,P[0][0])
	if cam and is_instance_valid(cam):
		for i in P.size():
			for h in Pick.under(get_tree().root,cam,P[i][0],1):
				var k=h.name.get_slice(":",0)+h.mesh+h.by; var g=P[i][1]*(2.2 if h.by in ["athlete","court"] else .35 if h.name in ["રેતી","બહારની ફરસ"] or h.dist>45 else 1.0)
				if K.has(k): K[k].w+=g
				else: h["w"]=g; K[k]=h
	var H=K.values(); H.sort_custom(func(a,b_): return a.w>b_.w); H=H.slice(0,7); var n=""
	if not w.is_empty() and w.text!="": n="\"%s\""%w.text
	elif H.size(): n="%s, %.1f મીટર દૂર"%[H[0].name,H[0].dist]
	return [n,H,w]
func detail(im:Image,cam:Camera3D,back:Callable,what:String,S:Array):
	var H=hits(cam,S); var p=blank(func(): ink(im,cam,back,what,S),.97); var h=HBoxContainer.new(); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left=40; h.offset_right=-40; h.offset_top=16; h.offset_bottom=-14; h.add_theme_constant_override("separation",22); p.add_child(h)
	var a=VBoxContainer.new(); a.custom_minimum_size.x=430; a.add_theme_constant_override("separation",10); h.add_child(a); var big=burn(im,S); var t=TextureRect.new(); t.texture=ImageTexture.create_from_image(big); t.custom_minimum_size=Vector2(430,430.0*im.get_height()/im.get_width()); t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; a.add_child(t); a.add_child(para((what+"\n" if what!="" else "")+"કઈ વસ્તુ? અડીને પસંદ કરો",20,Color.WHITE)); var fl=HFlowContainer.new(); fl.add_theme_constant_override("h_separation",6); fl.add_theme_constant_override("v_separation",6); a.add_child(fl); var nm=[H[0]]; var all=[]
	var names_=([H[0]] if not H[2].is_empty() and H[2].text!="" else [])+H[1].map(func(z): return "%s, %.1f મીટર દૂર"%[z.name,z.dist])
	for q in names_:
		var c=b(q.replace(" મીટર દૂર"," મી"),Callable(),RED if q==nm[0] else Color("2c3843"),18); c.custom_minimum_size.y=42; all.append(c); fl.add_child(c)
		c.pressed.connect(func():
			nm[0]=q
			for z in all: tint(z,RED if z==c else Color("2c3843")))
	var gap_=Control.new(); gap_.size_flags_vertical=Control.SIZE_EXPAND_FILL; a.add_child(gap_)
	var r=VBoxContainer.new(); r.size_flags_horizontal=Control.SIZE_EXPAND_FILL; r.add_theme_constant_override("separation",12); h.add_child(r); r.add_child(UI.lab("શું ખોટું છે?",28,Color.WHITE,800)); var f=HFlowContainer.new(); f.add_theme_constant_override("h_separation",8); f.add_theme_constant_override("v_separation",8); r.add_child(f); var got={}
	for q in KIND:
		var c=b(q[1],Callable(),Color("2c3843"),21); c.custom_minimum_size.y=50; f.add_child(c)
		c.pressed.connect(func():
			if got.has(q[0]): got.erase(q[0]); tint(c,Color("2c3843"))
			else: got[q[0]]=1; tint(c,RED))
	var e=field(""); r.add_child(e); var z=HBoxContainer.new(); z.add_theme_constant_override("separation",12); r.add_child(z); z.add_child(b("‹ પાછા",func(): ink(im,cam,back,what,S)))
	var sv=b("સાચવો",func(): add({"kind":got.keys(),"note":e.text,"name":(what+": " if what!="" else "")+nm[0],"hits":H[1],"ui":H[2],"state":facts(cam)},big,im,S); back.call(),RED,28,240); z.add_child(sv); tell("save",sv)
func burn(im:Image,S:Array)->Image: # the red line goes into the picture
	var o=im.duplicate(); o.convert(Image.FORMAT_RGBA8); var k=float(im.get_width())/get_viewport().get_visible_rect().size.x; var r=maxi(3,int(4*k)); var d=Image.create(r*2+1,r*2+1,false,Image.FORMAT_RGBA8)
	for y in r*2+1:
		for x in r*2+1:
			if Vector2(x-r,y-r).length()<=r: d.set_pixel(x,y,Color(1,.12,.05))
	for s in S:
		for i in s.size()-1:
			var n=maxi(1,int(s[i].distance_to(s[i+1])*k/maxf(1,r*.6)))
			for j in n+1: var q=s[i].lerp(s[i+1],float(j)/n)*k; o.blend_rect(d,Rect2i(0,0,r*2+1,r*2+1),Vector2i(int(q.x)-r,int(q.y)-r))
	o.convert(Image.FORMAT_RGB8); return o
func facts(cam:Camera3D=null)->Dictionary: # everything needed to stand in the same spot again
	var s=m.sim; var d={"at":Time.get_datetime_string_from_system(),"ctx":ctx(),"lang":Txt.lang,"hour":snappedf(m.world.hour,.01),"wx":m.world.wx,"night":snappedf(m.world.night,.01),"gfx":m.world.quality,"scale":snappedf(m.scale3d,.01),"fest":m.fest.key if m.fest else "","fps":Engine.get_frames_per_second()}
	if cam and is_instance_valid(cam): d["cam"]=[Pick.v3(cam.global_position),[snappedf(cam.global_rotation.x,.001),snappedf(cam.global_rotation.y,.001),snappedf(cam.global_rotation.z,.001)],snappedf(cam.fov,.1)]
	if m.mv and is_instance_valid(m.mv) and s:
		d["match"]={"spec":m.spec.duplicate(),"score":s.score,"sets":s.set_scores,"ph":s.ph,"t":snappedf(s.t,.01),"view":m.mv.view,"replay":m.hud.replay,"gx":str(m.hud.gx.a.get("k","")) if m.hud.gx.busy() else "","ball":Pick.v3(s.bp),"pl":s.pl.map(func(p): return [p.name,p.num,p.head,snappedf(p.pos.x,.01),snappedf(p.pos.y,.01),snappedf(p.y,.01),p.act,m.mv.ath[p.i].ap.current_animation if p.i<m.mv.ath.size() and is_instance_valid(m.mv.ath[p.i]) else ""])}
	return d
func add(e:Dictionary,big:Image,im:Image,S:Array): # kept at once: a picture, a close one, and the rally itself so that it can be played again
	var id=int(rd("n.json").get("n",0))+1; wr("n.json",{"n":id}); e["id"]=id; e["build"]=str(ProjectSettings.get_setting("jk/build","")); marks.append(e)
	if big:
		var b2=big.duplicate(); var w2=mini(1600,b2.get_width()); b2.resize(w2,int(float(w2)*b2.get_height()/b2.get_width()),Image.INTERPOLATE_LANCZOS); b2.save_jpg(D+"m/%d.jpg"%id,.88)
	if im and S.size():
		var k=float(im.get_width())/get_viewport().get_visible_rect().size.x; var r=Rect2(S[-1][0],Vector2.ZERO); for q in S[-1]: r=r.expand(q)
		var c=r.get_center()*k; var w=clampf(maxf(r.size.x,r.size.y*1.5)*k*1.3,240,im.get_width()); var q2=Rect2i(Vector2i(c-Vector2(w,w/1.5)*.5),Vector2i(int(w),int(w/1.5))).intersection(Rect2i(Vector2i.ZERO,im.get_size())); if q2.has_area(): var z=im.get_region(q2); z.convert(Image.FORMAT_RGB8); z.save_jpg(D+"m/%d_z.jpg"%id,.9)
	if e.state.has("match") and not m.room:
		var c2=m.mv.cur_clip if m.hud.replay and not m.mv.cur_clip.is_empty() else {"f":m.mv.buf.slice(-150),"land":140,"hi":100,"why":"kill","focus":0,"rally":m.sim.rally_len,"L":m.sim.bp,"in":true}
		if c2.f.size()>20: var f=FileAccess.open_compressed(D+"m/%d.clip"%id,FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD); if f: f.store_var(m.media.pack(c2)); f.close()
	wr("marks.json",{"L":marks}); bar.say("સાચવ્યું: ભૂલ #%d"%id)
# ---------- walk round the frozen moment
func roam(cam:Camera3D,back:Callable,what:String):
	var p=blank(func(): un_roam(cam); ink_again(cam,back,what)); var k=Orbit.new(); k.set_anchors_preset(Control.PRESET_FULL_RECT); p.add_child(k); var h=Pick.under(get_tree().root,cam,get_viewport().get_visible_rect().size*.5,1); k.from(cam,clampf(h[0].dist if h.size() else 6.0,1.0,12.0)); page.set_meta("orb",k)
	RenderingServer.global_shader_parameter_set("cut_k",0.0); var uv=m.ui.visible; m.ui.visible=false; page.tree_exiting.connect(func(): m.ui.visible=uv)
	var b1=b("‹ પાછા",func(): un_roam(cam); ink_again(cam,back,what)); b1.position=Vector2(36,640); p.add_child(b1); var b2=b("અહીં ભૂલ લખો",func(): var i=await photo(); var c=k.cam; c.reparent(self); ink(i,c,func(): c.queue_free(); un_roam(cam); back.call(),what,[]),RED,26); b2.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); b2.offset_left=-290; b2.offset_top=-80; b2.offset_right=-36; b2.offset_bottom=-20; p.add_child(b2); var l=UI.lab("એક આંગળી: ફેરવો   •   બે આંગળી: નજીક, દૂર અને ખસેડો",20,Color.WHITE,700); l.position=Vector2(40,16); l.add_theme_constant_override("outline_size",8); l.add_theme_color_override("font_outline_color",Color(0,0,0,.8)); p.add_child(l)
func un_roam(cam): if is_instance_valid(cam): cam.make_current()
func ink_again(cam,back,what): shut(); var i=await photo(); ink(i,cam,back,what,[])
# ---------- drawing with the finger
class Ink extends Control:
	signal done
	var S:=[]; var on:=false
	func _gui_input(e:InputEvent):
		if e is InputEventMouseButton and e.button_index==1:
			on=e.pressed
			if on: S.append(PackedVector2Array([e.position]))
			elif S.size() and S[-1].size()<3: var c=S[-1][0]; var q=PackedVector2Array(); for i in 25: q.append(c+Vector2.from_angle(TAU*i/24.0)*34.0); S[-1]=q # a tap makes a small ring
			if not on: done.emit()
			queue_redraw()
		elif e is InputEventMouseMotion and on and S.size(): if S[-1][S[-1].size()-1].distance_to(e.position)>3: S[-1].append(e.position); queue_redraw()
	func _draw():
		for s in S: if s.size()>1: draw_polyline(s,Color(0,0,0,.5),13,true); draw_polyline(s,Color(1,.12,.05),8,true)
# ---------- the two small buttons that are always there
class Bar extends Control:
	var o; var p:=Vector2(12,300); var grab_:=-1; var g0:=Vector2.ZERO; var p0:=Vector2.ZERO; var moved:=false; var tx:=""; var tx_t:=0.0
	func _ready(): mouse_filter=MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_FULL_RECT); var d=o.rd("bar.json"); if d.has("x"): p=Vector2(d.x,d.y)
	func box()->Rect2: var v=get_viewport_rect().size; p=p.clamp(Vector2.ZERO,v-Vector2(152,54)); return Rect2(p,Vector2(152,54))
	func say(t:String): tx=t; tx_t=2.6
	func _process(_d): tx_t-=get_process_delta_time() if Engine.time_scale>0 else .016; queue_redraw()
	func _input(e:InputEvent):
		if not is_visible_in_tree(): return
		if e is InputEventScreenTouch:
			if e.pressed and grab_<0 and box().has_point(e.position): grab_=e.index; g0=e.position; p0=p; moved=false; get_viewport().set_input_as_handled()
			elif not e.pressed and e.index==grab_:
				grab_=-1; get_viewport().set_input_as_handled()
				if moved: o.wr("bar.json",{"x":p.x,"y":p.y})
				elif g0.x<p.x+98: o.mark()
				else: o.menu()
		elif e is InputEventScreenDrag and e.index==grab_: if e.position.distance_to(g0)>14 or moved: moved=true; p=p0+e.position-g0; get_viewport().set_input_as_handled()
		elif e is InputEventMouse and (grab_>=0 or box().has_point(e.position)): get_viewport().set_input_as_handled()
	func _draw():
		var r=box(); var f=UiFont.f(800); draw_style_box(UI.sb(RED,12,0,2,Color.WHITE),Rect2(r.position,Vector2(98,54))); draw_string(f,r.position+Vector2(20,37),"ભૂલ",0,-1,29,Color.WHITE); draw_style_box(UI.sb(Color(INK,.9),12,0,2,Color(1,1,1,.7)),Rect2(r.position+Vector2(102,0),Vector2(50,54)))
		for i in 3: draw_rect(Rect2(r.position+Vector2(115,16+i*9),Vector2(24,4)),Color.WHITE)
		var n=o.err.bad().size(); if n>0: draw_circle(r.position+Vector2(148,4),13,Color("ffd23f")); var s=str(mini(n,99)); draw_string(f,r.position+Vector2(148-f.get_string_size(s,0,-1,17).x*.5,10),s,0,-1,17,INK)
		if tx_t>0.0: var w=f.get_string_size(tx,0,-1,26).x+44; var q=Rect2(get_viewport_rect().size.x*.5-w*.5,86,w,54); draw_style_box(UI.sb(OKC,12),q); draw_string(f,q.position+Vector2(22,36),tx,0,-1,26,Color.WHITE)
