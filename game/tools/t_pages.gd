extends "res://tools/apptest.gd"
# opens every page once and saves a picture of each
var L=[]; var i=0; var at=0
func _init(): super(); limit=6000; fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if L.is_empty():
		Cfg.d.lang=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() else "gu"; Txt.lang=Cfg.d.lang
		Prog.P().xp=9000; Prog.P().coins=1240; Prog.P().rp=420
		var g=m.pg; L=[["home",m.home],["modes",g.modes],["setup",m.setup_screen],["mix",g.mix],["gp12",g.gp12],["cup",func(): g.cup("ko")],["lg",func(): Prog.new_cup("lg"); g.cup("lg")],["beat",g.beat],["drills",g.drills],["pass0",func(): g.jkpass(0)],["pass1",func(): g.jkpass(1)],["pass2",func(): g.jkpass(2)],["pass3",func(): g.jkpass(3)]]
		for k in 8: L.append(["lk%d"%k,func(): g.locker(k)])
		for k in 5: L.append(["st%d"%k,func(): g.stats(k)])
		for k in 5: L.append(["set%d"%k,func(): m.settings_screen(m.home,k)])
		L.append_array([["fb",func(): g.feedback(m.home)],["bday",func(): g.bday(m.home)],["room",g.room_page]])
		var only=OS.get_cmdline_user_args().slice(1); if only.size(): L=L.filter(func(q): return q[0] in only)
		at=fr
	if fr<at: return
	if i>=L.size()*2: quit(); return
	if i%2==0: L[i/2][1].call(); at=fr+40
	else: save("pg_"+L[i/2][0]); at=fr+12
	i+=1
