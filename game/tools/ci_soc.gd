extends SceneTree
# A friend on another machine, over the real internet. args: FRIENDCODE CLANCODE ; sends the second part when /tmp/go appears
var m; var fr:=0; var st:=0; var t0:=0; var t1:=0
func say(s): print("FRIEND %.1f %s"%[(Time.get_ticks_msec()-t0)/1000.0,s])
func _process(_d):
	fr+=1; var a=OS.get_cmdline_user_args()
	if fr==1: t0=Time.get_ticks_msec(); Cfg.load_(); Cfg.d.tut=1; Cfg.d.nick="Montu"; m=load("res://src/main.tscn").instantiate(); root.add_child(m); return false
	if m.state=="load": return false
	var S=Social.S()
	match st:
		0: st=1; Prog.wxp(300); m.soc.make_me(func(): st=2)
		2: st=3; say("join '%s' add '%s'"%[m.soc.clan_join(a[1]),m.soc.add(a[0])])
		3: if S.fr.values()[0].get("ok",false): st=4; say("accepted by %s, clan %s"%[S.fr.values()[0].n,S.clan.get("n","")]); m.soc.send(a[0],"msg","HELLO"); m.soc.clan_say("SALAM")
		4: if FileAccess.file_exists("/tmp/go"): st=5; t1=Time.get_ticks_msec(); m.soc.send(a[0],"room","QRSTU"); m.soc.clan_say("CLAN HI"); say("sent the second part")
		5: if Time.get_ticks_msec()-t1>9000: DirAccess.remove_absolute("/tmp/go"); st=6; say("ready")
		6: if FileAccess.file_exists("/tmp/go"): st=7; t1=Time.get_ticks_msec(); m.soc.send(a[0],"msg","THIRD"); say("sent the third")
		7: if Time.get_ticks_msec()-t1>9000: DirAccess.remove_absolute("/tmp/go"); say("end, members %d chat %d"%[m.soc.members().size(),m.soc.chat().size()]); quit()
	if Time.get_ticks_msec()-t0>420000: say("too long, step %d up %d"%[st,m.soc.mq.up if m.soc.mq else -1]); quit()
	return false
