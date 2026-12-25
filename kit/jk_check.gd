extends CanvasLayer
## JK Store check for a Godot 4.4+ game. Project > Project Settings > Globals > Autoload: add this file, name JKCheck.
## A copy installed from outside plays for 7 days, then it has to come through JK Store.
const STORE := "com.jk.store"; const PAGE := "https://jaytailor9395.github.io/JK-Store/?a="; const DAYS := 7
const SAVE := "user://jkcheck.cfg"
var _c := ConfigFile.new(); var _pkg := ""
func _ready() -> void:
	layer = 100; process_mode = PROCESS_MODE_ALWAYS
	if not OS.has_feature("android") or OS.is_debug_build(): return
	var left := days_left()
	print("JKCheck days ", left)
	if left <= DAYS: _show(left)
## DAYS + 1: installed by JK Store, or the phone gives no answer
func days_left() -> int:
	var rt = Engine.get_singleton("AndroidRuntime") if Engine.has_singleton("AndroidRuntime") else null
	var a = rt.getActivity() if rt else null; if a == null: return DAYS + 1
	var path = a.getPackageCodePath(); var n = a.getPackageName(); var pm = a.getPackageManager()
	if not path is String or not n is String or pm == null: return DAYS + 1
	_pkg = n; _c.load(SAVE)
	if _c.get_value("jk", "ok", "") == path: return DAYS + 1
	var who = pm.getInstallerPackageName(_pkg); if JavaClassWrapper.get_exception() != null: return DAYS + 1
	if who is String and who == STORE: _c.clear(); _c.set_value("jk", "ok", path); _c.save(SAVE); return DAYS + 1
	var now := Time.get_unix_time_from_system(); var top := maxf(now, _c.get_value("jk", "top", 0.0)); var from: float = _c.get_value("jk", "from", top)
	_c.set_value("jk", "from", from); _c.set_value("jk", "top", top); _c.save(SAVE); return maxi(DAYS - int((top - from) / 86400.0), 0)
func _show(left: int) -> void:
	var gu := OS.get_locale_language() == "gu"; var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.8); bg.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(bg)
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.add_theme_constant_override("separation", 18); bg.add_child(v)
	var u: float = get_viewport().get_visible_rect().size.y / 720.0; var body := "Open JK Store and tap Verify. Your progress stays."
	if left > 0: body += "\nDays left: %d" % left
	for q in [["Please install this app from JK Store", 40], [body, 24]]:
		var l := Label.new(); l.text = q[0]; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size", int(q[1] * u)); v.add_child(l)
	if gu: v.get_child(0).text = "આ એપ JK Store માંથી ઇન્સ્ટોલ કરો"
	var ask := [["Open JK Store", func(): if OS.shell_open("jkstore://app?id=" + _pkg) != OK: OS.shell_open(PAGE + _pkg)], ["Later" if left > 0 else "Close", bg.queue_free if left > 0 else get_tree().quit]]
	for q in ask: var b := Button.new(); b.text = q[0]; b.custom_minimum_size = Vector2(320, 64) * u; b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.add_theme_font_size_override("font_size", int(26 * u)); b.pressed.connect(q[1]); v.add_child(b)
	get_tree().paused = left <= 0
