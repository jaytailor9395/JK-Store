class_name Phone
# Things only the phone itself can do: share sheet, gallery, reminders, home-screen widget, invite links
static var _j=null; static var _tried:=false
static func J(): # our small Java helper inside the APK; null on a computer
	if not _tried:
		_tried=true
		if OS.get_name()=="Android": _j=JavaClassWrapper.wrap("com.jk.volleyball.JK")
	return _j
static func act():
	var r=Engine.get_singleton("AndroidRuntime") if Engine.has_singleton("AndroidRuntime") else null; return r.getActivity() if r else null
static func ok()->bool: return J()!=null and act()!=null
static var _top:=0.0
static func fast_screen(on:bool): _top=float(str(J().rate(act(),on))) if ok() and OS.get_name()=="Android" else 0.0 # 90 or 120 pictures a second where the screen can
static func top_rate()->float: return _top
static func hz()->int: # pictures a second this screen can show
	var a=DisplayServer.screen_get_refresh_rate(); a=a if is_finite(a) and a>30.0 and a<400.0 else 60.0; return int(round(maxf(60.0,maxf(a,_top))))
static func whatsapp(t:String): OS.shell_open("https://wa.me/?text="+t.uri_encode())
static func share(path:String,mime:String,t:String)->bool:
	var p=ProjectSettings.globalize_path(path)
	if ok(): return str(J().share(act(),p,mime,t))=="ok"
	return false
static func gallery(path:String,name:String,mime:String)->bool:
	if ok(): return str(J().save(act(),ProjectSettings.globalize_path(path),name,mime))=="ok"
	return false
static func remind(id:int,title:String,text:String,in_s:float,every_day:=false):
	if ok(): J().remind(act(),id,title,text,int(in_s),every_day)
static func unremind(id:int):
	if ok(): J().unremind(act(),id)
static func ask_notify():
	if OS.get_name()=="Android": OS.request_permission("android.permission.POST_NOTIFICATIONS")
static func widget(d:Dictionary):
	if ok(): J().widget(act(),JSON.stringify(d))
static func link()->String: return str(J().link(act())) if ok() else ""
static func mic()->bool: # true when the microphone may be used now
	if OS.get_name()!="Android": return true
	return OS.request_permission("RECORD_AUDIO")
static func lan(on:bool):
	if ok(): J().lan(act(),on)
static func ip()->String: return str(J().ip(act())) if ok() else ""
static func mail(d:Dictionary): # what the background check needs to know
	if ok(): J().mail(act(),JSON.stringify(d))
static func mailed()->String: return str(J().mailed(act())) if ok() else ""
static func front(on:bool):
	if ok(): J().front(on)
static func front_(on:bool)->bool: front(on); return true
static func card(d:Dictionary): # our card for JK Store and the other JK games
	if ok(): J().card(act(),JSON.stringify(d))
static func others()->Array:
	if not ok(): return []
	var j=JSON.parse_string(str(J().others(act()))); return j if j is Array else []
static func from()->String: return str(J().from(act())) if ok() else ""
static func pkg()->String: return str(J().pkg(act())) if ok() else ""
# ---------- a film of a replay: the phone's own encoder does the work
static var _v=null; static var raw:FileAccess
static func film_ok()->bool: return ok() or OS.has_environment("FILM")
static func film(path:String,w:int,h:int,fps:int,audio:String)->bool:
	if ok():
		if _v==null: _v=JavaClassWrapper.wrap("com.jk.volleyball.Vid")
		var r=str(_v.open(ProjectSettings.globalize_path(path),w,h,fps,ProjectSettings.globalize_path(audio))); if r!="ok": print("film: ",r)
		return r=="ok"
	raw=FileAccess.open(path,FileAccess.WRITE); return raw!=null # on a computer: plain pictures, for the tests
static func film_add(im:Image)->bool:
	im.convert(Image.FORMAT_RGB8)
	if ok():
		var r=str(_v.frame(im.get_data())); if r!="ok": print("film: ",r)
		return r=="ok"
	raw.store_buffer(im.get_data()); return true
static func film_end()->bool:
	if ok(): var r=str(_v.close()); print("film end: ",r); return r=="ok"
	raw.close(); raw=null; return true
