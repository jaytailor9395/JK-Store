extends "res://tools/apptest.gd"
# two copies of the game talk to each other. args: host|guest, lan|rtc|relay, seconds, picture name
var role:=""; var road:=""; var secs:=60.0; var t0:=0; var log2:={}; var evn:={}; var lastsc:=""; var shotn:=0; var delays:=[]; var err:=[]; var began:=0; var bad:=0; var fillv:=0
func _init():
	super(); limit=1<<30; fast=true; RenderingServer.render_loop_enabled=false; var a=OS.get_cmdline_user_args(); role=a[0]; road=a[1]; secs=float(a[2]); fillv=int(a[3]) if a.size()>3 else 0; Mqtt.HOSTS=["ws://127.0.0.1:9001"]; human_q=.03; t0=Time.get_ticks_msec()
func el()->float: return (Time.get_ticks_msec()-t0)/1000.0
func bot2():
	var s=m.sim; if s==null or m.hud==null or m.hud.intro: return
	if s.ph==Sim.AIM and s.server==s.ctl and s.ctl>=0:
		if s.me.charge_t<0 and s.t-s.ph_t>0.8 and not log2.has("ch%d"%int(s.ph_t*10)): m.hud.down.call(); log2["ch%d"%int(s.ph_t*10)]=1
		elif s.me.charge_t>0 and s.power_now(s.ctl)>0.72: m.hud.up.call()
	var i=s.ideal(s.ctl) if s.ctl>=0 else -1.0
	if i>0 and s.me.tap_t<0:
		if tapw<0: tapw=randfn(0,human_q)
		if s.t>=i+tapw: m.hud.down.call(); tapw=-1.0
	elif i<0: tapw=-1.0
func run():
	if m.state=="load": return
	if st==0:
		st=1; Cfg.d.lang="gu"; Cfg.d.tut=1; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.me=0 if role=="host" else 4
		var r=Room.new(); m.hook(r)
		if role=="host":
			r.create(road!="lan"); r.code="TEST7"; if road!="lan": r.ln.queue_free(); r.ln=null; r.start_link(); r.ln.open("TEST7",true)
			else: r.ln.code="TEST7"
			r.opts.pts=5; r.opts.fill=fillv; m.pg.lobby()
		else:
			r.code="TEST7"; r.start_link(); r.ln.no_lan=road!="lan"; r.ln.relay_only=road=="relay"; r.ln.join("TEST7"); m.pg.lobby()
		return
	if role=="host" and st==1 and m.room and m.room.M.size()>1: st=2; began=fr; save("rm_%s_lobby"%role); return
	if role=="guest" and st==1 and m.room and m.room.M.size()>1: st=2; save("rm_%s_lobby"%role)
	if role=="host" and st==2 and fr>began+90: st=3; m.room.launch(); m.mv.event.connect(func(e): evn[e.e]=evn.get(e.e,0)+1)
	if role=="guest" and st==2 and m.state=="match": st=3; print("guest in match after %.1fs by "%el(),m.room.ln.kind("H")); m.mv.event.connect(func(e): evn[e.e]=evn.get(e.e,0)+1; if e.e=="judge" and e.p==m.sim.ctl: log_.append(e.lab))
	if st==3 and m.sim:
		bot2(); var s=m.sim; var sc="%s %s"%[s.score,s.sets]
		if sc!=lastsc: lastsc=sc; print(role," t %.2f score %s"%[s.t,sc])
		if role=="guest" and fr%30==0: delays.append(m.room.delay)
		if s.ph==Sim.RALLY and shotn<3 and s.t-s.ph_t>1.0 and s.score[0]+s.score[1]>=shotn: save("rm_%s_%d"%[role,shotn]); shotn+=1
		if m.state=="result": save("rm_%s_res"%role); st=4; began=fr
	if st==4 and fr>began+60 or el()>secs:
		print(role," end state ",m.state," events ",evn," labels ",log_," delay avg %.3f max %.3f"%[delays.reduce(func(a,b): return a+b,0.0)/maxi(1,delays.size()),delays.max() if delays.size() else 0.0]," fps %.0f"%(fr/el()))
		if m.room and role=="host": print("rtt ",m.room.rtt," lag ",m.room.sim.seats.values().map(func(u): return snappedf(u.lag,.001)) if m.room.sim else "")
		quit()
