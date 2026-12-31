extends "res://tools/apptest.gd"
# pages with something new: match setup, settings tabs, pause menu, lobby
var i:=0; var at:=0
func _init(): super(); limit=99999; root.disable_3d=true
func run():
	if m.state=="load" or fr<80: return
	if at==0:
		Cfg.d.tut=1; Cfg.d.lang=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() else "gu"; Txt.lang=Cfg.d.lang; Cfg.d.recon=true
		match i:
			0:
				if m.spl and is_instance_valid(m.spl): m.spl.queue_free()
				m.setup_screen()
			1,2,3,4,5: m.settings_screen(m.home,i-1)
			6: Cfg.d["lastroom"]={"c":"AB7KQ","tk":"x","t":Time.get_unix_time_from_system()}; m.pg.room_page()
			7: Cfg.d.erase("lastroom"); m.start_match({"quick":true})
			8: m.pause_menu()
			9: quit(); return
		at=fr
	if fr==at+(30 if i!=7 else 60): if i!=7: snap("u7_%d"%i)
	if fr==at+(34 if i!=7 else 64): i+=1; at=0
