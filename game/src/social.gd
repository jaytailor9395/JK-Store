class_name Social extends Node
# Friends' messages, the clan and the world list without a server of our own.
# Everything is a small locked letter left on free public brokers: only someone with the friend code or clan code can open it.
# A name goes on the open world list only when the player asks for it.
signal changed
var m; var mq:Mqtt; var rest:=0.0; var dirty:={}; var push_t:=0.0; var up_t:=0.0; var top_d:={}; var top_at:=-9999.0; var top_busy:=false; var th:Thread; var other:=[]
var top_t:="jkvb1/top/"
const A32="ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const START={"fc":"","fr":{},"req":[],"in":[],"out":{},"seen":[],"unread":0,"clan":{},"cm":{},"ct":{},"cread":0,"mute":[],"top":false,"topclan":true,"last":0,"say":[],"cgot":[]}
const CHEST=[[800,60],[2500,120],[6000,250]] # clan XP in one week -> coins for each member who played
static func S()->Dictionary:
	var s=Cfg.d.soc
	for k in START:
		if not s.has(k): s[k]=START[k].duplicate(true) if START[k] is Dictionary or START[k] is Array else START[k]
	return s
static func now()->int: return int(Time.get_unix_time_from_system()+Prog.skew)
static func rnd(n:int)->String:
	var b=Crypto.new().generate_random_bytes(n); var o=""
	for i in n: o+=A32[b[i]%32]
	return o
static func fix(c:String)->String:
	# a typed or pasted code
	var r=RegEx.new(); r.compile("[A-HJ-NP-Z2-9]{10}"); var q=r.search(c.to_upper().replace("-","").replace(" ","")); return q.get_string() if q else ""
static func show_code(c:String)->String: return c.substr(0,5)+"-"+c.substr(5)
# ---------- locking
static func sha(t:String)->PackedByteArray: var h=HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(t.to_utf8_buffer()); return h.finish()
static func topic(c:String)->String: return sha("jkvb-t1"+c).slice(0,10).hex_encode()
static func lock(c:String,d:Dictionary)->PackedByteArray:
	var b=JSON.stringify(d).to_utf8_buffer(); var p=16-b.size()%16
	for i in p: b.append(p)
	var iv=Crypto.new().generate_random_bytes(16); var a=AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT,sha("jkvb-k1"+c),iv); var o=iv.duplicate(); o.append_array(a.update(b)); a.finish(); o.append_array(Crypto.new().hmac_digest(HashingContext.HASH_SHA256,sha("jkvb-m1"+c),o).slice(0,16)); return o
static func unlock(c:String,o:PackedByteArray)->Dictionary:
	if o.size()<48 or o.size()>20000 or o.size()%16: return {}
	var b=o.slice(0,-16); var cr=Crypto.new()
	if not cr.constant_time_compare(cr.hmac_digest(HashingContext.HASH_SHA256,sha("jkvb-m1"+c),b).slice(0,16),o.slice(-16)): return {}
	var a=AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT,sha("jkvb-k1"+c),b.slice(0,16)); var t=a.update(b.slice(16)); a.finish(); var p=t[-1]
	if p<1 or p>16: return {}
	var j=JSON.parse_string(t.slice(0,-p).get_string_from_utf8()); return j if j is Dictionary else {}
# ---------- who I am: a key made on this phone; my id is its fingerprint
func ready_me()->bool: return Cfg.d.uid!=""
func make_me(cb:Callable):
	if ready_me(): cb.call(); return
	if th: return
	th=Thread.new(); th.start(func(): var k=Crypto.new().generate_rsa(2048); _made.call_deferred(k.save_to_string(false),k.save_to_string(true),cb))
func _made(priv:String,pub:String,cb:Callable):
	th.wait_to_finish(); th=null; Cfg.d.key=priv; Cfg.d.uid=sha(pub).hex_encode().substr(0,16); S().fc=rnd(10); Cfg.save(); sub_all(); cb.call()
func new_fc():
	# a fresh friend code: the old one stops working, friends are told
	var s=S(); wipe(in_t(s.fc)); s.fc=rnd(10)
	for f in s.fr: send(f,"add","")
	sub_all(); sync(); Cfg.save()
static func pub_of(priv:String)->String: var k=CryptoKey.new(); return k.save_to_string(true) if k.load_from_string(priv,false)==OK else ""
static func seal(t:String)->String: var k=CryptoKey.new(); k.load_from_string(Cfg.d.key,false); return Marshalls.raw_to_base64(Crypto.new().sign(HashingContext.HASH_SHA256,sha(t),k))
static func signed(t:String,s:String,pub:String)->bool: var k=CryptoKey.new(); return k.load_from_string(pub,true)==OK and Crypto.new().verify(HashingContext.HASH_SHA256,sha(t),Marshalls.base64_to_raw(s),k)
static func nm()->String: return Cfg.d.nick if Cfg.d.nick!="" else GD.HOME[int(Cfg.d.me)][0]
static func cut(v,n:int)->String: return str(v).strip_edges().replace("\n"," ").substr(0,n)
# ---------- the road
func in_t(fc:String)->String: return "jkvb1/in/"+topic(fc)
func cl_t()->String: return "jkvb1/c/"+topic(S().clan.c)
func wanted()->bool: var s=S(); return ready_me() and (s.fc!="" or s.clan.has("c") or s.top)
func sub_all():
	if mq==null: return
	var s=S(); var L=[]
	if s.fc!="": L.append(in_t(s.fc)+"/+")
	if s.clan.has("c"): L.append(cl_t()+"/+/+")
	for t in mq.subs.duplicate(): if not t in L: mq.unsub(t)
	for t in L: if not t in mq.subs: mq.sub(t)
func wipe(t:String): if mq: mq.pub(t,PackedByteArray(),-1,true)
func _ready():
	if OS.has_environment("MQ"): Mqtt.HOSTS=[OS.get_environment("MQ")]
	elif OS.has_feature("emu") or OS.has_feature("editor"): top_t="jkvb1/trial/" # test runs never reach the real world list
	var s=S(); var t=Phone.mailed() # what the background check has already announced
	for i in t.split(",",false): if not i in s.say: s.say.append(i)
	while s.say.size()>300: s.say.pop_front()
	other=Phone.others()
func _process(dt:float):
	var busy=m.state in ["match","tut","load","pause","break","sub","vault","reel","photo"]
	if busy or not wanted():
		rest+=dt
		if mq and rest>4.0: mq.close(); mq.queue_free(); mq=null
		return
	rest=0.0
	if mq==null: mq=Mqtt.new(); add_child(mq); mq.got.connect(on_got); sub_all(); mq.open(); up_t=0.0; for k in ["in","clan","top"]: dirty[k]=true
	if mq.up<1: up_t=0.0; return
	up_t+=dt; push_t-=dt
	if up_t>2.6 and push_t<=0.0 and not dirty.is_empty(): push_t=1.2; push()
func push():
	var s=S(); var d=dirty; dirty={}
	if d.has("in"):
		for f in s.out.keys():
			var L=s.out[f].filter(func(x): return now()-int(x.a)<172800); s.out[f]=L; var t=in_t(f)+"/"+topic(s.fc)
			if L.is_empty(): s.out.erase(f); wipe(t)
			else: mq.pub(t,lock(f,{"u":Cfg.d.uid,"n":cut(nm(),14),"f":s.fc,"lv":Prog.level(),"rp":int(Prog.P().rp),"m":L}),-1,true)
	if d.has("clan") and s.clan.has("c"):
		var c=s.clan; var t=cl_t(); var me={"u":Cfg.d.uid,"n":cut(nm(),14),"lv":Prog.level(),"rp":int(Prog.P().rp),"w":Prog.wkey(),"x":Prog.wxp(),"at":now(),"f":s.fc}; s.cm[Cfg.d.uid]=me; mq.pub(t+"/m/"+Cfg.d.uid,lock(c.c,me),-1,true)
		if c.has("info"): mq.pub(t+"/i/0",lock(c.c,c.info),-1,true)
		if s.ct.has(Cfg.d.uid): mq.pub(t+"/t/"+Cfg.d.uid,lock(c.c,{"u":Cfg.d.uid,"n":cut(nm(),14),"m":s.ct[Cfg.d.uid].m}),-1,true)
	if d.has("top"):
		if s.top: mq.pub(top_t+Cfg.d.uid,letter({}),-1,true)
		elif int(s.last)>0: mq.pub(top_t+Cfg.d.uid,letter({"del":true}),-1,true)
		if s.top: s.last=now()
	Cfg.save()
func letter(x:Dictionary)->PackedByteArray:
	# signed, not locked: this one is for everybody
	var s=S(); var p=Prog.P(); var d={"at":now()}
	if x.is_empty():
		d.merge({"n":cut(nm(),14),"rp":int(p.rp),"xp":int(p.xp),"m":int(p.life.get("play",0)),"w":int(p.life.get("win",0)),"wx":Prog.wxp(),"wk":Prog.wkey()})
		if s.topclan and s.clan.has("n"): d["c"]=sha("jkvb-w1"+s.clan.c).slice(0,6).hex_encode(); d["cn"]=cut(s.clan.n,14)
	else: d.merge(x)
	var t=JSON.stringify(d); return JSON.stringify({"d":t,"s":seal(t),"k":pub_of(Cfg.d.key)}).to_utf8_buffer()
func touch(k:String): dirty[k]=true; push_t=minf(push_t,.25)
func sync():
	# for the check that runs while the game is closed
	var s=S(); var no={}
	for u in s.mute: no[u]=1
	Phone.mail({"on":Cfg.d.note and ready_me() and (s.fr.size()>0 or s.req.size()>0 or s.clan.has("c") or s.fc!=""),"u":Cfg.d.uid,"fc":s.fc,"cc":s.clan.get("c",""),"cn":s.clan.get("n",""),"seen":",".join(s.seen.slice(-120)),"no":no,"w":{"room":Txt.p("રૂમ માં બોલાવે છે:","रूम में बुला रहा है:"),"add":Txt.p("તમને મિત્ર બનાવવા માગે છે","आपको दोस्त बनाना चाहता है"),"ok":Txt.p("હવે તમારા મિત્ર છે","अब आपका दोस्त है")}})
# ---------- letters coming in
func on_got(t:String,raw:PackedByteArray,_b:int):
	if raw.is_empty(): return
	var s=S(); var p=t.split("/")
	if p.size()==4 and p[1]=="in" and p[2]==topic(s.fc): got_in(p[3],unlock(s.fc,raw)); wipe(t)
	elif p.size()==5 and p[1]=="c" and s.clan.has("c") and p[2]==topic(s.clan.c): got_clan(p[3],p[4],unlock(s.clan.c,raw))
func got_in(from:String,d:Dictionary):
	var s=S(); var f=str(d.get("f","")); if d.is_empty() or fix(f)!=f or topic(f)!=from or not d.get("m") is Array: return
	var u=cut(d.get("u",""),16); if u in s.mute or u==Cfg.d.uid: return
	var n=cut(d.get("n","?"),14); var ch=false
	for k in s.fr.keys(): if s.fr[k].get("u","")==u and u!="" and k!=f: s.fr[f]=s.fr[k]; s.fr.erase(k); ch=true # they changed their code
	if s.fr.has(f): var q=s.fr[f]; q.n=n; q.u=u; q.lv=int(d.get("lv",1)); q.rp=int(d.get("rp",0)); q.at=now(); ch=true
	for x in d.m.slice(0,20):
		if not x is Dictionary: continue
		var i=cut(x.get("i",""),24); var k=str(x.get("k","")); var a=int(x.get("a",0))
		if i=="" or i in s.seen: continue
		s.seen.append(i); ch=true; if s.seen.size()>300: s.seen.pop_front()
		if absi(now()-a)>259200: continue
		match k:
			"add":
				if s.fr.has(f): send(f,"ok","")
				elif not s.req.any(func(r): return r.f==f): s.req.append({"f":f,"n":n,"u":u,"a":a}); s.req=s.req.slice(-20); s.unread=int(s.unread)+1; say_(Txt.p("%s તમને મિત્ર બનાવવા માગે છે","%s आपको दोस्त बनाना चाहता है")%n)
			"ok": if s.fr.has(f): s.fr[f].ok=true; say_(Txt.p("%s હવે તમારા મિત્ર છે","%s अब आपका दोस्त है")%n)
			"msg","room":
				if not s.fr.has(f): continue
				var tx=cut(x.get("t",""),90); if k=="room" and (tx.length()!=5 or now()-a>2700): continue
				s["in"].push_front({"f":f,"n":n,"a":a,"k":k,"t":tx}); if s["in"].size()>60: s["in"].resize(60)
				s.unread=int(s.unread)+1; if k=="room": m.pg.club.called(n,tx)
				else: say_("%s: %s"%[n,tx])
	if ch: Cfg.save(); sync(); changed.emit()
func say_(t:String): if m.state in ["home","page","setup","team","lobby"]: m.pg.note(t); m.sfx.click()
func got_clan(k:String,id:String,d:Dictionary):
	var s=S(); if d.is_empty(): return
	match k:
		"i": take_info(d)
		"m":
			if str(d.get("u",""))!=id or id==Cfg.d.uid: return
			if s.cm.has(id) and int(s.cm[id].get("at",0))>int(d.get("at",0)): return
			if d.get("gone",false): s.cm.erase(id); s.ct.erase(id)
			elif s.cm.size()<40 or s.cm.has(id): s.cm[id]={"u":id,"n":cut(d.get("n","?"),14),"lv":int(d.get("lv",1)),"rp":int(d.get("rp",0)),"w":str(d.get("w","")),"x":clampi(int(d.get("x",0)),0,100000),"at":int(d.get("at",0)),"f":fix(str(d.get("f","")))}
			changed.emit()
		"t":
			if str(d.get("u",""))!=id or id==Cfg.d.uid or not d.get("m") is Array: return
			var L=[]; var new=0; var old=s.ct.get(id,{"m":[]}).m.map(func(x): return x.i); var last={}
			for x in d.m.slice(-10):
				if x is Dictionary and x.has("i"): var y={"i":cut(x.i,24),"a":int(x.get("a",0)),"k":"room" if x.get("k","")=="room" else "msg","t":cut(x.get("t",""),90)}; L.append(y); if not y.i in old: new+=1; last=y
				if x is Dictionary and x.has("i") and not str(x.i) in s.seen: s.seen.append(cut(x.i,24))
			while s.seen.size()>300: s.seen.pop_front()
			s.ct[id]={"n":cut(d.get("n","?"),14),"m":L}
			if new and not id in s.mute and now()-int(last.a)<3600:
				if last.k=="room": m.pg.club.called(s.ct[id].n,last.t)
				else: say_("%s: %s"%[s.ct[id].n,last.t])
			if new: Cfg.save(); sync()
			changed.emit()
func take_info(d:Dictionary):
	# the clan's card is signed by the one who made the clan
	var s=S(); var c=s.clan; if not d.has("d") or not signed(str(d.d),str(d.get("s","")),str(d.get("k",""))): return
	var own=sha(str(d.k)).hex_encode().substr(0,16); var j=JSON.parse_string(str(d.d)); if not j is Dictionary or c.has("own") and c.own!=own or c.has("info") and int(j.get("at",0))<=int(c.get("iat",0)): return
	c.own=own; c.info={"d":str(d.d),"s":str(d.s),"k":str(d.k)}; c.iat=int(j.get("at",0)); c.n=cut(j.get("n","Clan"),14); c.nt=cut(j.get("nt",""),90); c.out=j.get("out",[]) if j.get("out") is Array else []; c.e=j.e if j.get("e") is Dictionary and j.e.has_all(["sh","sy","c1","c2"]) else {}; dirty["clan"]=true; Cfg.save(); sync(); changed.emit()
# ---------- what the player does
func send(f:String,k:String,t:String):
	var s=S(); var L=s.out.get(f,[]); if L.size()>=8: L=L.slice(-7)
	L.append({"i":rnd(9),"a":now(),"k":k,"t":cut(t,90)}); s.out[f]=L; Cfg.save(); touch("in")
func add(f:String,n:="")->String:
	var s=S(); f=fix(f); if f=="": return Txt.p("કોડ ૧૦ અક્ષર નો હોય","कोड 10 अक्षर का होता है")
	if f==s.fc: return Txt.p("આ તો તમારો જ કોડ છે","यह तो आपका ही कोड है")
	if s.fr.has(f): return Txt.p("એ પહેલેથી મિત્ર છે","वह पहले से दोस्त है")
	if s.fr.size()>=60: return Txt.p("૬૦ મિત્રો થઈ ગયા","60 दोस्त हो गए")
	var was=s.req.filter(func(r): return r.f==f); s.req=s.req.filter(func(r): return r.f!=f); s.fr[f]={"n":was[0].n if was.size() else n,"u":was[0].u if was.size() else "","ok":was.size()>0,"at":0,"lv":1,"rp":0}; send(f,"ok" if was.size() else "add",""); sync(); changed.emit(); return ""
func drop(f:String,block:=false):
	var s=S(); var u=str(s.fr[f].get("u","")) if s.fr.has(f) else ""; for r in s.req: if r.f==f: u=r.u
	if block and u!="" and not u in s.mute: s.mute.append(u)
	s.fr.erase(f); s.out.erase(f); s.req=s.req.filter(func(r): return r.f!=f); s["in"]=s["in"].filter(func(x): return x.f!=f); wipe(in_t(f)+"/"+topic(s.fc)); Cfg.save(); sync(); changed.emit()
func clan_new(n:String):
	var s=S(); s.clan={"c":rnd(10),"own":Cfg.d.uid}; s.cm={}; s.ct={}; clan_edit({"n":cut(n,14),"nt":"","out":[],"e":Cfg.d.emb}); sub_all(); touch("clan")
func clan_edit(x:Dictionary):
	var c=S().clan; var d={"n":c.get("n",""),"nt":c.get("nt",""),"out":c.get("out",[]),"e":c.get("e",{}),"at":now()}; d.merge(x,true); d.at=maxi(now(),int(c.get("iat",0))+1); var t=JSON.stringify(d); take_info({"d":t,"s":seal(t),"k":pub_of(Cfg.d.key)}); touch("clan")
func clan_join(c:String)->String:
	c=fix(c); if c=="": return Txt.p("કોડ ૧૦ અક્ષર નો હોય","कोड 10 अक्षर का होता है")
	if S().clan.get("c","")==c: return Txt.p("આ ક્લાન માં જ છો","इसी क्लान में हो")
	if S().clan.has("c"): clan_leave()
	var s=S(); s.clan={"c":c,"at":now()}; s.cm={}; s.ct={}; sub_all(); touch("clan"); Cfg.save(); sync(); return ""
func clan_leave():
	var s=S(); if not s.clan.has("c"): return
	if mq: var t=cl_t(); mq.pub(t+"/m/"+Cfg.d.uid,lock(s.clan.c,{"u":Cfg.d.uid,"gone":true,"at":now()}),-1,true); wipe(t+"/t/"+Cfg.d.uid)
	s.clan={}; s.cm={}; s.ct={}; sub_all(); Cfg.save(); sync(); if s.top: touch("top")
	changed.emit()
func clan_say(t:String,k:="msg"):
	t=cut(t,90); if t=="": return
	var s=S(); var q=s.ct.get(Cfg.d.uid,{"n":"","m":[]}); q.n=nm(); q.m.append({"i":rnd(9),"a":now(),"k":k,"t":t}); q.m=q.m.slice(-10); s.ct[Cfg.d.uid]=q; Cfg.save(); touch("clan"); changed.emit()
func members()->Array:
	var s=S(); var o=s.cm.values().filter(func(x): return not x.u in s.clan.get("out",[]) and (x.u==Cfg.d.uid or now()-int(x.at)<30*86400)); o.sort_custom(func(a,b): return wk(a)>wk(b) or wk(a)==wk(b) and int(a.rp)>int(b.rp)); return o
static func wk(x:Dictionary)->int: return Prog.wxp() if x.u==Cfg.d.uid else int(x.x) if str(x.w)==Prog.wkey() else 0
func clan_xp()->int:
	var n=0; for x in members(): n+=wk(x)
	return n
func chat()->Array:
	var s=S(); var o=[]
	for u in s.ct:
		if u in s.mute or u in s.clan.get("out",[]): continue
		for x in s.ct[u].m: if now()-int(x.a)<14*86400: o.append({"u":u,"n":s.ct[u].n,"a":int(x.a),"k":x.get("k","msg"),"t":x.t})
	o.sort_custom(func(a,b): return a.a<b.a); return o.slice(-40)
func chests()->Array:
	# hand over the clan's weekly boxes, once each
	var s=S(); var o=[]; if not s.clan.has("c") or Prog.wxp()<=0: return o
	var x=clan_xp(); var got=s.cgot
	for i in CHEST.size(): var k="%s_%d"%[Prog.wkey(),i]; if x>=CHEST[i][0] and not k in got: got.append(k); Prog.P().coins+=CHEST[i][1]; o.append(CHEST[i][1])
	s.cgot=got.slice(-12); if o.size(): Cfg.save()
	return o
func set_top(on:bool): S().top=on; touch("top"); Cfg.save(); changed.emit()
func load_top():
	# the list a small robot makes every hour
	if top_busy or Time.get_ticks_msec()/1000.0-top_at<240.0: return
	top_busy=true; var r=HTTPRequest.new(); r.timeout=12.0; add_child(r); r.request_completed.connect(func(res,code,_h,body):
		r.queue_free(); top_busy=false; top_at=Time.get_ticks_msec()/1000.0; var j=JSON.parse_string(body.get_string_from_utf8()) if res==0 and code==200 else null
		if j is Dictionary: top_d=j
		changed.emit())
	r.request(OS.get_environment("TOP") if OS.has_environment("TOP") else "https://raw.githubusercontent.com/jaytailor9395/JK-Store/live/volleyball/top.json")
func unread()->int:
	# number on the front page
	var s=S(); var n=int(s.unread)
	if s.clan.has("c"): for x in chat(): if x.u!=Cfg.d.uid and x.a>int(s.cread): n+=1
	return n
# ---------- the other JK games on this phone: what is played there counts here too
const JKG={"com.jk.cricket":["JK Cricket","ball_cricket","ક્રિકેટ બોલ","क्रिकेट बॉल"],"com.jk.ludo":["JK Ludo","kit_ludo","લુડો ની જર્સી","लूडो की जर्सी"],"com.jk.cargame":["JK Car Game","trail_car","ગાડી ની લાઈટ","गाड़ी की लाइट"]}
func gift(p:String)->bool:
	var g=Prog.P().jkg; if p in g: return false
	g.append(p); Prog.P().items.append(JKG[p][1]); Prog.P().coins+=200; Cfg.save(); return true
func card():
	# our own card: JK Store shows it in the profile, the other JK games may read it
	var p=Prog.P(); var t=Prog.TIERS[Prog.tier()]; var L=p.life; Phone.card({"v":1,"pkg":"com.jk.volleyball","game":"JK Volleyball","at":now(),"level":Prog.level(),"xp":int(p.xp),"next":Prog.need(Prog.level()+1),"rank":t[0],"color":t[2],"points":int(p.rp),"coins":int(p.coins),"play":int(L.get("play",0)),"win":int(L.get("win",0)),"streak":int(p.streak),"trophies":p.tro.size(),"stats":[["smash",int(L.get("kill",0))],["block",int(L.get("block",0))],["ace",int(L.get("ace",0))],["dig",int(L.get("dig",0))]],"hist":Cfg.d.hist.slice(0,20).map(func(h): return {"d":h.d,"t":h.t,"a":h.a,"b":h.b,"s":"  ".join(h.s.map(func(q): return "%d-%d"%[int(q[0]),int(q[1])])),"w":bool(h.w),"x":int(h.get("x",0)),"hero":h.get("hero","")})})
