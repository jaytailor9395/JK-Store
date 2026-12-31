class_name Filmer extends Node
# The whole match as one video: opening picture, the way in through the gate, every rally, the result and a closing card, with the store's mark on it.
# The phone's own encoder takes the picture straight from the graphics chip; the sound is what the game plays. HD, Full HD, 2K or 4K.
const Q:=[[720,4200],[1080,8000],[1440,15000],[2160,30000]]; const PATH:="user://share/match.mp4"
var m; var on:=false; var st:=""; var t0:=0; var hole:=0; var hold_:=0; var n:=0; var lay:CanvasLayer; var cap:AudioEffectCapture; var fps:=30; var last:=-1; var card:Control; var cl:CanvasLayer; var ct:=0.0; var size_:=Vector2i.ZERO; var fake:=false; var busy:=false; var err:=""; var fn:=0; var then_:=Callable(); static var _r=null
static func R():
	if _r==null and Phone.ok(): _r=JavaClassWrapper.wrap("com.jk.volleyball.Rec")
	return _r
static func able()->bool: return Phone.ok() or OS.has_environment("REC")
static func names()->Array: return ["HD 720","Full HD 1080","2K 1440","4K 2160"]
static func dims(q:int,wide:float)->Vector2i: # the short side is what the name says, the long side follows the phone's screen; encoders like steps of 16
	var h=int(Q[q][0]); return Vector2i(int(roundf(h*wide/16.0))*16,h if q!=1 else 1088 if false else h)
static func fit(q:int,wide:float)->int: # the best this phone can do, not more than asked
	while q>0 and R()!=null and not R().can(dims(q,wide).x,dims(q,wide).y): q-=1
	return q
static func mb(q:int,minutes:float)->int: return int((Q[q][1]+128)*60.0*minutes/8000.0)
func _ready(): # the copy inside the game is only for sharing; the film itself is in the gallery
	if FileAccess.file_exists(PATH): DirAccess.remove_absolute(PATH)
func T(g:String,h:String)->String: return Txt.p(g,h)
func start()->bool:
	if on or busy or not able(): return false
	var s=m.get_viewport().get_visible_rect().size; var w=clampf(s.x/s.y,1.3,2.4); var q=fit(clampi(int(Cfg.d.get("recq",1)),0,3),w); size_=dims(q,w); DirAccess.make_dir_recursive_absolute("user://share"); if FileAccess.file_exists(PATH): DirAccess.remove_absolute(PATH)
	if cap==null: cap=AudioEffectCapture.new(); cap.buffer_length=.7; AudioServer.add_bus_effect(0,cap)
	cap.clear_buffer(); fake=R()==null
	if not works(): m.pg.note(T("આ ફોન માં આખી મેચ નો વિડિયો નહીં બને","इस फ़ोन में पूरे मैच का वीडियो नहीं बनेगा")); return false
	if not fake:
		var free=int(R().room(ProjectSettings.globalize_path("user://")))
		if free>=0 and free<mb(q,6.0)+300: m.pg.note(T("ફોન માં જગ્યા ઓછી છે. વિડિયો ન બન્યો.","फ़ोन में जगह कम है। वीडियो नहीं बना।")); return false
		var r=str(R().open(ProjectSettings.globalize_path(PATH),size_.x,size_.y,fps,int(Q[q][1]),int(AudioServer.get_mix_rate()),"")); print("REC open ",size_," ",r)
		if r!="ok": err=r; m.pg.note(T("આ ફોન માં વિડિયો ન બન્યો","इस फ़ोन में वीडियो नहीं बना")); return false
	on=true; st="run"; t0=Time.get_ticks_usec(); hole=0; hold_=0; n=0; last=-1; lay=CanvasLayer.new(); lay.layer=70; m.add_child(lay); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",10); h.position=Vector2(16,12); lay.add_child(h); h.add_child(m.media.mark()); RenderingServer.frame_post_draw.connect(shoot); return true
static var sure:=-1
static func tex(v:Viewport)->int: return RenderingServer.texture_get_native_handle(RenderingServer.viewport_get_texture(v.get_viewport_rid())) # the real picture; the texture that Viewport hands out is only a stand-in without a number
static func works()->bool: # once for every phone: it films four coloured squares and looks at its own file. Only a phone that passes films this way
	if R()==null: return true
	if sure<0:
		var k="%d|%s"%[Gate.code(),OS.get_model_name()]; var c=str(Cfg.d.get("recok",""))
		if c==k+"|1": sure=1
		else:
			DirAccess.make_dir_recursive_absolute("user://share"); var r=str(R().self(ProjectSettings.globalize_path("user://share/try.mp4"))); print("REC self ",r); sure=1 if r.begins_with("ok") else 0; Cfg.d["recok"]="%s|%d"%[k,sure]; Cfg.save(); DirAccess.remove_absolute("user://share/try.mp4")
	return sure==1
func toggle():
	if on: finish()
	else: start()
func away()->bool: return m.state in ["pause","sub","ask2","photo"] or not get_window().has_focus() and Phone.ok()
func now()->int: return Time.get_ticks_usec()-t0-hole
func shoot(): # after every drawn picture
	if not on: return
	if away(): # menus are left out of the film
		if hold_==0: hold_=Time.get_ticks_usec()
		cap.clear_buffer(); return
	if hold_>0: hole+=Time.get_ticks_usec()-hold_; hold_=0
	if n==0: t0=Time.get_ticks_usec(); hole=0; cap.clear_buffer() # the clock starts with the first picture, so the film has no black beginning
	var us=now(); var a=cap.get_frames_available()
	if a>0:
		var b=cap.get_buffer(a).to_byte_array(); if not fake: R().sound(b,maxi(0,us-int(a*1000000.0/AudioServer.get_mix_rate())))
	var k=int(us*fps/1000000.0)
	if k<=last: return
	last=k; n+=1
	if fake: return
	var h=tex(m.get_viewport()); var r=str(R().frame(h,-1.0,us))
	if r!="ok" and err=="": err=r; print("REC frame ",r)
func _process(dt:float):
	if st=="open":
		ct-=dt; if m.intro_t>=0.0 and m.room==null and m.state=="match": m.intro_t=0.0; if m.sim: m.sim.ph_t=m.sim.t+6.5
		if ct<=0.0:
			st="run"
			if is_instance_valid(card): var q=cl; card.done(); card.tree_exited.connect(func(): if is_instance_valid(q): q.queue_free())
	elif st=="wait":
		ct-=dt
		if ct<=0.0: finish()
	elif st=="end":
		ct-=dt
		if ct<=0.0: stop()
func spl(a:String,b:String,i:String)->Control:
	if is_instance_valid(cl): cl.queue_free()
	cl=CanvasLayer.new(); cl.layer=40; m.add_child(cl); var s=load("res://src/spl.gd").new(); cl.add_child(s); s.ln=[a,b]; s.info=i; return s
func begin_match(): # called when a match has just been put up
	if not start(): return
	card=spl("JK Volleyball","%s  vs  %s"%[m.hud.na,m.hud.nb],T("ગોવિંદ પાર્ક, ઉત્રાણ, સુરત","गोविंद पार्क, उत्राण, सूरत")); card.k=.25; card.goal=1.0; st="open"; ct=2.1; if m.intro_t>50.0: m.intro_t=0.0; m.hud.intro=true; m.mv.intro=1.0
func result(): if on and st in ["run","open"]: st="wait"; ct=5.0 # the result page stays in the film for a while
func finish(cb:=Callable()):
	if not on or st=="end":
		if cb.is_valid(): cb.call()
		return
	then_=cb; var r="" if m.sim==null or m.hud==null or not is_instance_valid(m.hud) else "%s  %d - %d  %s"%[m.hud.na,m.sim.sets[0],m.sim.sets[1],m.hud.nb]; card=spl("JK Volleyball",r,T("JK Store પર","JK Store पर")); card.k=1.0; card.goal=1.0; st="end"; ct=2.3
func stop(): # close the file, put it in the gallery without holding up the game
	if not on: return
	on=false; st=""; busy=true; RenderingServer.frame_post_draw.disconnect(shoot); var r="ok %d"%n if fake else str(R().close()); print("REC close ",r," frames ",n," seconds ",now()/1000000," ",size_," ",err); lay.queue_free()
	if is_instance_valid(cl): cl.queue_free()
	var cb=then_; then_=Callable(); if cb.is_valid(): cb.call()
	if not r.begins_with("ok") or n<30: busy=false; m.pg.note(T("વિડિયો પૂરો ન થયો","वीडियो पूरा नहीं हुआ")); return
	var nm="JK_Match_%s.mp4"%m.media.stamp(); var th=Thread.new(); th.start(func(): return Phone.gallery(PATH,nm,"video/mp4"))
	while th.is_alive(): await get_tree().process_frame
	var ok=th.wait_to_finish(); busy=false; print("REC gallery ",ok); toast(ok)
func toast(ok:bool): # ready: share it now or later
	var L=CanvasLayer.new(); L.layer=65; m.add_child(L); var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(Color(.03,.10,.13,.95),16,14,2,UI.AMB)); L.add_child(p); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",16); p.add_child(h); h.add_child(UI.lab(T("આખી મેચ નો વિડિયો ગેલેરી માં છે","पूरे मैच का वीडियो गैलरी में है") if ok else T("આખી મેચ નો વિડિયો તૈયાર છે","पूरे मैच का वीडियो तैयार है"),23,UI.WHITE,800)); h.add_child(UI.btn(T("શેર કરો","शेयर करो"),func(): m.sfx.click(); Phone.share(PATH,"video/mp4","JK Volleyball, JK Store"),22,UI.RED)); h.add_child(UI.btn("✕",func(): L.queue_free(),22,Color(1,1,1,.12)))
	p.grow_horizontal=Control.GROW_DIRECTION_BOTH; p.grow_vertical=Control.GROW_DIRECTION_BEGIN; p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM,Control.PRESET_MODE_MINSIZE,24); await get_tree().create_timer(12.0).timeout; if is_instance_valid(L): L.queue_free()
func _notification(w:int): # the phone puts the game away: save what there is
	if w==NOTIFICATION_APPLICATION_PAUSED and on: stop()
# ---------- a replay film drawn picture by picture: real 1080, 1440 or 2160 lines, however slow the phone is
func film(L:Array,tall:bool,back:Callable)->bool:
	if R()==null and not OS.has_environment("REC") or not works(): return false
	var q=fit(clampi(int(Cfg.d.get("recq",1)),0,3),16.0/9.0); var W=int(Q[q][0]*16/9); var H=int(Q[q][0]); if tall: var z=W; W=H; H=z
	fake=R()==null; var au="user://share/reel.m4a"; DirAccess.make_dir_recursive_absolute("user://share"); var af=FileAccess.open(au,FileAccess.WRITE); af.store_buffer(FileAccess.get_file_as_bytes("res://res/reel.bin")); af.close(); var path="user://share/reel.mp4"
	if not fake: var r=str(R().open(ProjectSettings.globalize_path(path),W,H,30,int(Q[q][1]*1.6),0,ProjectSettings.globalize_path(au))); print("REC film open ",W,"x",H," ",r); if r!="ok": return false
	var mv=m.mv; var vp=SubViewport.new(); vp.size=Vector2i(W,H); vp.msaa_3d=Viewport.MSAA_2X if m.quality()>0 and q<3 else Viewport.MSAA_DISABLED; vp.render_target_update_mode=SubViewport.UPDATE_DISABLED; vp.positional_shadow_atlas_size=1024; m.add_child(vp); var c2=Camera3D.new(); c2.near=.08; c2.far=400; vp.add_child(c2); c2.current=true; var k=(H/720.0) if not tall else (W/405.0); var ui=Control.new(); ui.scale=Vector2(k,k); ui.size=Vector2(W,H)/k; vp.add_child(ui); var root=m.get_viewport(); root.disable_3d=true; var s=m.screen(); m.hud.visible=false; var bg=ColorRect.new(); bg.color=Color("0b2f36"); m.put(bg,0,0,1,1); var pc=UI.lab("",44,UI.AMB,800); pc.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; pc.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; m.put(pc,0,0,1,1); fn=0; var ok=true; m.media.film_pic=null
	var emit=func()->bool:
		vp.render_target_update_mode=SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; fn+=1
		if fake:
			if fn in [30,48,90,150,240]: vp.get_texture().get_image().save_png("user://share/f%d_%d.png"%[H,fn])
			return true
		var r=str(R().frame(tex(vp),-1.0,int((fn-1)*1000000.0/30.0))); if r!="ok": print("REC film ",r)
		return r=="ok"
	var sp=load("res://src/spl.gd").new(); sp.set_process(false); ui.add_child(sp); sp.ln=["JK Volleyball","%s  vs  %s"%[m.hud.na,m.hud.nb]]; sp.k=.4; sp.goal=1.0
	for ci in L.size():
		if not ok: break
		var c=L[ci]; mv.play_clip(c); mv.rep_hold=true
		if tall: mv.rep_mode="orbit" if c.why in ["kill","ace","block"] and ci%2==0 else "hero"; mv.start_angle()
		mv.rep_i=maxf(mv.rep_i,float(mv.rep_hi-52)) if mv.rep_mode!="orbit" else mv.rep_i; c2.transform=mv.cam.transform; c2.fov=mv.cam.fov
		if ci==0: # the opening picture opens onto the first rally
			for i in 34:
				if ok: sp._process(1.0/30.0); ok=await emit.call()
			sp.done(); sp.open_=.05
		var wm=m.media.mark(); wm.position=Vector2(14,14); ui.add_child(wm); var lt=Media.Lower.new(); lt.a=str(c.get("who","")) if str(c.get("who",""))!="" else Txt.t(c.why); lt.b=Txt.t(c.why); lt.s="%s  %d - %d  %s"%[m.hud.na,int(c.get("score",[0,0])[0]),int(c.get("score",[0,0])[1]),m.hud.nb]; lt.n="%d / %d"%[ci+1,L.size()] if L.size()>1 else ""; ui.add_child(lt); lt.position=Vector2(14,ui.size.y-106); lt.size=Vector2(minf(660.0,ui.size.x-28),88); if is_instance_valid(sp): ui.move_child(sp,-1)
		var wl:Wall=null
		if not tall and Cfg.d.get("wall",true): wl=Wall.new(); wl.mv=mv; wl.film=true; ui.add_child(wl); wl.open("replay")
		if is_instance_valid(sp): ui.move_child(sp,-1)
		var f=0
		while mv.rep.size()>0 and f<(70 if OS.has_feature("emu") else 215) and ok and not (mv.rep_i>mv.rep_land+34):
			for u in 2: if mv.rep.size()>0: mv.do_replay(1.0/60.0)
			if mv.rep.is_empty(): break
			mv.clear_view(); c2.transform=mv.cam.transform; c2.fov=mv.cam.fov; lt.t=f/30.0; lt.queue_redraw(); if is_instance_valid(sp): sp._process(1.0/30.0)
			ok=await emit.call(); f+=1; pc.text="%s  %d%%"%[T("વિડિયો બને છે","वीडियो बन रहा है"),int(100.0*(ci+clampf(f/170.0,0,1))/L.size())]
			if f==50 and m.media.film_pic==null: var im=vp.get_texture().get_image(); im.resize(960 if not tall else 540,540 if not tall else 960); m.media.film_pic=ImageTexture.create_from_image(im)
		mv.rep_hold=false; mv.done_clip=Callable(); mv.stop_replay(); wm.queue_free(); lt.queue_free(); if wl: wl.queue_free()
	var e=load("res://src/spl.gd").new(); e.set_process(false); ui.add_child(e); e.ln=["JK Volleyball",T("JK Store પર","JK Store पर")]; e.k=1.0; e.goal=1.0
	for i in 45: if ok: e._process(1.0/30.0); ok=await emit.call()
	root.disable_3d=false; var fin="ok" if fake else str(R().close()); print("REC film close ",fin," ",fn); vp.queue_free(); pc.text=""
	if not fin.begins_with("ok"): return false # this phone's encoder does not take pictures from the chip here: the plain way
	if fn>20: m.media.done_card(path,"video/mp4","JK_Volleyball_%s.mp4"%m.media.stamp(),back)
	else: m.pg.note(T("આ ફોન માં વિડિયો ન બન્યો","इस फ़ोन में वीडियो नहीं बना")); back.call()
	return true
