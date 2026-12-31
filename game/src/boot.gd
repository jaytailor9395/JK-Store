extends Node
# The first thing that runs. Small fixes ("patches") arrive as one little signed file and are laid over the game here, before any other
# script is loaded, so the version number stays the same and nobody has to install anything.
# A patch that makes the game crash twice while opening is thrown away by itself. This file must not name any other class of the game.
const BASE="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/com.jk.volleyball/patch/"; const DIR="user://patch/"
var n:=0; var data:={}; var code:=0; var st:={}; var ui:CanvasLayer; var lab:Label; var bar:ProgressBar; var later:Button; var main:Node; var gone:=false; var log_:=""
func _ready():
	Engine.set_meta("boot",self); code=int(ProjectSettings.get_setting("jk/code",0)); DirAccess.make_dir_recursive_absolute(DIR); splash()
	st=read(DIR+"state.json"); if int(st.get("code",0))!=code: st={"code":code,"n":0,"tries":0,"bad":[]} # a new version starts clean
	tidy("%d-%d.pck"%[code,int(st.n)]); await look(); lay(); start()
func read(p:String)->Dictionary:
	var f=FileAccess.open(p,FileAccess.READ); var j=JSON.parse_string(f.get_as_text()) if f else null; return j if j is Dictionary else {}
func keep(): var f=FileAccess.open(DIR+"state.json",FileAccess.WRITE); if f: f.store_string(JSON.stringify(st))
func tidy(but:String):
	for x in DirAccess.get_files_at(DIR): if x!=but and x!="state.json": DirAccess.remove_absolute(DIR+x)
func lay():
	# put the patch we already have under the game
	if int(st.n)<1: return
	var f=DIR+"%d-%d.pck"%[code,int(st.n)]
	if int(st.tries)>=2: say("patch %d dropped: the game did not open twice"%int(st.n)); st.bad.append(int(st.n)); st.n=0; st.tries=0; tidy(""); keep(); return
	var d=proof(str(st.get("d","")),str(st.get("s","")))
	if d.is_empty() or int(d.n)!=int(st.n) or not FileAccess.file_exists(f) or FileAccess.get_sha256(f)!=str(d.sha256): say("patch file is not right, dropped"); st.n=0; tidy(""); keep(); return
	st.tries=int(st.tries)+1; keep()
	if ProjectSettings.load_resource_pack(f,true): n=int(st.n); data=d; say("patch %d on"%n)
func proof(d:String,s:String)->Dictionary:
	# only what is signed with this app's own key
	if d=="" or s=="": return {}
	var ok=false
	if OS.get_name()=="Android":
		var rt=Engine.get_singleton("AndroidRuntime") if Engine.has_singleton("AndroidRuntime") else null; var a=rt.getActivity() if rt else null
		if a: ok=str(JavaClassWrapper.wrap("com.jk.volleyball.JK").check(a,d,s))=="ok"
	elif FileAccess.file_exists("res://tools/patch_test.pub"): # trying it on a computer
		var h=HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(d.to_utf8_buffer()); var k=CryptoKey.new(); ok=k.load("res://tools/patch_test.pub",true)==OK and Crypto.new().verify(HashingContext.HASH_SHA256,h.finish(),Marshalls.base64_to_raw(s),k)
	var j=JSON.parse_string(d) if ok else null
	return j if j is Dictionary and j.get("app","")=="com.jk.volleyball" and int(j.get("for",0))==code and int(j.get("n",0))>0 and j.has("sha256") and j.has("file") else {}
func look():
	# is there a newer one? never more than a few seconds of waiting
	var base=OS.get_environment("PATCH") if OS.has_environment("PATCH") else "http://10.0.2.2:8123/" if OS.has_feature("emu") else BASE; var r=HTTPRequest.new(); r.timeout=4.0; add_child(r)
	if r.request(base+"%d.json?t=%d"%[code,int(Time.get_unix_time_from_system()/60.0)])!=OK: r.queue_free(); return
	var a=await r.request_completed; r.queue_free(); if a[0]!=0 or a[1]!=200: say("no patch for this version"); return
	var o=JSON.parse_string(a[3].get_string_from_utf8()); if not o is Dictionary: return
	var d=proof(str(o.get("data","")),str(o.get("sig",""))); if d.is_empty(): say("patch note is not signed by us, ignored"); return
	if int(d.n)<=int(st.n) or st.bad.any(func(x): return int(x)==int(d.n)): return
	var f="%d-%d.pck"%[code,int(d.n)]; var q=HTTPRequest.new(); q.timeout=120.0; q.download_file=DIR+f+".part"; get_tree().root.add_child.call_deferred(q); await get_tree().process_frame; await get_tree().process_frame
	if q.request(base+str(d.file).get_file())!=OK: q.queue_free(); return
	bar.visible=true; lab.text=tr2("નાનો સુધારો આવે છે...","छोटा सुधार आ रहा है..."); var t0=Time.get_ticks_msec(); var done=[null]; q.request_completed.connect(func(res,c,_h,_b): done[0]=[res,c])
	var size=maxf(1.0,float(d.get("size",1)))
	while done[0]==null and not gone:
		bar.value=q.get_downloaded_bytes()/size; if Time.get_ticks_msec()-t0>4000: later.visible=true
		await get_tree().process_frame
	if done[0]==null: # "later": it finishes in the background and is used the next time
		q.request_completed.connect(func(res,c,_h,_b): q.queue_free(); if res==0 and c==200: got(d,o,f)); return
	q.queue_free(); if done[0][0]==0 and done[0][1]==200: got(d,o,f)
func got(d:Dictionary,o:Dictionary,f:String):
	if FileAccess.get_sha256(DIR+f+".part")!=str(d.sha256): say("patch file came broken"); DirAccess.remove_absolute(DIR+f+".part"); return
	DirAccess.rename_absolute(DIR+f+".part",DIR+f); st.n=int(d.n); st.tries=0; st["d"]=o.data; st["s"]=o.sig; keep(); say("patch %d saved"%int(d.n))
func good():
	# the front page is up: this patch is fine
	if int(st.get("tries",0))>0: st.tries=0; keep()
func say(t:String): log_=t; print("JKPATCH ",t)
func tr2(g:String,h:String)->String: return h if str(read("user://jkvb.json").get("lang","gu"))=="hi" else g
func start():
	main=load("res://src/main.tscn").instantiate(); get_tree().root.add_child(main); get_tree().current_scene=main; await get_tree().process_frame; await get_tree().process_frame; ui.queue_free()
func splash():
	ui=CanvasLayer.new(); ui.layer=4; add_child(ui); var bg=ColorRect.new(); bg.color=Color("0b2f36"); bg.set_anchors_preset(Control.PRESET_FULL_RECT); ui.add_child(bg); var g=TextureRect.new(); g.texture=load("res://ui/splash.png"); g.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; g.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; g.set_anchors_preset(Control.PRESET_FULL_RECT); ui.add_child(g)
	var f:FontFile=load("res://ui/g700.woff2").duplicate(); f.fallbacks=[load("res://ui/d700.woff2"),load("res://ui/l700.woff2")]; var v=VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); v.grow_horizontal=Control.GROW_DIRECTION_BOTH; v.grow_vertical=Control.GROW_DIRECTION_BEGIN; v.offset_bottom=-86; v.offset_top=-196; v.alignment=BoxContainer.ALIGNMENT_END; v.add_theme_constant_override("separation",10); ui.add_child(v)
	later=Button.new(); later.text=tr2("પછી","बाद में"); later.visible=false; later.add_theme_font_override("font",f); later.add_theme_font_size_override("font_size",22); later.custom_minimum_size=Vector2(160,48); later.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; later.pressed.connect(func(): gone=true); v.add_child(later)
	lab=Label.new(); lab.text=tr2("મેદાન તૈયાર થાય છે...","मैदान तैयार हो रहा है..."); lab.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; lab.add_theme_font_override("font",f); lab.add_theme_font_size_override("font_size",24); v.add_child(lab); bar=ProgressBar.new(); bar.max_value=1.0; bar.step=.001; bar.show_percentage=false; bar.custom_minimum_size=Vector2(420,10); bar.visible=false; v.add_child(bar)
	var j=HBoxContainer.new(); j.alignment=BoxContainer.ALIGNMENT_CENTER; j.add_theme_constant_override("separation",10); var ic=TextureRect.new(); ic.texture=load("res://ui/jkstore.png"); ic.custom_minimum_size=Vector2(34,34); ic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; j.add_child(ic); var a=Label.new(); a.text="JK Store"; a.add_theme_font_override("font",f); a.add_theme_font_size_override("font_size",24); j.add_child(a); ui.add_child(j); j.anchor_right=1; j.anchor_top=1; j.anchor_bottom=1; j.offset_top=-74; j.offset_bottom=-36
	var t=Label.new(); t.text=tr2("નિયમો  •  પ્રાઇવસી","नियम  •  प्राइवेसी"); t.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; t.add_theme_font_override("font",f); t.add_theme_font_size_override("font_size",15); t.modulate.a=.7; ui.add_child(t); t.anchor_right=1; t.anchor_top=1; t.anchor_bottom=1; t.offset_top=-34; t.offset_bottom=-8
