class_name Room extends Node
# Friends together: one phone = one player. The host's phone runs the rules; every other phone shows exactly what the host's phone decided.
signal changed; signal closed(why:String); signal go(spec:Dictionary); signal lost(on:bool); signal bot_(on:bool,i:int)
const VER:=6
var m; var host:=false; var code:=""; var ln:Link; var M:={}; var opts:={"pts":15,"best":1,"fill":0,"casual":false,"lev":1,"lock":false}; var me_c:="me"; var spec_now:={}; var seats:={}; var sim:Sim; var mv:MatchView; var hud:Hud; var playing:=false; var my_i:=-1; var status:=""; var vc:Voice; var heard:=0.0; var rtt:={}
var tok:={}; var tk:=""; var ban:=[]; var bots:={}; var rc:={}; var i_bot:=false # rc: trying to come back; bots: friends whose place the computer is keeping warm
func T(g:String,h:String)->String: return Txt.p(g,h)
func mine()->Dictionary: var p=int(Cfg.d.me); var d=GD.ply(p,GD.HOME[p][4]); return {"n":str(Cfg.d.get("nick","")),"p":p,"id":m.pg.my_id(),"ref":str(Prog.P().refs[0]) if Prog.P().refs.size() else "","lv":Prog.level(),"rp":int(Prog.P().rp),"fc":str(Social.S().fc),"d":{"look":d.look,"h":d.h,"num":d.num,"nm":d.nm,"cele":d.cele},"v":VER,"tk":tk}
static func new_code()->String:
	var A="ABCDEFGHJKLMNPQRSTUVWXYZ23456789"; var o=""
	for b in Safe.rnd(5): o+=A[b%32]
	return o
func _ready(): vc=Voice.new(); add_child(vc); vc.out.connect(on_voice)
func start_link():
	ln=Link.new(); add_child(ln); ln.up.connect(on_up); ln.down.connect(on_down); ln.msg.connect(on_msg); ln.note.connect(on_note)
func create(online:=true):
	host=true; code=new_code(); start_link(); var x=mine(); x["tm"]=0; M["me"]=x; ln.info=func(): return {"n":M.me.n if M.me.n!="" else GD.HOME[M.me.p][0],"k":M.size(),"v":VER,"on":playing}
	ln.open(code,online)
func enter(c:String): host=false; code=c; var q=Cfg.d.get("lastroom",{}); tk=str(q.get("tk","")) if q is Dictionary and str(q.get("c",""))==c else ""; start_link(); status=T("શોધે છે...","ढूँढ रहा है..."); ln.join(c); changed.emit()
func on_note(s:String):
	status={"net":T("ઇન્ટરનેટ થી જોડે છે...","इंटरनेट से जोड़ रहा है..."),"relay":T("બીજા રસ્તે થી જોડે છે...","दूसरे रास्ते से जोड़ रहा है..."),"nolan":T("WiFi રૂમ ન ખૂલ્યો","WiFi रूम नहीं खुला"),"fail":""}.get(s,status)
	if s in ["fail","old"] and not rc.is_empty(): rc.at=now()+minf(12.0,2.0+rc.n*1.5); rc.busy=false; return # one more try in a moment
	if s=="old": closed.emit(T("હોસ્ટ ના ફોન સાથે સુરક્ષિત જોડાણ ન થયું. બંને માં નવું વર્ઝન જોઈએ.","होस्ट के फ़ोन से सुरक्षित जुड़ाव नहीं हुआ। दोनों में नया वर्ज़न चाहिए।")); return
	if s=="fail": closed.emit(T("રૂમ ન મળ્યો. કોડ અને ઇન્ટરનેટ જુઓ.","रूम नहीं मिला। कोड और इंटरनेट देखो।"))
	changed.emit()
func on_up(c:String):
	if not host: status=""; heard=0.0; var x=mine(); x["t"]="hi"; ln.send("H",x)
func now()->float: return Time.get_ticks_msec()*.001
func on_down(c:String):
	if not host:
		if rc.is_empty(): drop()
		else: rc["busy"]=false; rc["at"]=now()+1.5
		return
	if not M.has(c): return
	bots.erase(c)
	var i=seats.get(c,-1)
	if playing and sim and i>=0: if sim.seats.has(i): sim.seats.erase(i); tell_bot(i,true,label(M[c]))
	if playing and i>=0: M[c]["gone"]=true; M[c]["seat"]=i
	else: M.erase(c)
	seats.erase(c); push_lobby()
func label(x:Dictionary)->String: return x.n if x.n!="" else GD.HOME[int(x.p)][0]
# ---------- lobby
func free_p(p:int,but:="")->bool:
	for c in M: if c!=but and int(M[c].p)==p and M[c].tm>=0: return false
	return true
func some_free(p:int,but:="")->int:
	if free_p(p,but): return p
	for i in 14: if free_p(i,but): return i
	return p
func count(tm:int)->int:
	var n=0
	for c in M: n+=1 if M[c].tm==tm and not M[c].has("gone") else 0
	return n
func push_lobby():
	changed.emit()
	if not host: return
	var L={}
	for c in M: L[c]=M[c]
	for c in ln.C: ln.send(c,{"t":"lobby","M":L,"o":opts,"you":c,"on":playing,"tk":tok.get(c,"")})
func cycle(c:String): # the host moves people between the teams and the benches
	if not host or not M.has(c): return
	var q=[0,1,-1]; var at=q.find(int(M[c].tm))
	for k in 3:
		at=(at+1)%3
		if q[at]<0 or count(q[at])<6: break
	M[c].tm=q[at]; if q[at]>=0: M[c].p=some_free(int(M[c].p),c)
	push_lobby()
func shuffle_teams():
	var L=M.keys().filter(func(c): return M[c].tm>=0); L.shuffle()
	for i in L.size(): M[L[i]].tm=i%2
	push_lobby()
func choose(p:int):
	if host:
		if free_p(p,"me"): var x=mine_for(p); for k in x: M.me[k]=x[k]
	else: ln.send("H",{"t":"pick","p":p,"d":mine_for(p).d})
	Cfg.d.me=p; push_lobby()
func mine_for(p:int)->Dictionary: var d=GD.ply(p,GD.HOME[p][4]); return {"p":p,"d":{"look":d.look,"h":d.h,"num":d.num,"nm":d.nm,"cele":d.cele}}
# ---------- start
func dict_for(c:String,role:String)->Dictionary:
	var x=M[c]; var d=GD.ply(int(x.p),role)
	for k in ["look","num","nm","cele","h"]: if x.has("d") and x.d.has(k): d[k]=x.d[k]
	d["num"]=str(d.num).substr(0,2); d["nm"]=str(d.nm).substr(0,10); d["h"]=clampf(float(d.h),.94,1.07); d["who"]=label(x); return d
func launch():
	var used=[]; var S=[[],[]]; seats={}; var teams=[[],[]]
	for c in M: if M[c].tm>=0 and not M[c].has("gone"): S[M[c].tm].append(c); used.append(int(M[c].p))
	if S[0].is_empty() and S[1].is_empty(): return
	var need=[S[0].size(),S[1].size()]
	if opts.fill==1: need=[6,6]
	else:
		for t in 2: if need[t]==0: need[t]=need[1-t] # nobody across the net: the computer plays there
	for t in 2:
		var n=need[t]; var L=[]; var pool=range(14).filter(func(i): return not i in used)
		if S[t].is_empty() and opts.fill==0:
			teams[t]=GD.away_team([.25,.55,.85,.5][int(opts.lev)],randi()).slice(0,n); continue
		for c in S[t]: L.append([int(M[c].p),c])
		while L.size()<n and pool.size()>0: var q=pool.pop_at(randi()%pool.size()); used.append(q); L.append([q,""])
		var ord=Pages.order6(L.map(func(q): return q[0])) if L.size()==6 else L.map(func(q): return q[0]); var k=0
		for p in ord:
			var c=""; for q in L: if q[0]==p: c=q[1]
			var role=GD.ROLES[k]; var d=dict_for(c,role) if c!="" else GD.ply(p,role if L.size()==6 else GD.HOME[p][4]); d.role=role; if t==1: d.body="b0"
			if c!="": seats[c]=t*6+k
			teams[t].append(d); k+=1
	var gp=not S[0].is_empty() and not S[1].is_empty() or opts.fill==1; var wx=int(Cfg.d.wx) if int(Cfg.d.wx)>0 else (m.surat_wx if m.surat_wx>0 else World.auto_weather(m.world.hour,randf()))
	spec_now={"mode":"room","home":teams[0],"away":teams[1],"n":teams[0].size(),"n2":teams[1].size(),"seed":randi()%100000,"pts":opts.pts,"best":opts.best,"casual":opts.casual,"lev":opts.lev,"rank":false,"wx":wx,"rf":m.rain_force(),"hr":m.hour(),"time":int(Cfg.d.time),"wdir":randf()*TAU,"gp":gp,"k1":Style.home_kit().map(func(c): return c.to_html(false)),"k2":Style.away_kit(["c8321a","26324a","ffffff","ffffff"]).map(func(c): return c.to_html(false)),"ai2":S[1].is_empty()}; begin_all()
func begin_all():
	for c in ln.C: ln.send(c,{"t":"go","s":spec_now,"you":seats.get(c,-1),"M":M})
	bots.clear(); my_i=seats.get("me",-1); playing=true; go.emit(spec_now)
func kit(t:int)->Array: return spec_now["k%d"%(t+1)].map(func(c): return Color(c))
func name_of(t:int)->String: return T("ગોવિંદ પાર્ક %d","गोविंद पार्क %d")%(t+1) if spec_now.get("gp",true) else (T("ગોવિંદ પાર્ક","गोविंद पार्क") if (t==0)==spec_now.get("ai2",true) else T("કોમ્પ્યુટર","कंप्यूटर"))
func begin(s:Sim):
	sim=s; s.dead_time=3.4; s.drs=Cfg.d.drs if host else true; q_ev.clear(); snaps.clear(); offs.clear(); base=-1e9; sent_sig=""; out.clear(); s.human=-1 if my_i<0 else my_i/6; s.ctl=my_i; s.lock_p=my_i; s.windows=1.35
	if host:
		for c in seats: if c!="me": var u=Inp.new(); u.lag=.05; s.seats[seats[c]]=u
	else: s.ev.clear(); s.ph=Sim.IDLE; s.held=-1
func view(v:MatchView,h:Hud):
	mv=v; hud=h; h.talk=true; h.watch=my_i<0
	for i in 12: if not sim.pl[i].off and sim.pl[i].who!="": h.who[i]=sim.pl[i].who
	if host: v.stepped.connect(after_step)
	else:
		remember(); v.ghost=ghost; h.down=press; h.up=lift; h.down2=ask.bind("p2")
# ---------- host: rules -> friends
var out:=[]; var sent_sig:=""; var snap_t:=0.0; const EV:=["slip","hit","floor","net","dive","jump","wall","whistle","judge","point","foul","review","break","resume","sub","time","setup","toss","miss","nochance","leave","rotate","servetype"]
const ACTS:=["","bump","set","spike","block","serve","toss","dive","pancake","sprawl","tip","dig"]
func on_sim(e:Dictionary):
	if host and e.e in EV:
		var x=e.duplicate(); if x.has("path"): x["path"]=x.path.slice(maxi(0,x.path.size()-46))
		out.append(x)
func sig()->String: var p=sim.plan; return "%d|%d|%d|%s|%.3f|%s|%s|%s"%[sim.ph,sim.server,p.get("p",-1),p.get("type",""),p.get("tc",0.0),p.has("started"),sim.attack.get("done",false),sim.held]
func full()->Dictionary:
	var L=sim.last_call; var d={"sc":sim.score,"se":sim.sets,"sn":sim.set_no,"ss":sim.set_scores,"sv":sim.serving,"sr":sim.server,"ph":sim.ph,"pt":sim.ph_t,"he":sim.held,"tc":sim.touches,"po":sim.poss,"lt":sim.last_team,"lp":sim.last_p,"lk":sim.last_kind,"pl":sim.plan,"at":sim.attack,"bl":sim.blockers,"ro":sim.rot,"la":sim.land,"ld":sim.land_t,"ti":sim.toss_info,"rl":sim.rally_len,"lo":sim.longest,"br":sim.brk,"so":sim.set_over,"to":sim.touts,"rv":sim.reviews,"en":sim.ends,"li":sim.lib_at,"sk":sim.streak,"we":sim.wet,"j":sim.seats[sim.server].jump if sim.seats.has(sim.server) else false}
	d["lc"]={"type":L.get("type",""),"win":L.get("win",0),"undo":1,"m":L.get("m",0.0)} if L.has("undo") else {}
	if L.has("used"): d.lc["used"]=1
	if sim.ph in [Sim.DEAD,Sim.OVER]: d["st"]=sim.pl.map(func(p): return p.stats)
	return d
func late_()->Dictionary: # for somebody who comes in the middle: the scorer's book as well
	var d=full(); if m.book: d["bk"]=m.book.ro()
	return d
func after_step():
	if not playing or not sim: return
	var s=sig()
	if out.size() or s!=sent_sig:
		sent_sig=s; var b=["e",sim.t,out.duplicate(),full()]; out.clear()
		for c in ln.C: ln.send(c,b)
func pack()->PackedByteArray:
	var b=PackedByteArray(); b.resize(38+12*18); b.encode_float(0,sim.t); b[4]=sim.held+1; var o=5
	for v in [sim.bp*1500.0,sim.bv*800.0]:
		for k in 3: b.encode_s16(o,clampi(int(v[k]),-32760,32760)); o+=2
	b.encode_s16(o,int(sim.serve_aim.x*1000)); b.encode_s16(o+2,int(sim.serve_aim.y*1000)); o=38
	for p in sim.pl:
		if not p.off:
			b.encode_s16(o,int(p.pos.x*1500)); b.encode_s16(o+2,int(p.pos.y*1500)); b[o+4]=clampi(int(p.y*180),0,255); b.encode_s16(o+5,int(wrapf(p.yaw,-PI,PI)*10000)); b.encode_s8(o+7,clampi(int(p.vel.x*16),-127,127)); b.encode_s8(o+8,clampi(int(p.vel.y*16),-127,127)); b[o+9]=maxi(0,ACTS.find(p.act)); b.encode_u16(o+10,clampi(int((sim.t-p.act_t0)*1000),0,65000)); b[o+12]=clampi(int(p.act_sp*50),0,255); b[o+13]=1 if p.stance=="netready" else 0; b[o+14]=int(p.sta*255); b[o+15]=int(p.hand*255); b[o+16]=int(p.knee*255); b[o+17]=int(p.zip)
		o+=18
	return b
func _process(dt:float):
	if ln==null: return
	heard+=dt
	if host:
		ping_t-=dt
		if ping_t<=0.0:
			ping_t=1.0; var now=Time.get_ticks_msec()
			for c in ln.C.keys():
				ln.send(c,["pg",now],false)
				if M.has(c) and now-int(M[c].get("at",now))>14000: ln.kick(c)
		if playing and sim and mv and is_instance_valid(mv):
			keep_seats(dt)
			snap_t-=dt; slow_t-=dt
			if snap_t<=0.0:
				snap_t+=1.0/30.0; if snap_t<-.1: snap_t=0.0
				var b=["s",pack()]
				for c in ln.C: if not ln.slow(c): ln.send(c,b,false)
			if slow_t<=0.0: slow_t=.12; for c in ln.C: if ln.slow(c): ln.send(c,["s",pack()],false)
	else:
		if not rc.is_empty(): retry(); return
		if ln.SS.has("H") and heard>6.0: drop(); return
		if playing and sim and hud and is_instance_valid(hud):
			hud.netinfo=T("હોસ્ટ ની રાહ...","होस्ट का इंतज़ार...") if heard>1.5 else "%s  %d ms"%[{"L":"WiFi","R":"Net","M":"Relay"}.get(ln.kind("H"),""),int(delay*1000)]
			inp_t-=dt
			if inp_t<=0.0 and my_i>=0: inp_t=.12 if ln.slow("H") else .04; ln.send("H",["i",sim.t,int(sim.me.mv.x*100),int(sim.me.mv.y*100)],false)
var ping_t:=0.0; var slow_t:=0.0; var inp_t:=0.0; var fair:={}
# ---------- friends -> host
func ask(k:String,v=0): ln.send("H",["a",k,sim.t,v])
func press():
	if sim.ph==Sim.AIM and sim.server==my_i: sim.me.charge_t=sim.t
	elif sim.ph==Sim.RALLY and sim.me.tap_t<0.0: ask("p"); if sim.ideal()>0.0: sim.me.tap_t=sim.t
func lift():
	if sim.me.charge_t>=0.0: var p=sim.power_now(my_i); sim.me.charge_t=-1.0; ask("r",p)
func act(k:String,i:int): # small buttons, from any phone
	if not host: ask(k,i); return
	do_act(my_i,k,sim.t,i)
func do_act(i:int,k:String,at:float,v):
	if i<0 and k!="emote": return
	var tm=i/6
	match k:
		"back":
			for c in seats: if seats[c]==i and bots.has(c): bots[c]["want"]=true
		"p": sim.press(i,at)
		"p2": sim.press2(i,at)
		"r": if sim.ph==Sim.AIM and sim.server==i: sim.I(i).charge_t=maxf(0.0,sim.t); sim.release(i,clampf(float(v),0.0,1.0))
		"timeout": sim.timeout(tm)
		"hold": if sim.ph in [Sim.DEAD,Sim.OVER] and sim.reviews[tm]>0: sim.wait_until=maxf(sim.wait_until,sim.t+6.0)
		"review": sim.wait_until=0.0; sim.review(tm,["line","net","foot"][clampi(int(v),0,2)])
		"refresh": if m.paani and sim.ph==Sim.BREAK and not sim.brk.has("ref%d"%tm): m.paani.serve(tm,Paani.KIND[clampi(int(v),0,2)])
		"emote":
			if i<0: return
			m.emote(i,int(v)); for c in ln.C: ln.send(c,["em",i,int(v)])
func on_msg(c:String,d):
	heard=0.0
	if host:
		if M.has(c): M[c]["at"]=Time.get_ticks_msec()
		if d is Dictionary: host_dict(c,d); return
		if not d is Array or d.is_empty(): return
		match d[0]:
			"po": rtt[c]=Time.get_ticks_msec()-int(d[1])
			"i":
				if not playing or not sim or not seats.has(c) or d.size()<4 or not sim.seats.has(seats[c]): return
				var u=sim.seats[seats[c]]; u.mv=Vector2(clampi(int(d[2]),-100,100),clampi(int(d[3]),-100,100))/100.0; u.mv=u.mv.limit_length(1.0); var x=clampf(sim.t-float(d[1])+.02,.05,.36); u.lag=x if x>u.lag else lerpf(u.lag,x,.04)
			"a":
				if not playing or not sim or not seats.has(c) or d.size()<4: return
				if d[1]=="p": watch_fair(c,float(d[2]))
				if not d[1] is String or not (d[2] is float or d[2] is int) or not (d[3] is float or d[3] is int): return
				do_act(seats[c],d[1],float(d[2]),d[3])
			"v": if d.size()>1 and d[1] is PackedByteArray and d[1].size()<900: vc.play(c,d[1]); relay_voice(c,d[1])
		return
	if d is Dictionary:
		match d.get("t",""):
			"lobby":
				M=d.M; opts=d.o; me_c=d.you; tk=str(d.get("tk","")); if playing: remember()
				if not rc.is_empty(): rc={}; lost.emit(false)
				changed.emit()
			"go":
				var again=playing and sim!=null and mv and is_instance_valid(mv) and int(d.s.seed)==int(spec_now.get("seed",-1)); M=d.M; my_i=int(d.you)
				if again: snaps.clear(); offs.clear(); q_ev.clear(); base=-1e9; last_plan=""; sim.ctl=my_i; sim.lock_p=my_i; heard=0.0; hud.banner(T("પાછા જોડાઈ ગયા","फिर जुड़ गए"),"",UI.TEAL,1.6) # the same match goes on
				else: spec_now=d.s; playing=true; go.emit(spec_now)
				if not rc.is_empty(): rc={}; lost.emit(false)
			"bye":
				if playing and sim and mv and is_instance_valid(mv): rc={"end":true,"why":str(d.get("w",""))}; lost.emit(true)
				else: closed.emit(str(d.get("w","")))
		return
	if not d is Array: return
	match d[0]:
		"pg": ln.send("H",["po",d[1]],false)
		"s": if playing: add_snap(d[1])
		"e": if playing: q_ev.append(d)
		"bot":
			if d.size()>3 and hud and is_instance_valid(hud): said_bot(int(d[1]),bool(d[2]),str(d[3]))
		"em": if mv and is_instance_valid(mv): m.emote(int(d[1]),int(d[2]))
		"v": vc.play(str(d[1]),d[2])
func host_dict(c:String,d:Dictionary):
	match d.get("t",""):
		"hi":
			if int(d.get("v",0))!=VER: ln.send(c,{"t":"bye","w":T("બંને ફોન માં એક જ વર્ઝન જોઈએ","दोनों फ़ोन में एक ही वर्ज़न चाहिए")}); return
			d=clean(d); var key=str(d.tk); d.erase("tk")
			if d.id in ban: ln.send(c,{"t":"bye","w":T("હોસ્ટે આ રૂમ માં ના પાડી છે","होस्ट ने इस रूम में मना किया है")}); return
			for o in M.keys(): # the same person coming back after a dropped call: only his own phone has the key to his place
				if o!="me" and o!=c and key!="" and tok.get(o,"")==key:
					if ln.C.has(o): ln.kick(o)
					if not M.has(o): break
					var i=int(M[o].get("seat",-1)); d["tm"]=M[o].tm; d["p"]=M[o].p; M.erase(o); M[c]=d; tok[c]=key; tok.erase(o); d["at"]=Time.get_ticks_msec()
					if playing and sim and i>=0: seats[c]=i; var u=Inp.new(); u.lag=.05; sim.seats[i]=u; tell_bot(i,false,label(d)); ln.send(c,{"t":"go","s":spec_now,"you":i,"M":M}); ln.send(c,["e",sim.t,[],late_()])
					push_lobby(); return
			if opts.get("lock",false): ln.send(c,{"t":"bye","w":T("હોસ્ટે રૂમ ને તાળું માર્યું છે","होस्ट ने रूम को ताला लगाया है")}); return
			if M.size()>=16: ln.send(c,{"t":"bye","w":T("રૂમ ભરાઈ ગયો છે","रूम भर गया है")}); return
			tok[c]=Safe.rnd(12).hex_encode(); d["at"]=Time.get_ticks_msec(); d["p"]=some_free(clampi(int(d.p),0,13),c); d["tm"]=(0 if count(0)<=count(1) else 1) if count(0)+count(1)<12 else -1; d["n"]=str(d.n).substr(0,12); M[c]=d
			if playing: d["tm"]=-1; ln.send(c,{"t":"go","s":spec_now,"you":-1,"M":M}); ln.send(c,["e",sim.t,[],late_()]) # late: he can watch
			push_lobby(); m.sfx.one(m.sfx.ui,"good",-8)
		"pick":
			d=clean(d); if M.has(c) and free_p(int(d.p),c): M[c].p=int(d.p); M[c].d=d.d
			push_lobby()
func clean(x:Dictionary)->Dictionary: # whatever a phone says about itself is cut down to what the game can use
	var o={"p":0,"lv":1,"rp":0,"n":"","id":"","ref":"","fc":"","tk":"","d":{}}
	for k in o:
		if not x.has(k): continue
		if o[k] is int and (x[k] is int or x[k] is float): o[k]=clampi(int(x[k]),0,13 if k=="p" else 99999)
		elif o[k] is String and x[k] is String: o[k]=x[k].substr(0,12 if k=="n" else 40).strip_edges().replace("\n"," ")
	if x.get("d") is Dictionary:
		var e=x.d
		for k in ["num","nm","cele"]: if e.get(k) is String: o.d[k]=e[k].substr(0,10)
		if e.get("num") is int: o.d["num"]=str(e.num)
		if e.get("h") is float: o.d["h"]=clampf(e.h,.94,1.07)
		if e.get("look") is Dictionary and e.look.size()<24:
			var L={}
			for k in e.look: if k is String and k.length()<12: var v=e.look[k]; if v is bool or v is Color or (v is int or v is float) and absf(float(v))<64.0 or v is String and v.length()<16: L[k]=v
			o.d["look"]=L
	return o
func throw_out(c:String): # the host shows somebody the gate
	if not host or c=="me" or not M.has(c): return
	ban.append(M[c].id); tok.erase(c); ln.send(c,{"t":"bye","w":T("હોસ્ટે તમને રૂમ માંથી કાઢ્યા","होस्ट ने आपको रूम से निकाला")}); M[c]["out"]=true; await get_tree().create_timer(.4).timeout
	if ln and ln.C.has(c): ln.kick(c)
	if M.has(c) and not playing: M.erase(c)
	push_lobby()
# ---------- a friend whose net goes away: the computer plays in his place until he is back
func keep_seats(dt:float):
	var n=Time.get_ticks_msec()
	for c in seats.keys():
		if c=="me" or not M.has(c) or M[c].has("gone"): continue
		var i=int(seats[c]); var q=n-int(M[c].get("at",n)); var b=bots.get(c,{"on":false,"ok":0.0,"n":0,"want":false}); bots[c]=b
		if not b.on:
			if q>2500: b.on=true; b.n+=1; b.ok=0.0; b.want=false; sim.seats.erase(i); tell_bot(i,true,label(M[c]))
		else:
			b.ok=b.ok+dt if q<700 else 0.0
			var need=[1.0,1.0,2.5,6.0][mini(int(b.n),3)] if b.n<4 else 2.0 # comes and goes again and again: the computer stays until he presses the button himself
			if b.ok>need and (b.n<4 or b.want): b.on=false; b.want=false; var u=Inp.new(); u.lag=.1; sim.seats[i]=u; tell_bot(i,false,label(M[c]))
func tell_bot(i:int,on:bool,who:String):
	for c in ln.C: ln.send(c,["bot",i,on,who])
	said_bot(i,on,who)
func said_bot(i:int,on:bool,who:String):
	if hud==null or not is_instance_valid(hud): return
	if on: hud.who[i]="%s (%s)"%[who,T("કોમ્પ્યુટર","कंप्यूटर")]
	else: hud.who[i]=who
	if i==my_i and not host: i_bot=on; bot_.emit(on,i)
	else: hud.banner(T("%s નું નેટ ગયું","%s का नेट गया")%who if on else T("%s પાછો આવ્યો","%s वापस आया")%who,T("એની જગ્યા કોમ્પ્યુટર રમશે","उसकी जगह कंप्यूटर खेलेगा") if on else "",UI.RED if on else UI.TEAL,2.2)
	m.sfx.say.comm("drop" if on else "join",false)
# ---------- this phone lost the host: keep knocking, the match waits on the screen
func remember(): if not host and tk!="": Cfg.d["lastroom"]={"c":code,"tk":tk,"t":int(Time.get_unix_time_from_system())}; Cfg.save()
func drop():
	if not rc.is_empty() or ln==null: return
	if M.is_empty(): closed.emit(T("હોસ્ટ નો ફોન જતો રહ્યો","होस्ट का फ़ोन चला गया")); return
	rc={"n":0,"at":now()+.6,"t0":now(),"busy":false}; lost.emit(true)
func retry():
	if rc.has("end"): return
	if rc.busy and now()-rc.get("since",0.0)>40.0: rc.busy=false
	if rc.busy or now()<rc.at: return
	if now()-rc.t0>300.0: rc={"end":true,"why":T("હોસ્ટ ૫ મિનિટ થી મળતો નથી","होस्ट 5 मिनट से नहीं मिल रहा")}; lost.emit(true); return
	knock()
func knock(): # the big button, and the clock behind it
	rc.n+=1; rc.busy=true; rc["since"]=now(); var L=ln; L.close(); var nl=L.no_lan; var ro=L.relay_only and L.no_lan; start_link(); ln.no_lan=nl; ln.relay_only=ro; heard=0.0; ln.join(code)
func watch_fair(c:String,at:float): # a real person is never perfect every time
	var i=seats[c]; var q=sim.ideal(i); if q<=0.0: return
	var f=fair.get(c,{"n":0,"k":0}); f.n+=1; if absf(at-q)<.012: f.k+=1
	fair[c]=f; if f.n>=25 and float(f.k)/f.n>.80 and M.has(c): M[c]["sus"]=true
# ---------- the friend's screen: the host's picture, a few hundredths of a second later
var snaps:=[]; var offs:=[]; var q_ev:=[]; var base:=-1e9; var delay:=.06; var jit:=.02; var last_plan:=""
func add_snap(b:PackedByteArray):
	if b.size()<38: return
	var t=b.decode_float(0); var now=Time.get_ticks_usec()*1e-6; var o=t-now
	offs.append(o); if offs.size()>40: offs.pop_front() # the newest second or so: follows the host's phone even when it runs slow
	var hi=-1e9; for x in offs: hi=maxf(hi,x)
	base=hi; jit=lerpf(jit,minf(.25,base-o),.04) if base-o<jit else minf(.25,lerpf(jit,base-o,.35)); delay=clampf(jit+(.05 if not ln.slow("H") else .16),.05,.40)
	var i=snaps.size()
	while i>0 and snaps[i-1].t>t: i-=1
	if i>0 and snaps[i-1].t==t: return
	snaps.insert(i,{"t":t,"b":b}); if snaps.size()>40: snaps.pop_front()
func v3(b:PackedByteArray,o:int,k:float)->Vector3: return Vector3(b.decode_s16(o),b.decode_s16(o+2),b.decode_s16(o+4))/k
func ghost():
	var s=sim; s.bprev=s.bp; var now=Time.get_ticks_usec()*1e-6; var goal=now+base-delay; var er=goal-s.t; s.t=goal if absf(er)>.5 and base>-1e8 else s.t+Sim.DT*(1.0+clampf(er*2.0,-.2,.2))
	if snaps.size() and s.t>snaps[-1].t+.15: s.t=snaps[-1].t+.15 # nothing new from the host: wait, do not run ahead
	while q_ev.size() and q_ev[0][1]<=s.t: var q=q_ev.pop_front(); apply(q[3]); for e in q[2]: s.ev.append(e)
	while snaps.size()>2 and snaps[1].t<=s.t: snaps.pop_front()
	if snaps.is_empty(): return
	var A=snaps[0]; var B=snaps[mini(1,snaps.size()-1)]; var a:PackedByteArray=A.b; var b:PackedByteArray=B.b; var k=clampf((s.t-A.t)/maxf(.001,B.t-A.t),0.0,1.0) if B.t>A.t else 0.0
	var p0=v3(a,5,1500.0); var p1=v3(b,5,1500.0); var v1=v3(b,11,800.0); s.bv=v3(a,11,800.0).lerp(v1,k); s.bp=p0.lerp(p1,k); if s.t>B.t: var x=minf(.12,s.t-B.t); s.bp=p1+(v1*x if b[4]==0 else Vector3.ZERO); s.bp.y=maxf(s.bp.y,Sim.R)
	s.held=b[4]-1; s.serve_aim=Vector2(b.decode_s16(17),b.decode_s16(19))*.001; var o=38
	for p in s.pl:
		if not p.off:
			var q0=Vector2(a.decode_s16(o),a.decode_s16(o+2))/1500.0; var q1=Vector2(b.decode_s16(o),b.decode_s16(o+2))/1500.0; p.pos=q0.lerp(q1,k); p.y=lerpf(a[o+4],b[o+4],k)/180.0; p.yaw=lerp_angle(a.decode_s16(o+5)*1e-4,b.decode_s16(o+5)*1e-4,k); p.vel=Vector2(b.decode_s8(o+7),b.decode_s8(o+8))/16.0; var ac=ACTS[mini(b[o+9],ACTS.size()-1)]; var t0=B.t-b.decode_u16(o+10)*.001
			if ac!="" and t0<=s.t+.02 or ac=="": if ac!=p.act or absf(t0-p.act_t0)>.05: p.act=ac; p.act_t0=t0
			p.act_sp=b[o+12]/50.0; p.stance="netready" if b[o+13]==1 else "ready"; p.sta=b[o+14]/255.0; p.hand=b[o+15]/255.0; p.knee=b[o+16]/255.0; p.zip=float(b[o+17])
		o+=18
func apply(d:Dictionary):
	var s=sim; s.score=d.sc; s.sets=d.se; s.set_no=d.sn; s.set_scores=d.ss; s.serving=d.sv; s.server=d.sr; s.touches=d.tc; s.poss=d.po; s.last_team=d.lt; s.last_p=d.lp; s.last_kind=d.lk; s.plan=d.pl; s.attack=d.at; s.blockers=d.bl; s.rot=d.ro; s.land=d.la; s.land_t=d.ld; s.toss_info=d.ti; s.rally_len=d.rl; s.longest=d.lo; s.brk=d.br; s.set_over=d.so; s.touts=d.to; s.reviews=d.rv; s.last_call=d.lc; s.ph_t=d.pt; if s.path.is_empty(): s.path=PackedVector3Array([Vector3.ZERO])
	if s.ph!=d.ph: s.ph=d.ph; s.me.clear(); if s.ph!=Sim.AIM: s.me.charge_t=-1.0
	if s.server==my_i: s.me.jump=d.j
	var k="%d|%.2f|%s|%d"%[s.plan.get("p",-1),s.plan.get("tc",0.0),str(s.attack.get("tc",0.0)),s.touches]
	if k!=last_plan: last_plan=k; s.me.clear()
	if d.has("st"): for i in 12: s.pl[i].stats=d.st[i]
	s.ends=int(d.get("en",0)); s.streak=d.get("sk",[0,0]); s.wet=float(d.get("we",0.0)); var li=d.get("li",[-1,-1])
	for tm in 2: # the liberos where the host has them
		if int(li[tm])==s.lib_at[tm]: continue
		if s.lib_at[tm]>=0: s.lib_put(tm,-1)
		if int(li[tm])>=0: s.lib_put(tm,int(li[tm]))
	if d.has("bk") and m.book: m.book.take(d.bk)
# ---------- voices
func mic(on:bool):
	vc.talk(on)
	if on and not vc.on: m.pg.note(T("માઈક ની પરવાનગી આપો, પછી ફરી અડો","माइक की इजाज़त दो, फिर दोबारा छुओ")); if hud and is_instance_valid(hud): hud.mic=false
func on_voice(b:PackedByteArray):
	if ln==null: return
	if host: relay_voice("me",b)
	elif ln.C.has("H"): ln.send("H",["v",b],false)
func relay_voice(from:String,b:PackedByteArray):
	for c in ln.C: if c!=from: ln.send(c,["v",from,b],false)
# ---------- after the match, and goodbye
func finished(won:bool): # remember who we played with; pay for a friend who came with our code
	playing=false; Cfg.d.erase("lastroom"); var F=Prog.P().friends; var me_=m.pg.my_id(); var o=[]
	for c in M:
		var x=M[c]; if x.id==me_: continue
		var f=F.get(x.id,{"n":"","g":0,"w":0,"lv":1,"rp":0,"paid":false}); f.n=label(x); f.g=int(f.g)+1; f.w=int(f.w)+(1 if won else 0); f.lv=int(x.get("lv",1)); f.rp=int(x.get("rp",0)); f["fc"]=Social.fix(str(x.get("fc","")))
		if str(x.get("ref",""))==me_ and not f.paid: f.paid=true; Prog.P().coins+=200; o.append(["text",T("મિત્ર લાવ્યા: +200 સિક્કા","दोस्त लाए: +200 सिक्के"),0])
		F[x.id]=f
	if F.size()>0 and Prog.trophy("friend"): o.append(["trophy","friend",100])
	for c in M.keys(): if M[c].has("gone"): M.erase(c)
	return o
func quit():
	playing=false
	if ln:
		if host: for c in ln.C.keys(): ln.send(c,{"t":"bye","w":T("હોસ્ટે રૂમ બંધ કર્યો","होस्ट ने रूम बंद किया")})
		var L=ln; ln=null; remove_child(L); m.add_child(L) # half a second more, so that the goodbye really leaves the phone
		m.get_tree().create_timer(.5).timeout.connect(func(): if is_instance_valid(L): L.close())
	queue_free()
