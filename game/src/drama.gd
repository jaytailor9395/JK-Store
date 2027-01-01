class_name Drama extends Node
# What happens between the rallies: a team-mate's scolding, a tap on the head, a small push, a hard look over the net, and somebody hurt.
# Always playful and always ends in peace; it never changes the score. Off in rooms, and can be switched off in the settings.
var mv:MatchView; var m; var on:=false; var kind:=""; var t:=0.0; var steps:=[]; var who:=[]; var cam_p:=Vector3.ZERO; var cam_t:=Vector3.ZERO; var side_:=1.0; var len_:=0.0; var used:={}; var dived:=-1; var bad:=-1; var bad_t:=-9.0; var doc_on:=false; var zoom:=0.0
func sim()->Sim: return mv.sim
func level()->int: return int(Cfg.d.get("masti",1)) # 0 off, 1 now and then, 2 often
func hold(s:float): sim().wait_until=maxf(sim().wait_until,sim().t+s)
func note(e:Dictionary): # remember what could be talked about after this rally
	if e.e=="dive": dived=e.p
	elif e.e=="setup": dived=-1; bad=-1
func after(e:Dictionary)->bool: # a rally is over: is there a scene in it?
	if on or m.room or e.set_end or e.match_end or sim().noscore: return false
	var s=sim(); var err=e.why in ["out","net","serve_out","serve_net","foot"]
	if err and e.p>=0: bad=e.p; bad_t=s.t
	var med=Cfg.d.get("medi",true) and dived>=0 and not used.has("medical") and s.score[0]+s.score[1]>=4 and s.cnt(0)>=4
	if med and randf()<.13: medical(dived); return true
	if Cfg.d.get("paani",true) and mv.has_meta("paani") and mv.get_meta("paani")!=null and s.score[0]+s.score[1]-int(used.get("water_at",-20))>=9: # somebody has no legs left: a bottle comes over the line
		var lo=-1; var lv=.46
		for i in s.on[0]+(s.on[1] if randf()<.35 else []): if s.pl[i].sta<lv and i!=s.server: lv=s.pl[i].sta; lo=i
		if lo>=0 and randf()<.55: water(lo); return true
	if level()<1 or m.spec.get("watch",false) and randf()<.5: return false
	var k=[0.0,.20,.42][level()]
	if err and e.p>=0 and s.cnt(s.pl[e.p].team)>=3:
		var tm=s.pl[e.p].team; var a=mate(e.p)
		if a<0 or a==s.ctl and s.human==tm: return false
		if not used.has("push") and s.score[0]+s.score[1]>=8 and absi(s.score[0]-s.score[1])<=3 and randf()<k*.45: push(a,e.p); return true
		if int(used.get("scold",0))<[0,3,6][level()] and randf()<k: scold(a,e.p,randf()<.5); return true
	if e.why=="block" and not used.has("stare") and e.p>=0 and randf()<k*1.2:
		var op=near(s.on[1-s.pl[e.p].team],s.pl[e.p].pos); if op>=0: stare(e.p,op); return true
	return false
func near(L:Array,p:Vector2,no:=-1)->int:
	var b=-1; var d=99.0
	for i in L:
		var q=sim().pl[i].pos.distance_to(p)
		if i!=no and q<d: d=q; b=i
	return b
func mate(p:int)->int: return near(sim().on[sim().pl[p].team],sim().pl[p].pos,p)
# ---------- staging
func begin(k:String,w:Array,l:float,sd:=1.0):
	on=true; kind=k; who=w; t=0.0; steps=[]; len_=l; zoom=0.0; used[k]=int(used.get(k,0))+1; mv.want_rep=false; hold(l+.3); side_=sd; m.hud.drama=k; m.sfx.heat=.4
	for i in w: mv.celebrate.erase(i); mv.emo.erase(i)
func at(s:float,f:Callable): steps.append([s,f])
func go(i:int,p:Vector2,sp:=.42): var q=sim().pl[i]; q.tgt=p; q.fast=sp; q.act=""
func look(i:int,j:int): sim().pl[i].eye=j
func clip(i:int,c:String,d:=-1.0):
	mv.emote(i,c)
	if mv.emo.has(i): mv.emo[i].erase("l")
	if d>0.0 and mv.emo.has(i): mv.emo[i].t=d
func line(i:int,k:String):
	var a=m.sfx.say.player(k,mv.ath[i].position,i); m.hud.bubble(i,Say.tx(k),maxf(a,1.0)+.9)
func done():
	if not on: return
	on=false; m.hud.drama=""; zoom=0.0
	for i in who:
		if i>=0 and i<12: sim().pl[i].eye=-1; sim().pl[i].hurt=false; mv.emo.erase(i)
	if doc_on: doc_home()
	if kind=="water" and mv.has_meta("paani"):
		var W=mv.get_meta("paani"); W.act=-1; W.drop(who[0]); if not W.fly.is_empty(): W.fly.n.queue_free(); W.fly={}
		var i=0 if sim().pl[who[0]].team==0 else 1; W.run(i,W.home(i),-PI/2,"back")
	sim().wait_until=minf(sim().wait_until,sim().t+.15); sim().ph_t=minf(sim().ph_t,sim().t-sim().dead_time+.5)
func skip(): done()
func _process(dt:float):
	if not on or mv.paused: return
	if sim()==null or sim().ph!=Sim.DEAD: done(); return
	t+=dt; zoom=move_toward(zoom,1.0,dt*2.2)
	while steps.size() and t>=steps[0][0]: var f=steps.pop_front()[1]; f.call()
	if t>=len_: done(); return
	if doc_on: doc_step(dt)
	if kind=="medical": # from in front of him: his face, the doctor at his side, the team behind
		var P=mv.ath[who[0]].position; var yw=sim().pl[who[0]].yaw; var an=yw+lerpf(.62,1.02,t/len_); cam_t=Vector3(P.x,.66,P.z)+Vector3(sin(yw),0,cos(yw))*.45; cam_p=cam_t+Vector3(sin(an),0,cos(an))*3.5+Vector3(0,.95,0); return
	if kind=="water": # his face, with the helper on the line behind him
		var P=mv.ath[who[0]].position; var yw=sim().pl[who[0]].yaw; var sx=signf(sin(yw+.8)-sin(yw-.8)); var an=yw-.62*(sx if sx!=0.0 else 1.0)+t*.03; cam_t=Vector3(P.x,1.22,P.z)+Vector3(.35,0,0); cam_p=Vector3(P.x,1.55,P.z)+Vector3(sin(an),0,cos(an))*3.3; cam_p.x=clampf(cam_p.x,-7.6,7.6)
		var sz=1.0 if P.z>=0.0 else -1.0
		if cam_p.z*sz<.75: cam_p.z=.75*sz; cam_p.x=P.x+(2.9 if P.x<0.0 else -2.9) # never through the net
		return
	var a=mv.ath[who[0]].position; var b=mv.ath[who[1]].position if who.size()>1 else a; var c=(a+b)*.5; c.y=(.62 if kind=="medical" else 1.38); var d=b-a; d.y=0.0; var n=Vector3(-d.z,0,d.x).normalized() if d.length()>.2 else Vector3(0,0,1)
	if n.z*side_<0: n=-n
	if kind=="stare" and absf(c.x+n.x*4.0)>4.4: n=-n # never from behind the post
	var r=clampf(d.length()*.7+2.5,2.9,4.6) if kind!="medical" else 3.5; var q=c+n.rotated(Vector3.UP,sin(t*.22)*.35)*r+Vector3(0,.42 if kind!="medical" else 1.15,0); q.x=clampf(q.x,-8.0,8.0); cam_p=q; cam_t=c
# ---------- scenes
func scold(a:int,b:int,tap_too:bool):
	var s=sim(); begin("scold",[a,b],6.6 if tap_too else 5.0,s.side(s.pl[a].team)); var pa=s.pl[a].pos; var pb=s.pl[b].pos; var d=(pa-pb).normalized() if pa.distance_to(pb)>.2 else Vector2(1,0); go(a,pb+d*.88,.62); look(a,b); look(b,a)
	at(.9,func(): clip(a,"scold",2.0); line(a,"p_mad%d"%(randi()%4)))
	at(2.4,func(): clip(b,"shrug" if randf()<.6 else "sad",1.6); line(b,["p_sorry","p_re0","p_re1"][randi()%3]))
	if tap_too:
		at(3.6,func(): clip(a,"tap"))
		at(3.92,func(): clip(b,"tapped"); m.sfx.at("set1",mv.ath[b].position+Vector3.UP*1.6,-2,1.5); m.sfx.cr("ohh",-9); m.sfx.cr("cheer_mid",-15))
		at(4.9,func(): clip(a,"pat"); line(a,"p_ok"))
	else: at(3.7,func(): clip(a,"pat"); line(a,"p_ok"))
func tapli(a:int,b:int): # the player pressed the button
	var s=sim(); begin("tapli",[a,b],4.3,s.side(s.pl[a].team)); var pb=s.pl[b].pos; var d=(s.pl[a].pos-pb).normalized() if s.pl[a].pos.distance_to(pb)>.2 else Vector2(1,0); go(a,pb+d*.80,.75); look(a,b)
	at(1.0,func(): clip(a,"tap"); line(a,"p_mad3"))
	at(1.32,func(): clip(b,"tapped"); m.sfx.at("set1",mv.ath[b].position+Vector3.UP*1.6,-1,1.5); m.sfx.cr("ohh",-8); m.sfx.cr("cheer_mid",-14))
	at(2.5,func(): look(b,a); line(b,["p_sorry","p_re1"][randi()%2]))
	at(3.2,func(): clip(a,"pat"))
func praise(a:int,b:int):
	var s=sim(); begin("praise",[a,b],3.2,s.side(s.pl[a].team)); var pb=s.pl[b].pos; var d=(s.pl[a].pos-pb).normalized() if s.pl[a].pos.distance_to(pb)>.2 else Vector2(1,0); go(a,pb+d*.80,.75); look(a,b); look(b,a)
	at(.9,func(): clip(a,"pat"); line(a,"p_ok"))
	at(1.9,func(): clip(b,"thumb"); s.pl[b].sta=minf(1.0,s.pl[b].sta+.06); m.sfx.cr("cheer_mid",-12))
func push(a:int,b:int):
	var s=sim(); var tm=s.pl[a].team; var c=near(s.on[tm].filter(func(x): return x!=a and x!=b),s.pl[b].pos); begin("push",[a,b,c] if c>=0 else [a,b],10.6,s.side(tm)); var pb=s.pl[b].pos; var d=(s.pl[a].pos-pb).normalized() if s.pl[a].pos.distance_to(pb)>.2 else Vector2(1,0); go(a,pb+d*.86,.7); look(a,b); look(b,a)
	at(.8,func(): clip(a,"scold",1.5); line(a,"p_mad%d"%(randi()%3)))
	at(2.2,func(): clip(b,"scold",1.2); line(b,["p_re0","p_re1"][randi()%2]))
	at(3.4,func(): clip(a,"push"); m.sfx.cr("ohh",-3))
	at(3.7,func(): clip(b,"pushed"); m.sfx.at("land",mv.ath[b].position,-3); m.sfx.comm_k("fight"))
	at(4.9,func(): clip(b,"push"))
	at(5.2,func(): clip(a,"pushed"); m.sfx.at("whistle2",Vector3(-6.1,3,0),1.0))
	if c>=0: at(4.6,func(): var x=(s.pl[a].pos+s.pl[b].pos)*.5; go(c,x+Vector2(-d.y,d.x)*.55,.9); look(c,a))
	at(5.7,func(): m.sfx.say.call_("calm"))
	at(7.0,func():
		if tm==0: m.sfx.say.coach(int(Cfg.d.coach),8,1.0)
		if c>=0: clip(c,"no"))
	at(8.6,func(): clip(a,"pat"); clip(b,"yes"); line(a,"p_ok"))
	at(9.5,func(): m.sfx.comm_k("calm"); m.sfx.cr("cheer_mid",-6))
func stare(a:int,b:int): # face to face through the net after a big block
	var s=sim(); begin("stare",[a,b],5.2,1.0); var x=clampf((s.pl[a].pos.x+s.pl[b].pos.x)*.5,-3.2,3.2); go(a,Vector2(x,.62*s.side(s.pl[a].team)),.6); go(b,Vector2(x+.1,.62*s.side(s.pl[b].team)),.6); look(a,b); look(b,a)
	at(1.0,func(): clip(a,"flex"); line(a,"m_4"))
	at(2.5,func(): clip(b,"scold",1.4); line(b,"m_%d"%[5,10][randi()%2]); m.sfx.cr("ohh",-8))
	at(3.9,func(): m.sfx.at("whistle2",Vector3(-6.1,3,0),0.0); m.sfx.say.call_("warn"))
func water(p:int):
	if not mv.has_meta("paani") or mv.get_meta("paani")==null: return
	var s=sim(); var W=mv.get_meta("paani"); begin("water",[p],8.4,s.side(s.pl[p].team)); used["water_at"]=s.score[0]+s.score[1]; var P=s.pl[p]; go(p,P.pos,.3); P.eye=-1; W.throw_to(p); mv.emo[p]={"c":"tired","t":2.3}
	at(.25,func(): line(p,"p_tired" if randf()<.5 else "p_water"))
	at(1.9,func(): W.lob(p); mv.emo[p]={"c":"grab","t":1.2})
	at(5.9,func(): P.sta=minf(1.0,P.sta+.24); P.hand*=.5; P.knee*=.6; line(p,"p_fresh"); W.lob(p,true))
	at(6.2,func(): if randf()<.5: m.sfx.comm_k("water",false))
	at(7.4,func(): mv.emo[p]={"c":"thumb","t":1.0}; W.run(0 if P.team==0 else 1,W.home(0 if P.team==0 else 1),-PI/2,"back"); W.act=-1)
# ---------- somebody is hurt
var doc_goal:=Vector3.ZERO; var doc_yaw:=0.0; var doc_clip:=""
func medical(p:int):
	var s=sim(); var tm=s.pl[p].team; begin("medical",[p],15.0,s.side(tm)); used["medical"]=1; var P=s.pl[p]; P.act=""; P.tgt=P.pos; P.hurt=true; mv.emo[p]={"c":"hurt_in","t":1.1}; m.crew.led.say(Txt.p("મેડિકલ","मेडिकल"),4.0)
	at(.2,func(): line(p,"p_ow"); m.sfx.cr("ohh",-2))
	at(1.05,func(): mv.emo[p]={"c":"hurt","t":9.0})
	at(1.3,func():
		m.sfx.at("whistle_long",Vector3(-6.1,3,0),0.0); m.sfx.say.call_("medi",func(): m.sfx.comm_k("medi")))
	at(1.6,func():
		var f=Vector3(sin(P.yaw),0,cos(P.yaw)); doc_go(Vector3(P.pos.x,0,P.pos.y)+f*1.18,atan2(-f.x,-f.z)); var L=s.on[tm].filter(func(x): return x!=p); L.sort_custom(func(x,y): return s.pl[x].pos.distance_to(P.pos)<s.pl[y].pos.distance_to(P.pos))
		for i in mini(3,L.size()): var an=P.yaw+PI+(i-1)*.95; go(L[i],P.pos+Vector2(sin(an),cos(an))*1.25,.5); look(L[i],p); who.append(L[i]); mv.emo[L[i]]={"c":["think","sad","idle"][i],"t":12.0})
	at(6.2,func(): m.sfx.say.coach(int(Cfg.d.coach) if tm==0 else 0,7,0.0))
	at(10.0,func(): mv.emo[p]={"c":"hurt_out","t":1.85}; P.hurt=false; P.sta=minf(P.sta,.62); doc_wait())
	at(10.8,func():
		for i in 12:
			if i!=p and not s.pl[i].off: mv.emo[i]={"c":"clap","t":3.4}
		m.sfx.cr("cheer_big",-3); m.world.excite(.9,.8); m.crew.shoot(6); m.sfx.comm_k("back"))
	at(12.2,func(): mv.emo[p]={"c":"thumb","t":1.8})
func doc_go(p:Vector3,yw:float): var d=m.crew.doc; d.visible=true; doc_on=true; doc_goal=p; doc_yaw=yw; doc_clip=""; m.crew.bag.reparent(d); m.crew.bag.position=Vector3(-.34,.42,.10)
func doc_wait(): doc_clip="idle"; m.crew.doc.ap.play("idle",.4)
func doc_home():
	doc_on=false; var c=m.crew; c.bag.reparent(c); var d=c.doc; doc_goal=c.doc_home
	d.ap.play("run",.2); var L=d.position.distance_to(c.doc_home); d.rotation.y=atan2(c.doc_home.x-d.position.x,c.doc_home.z-d.position.z); c.bag.position=c.doc_home+Vector3(.1,0,.42); c.bag.rotation=Vector3.ZERO; var tw=c.create_tween(); tw.tween_property(d,"position",c.doc_home,L/3.4); tw.tween_callback(func(): d.ap.play("idle",.3); d.rotation.y=-PI/2; d.visible=m.world.quality>0)
func doc_step(dt:float):
	var d=m.crew.doc; var v=doc_goal-d.position; v.y=0.0
	if v.length()>.10 and doc_clip!="medic" and doc_clip!="idle":
		if doc_clip!="run": doc_clip="run"; d.ap.play("run",.2)
		d.position+=v.normalized()*minf(3.7,v.length()*4.0+.3)*dt; d.rotation.y=lerp_angle(d.rotation.y,atan2(v.x,v.z),1.0-exp(-8.0*dt))
	elif doc_clip=="run": doc_clip="medic"; d.ap.play("medic",.35); m.crew.bag.reparent(m.crew); m.crew.bag.position=doc_goal+Vector3(.55,0,.15)
	if doc_clip in ["medic","idle"]: d.rotation.y=lerp_angle(d.rotation.y,doc_yaw,1.0-exp(-8.0*dt))
