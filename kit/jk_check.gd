extends CanvasLayer
## JK Store check for a Godot 4.4+ game. Project > Project Settings > Globals > Autoload: add this file, name JKCheck.
## The game opens only when JK Store installed it and JK Store has nothing newer. No grace days.
## Android export needs the INTERNET permission, and VERSION_CODE below must equal the export's version code.
const VERSION_CODE := 1
const STORE := "com.jk.store"; const PAGE := "https://jaytailor9395.github.io/JK-Store/?a="
const LIST := "https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/apps.json"
const SAVE := "user://jkcheck.cfg"
enum {OPEN, OUTSIDE, UPDATE}
var _c := ConfigFile.new(); var _pkg := ""; var _box: ColorRect
func _ready() -> void:
	layer = 100; process_mode = PROCESS_MODE_ALWAYS
	if not OS.has_feature("android") or OS.is_debug_build(): return
	_c.load(SAVE)
	var s := state()
	print("JKCheck ", s)
	if s != OPEN: _show(s)
	if s != OUTSIDE: _ask()
func state() -> int:
	var rt = Engine.get_singleton("AndroidRuntime") if Engine.has_singleton("AndroidRuntime") else null
	var a = rt.getActivity() if rt else null
	if a == null: return OUTSIDE
	var n = a.getPackageName(); var pm = a.getPackageManager()
	if not n is String or pm == null: return OUTSIDE
	_pkg = n
	var who = pm.getInstallerPackageName(_pkg)
	if JavaClassWrapper.get_exception() != null or not who is String or who != STORE: return OUTSIDE
	return UPDATE if int(_c.get_value("jk", "newest", 0)) > VERSION_CODE else OPEN
## The newest version code of a package in the store list, 0 when the list does not say
static func newest(list: String, pkg: String) -> int:
	var d = JSON.parse_string(list)
	if d is Dictionary and d.get("apps") is Array:
		for x in d.apps:
			if x is Dictionary and x.get("package") == pkg: return int(x.get("versionCode", 0))
	return 0
func _ask() -> void: # without internet the last known answer is used
	var h := HTTPRequest.new(); h.timeout = 15; add_child(h)
	h.request_completed.connect(func(_r, code, _h, body):
		h.queue_free()
		var v := newest(body.get_string_from_utf8(), _pkg) if code == 200 else 0
		if v == 0: return
		_c.set_value("jk", "newest", v); _c.save(SAVE)
		if v > VERSION_CODE: _show(UPDATE)
		elif _box: _box.queue_free(); _box = null; get_tree().paused = false)
	h.request(LIST + "?t=%d" % int(Time.get_unix_time_from_system()))
func _show(kind: int) -> void:
	if _box: return
	var gu := OS.get_locale_language() == "gu"; var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.92); bg.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(bg); _box = bg
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.add_theme_constant_override("separation", 18); bg.add_child(v)
	var u: float = get_viewport().get_visible_rect().size.y / 720.0
	var head := "Update required" if kind == UPDATE else "Please install this app from JK Store"
	var body := "A new version is ready in JK Store. Your progress stays." if kind == UPDATE else "Open JK Store and tap Verify. Your progress stays."
	if gu: head = "અપડેટ જરૂરી છે" if kind == UPDATE else "આ એપ JK Store માંથી ઇન્સ્ટોલ કરો"
	for q in [[head, 40], [body, 24]]:
		var l := Label.new(); l.text = q[0]; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size", int(q[1] * u)); v.add_child(l)
	var ask := [["Open JK Store", func(): if OS.shell_open("jkstore://app?id=" + _pkg) != OK: OS.shell_open(PAGE + _pkg)], ["Close", func(): get_tree().quit()]]
	for q in ask: var b := Button.new(); b.text = q[0]; b.custom_minimum_size = Vector2(320, 64) * u; b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.add_theme_font_size_override("font_size", int(26 * u)); b.pressed.connect(q[1]); v.add_child(b)
	get_tree().paused = true
