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
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",8); h.add_child(Style.emb_node(Cfg.d.emb,34)); var l=UI.lab("%s  |  JK Volleyball"%m.club(),21,Color(1,1,1,.92)); l.add_theme_constant_override("outline_size",6); l.add_theme_color_override("font_outline_color",Color(0,0,0,.5)); h.add_child(l); return h
func snap():
	m.screen(); m.put(watermark(),0,1,0,1,22,-56,500,-16); var vp=get_viewport(); var k=vp.scaling_3d_scale; vp.scaling_3d_scale=1.0; await get_tree().process_frame; await get_tree().process_frame; var im=await shot(); vp.scaling_3d_scale=k; m.sfx.one(m.sfx.ui,"good",-6); var n="JK_Volleyball_%s.png"%stamp(); im.save_png("user://share/photo.png"); done_card("user://share/photo.png","image/png",n,photo_ui)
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
func keep(c:Dictionary)->bool:
	var L=ids(); if L.size()>=20: DirAccess.remove_absolute("user://vault/%s.clip"%L[-1])
	var d=pack(c); var f=FileAccess.open_compressed("user://vault/%s.clip"%d.id,FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
	if not f: return false
	f.store_var(d); f.close(); return true
func ids()->Array:
	var L=[]
	for f in DirAccess.get_files_at("user://vault"): if f.ends_with(".clip"): L.append(f.trim_suffix(".clip"))
	L.sort(); L.reverse(); return L
func load_clip(id:String)->Dictionary:
	var f=FileAccess.open_compressed("user://vault/%s.clip"%id,FileAccess.READ,FileAccess.COMPRESSION_ZSTD); var d=f.get_var() if f else null; return d if d is Dictionary else {}
func play_kept(id:String,gif:=false):
	var d=load_clip(id)
	if d.is_empty(): return m.pg.note(T("ખૂલતું નથી","खुलता नहीं"))
	m.clear(); m.sfx.music(false); m.drop_match(); Sim.HW=d.dim[0]; Sim.HL=d.dim[1]; Sim.NET=d.dim[2]; m.court.size_to(Sim.NET,Sim.HW); Style.ground(m.world); m.world.apply_time(d.hour); m.world.set_weather(d.wx); m.sfx.weather(d.wx); var s=Sim.new(); s.human=-1; s.start(d.pl.slice(0,6).filter(func(x): return x!=null),d.pl.slice(6).filter(func(x): return x!=null),{"seed":1}); s.ph=Sim.IDLE; m.sim=s; var mv=MatchView.new(); m.add_child(mv); mv.setup(s,d.kits[0],d.kits[1],m.court); mv.show_marks=false; mv.night=m.world.night; m.mv=mv; m.world.set_teams(d.kits[0],d.kits[1],true); var h=Hud.new(); m.ui.add_child(h); h.sim=s; h.mv=mv; h.na=d.na; h.nb=d.nb; h.okit=d.kits[1]; h.keep=d.score; m.hud=h; m.state="vault"; h.skip.connect(func(): mv.stop_replay()); h.angle.connect(func(): mv.next_angle(); m.sfx.click()); mv.event.connect(func(e): if e.e=="replay": h.replay=e.on)
	if gif: m.state="gif"; await make_gif(d.clip,func(): m.leave(); m.pg.stats(4)); return
	mv.done_clip=func(): m.leave.call_deferred(); m.pg.stats.call_deferred(4)
	mv.play_clip(d.clip); m.sfx.one(m.sfx.crowd[0],"cheer_mid",-8)
func vault(v:Control):
	var L=ids(); var b=m.pg.scroll(v)
	if L.is_empty(): m.pg.text(b,T("મેચ માં રીપ્લે ચાલે ત્યારે 'સાચવો' પર અડો. એ અહીં આવશે.","मैच में रीप्ले चले तब 'सेव' छुओ। वह यहाँ आएगा।"),23,Color(1,1,1,.75),1); return
	for id in L:
		var d=load_clip(id); if d.is_empty(): continue
		var x=PanelContainer.new(); x.add_theme_stylebox_override("panel",UI.sb(Color(1,1,1,.08),14,16)); b.add_child(x); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",14); x.add_child(h); var t=m.pg.text(h,"%s   %s %d-%d %s"%[d.date,d.na,int(d.score[0]),int(d.score[1]),d.nb],21,UI.WHITE,0,false); t.size_flags_horizontal=Control.SIZE_EXPAND_FILL; m.pg.text(h,"%s %s"%[Txt.t(d.why),d.who],20,UI.AMB,0,false)
		h.add_child(UI.btn(T("જુઓ","देखो"),func(): m.sfx.click(); play_kept(id),21,UI.RED)); h.add_child(UI.btn("GIF",func(): m.sfx.click(); play_kept(id,true),21)); h.add_child(UI.btn("✕",func(): DirAccess.remove_absolute("user://vault/%s.clip"%id); m.sfx.click(); m.pg.stats(4),21,Color(1,1,1,.10)))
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
func reel(w:bool,best:int,br:float):
	var L=m.clips.duplicate()
	var val=func(c): return float(c.rally)+(8.0 if c.focus==best else 0.0)+{"ace":5,"block":6,"kill":4}.get(c.why,0)
	L.sort_custom(func(a,b): return val.call(a)>val.call(b)); L=L.slice(0,4); L.sort_custom(func(a,b): return a.f[0].t<b.f[0].t); m.clear(); m.state="reel"; m.hud.visible=true; m.sfx.music(true)
	var end=func(): m.state="result"; m.hud.visible=false; m.hud.keep=[]; m.result_page(w,best,br)
	var step=func(me,i):
		if not m.mv or m.state!="reel": return
		if i>=L.size(): end.call(); return
		m.hud.keep=L[i].score; m.hud.banner(L[i].who if L[i].who!="" else Txt.t(L[i].why),"%d / %d"%[i+1,L.size()],UI.TEAL,1.6); m.mv.done_clip=func(): me.call_deferred(me,i+1)
		m.mv.play_clip(L[i]); m.sfx.cr("cheer_big",-5)
	step.call(step,0)
