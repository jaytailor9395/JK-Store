class_name Media extends Node
# Photos, score cards, kept replays, GIFs, the best moments after a match
var m
func _ready(): DirAccess.make_dir_recursive_absolute("user://vault"); DirAccess.make_dir_recursive_absolute("user://share")
func T(g:String,h:String)->String: return Txt.p(g,h)
func shot()->Image: await RenderingServer.frame_post_draw; return get_viewport().get_texture().get_image()
func stamp()->String: var d=P().date(); return "%04d%02d%02d_%02d%02d%02d"%[d.year,d.month,d.day,d.hour,d.minute,d.second]
func P(): return Prog
func done_card(path:String,mime:String,name:String,back:Callable): # saved: now share it?
	var saved=Phone.gallery(path,name,mime); var s=m.screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.72); m.put(sh,0,0,1,1); var v=VBoxContainer.new(); v.alignment=BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation",16); m.put(v,0,0,1,1,0,20,0,-20)
	if mime=="video/mp4":
		var th=TextureRect.new(); th.texture=film_pic; th.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; th.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; th.custom_minimum_size=Vector2(0,430); v.add_child(th)
	if mime=="image/png":
		var im=Image.load_from_file(ProjectSettings.globalize_path(path)); var t=TextureRect.new(); t.texture=ImageTexture.create_from_image(im); t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.custom_minimum_size=Vector2(0,470); v.add_child(t)
	var l=UI.lab(T("ગેલેરી માં સાચવ્યું","गैलरी में सेव हुआ") if saved else T("તૈયાર છે","तैयार है"),27,UI.AMB); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",16); v.add_child(h)
	var b=UI.btn(T("શેર કરો","शेयर करो"),func():
		m.sfx.click()
		if not Phone.share(path,mime,T("ગોવિંદ પાર્ક વોલીબોલ, JK Store","गोविंद पार्क वॉलीबॉल, JK Store")): m.pg.note(T("આ ફોન માં શેર ન થયું","इस फ़ोन में शेयर नहीं हुआ")),28,UI.RED); b.custom_minimum_size=Vector2(260,64); h.add_child(b); var c=UI.btn(Txt.t("back"),func(): m.sfx.click(); back.call(),26); c.custom_minimum_size=Vector2(200,64); h.add_child(c)
# ---------- photo mode
const FIL=[["સાદો","सादा",1.0,1.0,1.0],["રંગીન","रंगीन",1.12,1.45,1.0],["જૂનો","पुराना",.92,.55,1.06],["કાળો-સફેદ","काला-सफ़ेद",1.2,0.0,1.0],["ફિલ્મી","फ़िल्मी",1.28,.85,.95]]
var fil:=0; var env0:=[]
func photo():
	var mv=m.mv; m.state="photo"; mv.paused=true; mv.free_cam=true; m.hud.visible=false; var c=mv.cam.global_position; var b=m.court.ballp.position; mv.fc.c=Vector3(b.x*.6,1.35,b.z*.6); var d=c-mv.fc.c; mv.fc.d=clampf(d.length(),2.0,16.0); mv.fc.yaw=atan2(d.x,d.z); mv.fc.pitch=asin(clampf(d.y/d.length(),-.1,1.3)); mv.cam.fov=44; mv.show_marks=false; m.court.mark.visible=false; m.court.aim.visible=false; var e=m.world.env; env0=[e.adjustment_contrast,e.adjustment_saturation,e.adjustment_brightness]; fil=0; photo_ui()
func photo_ui():
	var s=m.screen(); var pad=Drag.new(); pad.mv=m.mv; m.put(pad,0,0,1,1); var l=UI.lab(T("આંગળી થી ફેરવો, બે આંગળી થી નજીક-દૂર","उँगली से घुमाओ, दो उँगली से पास-दूर"),20,Color(1,1,1,.85)); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter=Control.MOUSE_FILTER_IGNORE; m.put(l,0,0,1,0,0,16,0,50); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",14); m.put(h,0,1,1,1,0,-92,0,-20)
	h.add_child(UI.btn(Txt.t("back"),end_photo,24,Color(.03,.07,.1,.8))); h.add_child(UI.btn(T("ખેલાડી: ","खिलाड़ी: ")+m.sim.pl[focus_i].name,func():
		var on=m.sim.on[0]+m.sim.on[1]; focus_i=on[(on.find(focus_i)+1)%on.size()]; m.mv.fc.c=m.mv.ath[focus_i].position+Vector3(0,1.25,0); m.mv.fc.d=minf(m.mv.fc.d,4.5); m.sfx.click(); photo_ui(),22,Color(.03,.07,.1,.8))); h.add_child(UI.btn(T("ફોટો પાડો","फ़ोटो खींचो"),snap,30,UI.RED)); h.add_child(UI.btn(T("રંગ: ","रंग: ")+T(FIL[fil][0],FIL[fil][1]),func(): fil=(fil+1)%FIL.size(); grade(); m.sfx.click(); photo_ui(),22,Color(.03,.07,.1,.8)))
var focus_i:=0
func grade(): var e=m.world.env; var f=FIL[fil]; e.adjustment_contrast=env0[0]*f[2]; e.adjustment_saturation=env0[1]*f[3]; e.adjustment_brightness=env0[2]*f[4]
func end_photo():
	m.sfx.click(); m.mv.free_cam=false; m.mv.show_marks=not m.spec.get("watch",false); var e=m.world.env; e.adjustment_contrast=env0[0]; e.adjustment_saturation=env0[1]; e.adjustment_brightness=env0[2]; m.state="match"; m.pause_menu()
func watermark()->Control:
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",8); h.add_child(Style.emb_node(Cfg.d.emb,34)); var l=UI.lab(m.club(),21,Color(1,1,1,.95)); l.add_theme_constant_override("outline_size",6); l.add_theme_color_override("font_outline_color",Color(0,0,0,.55)); h.add_child(l); h.add_child(mark()); return h
func mark()->Control: # the store's stamp on everything that leaves the phone
	var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(Color(.03,.10,.13,.72),9,10)); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",7); p.add_child(h); var ic=TextureRect.new(); ic.texture=load("res://ui/jkstore.png"); ic.custom_minimum_size=Vector2(26,26); ic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; ic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; h.add_child(ic); h.add_child(UI.lab("JK Volleyball",18,Color.WHITE,800)); h.add_child(UI.lab("JK Store",18,UI.AMB,800)); return p
func snap():
	m.screen(); m.put(watermark(),0,1,0,1,22,-56,500,-16); var vp=get_viewport(); var k=vp.scaling_3d_scale; vp.scaling_3d_scale=1.0; await get_tree().process_frame; await get_tree().process_frame; var im=await shot(); vp.scaling_3d_scale=k; m.sfx.one(m.sfx.ui,"good",-6); var n="JK_Volleyball_%s.png"%stamp(); im.save_png("user://share/photo.png"); done_card("user://share/photo.png","image/png",n,photo_ui)
var qb:=false
func quick(): # a photo in the middle of the match: the game goes on, the picture lands in the gallery
	if qb: return
	qb=true; var h=m.hud; h.visible=false; if h.wall: h.wall.visible=false
	var L=CanvasLayer.new(); L.layer=50; m.add_child(L); var w=watermark(); L.add_child(w); w.position=Vector2(22,m.get_viewport().get_visible_rect().size.y-62); m.sfx.one(m.sfx.ui,"shutter" if m.sfx.s.has("shutter") else "good",-4); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var im=get_viewport().get_texture().get_image(); L.queue_free()
	if is_instance_valid(h): h.visible=true; h.flash=1.0; if h.wall: h.wall.visible=true
	var th=Thread.new(); th.start(func(): return im.save_jpg("user://share/quick.jpg",.93))
	while th.is_alive(): await get_tree().process_frame
	th.wait_to_finish(); var ok=Phone.gallery("user://share/quick.jpg","JK_Photo_%s.jpg"%stamp(),"image/jpeg"); if m.hud and is_instance_valid(m.hud): m.hud.say_tip(T("ફોટો ગેલેરી માં સચવાયો","फ़ोटो गैलरी में सेव हुआ") if ok else T("ફોટો પડ્યો","फ़ोटो खिंची"),2.5)
	qb=false
class Drag extends Control: # one finger turns, two fingers zoom, two fingers together move
	var mv; var f:={}
	func _gui_input(e:InputEvent):
		if e is InputEventScreenTouch:
			if e.pressed: f[e.index]=e.position
			else: f.erase(e.index)
		elif e is InputEventScreenDrag:
			var c=mv.fc
			if f.size()<2: c.yaw-=e.relative.x*.006; c.pitch=clampf(c.pitch+e.relative.y*.005,-.15,1.35)
			else:
				var o=null
				for k in f: if k!=e.index: o=f[k]
				if o!=null and f.has(e.index): var a=f[e.index].distance_to(o); var b=e.position.distance_to(o); c.d=clampf(c.d*a/maxf(b,10.0),1.6,18.0); var r=Vector3(cos(c.yaw),0,-sin(c.yaw)); c.c=(c.c-r*e.relative.x*.002*c.d*.5+Vector3.UP*e.relative.y*.002*c.d*.5).clamp(Vector3(-8,.2,-14),Vector3(8,4,14))
			f[e.index]=e.position
		elif e is InputEventMouseButton and e.button_index in [4,5]: mv.fc.d=clampf(mv.fc.d*(.92 if e.button_index==4 else 1.08),1.6,18.0)
# ---------- the player's own spoken lines
func own_path(i:int)->String: return "user://say/my_%d.wav"%i
func play_own(i:int):
	if FileAccess.file_exists(own_path(i)): var w=AudioStreamWAV.load_from_file(own_path(i)); if w: m.sfx.play_(m.sfx.talk,w,3.0,1.0)
var rec:AudioEffectRecord; var rsrc:AudioStreamPlayer
func rec_on()->bool: # start listening; false when the phone has not allowed the microphone yet
	if not Phone.mic(): return false
	if AudioServer.get_bus_index("Own")<0: var i=AudioServer.bus_count; AudioServer.add_bus(i); AudioServer.set_bus_name(i,"Own"); AudioServer.set_bus_mute(i,true); rec=AudioEffectRecord.new(); AudioServer.add_bus_effect(i,rec)
	rsrc=AudioStreamPlayer.new(); rsrc.stream=AudioStreamMicrophone.new(); rsrc.bus="Own"; add_child(rsrc); rsrc.play(); rec.set_recording_active(true); return true
func rec_off(i:int)->bool: # keep it: silence cut away, loud enough
	if rec==null: return false
	rec.set_recording_active(false); var w=rec.get_recording(); if rsrc: rsrc.stop(); rsrc.queue_free(); rsrc=null
	if w==null or w.data.size()<8000: return false
	var st=4 if w.stereo else 2; var n=w.data.size()/st; var a=0; var b=0; var pk=1
	for k in range(0,n,8):
		var v=absi(w.data.decode_s16(k*st)); pk=maxi(pk,v)
		if v>700:
			if a==0: a=k
			b=k
	if pk<900 or b<=a: return false
	a=maxi(0,a-w.mix_rate/12); b=mini(n,b+w.mix_rate/8); var d=w.data.slice(a*st,b*st); var g=minf(12.0,26000.0/pk)
	for k in range(0,d.size()-1,2): d.encode_s16(k,clampi(int(d.decode_s16(k)*g),-32000,32000))
	var o=AudioStreamWAV.new(); o.format=AudioStreamWAV.FORMAT_16_BITS; o.mix_rate=w.mix_rate; o.stereo=w.stereo; o.data=d; DirAccess.make_dir_recursive_absolute("user://say"); return o.save_to_wav(own_path(i))==OK
# ---------- score card
class ScoreCard extends Control:
	var d:={}
	func tx(p:Vector2,s:String,z:int,c:Color,al:=1,w:=800): var f=UiFont.f(w); var q=f.get_string_size(s,0,-1,z).x; draw_string(f,p-Vector2([0.0,q*.5,q][al],0),s,0,-1,z,c)
	func _draw():
		var A=UI.AMB; var W=Color("f7f3ea"); draw_rect(Rect2(0,0,1080,1350),Color("0b2f36")); draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(1080,0),Vector2(1080,330),Vector2(0,470)]),Color("0e7c86") if d.won else Color("7a2417")); draw_colored_polygon(PackedVector2Array([Vector2(0,470),Vector2(1080,330),Vector2(1080,346),Vector2(0,486)]),A)
		tx(Vector2(540,76),d.where,32,Color(1,1,1,.85)); tx(Vector2(540,176),d.head,86,A if d.won else W)
		Style.emblem(self,Vector2(180,300),70,d.emb); tx(Vector2(180,428),d.na,38,W); draw_circle(Vector2(900,232),62,d.c2); tx(Vector2(900,250),str(d.nb).substr(0,1),58,Color.WHITE if d.c2.get_luminance()<.6 else Color("0d1b26")); tx(Vector2(900,342),d.nb,36,W); tx(Vector2(540,350),"%d - %d"%[d.sets[0],d.sets[1]],120,W); tx(Vector2(540,520),d.ss,44,W)
		draw_style_box(UI.sb(Color(1,1,1,.08),28,0),Rect2(60,560,960,130)); tx(Vector2(96,612),d.l_mvp,28,A,0,700); tx(Vector2(96,664),"%s  %s"%[d.mvp_num,d.mvp],48,W,0); draw_style_box(UI.sb(A,20,0),Rect2(850,588,140,74)); tx(Vector2(920,642),d.mvp_r,46,Color("0d1b26"))
		var y=752.0; var X=[96,480,620,760,900]; tx(Vector2(X[0],y),d.l_team,26,Color(1,1,1,.6),0,700)
		for i in 4: tx(Vector2(X[i+1],y),d.lab[i],26,Color(1,1,1,.6),1,700)
		for r in d.rows:
			y+=68; draw_line(Vector2(80,y-50),Vector2(1000,y-50),Color(1,1,1,.12),2); tx(Vector2(X[0],y),r[0],34,A,0); tx(Vector2(X[0]+70,y),r[1],34,W,0)
			for i in 4: tx(Vector2(X[i+1],y),str(r[2+i]),36,W if int(r[2+i])>0 else Color(1,1,1,.35))
		tx(Vector2(96,1236),d.foot,28,Color(1,1,1,.75),0,700); tx(Vector2(984,1236),d.date,28,Color(1,1,1,.75),2,700); draw_rect(Rect2(0,1268,1080,82),Color(0,0,0,.28)); tx(Vector2(540,1322),"JK Volleyball   |   JK Store",32,W)
func card_data(w:bool,best:int,br:float)->Dictionary:
	var s=m.sim; var U=m.us(); var rows=[]
	for i in s.on[U]: var p=s.pl[i]; rows.append([p.num,p.name,p.stats.kill,p.stats.block,p.stats.ace,p.stats.dig])
	var d=Prog.date(); return {"won":w,"head":Txt.t("won") if w else T("મસ્ત મેચ!","ज़बरदस्त मैच!"),"where":T("ગોવિંદ પાર્ક, ઉત્રાણ, સુરત","गोविंद पार्क, उत्राण, सूरत"),"emb":Cfg.d.emb,"na":m.hud.na,"nb":m.hud.nb,"c2":m.hud.okit[0],"sets":s.sets.duplicate(),"ss":"   ".join(s.set_scores.map(func(q): return "%d-%d"%[q[0],q[1]])),"mvp":s.pl[best].name,"mvp_num":s.pl[best].num,"mvp_r":"%.1f"%br,"l_mvp":Txt.t("mvp"),"l_team":m.hud.na if U==0 else m.hud.nb,"lab":[Txt.t("s_kill"),Txt.t("s_block"),Txt.t("s_ace"),Txt.t("s_dig")],"rows":rows,"foot":"%s: %d"%[Txt.t("longest"),s.longest],"date":"%d/%d/%d"%[d.day,d.month,d.year]}
func draw_card(d:Dictionary)->Image:
	var vp=SubViewport.new(); vp.size=Vector2i(1080,1350); vp.disable_3d=true; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; var c=ScoreCard.new(); c.d=d; c.size=Vector2(1080,1350); vp.add_child(c); add_child(vp); await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var im=vp.get_texture().get_image(); vp.queue_free(); return im
func scorecard(w:bool,best:int,br:float):
	var im=await draw_card(card_data(w,best,br)); im.save_png("user://share/score.png"); done_card("user://share/score.png","image/png","JK_Score_%s.png"%stamp(),func(): m.result_page(w,best,br))
# ---------- kept replays
func pack(c:Dictionary)->Dictionary: # everything needed to show this rally again on any day
	var s=m.sim; var pl=[]
	for p in s.pl: pl.append(null if p.off else {"name":p.name,"num":p.num,"head":p.head,"body":p.body,"h":p.h,"look":p.look,"nm":p.nm,"role":p.role})
	var d=Prog.date(); return {"v":1,"id":stamp(),"date":"%d/%d/%d"%[d.day,d.month,d.year],"na":m.hud.na,"nb":m.hud.nb,"score":c.get("score",[0,0]),"who":c.get("who",""),"rally":c.rally,"why":c.why,"pl":pl,"kits":[m.mv.kits[0],m.mv.kits[1]],"dim":[Sim.HW,Sim.HL,Sim.NET],"hour":m.world.hour,"wx":m.sfx.wx,"clip":c}
func worth(c:Dictionary,best:=-1)->float: return float(c.rally)+(8.0 if c.focus==best else 0.0)+{"ace":5,"block":6,"kill":4}.get(c.why,0)
func autokeep(best:int): # the two best rallies of every match are kept by themselves: the highlight history
	if not Cfg.d.get("savehl",true) or m.room or m.clips.is_empty(): return
	var L=m.clips.filter(func(c): return not c.get("kept",false)); L.sort_custom(func(a,b): return worth(a,best)>worth(b,best)); var n=0
	for c in L.slice(0,2): keep(c,"a%d"%n); n+=1
func keep(c:Dictionary,au:="")->bool:
	var L=ids().filter(func(x): return x.contains("a")==(au!="")); if L.size()>=(30 if au!="" else 25): DirAccess.remove_absolute("user://vault/%s.clip"%L[-1])
	c["kept"]=true; var d=pack(c); d.id+=au; var f=FileAccess.open_compressed("user://vault/%s.clip"%d.id,FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
	if not f: return false
	f.store_var(d); f.close(); return true
func ids()->Array:
	var L=[]
	for f in DirAccess.get_files_at("user://vault"): if f.ends_with(".clip"): L.append(f.trim_suffix(".clip"))
	L.sort(); L.reverse(); return L
func load_clip(id:String)->Dictionary:
	var f=FileAccess.open_compressed("user://vault/%s.clip"%id,FileAccess.READ,FileAccess.COMPRESSION_ZSTD); var d=f.get_var() if f else null; return d if d is Dictionary else {}
func play_kept(id:String,how:=""):
	var d=load_clip(id)
	if d.is_empty(): return m.pg.note(T("ખૂલતું નથી","खुलता नहीं"))
	m.clear(); m.sfx.music(false); m.drop_match(); Sim.HW=d.dim[0]; Sim.HL=d.dim[1]; Sim.NET=d.dim[2]; m.court.size_to(Sim.NET,Sim.HW); Style.ground(m.world); m.world.apply_time(d.hour); m.world.set_weather(d.wx); m.sfx.weather(d.wx); var s=Sim.new(); s.human=-1; s.start(d.pl.slice(0,6).filter(func(x): return x!=null),d.pl.slice(6).filter(func(x): return x!=null),{"seed":1}); s.ph=Sim.IDLE; m.sim=s; var mv=MatchView.new(); m.add_child(mv); mv.setup(s,d.kits[0],d.kits[1],m.court); mv.show_marks=false; mv.night=m.world.night; m.mv=mv; m.world.set_teams(d.kits[0],d.kits[1],true); var h=Hud.new(); m.ui.add_child(h); h.sim=s; h.mv=mv; h.na=d.na; h.nb=d.nb; h.okit=d.kits[1]; h.keep=d.score; m.hud=h; h.wall=Wall.new(); h.wall.mv=mv; m.ui.add_child(h.wall); m.ui.move_child(h.wall,h.get_index()); m.state="vault"; h.skip.connect(func(): mv.stop_replay()); h.angle.connect(func(): mv.next_angle(); m.sfx.click()); mv.event.connect(func(e): if e.e=="replay": h.replay=e.on)
	var out=func(): m.leave(); m.pg.stats(4)
	if how=="gif": m.state="gif"; await make_gif(d.clip,out); return
	if how!="": m.state="gif"; await film([d.clip],how=="tall",out); return
	mv.done_clip=func(): m.leave.call_deferred(); m.pg.stats.call_deferred(4)
	mv.play_clip(d.clip); m.sfx.one(m.sfx.crowd[0],"cheer_mid",-8)
func vault(v:Control):
	var L=ids(); var b=m.pg.scroll(v)
	if L.is_empty(): m.pg.text(b,T("મેચ માં રીપ્લે ચાલે ત્યારે 'સાચવો' પર અડો. એ અહીં આવશે.","मैच में रीप्ले चले तब 'सेव' छुओ। वह यहाँ आएगा।"),23,Color(1,1,1,.75),1); return
	var day=""
	for id in L:
		var d=load_clip(id); if d.is_empty(): continue
		var hd="%s    %s  vs  %s"%[d.date,d.na,d.nb]
		if hd!=day: day=hd; b.add_child(UI.sect(hd))
		var x=PanelContainer.new(); x.add_theme_stylebox_override("panel",UI.sb(Color(1,1,1,.07),10,16)); b.add_child(x); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",12); x.add_child(h); m.pg.text(h,"★" if not id.contains("a") else "%d"%int(d.rally),24,UI.AMB,1,false).custom_minimum_size=Vector2(40,0); var t=m.pg.text(h,"%s %s"%[Txt.t(d.why),d.who],22,UI.WHITE,0,false); t.size_flags_horizontal=Control.SIZE_EXPAND_FILL; t.clip_text=true; m.pg.text(h,"%d - %d"%[int(d.score[0]),int(d.score[1])],22,Color(1,1,1,.7),0,false)
		h.add_child(UI.btn("▶ "+T("જુઓ","देखो"),func(): m.sfx.click(); play_kept(id),20,UI.RED)); h.add_child(UI.btn(T("વિડિયો","वीडियो"),func(): m.sfx.click(); ask_film(func(tall): play_kept(id,"tall" if tall else "wide"),func(): m.pg.stats(4)),20)); h.add_child(UI.btn("GIF",func(): m.sfx.click(); play_kept(id,"gif"),20)); h.add_child(UI.btn("✕",func(): DirAccess.remove_absolute("user://vault/%s.clip"%id); m.sfx.click(); m.pg.stats(4),20,Color(1,1,1,.10)))
# ---------- a film for WhatsApp and Instagram
var film_pic:Texture2D
func ask_film(go:Callable,back:Callable):
	if not Phone.film_ok(): m.pg.note(T("વિડિયો ફોન માં જ બને છે","वीडियो फ़ोन में ही बनता है")); return
	var v=m.card(T("વિડિયો બનાવો","वीडियो बनाओ"),back); m.pg.sp(v); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",40); v.add_child(h)
	for i in 2: var b=Shape.new(); b.tall=i==1; b.a=[T("આડો: YouTube, ગેલેરી","आड़ा: YouTube, गैलरी"),T("ઊભો: રીલ, WhatsApp સ્ટેટસ","खड़ा: रील, WhatsApp स्टेटस")][i]; b.pressed.connect(func(): m.sfx.click(); go.call(b.tall)); h.add_child(b)
	m.pg.text(v,T("વિડિયો બનતાં થોડી વાર લાગે. ઉપર JK Store નું નામ આવશે. પછી ગેલેરી માં સચવાશે અને શેર કરી શકાશે.","वीडियो बनने में थोड़ा समय लगेगा। ऊपर JK Store का नाम आएगा। फिर गैलरी में सेव होगा और शेयर कर सकोगे।"),20,Color(1,1,1,.7),1); m.pg.sp(v)
class Shape extends Button:
	var tall:=false; var a:=""
	func _ready():
		focus_mode=Control.FOCUS_NONE; custom_minimum_size=Vector2(330,320); add_theme_stylebox_override("pressed",UI.sb(UI.TEAL,12,10))
		for k in ["normal","hover"]: add_theme_stylebox_override(k,UI.sb(Color(1,1,1,.07),12,10))
	func _draw():
		var c=Vector2(size.x*.5,132); var s=Vector2(112,199) if tall else Vector2(214,121); var r=Rect2(c-s*.5,s); draw_rect(r,UI.TEAL); draw_rect(r,Color("f7f3ea"),false,4.0); draw_line(r.position+Vector2(0,s.y*.55),r.position+Vector2(s.x,s.y*.55),Color(1,1,1,.7),3); draw_texture_rect(Hub.bt(),Rect2(c+Vector2(-20,-s.y*.28),Vector2(40,40)),false); var f=UiFont.f(800); var z=22
		while f.get_string_size(a,0,-1,z).x>size.x-20: z-=1
		draw_string(f,Vector2(size.x*.5-f.get_string_size(a,0,-1,z).x*.5,282),a,0,-1,z,Color.WHITE)
func film(L:Array,tall:bool,back:Callable): # plays the rallies step by step and hands every picture to the encoder
	if await m.filmer.film(L,tall,back): return # straight from the graphics chip; what follows is for phones where that does not work
	var mv=m.mv; var W=540 if tall else 960; var H=960 if tall else 540; var au="user://share/reel.m4a"; DirAccess.make_dir_recursive_absolute("user://share"); var af=FileAccess.open(au,FileAccess.WRITE); af.store_buffer(FileAccess.get_file_as_bytes("res://res/reel.bin")); af.close(); var path="user://share/reel.mp4"
	if not Phone.film(path,W,H,24,au): m.pg.note(T("આ ફોન માં વિડિયો ન બન્યો","इस फ़ोन में वीडियो नहीं बना")); back.call(); return
	var vp=get_viewport(); var k3=vp.scaling_3d_scale; vp.scaling_3d_scale=clampf(k3*1.15,.5,1.0); var n=0; var okk=true; var wl=Cfg.d.wall; film_pic=null
	for ci in L.size():
		var c=L[ci]; m.screen(); m.hud.visible=false; var cw=720.0*9.0/16.0 if tall else 1280.0; var X=m.scr; var wm=mark(); m.put(wm,.5,0,.5,0,-cw*.5+14,14,-cw*.5+30,48); var lt=Lower.new(); lt.a=str(c.get("who","")) if str(c.get("who",""))!="" else Txt.t(c.why); lt.b=Txt.t(c.why); lt.s="%s  %d - %d  %s"%[m.hud.na,int(c.get("score",[0,0])[0]),int(c.get("score",[0,0])[1]),m.hud.nb]; lt.n="%d / %d"%[ci+1,L.size()] if L.size()>1 else ""; m.put(lt,.5,1,.5,1,-cw*.5+14,-104,-cw*.5+minf(660.0,cw-14),-18)
		mv.play_clip(c); mv.rep_hold=true
		if tall: mv.rep_mode="orbit" if c.why in ["kill","ace","block"] and ci%2==0 else "hero"; mv.start_angle()
		mv.rep_i=maxf(mv.rep_i,float(mv.rep_hi-52)) if mv.rep_mode!="orbit" else mv.rep_i
		if m.hud.wall: m.hud.wall.edge=640.0; m.hud.wall.film=true; Cfg.d.wall=Cfg.d.wall and not tall; m.hud.wall.open("" if tall else "replay")
		var q=0
		while mv.rep.size()>0 and q<170 and okk and not (mv.rep_i>mv.rep_land+34):
			for u in 2:
				if mv.rep.size()>0: mv.do_replay(1.0/48.0)
			if mv.rep.is_empty(): break
			lt.t=q/24.0; lt.queue_redraw(); await RenderingServer.frame_post_draw; var im=vp.get_texture().get_image(); var iw=im.get_width(); var ih=im.get_height(); var w2=mini(iw,int(ih*float(W)/H)); im=im.get_region(Rect2i((iw-w2)/2,0,w2,ih)); im.resize(W,H,Image.INTERPOLATE_BILINEAR); okk=Phone.film_add(im); n+=1; q+=1
			if q==46 and film_pic==null: film_pic=ImageTexture.create_from_image(im)
		mv.rep_hold=false; mv.done_clip=Callable(); mv.stop_replay()
	vp.scaling_3d_scale=k3; Cfg.d.wall=wl
	if m.hud and m.hud.wall: m.hud.wall.edge=0.0; m.hud.wall.film=false; m.hud.wall.open("")
	var ok2=Phone.film_end() and okk
	if ok2 and n>20: done_card(path,"video/mp4","JK_Volleyball_%s.mp4"%stamp(),back)
	else: m.pg.note(T("આ ફોન માં વિડિયો ન બન્યો","इस फ़ोन में वीडियो नहीं बना")); back.call()
class Lower extends Control: # name and score at the foot of the film
	var a:=""; var b:=""; var s:=""; var n:=""; var t:=0.0
	func _draw():
		var k=1.0-pow(1.0-clampf(t/.35,0,1),3); var f=UiFont.f(800); var W=size.x*k; draw_colored_polygon(PackedVector2Array([Vector2(12,0),Vector2(W,0),Vector2(W-12,52),Vector2(0,52)]),Color(UI.TEAL,.94)); draw_colored_polygon(PackedVector2Array([Vector2(12,0),Vector2(20,0),Vector2(8,52),Vector2(0,52)]),UI.AMB); draw_rect(Rect2(0,54,W-12,32),Color(.02,.07,.09,.86))
		if k<.9: return
		var z=30
		while f.get_string_size(a+"  "+b,0,-1,z).x>size.x-60: z-=1
		draw_string(f,Vector2(32,38),a,0,-1,z,Color.WHITE); draw_string(f,Vector2(32+f.get_string_size(a+"  ",0,-1,z).x,38),b if b!=a else "",0,-1,z,Color("ffd68a")); var z2=19
		while f.get_string_size(s,0,-1,z2).x>size.x-90: z2-=1
		draw_string(f,Vector2(16,77),s,0,-1,z2,Color.WHITE); draw_string(f,Vector2(size.x-26-f.get_string_size(n,0,-1,18).x,77),n,0,-1,18,Color("ffd68a"))
# ---------- GIF of one rally
func make_gif(c:Dictionary,back:Callable):
	var mv=m.mv; m.screen(); m.hud.visible=false; var wm=watermark(); wm.scale=Vector2(1.5,1.5); m.put(wm,0,1,0,1,22,-78,500,-16); mv.play_clip(c); mv.rep_hold=true; var fr=[]; var k=0
	mv.rep_i=maxf(mv.rep_i,float(mv.rep_hi-34)) if mv.rep_mode!="orbit" else mv.rep_i
	while mv.rep.size()>0 and k<46 and not (mv.rep_i>mv.rep_land+30):
		for q in 4: if mv.rep.size()>0: mv.do_replay(.034 if mv.rep_mode!="orbit" else .05)
		if mv.rep.is_empty(): break
		await RenderingServer.frame_post_draw; var im=get_viewport().get_texture().get_image(); var w=im.get_width(); var h=im.get_height(); var cw=mini(w,h*16/9); im=im.get_region(Rect2i((w-cw)/2 if false else 0,0,cw,h)); im.resize(384,216,Image.INTERPOLATE_BILINEAR); fr.append(im); k+=1
	mv.rep_hold=false; mv.done_clip=Callable(); mv.stop_replay()
	var s=m.screen(); var l=UI.lab("GIF 0%",40,UI.AMB,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; m.put(l,0,0,1,1)
	if fr.size()<4: back.call(); return
	var th=Thread.new(); th.start(func(): return Gif.encode(fr,11,func(x): if is_instance_valid(l): l.text="GIF %d%%"%int(x*100)))
	while th.is_alive(): await get_tree().process_frame
	var o:PackedByteArray=th.wait_to_finish(); var f=FileAccess.open("user://share/play.gif",FileAccess.WRITE); f.store_buffer(o); f.close(); done_card("user://share/play.gif","image/gif","JK_Volleyball_%s.gif"%stamp(),back)
# ---------- best moments after the match
func top(best:int,n:=4)->Array: var L=m.clips.duplicate(); L.sort_custom(func(x,y): return worth(x,best)>worth(y,best)); L=L.slice(0,n); L.sort_custom(func(x,y): return x.f[0].t<y.f[0].t); return L
func reel_film(w:bool,best:int,br:float):
	var back=func(): m.state="result"; m.hud.visible=false; m.hud.keep=[]; m.result_page(w,best,br)
	ask_film(func(tall): m.state="gif"; film(top(best,3),tall,back),back)
func reel(w:bool,best:int,br:float):
	var L=top(best); m.clear(); m.state="reel"; m.hud.visible=true; m.sfx.music(true)
	var end=func(): m.state="result"; m.hud.visible=false; m.hud.keep=[]; m.result_page(w,best,br)
	var step=func(me,i):
		if not m.mv or m.state!="reel": return
		if i>=L.size(): end.call(); return
		m.hud.keep=L[i].score; m.hud.banner(L[i].who if L[i].who!="" else Txt.t(L[i].why),"%d / %d"%[i+1,L.size()],UI.TEAL,1.6); m.mv.done_clip=func(): me.call_deferred(me,i+1)
		m.mv.play_clip(L[i]); m.sfx.cr("cheer_big",-5)
	step.call(step,0)
