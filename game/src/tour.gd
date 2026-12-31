class_name Tour extends Node
# Only in the emulator test build: walks through the game by itself and writes what happened to the log
var m; var tapw:=-1.0; var ch:=-1.0; var on:=false
func say(s:String): print("TOUR ",s)
func w(t:float): await get_tree().create_timer(t).timeout
func _process(_d):
	if not on or not m.sim or not m.hud or not is_instance_valid(m.hud) or m.hud.intro or m.state!="match": return
	var s=m.sim
	if m.hud.replay: m.mv.stop_replay()
	if s.ph==Sim.AIM and s.server==s.ctl and s.ctl>=0:
		if s.me.charge_t<0 and s.t-s.ph_t>0.8 and ch!=s.ph_t: ch=s.ph_t; m.hud.down.call()
		elif s.me.charge_t>0 and s.power_now(s.ctl)>0.70: m.hud.up.call()
	var i=s.ideal(s.ctl) if s.ctl>=0 else -1.0
	if i>0 and s.me.tap_t<0:
		if tapw<0: tapw=randfn(0,.03)
		if s.t>=i+tapw: m.hud.down.call(); tapw=-1.0
	elif i<0: tapw=-1.0
func go():
	Cfg.d.tut=1; Cfg.d.wx=1; Cfg.d.time=3; Cfg.d.pts=3; Cfg.d.best=0; Cfg.d.lev=0; say("start helper=%s"%str(Phone.ok())); say("ip %s link '%s'"%[Phone.ip(),Phone.link()]); Phone.remind(7,"JK Volleyball","TOUR notice",12.0); if Phone.ok(): Phone.J().probe(Phone.act()); await w(2); say("probe %s"%str(Phone.J().probed()) if Phone.ok() else "no helper"); await w(2)
	for q in [["modes",m.pg.modes],["locker",func(): m.pg.locker(1)],["pass",func(): m.pg.jkpass(0)],["settings",func(): m.settings_screen(m.home,2)]]: q[1].call(); say("page "+q[0]); await w(1)
	on=true; m.start_match({"quick":true}); say("match"); var t=0.0; await w(6); get_viewport().disable_3d=true # this machine draws without a graphics card
	while m.state!="result" and t<150.0:
		await w(1); t+=1.0
		if int(t)==15: m.sim.score=[2,1]; m.sim.finish_now()
	say("result after %d s, state %s, score %s"%[int(t),m.state,str(m.sim.set_scores if m.sim else [])]); await w(2)
	if m.state=="result":
		m.media.scorecard(true,0,7.5); await w(6); get_viewport().disable_3d=false; say("card file %s"%FileAccess.file_exists("user://share/score.png")); say("gallery %s"%str(Phone.gallery("user://share/score.png","JK_tour.png","image/png")))
		say("share %s"%str(Phone.share("user://share/score.png","image/png","hi"))); await w(9); say("shared")
	m.leave(); await w(3); m.make_room(); say("ROOM %s"%m.room.code); t=0.0
	while m.room and m.room.M.size()<2 and t<90.0: await w(1); t+=1.0
	if not m.room or m.room.M.size()<2: say("no guest came. up=%d"%(m.room.ln.mq.up if m.room and m.room.ln.mq else -1)); return
	say("guest came by %s after %d s"%[str(m.room.ln.C.keys()),int(t)]); m.room.opts.pts=7; await w(3); m.room.launch(); t=0.0; await w(8); get_viewport().disable_3d=true
	while m.state in ["match","ask2"] and t<75.0: await w(5); t+=5.0; if m.sim: say("room score %s rtt %s lag %s"%[str(m.sim.score),str(m.room.rtt.values() if m.room else []),str(m.sim.seats.values().map(func(u): return snappedf(u.lag,.001)))])
	say("done")
