extends Node
# The first thing that runs. Small fixes ("patches") arrive as one little signed file and are laid over the game here, before any other
# script is loaded, so the version number stays the same and nobody has to install anything.
# A patch that makes the game crash twice while opening is thrown away by itself. This file must not name any other class of the game.
const BASE="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/com.jk.volleyball/patch/"; const DIR="user://patch/"
var n:=0; var data:={}; var code:=0; var st:={}; var ui:CanvasLayer; var spl; var later:Button; var main:Node; var gone:=false; var log_:=""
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
	spl.info=tr2("નાનો સુધારો આવે છે...","छोटा सुधार आ रहा है...") if str(read("user://jkvb.json").get("lang","gu"))!="en" else "A small fix is coming..."; var t0=Time.get_ticks_msec(); var done=[null]; q.request_completed.connect(func(res,c,_h,_b): done[0]=[res,c])
	var size=maxf(1.0,float(d.get("size",1)))
	while done[0]==null and not gone:
		spl.k=.35+.3*q.get_downloaded_bytes()/size; if Time.get_ticks_msec()-t0>4000: later.visible=true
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
var want:=[] # pictures and meshes of the front page: read in the background, so the opening picture never stands still
func start():
	get_tree().root.disable_3d=true; var S="res://src/main.tscn"; ResourceLoader.load_threaded_request(S,"",true); var L=FileAccess.get_file_as_string("res://res/pre.txt").split("\n",false); var i=0; var t0=Time.get_ticks_msec()
	while true: # the scripts on one side thread, the pictures on others, a few at a time
		var on=0
		for q in want: if ResourceLoader.load_threaded_get_status(q)==ResourceLoader.THREAD_LOAD_IN_PROGRESS: on+=1
		while i<L.size() and on<6:
			if ResourceLoader.exists(L[i]) and ResourceLoader.load_threaded_request(L[i])==OK: want.append(L[i]); on+=1
			i+=1
		var pr=[]; var s=ResourceLoader.load_threaded_get_status(S,pr); spl.goal=maxf(spl.goal,.12+.38*float(i-on)/maxf(1.0,L.size()))
		if s!=ResourceLoader.THREAD_LOAD_IN_PROGRESS and i>=L.size() and on==0 or Time.get_ticks_msec()-t0>30000: break
		await get_tree().process_frame
	var kept=[]
	for q in want: kept.append(ResourceLoader.load_threaded_get(q))
	Engine.set_meta("pre",kept); var ps=ResourceLoader.load_threaded_get(S); if ps==null: ps=load(S)
	await get_tree().process_frame
	main=ps.instantiate(); get_tree().root.add_child(main); get_tree().current_scene=main; later.visible=false; spl.info=""
func splash():
	# one picture from the first moment to the front page: see spl.gd
	ui=CanvasLayer.new(); ui.layer=20; get_tree().root.add_child.call_deferred(ui); spl=load("res://src/spl.gd").new(); ui.add_child(spl); Engine.set_meta("spl",spl); var L=str(read("user://jkvb.json").get("lang","gu")); spl.ln=[tr2("ગોવિંદ પાર્ક","गोविंद पार्क") if L!="en" else "Govind Park",tr2("વોલીબોલ","वॉलीबॉल") if L!="en" else "Volleyball"]; spl.foot=tr2("નિયમો  •  પ્રાઇવસી","नियम  •  प्राइवेसी") if L!="en" else "Rules  •  Privacy"; spl.goal=.12
	later=Button.new(); later.text=tr2("પછી","बाद में") if L!="en" else "Later"; later.visible=false; later.add_theme_font_size_override("font_size",22); later.custom_minimum_size=Vector2(160,46); later.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); later.position-=Vector2(190,66); later.pressed.connect(func(): gone=true); ui.add_child(later)
