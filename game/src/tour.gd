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
func plan()->String: # the test script says which walk to take
	for i in 3: # the first pictures can take many seconds here
		var r=HTTPRequest.new(); r.timeout=30.0; add_child(r); r.request("http://10.0.2.2:8123/tour.txt"); var a=await r.request_completed; r.queue_free()
		if a[1]==200: return a[3].get_string_from_utf8().strip_edges()
	return "all"
func until(f:Callable,s:float)->bool:
	var t=0.0
	while t<s: 
		if f.call(): return true
		await w(.5); t+=.5
	return false
func go_new(): # clan, friends, world list, patch, and the card for JK Store
	Cfg.d.tut=1; say("version %s patch %d boot '%s'"%[Gate.ver(),Gate.patch(),Gate.boot().log_ if Gate.boot() else "-"]); Cfg.d.nick="EmuJay"; Prog.P().xp=2400; Prog.P().rp=360; Prog.P().life={"play":9,"win":6,"kill":31,"block":12,"ace":4,"dig":17}; Prog.wxp(900)
	Cfg.d.hist=[{"d":"31/12","t":"18:05","a":"ગોવિંદ પાર્ક","b":"સનરાઇઝ","s":[[15,12],[15,9]],"w":true,"m":"vs","x":140,"hero":"JAY"},{"d":"30/12","t":"20:40","a":"ગોવિંદ પાર્ક","b":"અમરોલી","s":[[11,15]],"w":false,"m":"vs","x":60,"hero":"Asli"}]; m.soc.card()
	var t0=Time.get_ticks_msec(); var S=Social.S(); m.soc.make_me(func(): say("key %d ms"%(Time.get_ticks_msec()-t0))); await until(func(): return m.soc.ready_me(),60.0); m.soc.clan_new("ગોવિંદ પાર્ક"); m.soc.set_top(true); m.pg.club.hub(0); say("SOC %s %s"%[S.fc,S.clan.c])
	var a=await until(func(): return S.req.size()>0,100.0); say("request %s, brokers %d"%[a,m.soc.mq.up if m.soc.mq else -1]); if a: m.soc.add(S.req[0].f)
	a=await until(func(): return S["in"].size()>0 and m.soc.members().size()>1,60.0); say("message %s members %d"%[S["in"][0].t if S["in"].size() else "none",m.soc.members().size()]); await w(3); say("SHOT clan"); await w(4); m.pg.club.hub(1); await w(2); say("SHOT friends"); await w(4)
	m.pg.club.hub(2); await w(6); say("world count %s"%str(m.soc.top_d.get("count","-"))); say("SHOT world"); await w(4); m.pg.club.hub(3); await w(2); say("others %s"%str(m.soc.other)); say("SHOT games"); await w(4); m.pg.club.history(0,m.home); await w(3); say("SHOT history"); await w(4); m.home(); await w(2); say("NEWDONE")
func go_film(): # front page, scenes between rallies, the film of a replay
	Cfg.d.tut=1; Cfg.d.wx=1; Cfg.d.time=3; Cfg.d.pts=5; Cfg.d.best=0; Cfg.d.lev=0; Cfg.d.masti=2; say("HOME helper=%s place %d"%[str(Phone.ok()),Hub.place]); var t=0.0; var was=-1
	while t<48.0:
		await w(.5); t+=.5
		if m.hub and is_instance_valid(m.hub) and m.hub.goal!=was: was=m.hub.goal; say("place %d"%was)
	say("voices %s"%str(ResourceLoader.exists("res://snd/say/su/c_kill0.ogg"))); on=true; m.start_match({"quick":true}); await w(3); var D=m.mv.drama; await until(func(): return m.sim.ph==Sim.DEAD,90.0); D.done(); m.mv.want_rep=false; m.mv.stop_replay(); D.medical(m.sim.on[0][4]); await w(4.0); say("SHOT medical"); await w(9.0)
	await until(func(): return m.sim.ph==Sim.DEAD and not D.on,90.0); m.mv.want_rep=false; m.mv.stop_replay(); D.push(m.sim.on[0][1],m.sim.on[0][4]); await w(3.6); say("SHOT push"); await w(8.0); say("SHOT match"); await w(2.0); await until(func(): return m.clips.size()>0,120.0); say("clips %d"%m.clips.size()); m.sim.score=[5,2]; m.sim.finish_now(); await until(func(): return m.state=="result",60.0); say("result, kept %d"%m.media.ids().size())
	for tall in [false,true]:
		var t0=Time.get_ticks_msec(); var fin=[false]; m.state="gif"; m.media.film_pic=null; m.media.film(m.clips.slice(0,1),tall,func(): fin[0]=true); await until(func(): return m.media.film_pic!=null and Phone._v!=null and not m.mv.rep_hold,240.0); await w(4.0); say("film %s %d ms, %d bytes"%["tall" if tall else "wide",Time.get_ticks_msec()-t0,FileAccess.get_file_as_bytes("user://share/reel.mp4").size()]); DirAccess.copy_absolute("user://share/reel.mp4","user://share/reel_%s.mp4"%("tall" if tall else "wide")); say("SHOT film_%s"%("tall" if tall else "wide")); await w(5.0)
	say("FILMDONE")
func go_rec(): # the whole match as a film, the camera button, the bottle, replay films
	Cfg.d.tut=1; Cfg.d.wx=1; Cfg.d.time=3; Cfg.d.pts=7; Cfg.d.best=0; Cfg.d.lev=0; Cfg.d.recq=0; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; say("HOME helper=%s can hd %s full %s 2k %s 4k %s"%[str(Phone.ok()),Filmer.R().can(1280,720),Filmer.R().can(1920,1088),Filmer.R().can(2560,1440),Filmer.R().can(3840,2160)]); await w(4); DirAccess.make_dir_recursive_absolute("user://share"); say("self %s"%Filmer.R().self(ProjectSettings.globalize_path("user://share/self.mp4"))); say("self again %s"%Filmer.R().self(ProjectSettings.globalize_path("user://share/self.mp4"))); await w(5)
	on=true; m.start_match({"film":true}); await w(1.2); say("SHOT open"); await until(func(): return m.intro_t>1.2,30.0); say("SHOT gate"); await until(func(): return m.state=="match" and not m.hud.intro and m.sim.ph==Sim.RALLY,90.0); say("SHOT play"); await w(3.5)
	for k in ["photo"]: m.on_act("view",0); await w(2.2); say("SHOT "+k); await w(2.0)
	m.mv.set_view(0)
	await w(4.0)
	say("rec %s frames %d fps %.1f"%[m.filmer.st,m.filmer.n,Engine.get_frames_per_second()]); m.sim.score=[6,2]; m.sim.end_rally(0,"kill",m.sim.on[0][3]); await until(func(): return m.state=="result",90.0); await w(1.5); say("SHOT result"); await until(func(): return m.filmer.st=="end",30.0); await w(.8); say("SHOT end"); await until(func(): return not m.filmer.on and not m.filmer.busy,60.0); await w(1.0); say("match film %d bytes"%FileAccess.get_file_as_bytes("user://share/match.mp4").size())
	var L=m.clips.slice(0,1); say("clips %d"%m.clips.size())
	for q in [["film_wide",false,0],["film_tall",true,0]]:
		if L.is_empty(): break
		var t0=Time.get_ticks_msec(); var fin=[false]; Cfg.d.recq=q[2]; m.state="gif"; m.media.film(L,q[1],func(): fin[0]=true); await w(2.0); await until(func(): return not m.get_viewport().disable_3d,300.0); await w(2.0); say("%s %d ms, %d bytes"%[q[0],Time.get_ticks_msec()-t0,FileAccess.get_file_as_bytes("user://share/reel.mp4").size()]); DirAccess.copy_absolute("user://share/reel.mp4","user://share/%s.mp4"%q[0]); say("SHOT "+q[0]); await w(4.0)
	say("RECDONE")
func go_diag(): # the replay film's way of writing, one thing changed at a time
	Cfg.d.tut=1; await w(4); DirAccess.make_dir_recursive_absolute("user://share"); var P=ProjectSettings.globalize_path("user://share/self.mp4"); say("self %s"%Filmer.R().self(P))
	var au="user://share/reel.m4a"; var af=FileAccess.open(au,FileAccess.WRITE); af.store_buffer(FileAccess.get_file_as_bytes("res://res/reel.bin")); af.close(); au=ProjectSettings.globalize_path(au)
	var vp=SubViewport.new(); vp.size=Vector2i(1280,720); vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; m.add_child(vp); var c=ColorRect.new(); c.color=Color("2060c0"); c.size=Vector2(1280,720); vp.add_child(c); var b=Label.new(); b.add_theme_font_size_override("font_size",200); vp.add_child(b)
	for q in [["both",1280,720,6720,au,0.0],["waits",1280,720,6720,au,6.0]]:
		var o=str(Filmer.R().open(P,q[1],q[2],30,q[3],0,q[4])); var e="none"; var k=0; vp.size=Vector2i(q[1],q[2]); await w(q[5])
		while o=="ok" and k<40 and e=="none":
			b.text=str(k); c.color=Color.from_hsv(k/40.0,.7,.8); await RenderingServer.frame_post_draw; var r=str(Filmer.R().frame(Filmer.tex(vp),-1.0,int(k*1000000.0/30.0))); k+=1
			if r!="ok": e="%d: %s"%[k,r]
		say("diag %s open %s error %s close %s bytes %d"%[q[0],o,e,str(Filmer.R().close()),FileAccess.get_file_as_bytes("user://share/self.mp4").size()])
	vp.queue_free(); Cfg.d.wx=1; Cfg.d.time=3; Cfg.d.pts=5; Cfg.d.best=0; Cfg.d.lev=0; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.rep=false; Cfg.d.recq=0; on=true; m.start_match({"quick":true}); await w(3); await until(func(): return m.sim.ph==Sim.RALLY and m.sim.rally_len>=2,120.0); m.sim.end_rally(0,"kill",m.sim.on[0][3]); await until(func(): return m.clips.size()>0,120.0); say("clips %d"%m.clips.size()); await w(2.0)
	for tall in [false,true]:
		m.state="gif"; m.media.film(m.clips.slice(0,1),tall,func(): pass); await w(3.0); await until(func(): return not m.get_viewport().disable_3d and m.state!="gif",400.0); await w(3.0); say("film tall %s: %d bytes, state %s"%[tall,FileAccess.get_file_as_bytes("user://share/reel.mp4").size(),m.state])
	say("RECDONE")
func go():
	var pl=await plan()
	if pl=="film": go_film(); return
	if pl=="new": go_new(); return
	if pl=="rec": go_rec(); return
	if pl=="diag": go_diag(); return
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
