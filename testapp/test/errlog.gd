extends Logger
# Everything that goes wrong inside the game, with file and line, kept on the phone at once so that it survives a crash
const F="user://test/errors.json"
var all:=[]; var lock:=Mutex.new(); var fresh:=0; var where:=Callable()
const SKIP=["ETC2_RGB","webrtc.gdextension","GDExtension dynamic library","resources still in use","Leaked instance","ObjectDB instances"]
func _log_error(function:String,file:String,line:int,code:String,rationale:String,_editor:bool,type:int,traces:Array[ScriptBacktrace])->void:
	var t=rationale if rationale!="" else code
	for s in SKIP: if s in t or s in code: return
	var at="%s:%d %s"%[file,line,function]
	for b in traces: if b.get_frame_count()>0: at=b.format(0,4).strip_edges(); break
	add("warning" if "Lambda capture" in t else ["error","warning","script","shader"][clampi(type,0,3)],t,at) # (a delayed call that found its match already over: the code looks for that itself)
func add(kind:String,t:String,at:String):
	lock.lock(); var k=kind+t.left(160)+at.left(120); var hit=null
	for e in all: if e.k==k: hit=e; break
	if hit: hit.n+=1
	elif all.size()<200: all.append({"k":k,"kind":kind,"t":t.left(600),"at":at.left(600),"n":1,"time":Time.get_datetime_string_from_system(),"ctx":""}); fresh+=1
	var first=hit==null; lock.unlock()
	if first: note.call_deferred(k)
func note(k:String): # on the main thread: where were we?
	for e in all: if e.k==k and where.is_valid(): e.ctx=where.call()
	save()
func save():
	var f=FileAccess.open(F,FileAccess.WRITE); if f: lock.lock(); var s=JSON.stringify(all); lock.unlock(); f.store_string(s); f.close()
func load_():
	var f=FileAccess.open(F,FileAccess.READ); var j=JSON.parse_string(f.get_as_text()) if f else null
	if j is Array: all=j
	for e in all: e.n=int(e.n)
func bad()->Array: return all.filter(func(e): return e.kind!="warning")
func wipe(): lock.lock(); all=[]; lock.unlock(); save()
