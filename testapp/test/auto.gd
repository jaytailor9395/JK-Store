extends Node
# The phone goes through the whole game by itself: opens every page in three languages, plays every mode, every moment, all weather,
# looks for letters that are cut off, for errors and for places where the game stands still, and keeps a picture of everything.
var o; var on:=false; var now_:=""; var R:=[]; var T:=[]; var i:=0; var stop:=false; var pick_:={}; var bak:={}; var strip:Control; var fr:={"n":0,"t":0,"w":0}; var last:=0; var max_:=0
const G=[["pages","દરેક પાનું, ત્રણેય ભાષા","4 મિનિટ"],["look","દરેક વસ્તુનો ફોટો","1 મિનિટ"],["moment","મોટી એનિમેશન અને સીન","5 મિનિટ"],["sky","વરસાદ, રાત, તહેવાર, જાહેરાત","4 મિનિટ"],["mode","બધી રમત, પૂરી મેચ","10 મિનિટ"],["speed","ઝડપ: ત્રણેય ગ્રાફિક્સ","3 મિનિટ"]]
func _ready():
	DirAccess.make_dir_recursive_absolute(o.D+"a"); var d=o.rd("auto.json"); R=d.get("R",[])
	for g in G: pick_[g[0]]=true
	if d.get("run",false): R.append({"g":"auto","k":d.get("now","?"),"n":d.get("nn","?"),"ok":false,"why":"અહીં ગેમ બંધ થઈ ગઈ","pic":""}); keep(false)
func keep(run_:bool,nn:=""): o.wr("auto.json",{"R":R,"run":run_,"now":now_,"nn":nn})
func sum_()->String: return "હજી ચલાવ્યો નથી" if R.is_empty() else "%d બરાબર, %d ખોટા"%[R.filter(func(q): return q.ok).size(),R.filter(func(q): return not q.ok).size()]
func open():
	var w=o.sheet("ઓટો ટેસ્ટ",o.menu); w.add_child(o.para("શું ચેક કરવું છે એ પસંદ કરો, પછી ફોન ચાર્જમાં મૂકી દો. વચ્ચે અડશો નહીં. તમારો સ્કોર, સિક્કા અને સેટિંગ જેમ છે એમ જ રહેશે.",20)); var f=HFlowContainer.new(); f.add_theme_constant_override("h_separation",8); f.add_theme_constant_override("v_separation",8); w.add_child(f)
	for g in G: var c=o.b("%s  (%s)"%[g[1],g[2]],Callable(),o.OKC if pick_[g[0]] else Color("2c3843"),22); c.pressed.connect(func(): pick_[g[0]]=not pick_[g[0]]; o.tint(c,o.OKC if pick_[g[0]] else Color("2c3843"))); f.add_child(c)
	var s=o.b("શરૂ કરો",start,o.RED,28); s.custom_minimum_size.y=70; w.add_child(s)
	if R.size():
		w.add_child(UI.lab("છેલ્લું પરિણામ: "+sum_(),24,UI.AMB,800))
		for q in R: if not q.ok: w.add_child(o.para("ખોટું  •  %s\n%s"%[q.n,q.why],19,Color("ffb3a6")))
		for q in R: if q.ok and q.get("fps",0)>0 and q.g=="speed": w.add_child(o.para("%s: %s"%[q.n,q.why],19))
# ---------- what is tried
func build():
	T=[]; var M=o.m; var J=o.jump
	if pick_.pages:
		for l in ["gu","hi","en"]:
			for q in pages(): T.append({"g":"pages","k":"%s_%s"%[l,q[0]],"n":"પાનું %s (%s)"%[q[0],l],"f":page_.bind(l,q[1],q[0])})
	if pick_.look:
		for k in o.look.L.size(): T.append({"g":"look","k":"v_"+o.look.L[k].k,"n":"%s: %s"%[o.look.L[k].g,o.look.L[k].n],"f":thing.bind(k)})
	if pick_.moment:
		for q in J.gxs(): T.append({"g":"moment","k":"g_%s_%s"%[q[1],q[2].get("f","")],"n":"એનિમેશન: "+q[0],"f":gx.bind(q)})
		for k in ["scold","push","stare","medical","tapli"]: T.append({"g":"moment","k":"d_"+k,"n":"સીન: "+k,"f":scene.bind(k)})
		for q in J.L().slice(0,11): T.append({"g":"moment","k":"m_%d"%T.size(),"n":"પળ: "+q[1],"f":moment.bind(q[2])})
	if pick_.sky:
		for q in J.L(): if q[0] in ["વરસાદ અને હવામાન","સમય","તહેવાર"]: T.append({"g":"sky","k":"s_%d"%T.size(),"n":q[0]+": "+q[1],"f":moment.bind(q[2])})
		T.append({"g":"sky","k":"ads","n":"જાહેરાત 12 જગ્યાએ","f":ads_})
	if pick_.mode:
		for q in J.modes(): T.append({"g":"mode","k":"x_"+q[0],"n":"રમત: "+q[1],"f":mode_.bind(q[0],q[2])})
	if pick_.speed:
		for g in 3: T.append({"g":"speed","k":"f_%d"%g,"n":"ઝડપ, ગ્રાફિક્સ %s"%["ઓછું","મધ્યમ","ઊંચું"][g],"f":speed.bind(g)})
func start():
	var M=o.m; if M.room: M.leave_room()
	bak=Cfg.d.duplicate(true); R=[]; build(); if max_>0: T=T.slice(0,max_)
	o.close(); o.hidden=true; o.bar.visible=false; on=true; stop=false; i=0; M.soc.process_mode=Node.PROCESS_MODE_DISABLED; if M.soc.mq: M.soc.mq.close(); M.soc.mq.queue_free(); M.soc.mq=null
	Cfg.d.tut=1; Cfg.d.note=false; Cfg.d.realwx=false; Cfg.d.recon=false; Cfg.d.savehl=false; DisplayServer.screen_set_keep_on(true); strip_()
	while i<T.size() and not stop:
		var q=T[i]; now_=q.k; keep(true,q.n); strip.queue_redraw(); var e0=o.err.bad().size(); var n0=o.err.bad().reduce(func(a,e): return a+int(e.n),0); fr={"n":0,"t":0,"w":0}; var why=await q.f.call(); var t=fr.duplicate(); why=str(why) if why!=null else ""
		var n1=o.err.bad().reduce(func(a,e): return a+int(e.n),0)
		if n1>n0: why+=(" • " if why!="" else "")+"એરર: "+(o.err.bad()[-1].t.left(140) if o.err.bad().size()>e0 else "પહેલાં જેવી જ, %d વાર"%(n1-n0))
		var pf=q.k+".jpg"; var im=await o.photo(); im.convert(Image.FORMAT_RGB8); im.resize(800,int(800.0*im.get_height()/im.get_width()),Image.INTERPOLATE_BILINEAR); im.save_jpg(o.D+"a/"+pf,.82)
		var info=q.g=="speed" and not why.begins_with("!"); R.append({"g":q.g,"k":q.k,"n":q.n,"ok":why=="" or info,"why":why,"pic":pf,"fps":snappedf(t.n*1000.0/maxf(1,t.t),.1),"worst":t.w}); i+=1
		await clean()
	await finish()
func clean(): # back to a quiet front page between two tries
	var M=o.m; o.jump.bot_on=false; Engine.time_scale=1.0; if is_instance_valid(M.stats_): M.stats_.close()
	if o.look.on: o.look.end(); o.bar.visible=false
	if M.state in ["match","pause","result","break","sub","ask","ask2","replay","tut","photo"] or M.mv: M.drop_match(); M.clear(); M.home()
	await get_tree().process_frame
func finish():
	var M=o.m; await clean(); Cfg.d.clear(); Cfg.d.merge(bak,true); Txt.lang=Cfg.d.lang; Fest.look=""; await o.jump.sponsor(false); Cfg.save(); M.soc.process_mode=Node.PROCESS_MODE_INHERIT; M.soc.sync(); M.guard.maint={}; M.guard.outside=false; M.soc.top_d={}; M.soc.top_at=-9999.0; on=false; now_=""; keep(false); strip.queue_free(); DisplayServer.screen_set_keep_on(false); o.hidden=false; M.home(); o.bar.visible=true; o.freeze(); open()
func _process(_d):
	var n=o.ms(); var dt=n-last; last=n
	if on and dt<4000: fr.n+=1; fr.t+=dt; fr.w=maxi(fr.w,dt)
func strip_():
	strip=Control.new(); strip.set_anchors_preset(Control.PRESET_FULL_RECT); strip.mouse_filter=Control.MOUSE_FILTER_IGNORE; o.add_child(strip)
	strip.draw.connect(func(): var f=UiFont.f(700); var q=T[mini(i,T.size()-1)]; var W=strip.size.x; strip.draw_rect(Rect2(0,0,W,34),Color(o.INK,.9)); strip.draw_rect(Rect2(0,31,W*float(i)/maxi(1,T.size()),3),o.OKC); strip.draw_string(f,Vector2(16,23),"ઓટો ટેસ્ટ %d/%d   %s   ખોટા: %d"%[i+1,T.size(),q.n,R.filter(func(z): return not z.ok).size()],0,-1,18,Color.WHITE))
	var b=o.b("બંધ કરો",func(): stop=true,o.RED,18); b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); b.custom_minimum_size=Vector2(120,34); b.offset_left=-130; b.offset_right=-10; b.offset_top=0; b.offset_bottom=34; strip.add_child(b)
# ---------- one page: opened, read for cut letters, left with the back key
func pages()->Array:
	var M=o.m; var g=M.pg; var L=[["home",M.home],["modes",g.modes],["setup",M.setup_screen],["mix",g.mix],["gp12",g.gp12],["cup",func(): Prog.new_cup("ko"); g.cup("ko")],["lg",func(): Prog.new_cup("lg"); g.cup("lg")],["beat",g.beat],["drills",g.drills]]
	for k in 4: L.append(["pass%d"%k,func(): g.jkpass(k)])
	for k in 8: L.append(["lk%d"%k,func(): g.locker(k)])
	for k in 5: L.append(["st%d"%k,func(): g.stats(k)])
	for k in 5: L.append(["set%d"%k,func(): M.settings_screen(M.home,k)])
	var C=g.club; L.append_array([["fb",func(): g.feedback(M.home)],["bday",func(): g.bday(M.home)],["room",g.room_page],["intro",func(): C.hub(0)],["noclan",func(): fake(); Social.S().clan={}; C.hub(0)],["clan",func(): fake(); C.hub(0)],["cmore",func(): fake(); C.clan_more()],["member",func(): fake(); C.member(Social.S().cm.values()[1])],["friends",func(): fake(); C.hub(1)],["write",func(): fake(); C.write(Social.S().fr.keys()[0])],["world",func(): fake(); C.hub(2)],["world1",func(): fake(); Social.S().top=true; C.sub=1; C.hub(2)],["world2",func(): fake(); C.sub=2; C.hub(2)],["games",func(): fake(); C.hub(3)],["hist",func(): C.history(0,M.home)],["legal",func(): C.legal(1,M.home)]]); return L
func fake(): # made-up friends, only while the pages are looked at; nothing is sent
	var S=Social.S(); var n=Social.now(); var M=o.m; Cfg.d.uid="aaaaaaaaaaaaaaaa"; Cfg.d.nick="JAY"; S.fc="AB3DEFGHJK"; M.soc.top_at=1e9; S.clan={"c":"QRSTUVWXYZ","own":"aaaaaaaaaaaaaaaa","n":"ગોવિંદ પાર્ક","nt":"આજે સાંજે ૬ વાગે બધા આવજો","e":Cfg.d.emb,"info":{},"iat":1}; S.cm={}; var k=0
	for q in ["JAY","Montu","Asli","Dhruv","Hiren","Neel","Krish"]: var u="aaaaaaaaaaaaaaaa" if k==0 else "b%015d"%k; S.cm[u]={"u":u,"n":q,"lv":3+k,"rp":120*k,"w":Prog.wkey(),"x":900-k*130,"at":n-k*4000,"f":"ZZZZZZZZZ"+"ABCDEFGH"[k]}; k+=1
	S.ct={"aaaaaaaaaaaaaaaa":{"n":"JAY","m":[{"i":"1","a":n-900,"k":"msg","t":"આવો રમવા!"}]},"b000000000000001":{"n":"Montu","m":[{"i":"2","a":n-700,"k":"msg","t":"૧૦ મિનિટ માં આવું"},{"i":"3","a":n-60,"k":"room","t":"H7KQ2"}]}}; S.fr={"MNPQRSTUVW":{"n":"Montu","u":"b1","ok":true,"at":n,"lv":5,"rp":400},"HJKLMNPQRS":{"n":"","u":"","ok":false,"at":0,"lv":1,"rp":0}}; S.req=[{"f":"ZZZZZZZZZZ","n":"Harshil","u":"b2","a":n}]; S["in"]=[{"f":"MNPQRSTUVW","n":"Montu","a":n-5000,"k":"msg","t":"કાલે મેચ છે?"}]
	var t=[]; for z in 12: t.append(["aaaaaaaaaaaaaaaa" if z==3 else "c%d"%z,["Montu","Rahul","સુરત નો વાઘ","JAY","Neel","Pratik","Sunny"][z%7],2600-z*170,30-z*2,900-z*60,["ગોવિંદ પાર્ક","","સનરાઇઝ"][z%3]])
	M.soc.top_d={"at":n-1500,"count":146,"top":t,"best":t,"clans":[["x","સનરાઇઝ",9200,8],["y","અમરોલી",4000,5]]}
func page_(l:String,c:Callable,k:String)->String:
	var M=o.m; Cfg.d.lang=l; Txt.lang=l; c.call(); await o.jump.wait(.55); var why=""; var C=cuts(M.scr) if M.scr else []; if C.size(): why="કપાયેલું લખાણ: "+" | ".join(C.slice(0,4))
	if M.scr==null or M.scr.get_child_count()==0: why+=" પાનું ખાલી છે"
	if k!="home" and l=="gu": # the phone's back key must bring us home, step by step
		var n=0
		while M.state!="home" and n<8: M._notification(NOTIFICATION_WM_GO_BACK_REQUEST); n+=1; await o.jump.wait(.12)
		if M.state!="home": why+=" પાછા બટનથી હોમ પર નથી આવતું"
		c.call(); await o.jump.wait(.3)
	return why
static func cuts(top:Node)->Array: # letters that do not fit in their box or that run off the screen
	var W=top.get_viewport_rect().size.x; var out=[]
	for c in top.find_children("*","Control",true,false):
		if not c.is_visible_in_tree() or not (c is Label or c is Button): continue
		var t=str(c.text); if t.strip_edges()=="": continue
		var f=c.get_theme_font("font"); var z=c.get_theme_font_size("font_size"); var r=c.get_global_rect(); var need=0.0
		for q in t.split("\n"): need=maxf(need,f.get_string_size(q,0,-1,z).x)
		var room_=r.size.x/c.get_global_transform().get_scale().x; if c is Button: var s=c.get_theme_stylebox("normal"); room_-=s.content_margin_left+s.content_margin_right if s and s.content_margin_left>0 else 0.0
		var wrap=c is Label and c.autowrap_mode!=TextServer.AUTOWRAP_OFF or c is Button and c.autowrap_mode!=TextServer.AUTOWRAP_OFF; var inside=false; var p=c.get_parent()
		while p and p!=top:
			if p is ScrollContainer and p.horizontal_scroll_mode!=ScrollContainer.SCROLL_MODE_DISABLED: inside=true
			p=p.get_parent()
		if not wrap and need>room_+2.5 and (c.clip_text or c.text_overrun_behavior!=TextServer.OVERRUN_NO_TRIMMING): out.append(t.left(40))
		elif not inside and (r.end.x>W+3 or r.position.x<-3) and r.size.x>4: out.append(t.left(40)+" (સ્ક્રીનની બહાર)")
	return out
# ---------- the rest
func thing(k:int)->String:
	if not o.look.on: o.look.begin(k)
	else: o.look.i=k; o.look.show_()
	await o.jump.wait(.3); return ""
func gx(q:Array)->String:
	var M=o.m; var J=o.jump
	if not await J.game(): return "મેચ શરૂ ન થઈ"
	await J.dead(); J.bot_on=false; var d=q[2].duplicate(true); d["k"]=q[1]; M.hud.gx.q.clear(); M.hud.gx.start(d); await J.wait(1.0); return "" if M.hud.gx.busy() else "એનિમેશન ન આવી"
func scene(k:String)->String: await o.jump.drama(k); await o.jump.wait(1.6); return "" if o.m.mv and o.m.mv.drama.on else "સીન શરૂ ન થયો"
func moment(c:Callable)->String:
	var a=[false]; run_(c,a); var t=o.ms()
	while not a[0] and o.ms()-t<120000: await get_tree().process_frame
	await o.jump.wait(2.4); return "" if a[0] else "2 મિનિટમાં ત્યાં ન પહોંચાયું"
func run_(c:Callable,a:Array): await c.call(); a[0]=true
func ads_()->String: await o.jump.sponsor(); await o.jump.game(); await o.jump.rally(2); await o.jump.wait(1.0); o.jump.bot_on=false; return "" if o.m.ads.real.size()==1 else "સ્પોન્સર ન દેખાયો"
func mode_(k:String,c:Callable)->String: # played to its end by the bot, twice as fast
	var M=o.m; var J=o.jump; Cfg.d.pts=5; Cfg.d.best=0; Cfg.d.lev=0; Cfg.d.rep=false; c.call(); await get_tree().process_frame
	if M.sim and not M.drill: M.sim.target=mini(M.sim.target,5); if M.clock>40.0: M.clock=40.0
	J.bot_on=true; Engine.time_scale=2.0; var t0=o.ms(); var seen=""; var at=t0; var long=60000 if k=="casual" else 200000
	while o.ms()-t0<long and not stop:
		if M.state=="result" or M.drill and M.drill.card: await J.wait(.8); return ""
		var s="%s %s %s %s"%[M.state,M.sim.ph,M.sim.score,M.sim.rally_len] if M.sim else M.state
		if s!=seen: seen=s; at=o.ms()
		elif o.ms()-at>25000 and not M.drill: return "અટકી ગયું: "+s
		await get_tree().process_frame
	return "" if k=="casual" or stop else "200 સેકન્ડમાં પૂરું ન થયું: "+seen
func speed(g:int)->String:
	var M=o.m; M.drop_match(); M.home(); Cfg.d.gfx=g; Cfg.d.down=0; M.regfx(); await M.world.built; await o.jump.wait(1.5); M.start_match({"mode":"watch","watch":true,"quick":true,"rank":false}); await o.jump.until(func(): return o.jump.ph([Sim.RALLY]),15.0); fr={"n":0,"t":0,"w":0}; var s0=M.scale3d; await o.jump.wait(40.0); var f=fr.n*1000.0/maxf(1,fr.t); var s="%.0f fps, સૌથી લાંબો ફ્રેમ %d ms, ચિત્ર %d%% થી %d%%, ખરેખર ગ્રાફિક્સ %d"%[f,fr.w,int(s0*100),int(M.scale3d*100),M.world.quality]
	return s if f>=45.0 else "! ધીમું: "+s
