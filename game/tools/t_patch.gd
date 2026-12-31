extends SceneTree
# opens the game the way the phone does (boot first) and says what is running. PATCH=http://127.0.0.1:8124/ serves the patch folder
var b; var fr:=0; var at:=-1
func _process(_d):
	fr+=1
	if fr==1: b=load("res://src/boot.tscn").instantiate(); root.add_child(b); return false
	var m=b.main
	if at<0 and (m==null or m.state!="home"):
		if Time.get_ticks_msec()>50000: print("never home, state ",m.state if m else "boot"); quit()
		return false
	if at<0: at=fr
	if OS.has_environment("DIE"): OS.kill(OS.get_process_id())
	if fr==at+30: m.pg.club.history(1)
	if fr==at+60:
		var t="?"; for l in m.scr.find_children("*","Label",true,false): if "પેચ" in l.text and l.get_theme_font_size("font_size")==34: t=l.text
		print("HOME n=%d title='%s' ver='%s' tries=%s"%[b.n,t,Gate.ver(),b.st.tries]); quit()
	return false
