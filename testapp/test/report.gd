extends Node
# One PDF with everything: pictures to look at, and inside it a small zip with all the facts so that the same spot can be found again.
var o; const W:=1600; const H:=1000
func make():
	var w=o.sheet("રિપોર્ટ",o.menu); var l=o.para("બને છે, થોડી વાર રાહ જુઓ...",24,Color.WHITE); w.add_child(l); await get_tree().process_frame; await get_tree().process_frame
	o.lap(); var M=o.marks.filter(func(e): return not e.get("sent",false)); if M.size()>40: M=M.slice(0,40)
	var P=[]; P.append(await draw(cover.bind(M))); var n=0
	for e in M: n+=1; l.text="ભૂલ %d / %d"%[n,M.size()]; P.append(await draw(one.bind(e)))
	var A=o.auto.R; var bad=A.filter(func(q): return not q.ok); var rest=A.filter(func(q): return q.ok); var S=bad+rest
	for k in range(0,S.size(),12): l.text="ઓટો ટેસ્ટ %d / %d"%[k,S.size()]; P.append(await draw(grid.bind(S.slice(k,k+12)),.72))
	var z=zip(M); var f=o.D+"JK-Volleyball-Test-Report.pdf"; pdf(f,P,z); var mb=FileAccess.get_file_as_bytes(f).size()/1048576.0
	for c in w.get_children(): c.queue_free()
	w.add_child(o.para("તૈયાર છે: %d પાનાં, %.1f MB. %d ભૂલ, %d ઓટો ચેક."%[P.size(),mb,M.size(),A.size()],26,Color.WHITE)); w.add_child(o.para("નીચેનું બટન દબાવો અને Claude પસંદ કરો. Claude ન દેખાય તો Drive કે Files માં સાચવો, પછી ચેટમાં + દબાવીને ફાઇલ જોડો.",22)); var b=o.b("મોકલો",func(): if not Phone.share(f,"application/pdf","JK Volleyball Test report"): o.bar.say("અહીંથી મોકલાતું નથી"),o.RED,30); b.custom_minimum_size.y=80; w.add_child(b); o.tell("send",b)
	w.add_child(o.b("મોકલાઈ ગયું: આ ભૂલો હવે ફરી ન મોકલો",sent.bind(M),Color("2c3843"),22))
func sent(M:Array):
	for e in M: e["sent"]=true
	o.wr("marks.json",{"L":o.marks}); o.menu()
func facts()->Dictionary:
	var v=Engine.get_version_info(); return {"app":"JK Volleyball Test","build":str(ProjectSettings.get_setting("jk/build","")),"game":str(ProjectSettings.get_setting("application/config/version","")),"godot":v.string,"device":OS.get_model_name(),"os":OS.get_name()+" "+OS.get_version(),"gpu":RenderingServer.get_video_adapter_name(),"gl":RenderingServer.get_video_adapter_api_version(),"screen":[DisplayServer.screen_get_size().x,DisplayServer.screen_get_size().y],"dpi":DisplayServer.screen_get_dpi(),"hz":str(DisplayServer.screen_get_refresh_rate()),"cpu":OS.get_processor_name(),"cores":OS.get_processor_count(),"mem":OS.get_memory_info(),"when":Time.get_datetime_string_from_system(),"started":o.start_,"gfx":Cfg.d.gfx,"quality":o.m.world.quality}
func zip(M:Array)->PackedByteArray:
	var f=o.D+"data.zip"; var z=ZIPPacker.new(); z.open(f); var put=func(n:String,b:PackedByteArray): z.start_file(n); z.write_file(b); z.close_file()
	put.call("facts.json",JSON.stringify(facts(),"\t").to_utf8_buffer()); put.call("marks.json",JSON.stringify(M,"\t").to_utf8_buffer()); put.call("errors.json",JSON.stringify(o.err.all,"\t").to_utf8_buffer()); put.call("auto.json",JSON.stringify(o.auto.R,"\t").to_utf8_buffer()); put.call("look.json",JSON.stringify(o.look.st).to_utf8_buffer()); put.call("manual.json",JSON.stringify(o.man).to_utf8_buffer()); put.call("perf.json",JSON.stringify(o.perf).to_utf8_buffer())
	for e in M:
		for x in [".jpg","_z.jpg",".clip"]: var p=o.D+"m/%d%s"%[int(e.id),x]; if FileAccess.file_exists(p): put.call("m/%d%s"%[int(e.id),x],FileAccess.get_file_as_bytes(p))
	z.close(); var b=FileAccess.get_file_as_bytes(f); DirAccess.remove_absolute(f); return b
# ---------- the pages
func draw(c:Callable,q:=.84)->PackedByteArray:
	var vp=SubViewport.new(); vp.size=Vector2i(W,H); vp.disable_3d=true; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; var r=ColorRect.new(); r.color=Color.WHITE; r.size=Vector2(W,H); vp.add_child(r); add_child(vp); c.call(r); var lp=RenderingServer.render_loop_enabled; RenderingServer.render_loop_enabled=true; await get_tree().process_frame; await RenderingServer.frame_post_draw; await get_tree().process_frame; await RenderingServer.frame_post_draw; var i=vp.get_texture().get_image(); RenderingServer.render_loop_enabled=lp; vp.queue_free(); i.convert(Image.FORMAT_RGB8); return i.save_jpg_to_buffer(q)
func fine(r:Control,s:String,x:float,y:float,w:float,h:float,z:=15): var l=t(r,s,x,y,w,z,Color("10161c"),500,h); l.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY; l.add_theme_constant_override("line_spacing",-7); return l
func t(r:Control,s:String,x:float,y:float,w:float,z:=24,c:=Color("10161c"),wt:=700,h:=0.0)->Label:
	var l=UI.lab(s,z,c,wt); l.position=Vector2(x,y); l.size=Vector2(w,h); l.custom_minimum_size=Vector2(w,0); l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; if h>0: l.clip_text=true
	r.add_child(l); return l
func pic(r:Control,p:String,x:float,y:float,w:float,h:float):
	if not FileAccess.file_exists(p): return
	var i=Image.load_from_file(p); if i==null or i.is_empty(): return
	var q=TextureRect.new(); q.texture=ImageTexture.create_from_image(i); q.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; q.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT; q.position=Vector2(x,y); q.size=Vector2(w,h); r.add_child(q)
static func short(a:String)->String: # the first places of a list of calls
	var o=[]
	for q in a.split("\n"): if "res://" in q: o.append(q.strip_edges().replace("res://",""))
	return " < ".join(o.slice(0,3)) if o.size() else a.left(150)
func cover(r:Control,M:Array):
	var f=facts(); var A=o.auto.R; t(r,"JK Volleyball Test: રિપોર્ટ",60,40,1400,52,Color("10161c"),800); t(r,"%s   •   ગેમ %s, %s   •   %s, %s   •   %s"%[f.when.replace("T"," "),f.game,f.build,f.device,f.os,f.gpu],60,118,1480,22)
	var b=o.look.st.values().filter(func(v): return v=="bad").size(); var g=o.look.st.size()-b; var mb=o.man.values().filter(func(v): return v=="bad").size(); var y=170
	for q in [["લખેલી ભૂલો",str(M.size())],["વસ્તુ જોઈ","%d બરાબર, %d ખોટી, %d બાકી"%[g,b,o.look.L.size()-o.look.st.size()]],["ઓટો ટેસ્ટ",o.auto.sum_()],["હાથથી ચેક","%d બરાબર, %d ખોટા, %d બાકી"%[o.man.size()-mb,mb,o.MAN.size()-o.man.size()]],["પકડાયેલી એરર",str(o.err.bad().size())]]: t(r,q[0],60,y,420,28); t(r,q[1],480,y,1000,28,Color("c3260f"),800); y+=46
	y+=14; t(r,"એરર",60,y,400,26,Color("10161c"),800); y+=40
	for e in o.err.bad().slice(0,8): fine(r,"x%d  %s\n%s  [%s]"%[e.n,e.t.left(150),short(e.at),e.ctx],60,y,720,62); y+=66
	y=440; t(r,"ઝડપ, મિનિટે મિનિટે",840,y-16,700,26,Color("10161c"),800); y+=30
	for p in o.perf.slice(-18): t(r,"%s  %s fps, સૌથી લાંબો %s ms, ધીમા %s, %s MB, ચિત્ર %s, g%s  %s"%[p.at,p.fps,p.worst,p.slow,p.mem,p.scale,p.g,str(p.c).left(26)],840,y,720,16,Color("10161c"),500); y+=26
func one(r:Control,e:Dictionary):
	t(r,"#%d  %s"%[int(e.id),", ".join(e.kind.map(o.kname))],50,24,1500,38,Color("c3260f"),800); pic(r,o.D+"m/%d.jpg"%int(e.id),50,92,990,560); pic(r,o.D+"m/%d_z.jpg"%int(e.id),1060,92,490,330)
	t(r,str(e.name),50,664,990,26,Color("10161c"),800); t(r,"\"%s\""%e.note if e.note!="" else "",50,704,990,26); var y=440 if e.hits.size() else 440
	for h in e.hits.slice(0,7): fine(r,"%.1fm  %s  %s %s%s%s\n%s"%[h.dist,h.name,str(h.mesh).trim_prefix("res://res/"),h.by,"  bone "+str(h.bone) if h.has("bone") else "","  uv "+str(h.uv) if h.has("uv") else "","  ".join(h.tex.slice(0,4))],1060,y,500,74); y+=78
	var s=e.state; fine(r,"%s   %s   hour %s  wx %s  night %s  gfx %s  scale %s  %s fps\ncam %s\n%s"%[s.at,s.ctx,s.hour,s.wx,s.night,s.gfx,s.scale,s.fps,s.get("cam","-"),JSON.stringify(s.match.pl).left(1100) if s.has("match") else ""],50,770,990,220)
func grid(r:Control,L:Array):
	for k in L.size(): var q=L[k]; var x=40+(k%4)*388; var y=24+(k/4)*322; pic(r,o.D+"a/"+str(q.pic),x,y,372,230); t(r,("બરાબર  " if q.ok else "ખોટું  ")+str(q.n),x,y+220,372,17,o.OKC.darkened(.2) if q.ok else Color("c3260f"),800,26); t(r,str(q.why) if q.why!="" else "%s fps, %s ms"%[q.get("fps","-"),q.get("worst","-")],x,y+246,372,14,Color("10161c"),500,64)
# ---------- the file itself
func pdf(f:String,P:Array,z:PackedByteArray):
	var h=FileAccess.open(f,FileAccess.WRITE); var at=[0]
	var s=func(t_:String): h.store_buffer(t_.to_utf8_buffer())
	var obj=func(t_:String,b=null):
		at.append(h.get_position()); s.call("%d 0 obj\n%s\n"%[at.size()-1,t_])
		if b!=null: s.call("stream\n"); h.store_buffer(b); s.call("\nendstream\n")
	var end=func(): s.call("endobj\n")
	s.call("%PDF-1.7\n"); h.store_buffer(PackedByteArray([37,226,227,207,211,10])); var n=P.size(); var kids=[]
	for k in n: kids.append("%d 0 R"%(5+k*3))
	obj.call("<</Type/Catalog/Pages 2 0 R/Names<</EmbeddedFiles<</Names[(data.zip) 3 0 R]>>>>>>"); end.call(); obj.call("<</Type/Pages/Kids[%s]/Count %d>>"%[" ".join(kids),n]); end.call(); obj.call("<</Type/Filespec/F(data.zip)/UF(data.zip)/EF<</F 4 0 R>>>>"); end.call(); obj.call("<</Type/EmbeddedFile/Subtype/application#2Fzip/Length %d>>"%z.size(),z); end.call()
	for k in n:
		var c="q 842 0 0 526.25 0 0 cm /I Do Q".to_utf8_buffer(); obj.call("<</Type/Page/Parent 2 0 R/MediaBox[0 0 842 526.25]/Resources<</XObject<</I %d 0 R>>>>/Contents %d 0 R>>"%[6+k*3,7+k*3]); end.call(); obj.call("<</Type/XObject/Subtype/Image/Width %d/Height %d/ColorSpace/DeviceRGB/BitsPerComponent 8/Filter/DCTDecode/Length %d>>"%[W,H,P[k].size()],P[k]); end.call(); obj.call("<</Length %d>>"%c.size(),c); end.call()
	var x=h.get_position(); s.call("xref\n0 %d\n0000000000 65535 f \n"%at.size())
	for k in range(1,at.size()): s.call("%010d 00000 n \n"%at[k])
	s.call("trailer\n<</Size %d/Root 1 0 R>>\nstartxref\n%d\n%%%%EOF\n"%[at.size(),x]); h.close()
