extends "res://tools/apptest.gd"
# the replay film drawn into its own picture (REC=1: nothing is encoded). args: wide|tall
var a0:="wide"; var at:=0
func _init(): super(); limit=30000; var a=OS.get_cmdline_user_args(); a0=a[0] if a.size() else "wide"
func run():
	if m.state=="load": return
	if st==0: Cfg.d.tut=1; Cfg.d.recq=0; st=1; m.media.play_kept(m.media.ids()[0],a0); at=fr; return
	if st==1 and fr%50==0: print(fr," ",Time.get_ticks_msec()/1000," 3d off ",m.get_viewport().disable_3d," ",m.state," pic ",m.media.film_pic!=null)
	if st==1 and m.state=="done_" or m.scr and is_instance_valid(m.scr) and fr>at+60 and m.media.film_pic!=null and not m.get_viewport().disable_3d: st=2; at=fr
	if st==2 and fr==at+20: snap("film_done"); quit()
