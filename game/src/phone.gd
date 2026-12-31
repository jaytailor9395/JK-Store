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
