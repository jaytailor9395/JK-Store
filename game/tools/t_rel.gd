extends "res://tools/apptest.gd"
# Records trailer and reels from the real game. args: w|t (wide or tall) then scene names. PREV=1: only a few still pictures of each scene.
var A; var tall:=false; var L:=[]; var i:=-1; var f:=0; var f0:=0; var cam:Camera3D; var cap:Cap; var prev:=false; var phase:=0; var ph0:=0; var D; var S; var look:=Vector3.ZERO
const LEN={"gate":165,"feel":165,"water":185,"views":180,"break":120,"net":105,"film":105,"open":150,"home":165,"rally":195,"voices":225,"scold":180,"medical":165,"review":135,"crew":108,"sponsor":120,"fest":150,"share":105,"end":105}
class Cap extends Control: # a slanted plate with big words, and a line under it
	var a:=""; var b:=""; var t:=0.0; var top:=false; var out_:=99.0; var mid:=false; var who:=""
	func set_(x:String,y:="",tp:=false,md:=false,w:=""): a=x; b=y; t=0.0; top=tp; out_=99.0; mid=md; who=w
	func _process(d:float): t+=d; queue_redraw()
	func _draw():
		if a=="": return
		var W=size.x; var u=minf(W,size.y)/720.0; var f=UiFont.f(800); var z=int((58 if not mid else 92)*u); var mw=W*.90-40*u
		while f.get_string_size(a,0,-1,z).x>mw: z-=1
		var k=1.0-pow(1.0-clampf(t/.30,0,1),3.0); var o=clampf((out_-t)/.22,0,1); var w=f.get_string_size(a,0,-1,z).x+64*u; var h=z*1.34; var y=(size.y*.13 if top else size.y*.44 if mid else size.y-(150.0*u if size.x>size.y else size.y*.17)); var c=Vector2(W*.5-(1.0-k)*W*.5,y); var s=h*.20
		draw_colored_polygon(PackedVector2Array([c+Vector2(-w*.5+s,-h*.5),c+Vector2(w*.5+s,-h*.5),c+Vector2(w*.5-s,h*.5),c+Vector2(-w*.5-s,h*.5)]),Color(Color("0e7c86") if who=="" else Color("c8321a"),.94*o)); draw_colored_polygon(PackedVector2Array([c+Vector2(-w*.5+s-16*u,-h*.5),c+Vector2(-w*.5+s-4*u,-h*.5),c+Vector2(-w*.5-s-4*u,h*.5),c+Vector2(-w*.5-s-16*u,h*.5)]),Color(Color("f5a524"),o)); draw_string(f,c+Vector2(-w*.5+32*u,z*.36),a,0,-1,z,Color(1,1,1,o))
		if b!="":
			var z2=int((31 if not mid else 42)*u)
			while f.get_string_size(b,0,-1,z2).x>mw: z2-=1
			var w2=f.get_string_size(b,0,-1,z2).x+36*u; var c2=Vector2(W*.5+(1.0-clampf((t-.12)/.3,0,1))*W*.6,y+h*.5+z2*.95); draw_rect(Rect2(c2.x-w2*.5,c2.y-z2*.78,w2,z2*1.5),Color(.02,.07,.09,.84*o)); draw_string(f,c2+Vector2(-w2*.5+18*u,z2*.34),b,0,-1,z2,Color(Color("ffd68a"),o))
		if who!="":
			var z3=int(34*u); var w3=f.get_string_size(who,0,-1,z3).x+30*u; var c3=c+Vector2(-w*.5+w3*.5,-h*.5-z3*.85); draw_rect(Rect2(c3.x-w3*.5,c3.y-z3*.8,w3,z3*1.5),Color(Color("f5a524"),o)); draw_string(f,c3+Vector2(-w3*.5+15*u,z3*.34),who,0,-1,z3,Color(Color("0d1b26"),o))
func _init():
	super(); A=OS.get_cmdline_user_args(); tall=A[0]=="t"; L=Array(A.slice(1)); limit=1<<30; prev=OS.has_environment("PREV"); root.size=Vector2i(720,1280) if tall else Vector2i(1280,720); root.disable_3d=true; seed(4)
func cc(p:Vector3,l:Vector3,fv:float): cam.make_current(); cam.fov=fv*(1.0 if not tall else 1.42); cam.look_at_from_position(p,l)
func lp(a:Vector3,b:Vector3)->Vector3: var u=clampf(float(f)/LEN[L[i]],0,1); return a.lerp(b,u*u*(3.0-2.0*u))
func match_(o:={}): Cfg.d.masti=0; Cfg.d.medi=false; auto=true; human_q=.012; var q={"quick":true,"opp":1}; q.merge(o); m.start_match(q); m.mv.drama.used={"x":1}; S=m.sim; D=m.mv.drama
func hide():
	if m.hud:
		m.hud.visible=false
		if m.hud.wall: m.hud.wall.visible=false
func begin(n:String): # get ready without drawing; true when the scene can start
	match n:
		"open": return true
		_: return ready(n)
func ready(n:String)->bool:
	if phase==0:
		phase=1; ph0=fr; Fest.look=""
		if n in ["rally","scold","medical","review","voices","feel","water","views","break","net","film"]:
			if m.mv==null or m.state!="match": match_({"wx":1,"time":3 if n!="rally" else 3})
			else: S=m.sim; D=m.mv.drama
			if m.hud:
				m.hud.visible=true
				if m.hud.wall: m.hud.wall.visible=true
		elif n in ["home","crew","sponsor","fest","gate"]:
			if m.mv: m.leave()
			m.world.apply_time({"fest":17.0}.get(n,17.3)); m.world.set_weather(1); m.home(); m.hub.opening=false; m.hub.u=0.0; m.hub.goal=0; m.hub.fill(); m.fly=-1.0; m.show_n.visible=n=="home"; m.hub_n.visible=n=="home"
		return false
	if fr-ph0<20: return false
	match n:
		"feel","views","film": return S.ph==Sim.RALLY and S.rally_len>=2 or fr-ph0>3000
		"water","break","net":
			if S.ph==Sim.DEAD and S.t-S.ph_t>.4 and not D.on: m.mv.want_rep=false; m.mv.stop_replay(); return true
			return fr-ph0>6000
		"rally": return S.ph==Sim.RALLY and S.rally_len>=2 and S.last_team==1 or fr-ph0>3000
		"scold","medical": 
			if S.ph==Sim.DEAD and S.t-S.ph_t>.5 and not D.on and S.sets[0]+S.sets[1]==0 and S.score[0]<14: m.mv.want_rep=false; m.mv.stop_replay(); return true
			return false
		"review": 
			if S.ph==Sim.DEAD and S.t-S.ph_t>.8 and S.last_call.get("type","")=="line" and absf(S.last_call.m)<.6 and not S.last_call.has("used"): m.mv.want_rep=false; m.mv.stop_replay(); S.review(0,"line"); return true
			return fr-ph0>9000
		"voices": return S.ph in [Sim.DEAD,Sim.SETUP]
	return true
func on(n:int)->bool: return f==n
func back_()->int: # the player furthest from the net, so that nothing stands before his face
	var o=S.on[0][0]
	for q in S.on[0]: if absf(S.pl[q].pos.y)>absf(S.pl[o].pos.y): o=q
	return o
func play(k:String,st:String):
	var a=Say.get_(st+"/"+k)
	if a: m.sfx.play_(m.sfx.talk,a,1.0,1.0)
func scene(n:String):
	var P=m.sfx.say
	match n:
		"open":
			if on(0): m.spl.goal=1.0; m.spl.k=.55
			if on(34): m.hub.modulate.a=0.0; m.hub.open_(); m.fly=0.0; m.ball_shot(0.0); m.show_cam.make_current(); m.spl.done()
			if on(92): cap.set_("ગોવિંદ પાર્ક વોલીબોલ","ઉત્રાણ, સુરત")
			m.scr.visible=false
			if tall and f>34: m.show_cam.fov*=1.25; m.show_cam.h_offset=.80*smoothstep(34.0,60.0,f)
		"home":
			if on(0): m.show_cam.make_current(); m.scr.visible=not tall; cap.set_("સ્વાઇપ કરો, મેદાન ફરો","નવું 3D હોમ",true)
			for q in [[24,1],[62,2],[98,4],[130,5]]:
				if on(q[0]): m.hub.to(q[1])
			if tall: m.show_cam.fov*=1.25; m.show_cam.h_offset=.80*(1.0-smoothstep(20.0,34.0,f))
		"rally":
			if on(0): cap.set_("અમ્પાયર પોઇન્ટ બોલે","અને કોમેન્ટરી ચાલુ!",true)
			if on(110): cap.out_=cap.t+.2
			hide(); var q=m.mv.court.ballp.position; var tg=Vector3(clampf(q.x,-4,4)*.6,1.45+clampf(q.y,0,7)*.17,clampf(q.z,-7,7)*.55)
			if S.ph==Sim.DEAD and S.t-S.ph_t>.7: tg=m.mv.ath[m.mv.star].position+Vector3(0,1.2,0)
			look=tg if on(0) else look.lerp(tg,.10); cc(Vector3(6.9-f*.005,2.4,7.2),look,42.0 if S.ph!=Sim.DEAD else 36.0)
		"voices":
			hide(); var V=[["su","c_kill0","સુરતી"],["ka","c_kill0","કાઠિયાવાડી"],["ad","c_kill0","આદિવાસી"],["en","c_kill0","English"]]; var w=[0,62,116,168]
			if on(0): S.wait_until=S.t+30.0; m.sfx.say.hush()
			for q in 4:
				if on(w[q]): cap.set_(Say.tx(V[q][1],V[q][0]),"",false,false,V[q][2]); play(V[q][1],V[q][0])
			if f<62: cc(Vector3(-3.7,2.95,1.35+f*.004),Vector3(-6.15,2.62,0),30.0)
			elif f<116:
				var h=m.mv.coach.position
				if on(62): m.mv.coach_do("shout",3.0); var ry=m.mv.coach.rotation.y; look=Vector3(sin(ry),0,cos(ry))
				cc(h+look*(2.5-(f-62)*.005)+Vector3(look.z,0,-look.x)*.55+Vector3(0,1.55,0),h+Vector3(0,1.45,0),32.0)
			elif f<168:
				cc(Vector3(6.4,1.65,2.7-(f-116)*.012),Vector3(9.6,1.45,.3),40.0)
				if on(116): m.world.excite(1.0,1.0)
			else:
				var a=m.mv.ath[S.on[0][5]]
				if on(168): m.mv.emote(S.on[0][5],"flex")
				var fw=Vector3(sin(a.rotation.y),0,cos(a.rotation.y)); cc(a.position+fw*2.6+Vector3(.5,1.5,0),a.position+Vector3(0,1.3,0),36.0)
		"gate": # from the road, past the bikes, in through the gate
			m.scr.visible=false
			if on(0): m.street.start(); cap.set_("ગોવિંદ પાર્ક નો અસલી ગેટ","પાર્કિંગ, કાર, રિક્ષા, બાઇક",true)
			if on(62): m.sfx.at("gate",Vector3(0,1.5,17.4),4.0)
			for q in 2: m.gate[q].rotation.y=(1.0 if q==0 else -1.0)*smoothstep(60.0,108.0,f)*1.75
			var K=[[0,Vector3(12.4,1.55,21.6),Vector3(4.6,1.05,18.3)],[52,Vector3(4.6,1.75,24.0),Vector3(-1.0,2.1,17.2)],[100,Vector3(0,1.8,21.2),Vector3(0,1.9,14)],[165,Vector3(-1.2,2.2,13.8),Vector3(0,1.6,4)]]
			for q in 3:
				if f>=K[q][0] and f<=K[q+1][0]: var u=smoothstep(K[q][0],K[q+1][0],f); cc(K[q][1].lerp(K[q+1][1],u),K[q][2].lerp(K[q+1][2],u),52.0)
		"feel":
			hide()
			if on(0): cap.set_("ધૂળ, પગલાં, પરસેવો","મેદાન અસલી જેવું",true); D=m.mv.drama; m.set_meta("who",S.on[0][4])
			if f<96:
				var b=m.mv.court.ballp.position; var w=S.on[0][0]; var bd=99.0
				for q in S.on[0]: var d2=Vector2(m.mv.ath[q].position.x-b.x,m.mv.ath[q].position.z-b.z).length(); if d2<bd: bd=d2; w=q
				var g=m.mv.ath[w].position; look=g+Vector3(0,.55,0) if on(0) else look.lerp(g+Vector3(0,.55,0),.09); cc(look+Vector3(2.7*(1.0 if look.x>0.0 else -1.0),.02,3.1),look,36.0)
			else:
				if on(96): m.set_meta("who",back_()); if S.ph==Sim.RALLY: S.end_rally(0,"kill",int(m.get_meta("who")))
				m.mv.want_rep=false
				var w=int(m.get_meta("who")); var a=m.mv.ath[w]
				if on(96): S.pl[w].sta=.12; S.pl[w].hand=.9; m.mv.emo[w]={"c":"handpain","t":4.0}; S.wait_until=S.t+6.0; cap.set_("સ્મેશ પછી હાથ દુખે","થાકે એટલે હાંફે",true); m.sfx.say.player("p_hand",a.position,w,4.0)
				var fw=Vector3(sin(a.rotation.y+.45),0,cos(a.rotation.y+.45)); cc(a.position+fw*1.9+Vector3(0,1.45,0),a.position+Vector3(0,1.28,0),34.0)
		"water":
			hide()
			if on(0): D=m.mv.drama; D.used.erase("water_at"); D.water(back_()); m.mv.cam.make_current(); cap.set_("વચ્ચે પાણી ની બોટલ","ગ્લુકોઝ અને નાસ્તો પણ")
			if tall: m.mv.cam.fov=54.0
		"views":
			if on(0): m.mv.cam.make_current(); m.mv.set_view(1); m.hud.vname_t=2.0; cap.set_("કેમેરા તમારા હાથ માં","ફોટોગ્રાફર ની નજર થી",tall)
			if on(62): m.mv.set_view(3); m.hud.vname_t=2.0; cap.set_("હાથ માં કેમેરા","",tall)
			if on(122): m.mv.set_view(4); m.hud.vname_t=2.0; cap.set_("ઉપર થી આખું મેદાન","",tall)
			if on(178): m.mv.set_view(0)
		"break":
			if on(0): m.mv.set_view(0); m.mv.cam.make_current(); S.timeout(0)
			if on(44): cap.set_("દરેક સ્ક્રીન પર સ્પોન્સર","પાણી, ગ્લુકોઝ કે કેળું: તમે પસંદ કરો",true)
			if on(118): S.brk.end=S.t
		"net":
			if on(0): m.mv.cam.make_current(); var r=Room.new(); r.m=m; r.playing=true; r.my_i=2; r.rc={"n":1}; m.room=r; m.net_lost(true); cap.set_("નેટ જાય? ફરી જોડાઓ","રૂમ ની વાત E2EE થી સુરક્ષિત",true)
			if on(103): m.net_lost(false); var r=m.room; m.room=null; r.free()
		"film":
			if on(0): m.mv.set_view(0); m.mv.cam.make_current(); var w=m.media.mark(); w.name="wm"; w.position=Vector2(16,12); w.scale=Vector2(1.3,1.3); m.hud.add_child(w); cap.set_("આખી મેચ નો વિડિયો","HD થી 4K, JK Store ના નામ સાથે",false)
			if on(103) and m.hud.has_node("wm"): m.hud.get_node("wm").queue_free()
		"scold":
			if on(0): var b=S.on[0][4]; D.scold(D.mate(b),b,true); cap.set_("ગુસ્સો, ટપલી, પછી ભાઈબંધી","મસ્તી વાળી ટીમ",tall); m.mv.cam.make_current()
			if tall: m.mv.cam.fov=52.0
			if on(100): cap.out_=cap.t+.2
		"medical":
			if on(0): D.medical(S.on[0][4]); m.mv.cam.make_current(); cap.set_("મેડિકલ ટાઇમ આઉટ","ડોક્ટર મેદાન માં",tall)
			if on(38): D.t=3.4; m.crew.doc.position=m.crew.doc.position.lerp(D.doc_goal,.35)
			if on(105): D.t=9.95
			if tall: m.mv.cam.fov=54.0
		"review":
			if on(0): cap.set_("લાઇન કેમેરા થી રીવ્યૂ","ઘણા કેમેરા એક સાથે",tall); m.mv.cam.make_current()
			if on(4): m.mv.rv.t=1.3
			if on(80): m.mv.rv.t=maxf(m.mv.rv.t,5.0)
			if tall: m.mv.cam.fov*=1.18
		"crew":
			m.scr.visible=false
			if on(0): m.crew.shoot(30); cap.set_("કેમેરામેન અને ફોટોગ્રાફર","મેદાન ની આસપાસ",true)
			if f<54: cc(Vector3(-4.3,1.55,-7.9+f*.006),Vector3(-6.7,1.05,-10.4),40.0)
			else: cc(Vector3(-4.6+(f-54)*.004,1.75,5.0),Vector3(-7.3,1.35,2.9),40.0)
		"sponsor":
			m.scr.visible=false
			if on(0): cap.set_("તમારી દુકાન ની જાહેરાત અહીં","બિલ્ડિંગ, બોર્ડ, ઝંડા, બેનર",true)
			var a=lp(Vector3(-3.4,2.6,1.0),Vector3(2.4,3.0,-3.0)); cc(a,lp(Vector3(-7.8,6.4,-20.0),Vector3(6.6,4.6,-18.0)),48.0)
		"fest":
			m.scr.visible=false
			if on(0): Fest.look="uttarayan"; cap.set_("ઉત્તરાયણ, હોળી, દિવાળી","JK પાસ: 1 જાન્યુઆરી 2027 થી",true)
			if on(76): m.world.apply_time(20.6); Fest.look="diwali"; m.fest.build("diwali"); MatchView.sparks(m.fest,16)
			cc(Vector3(0,2.1,10.0-f*.006),Vector3(0,5.6 if f<76 else 5.0,-9.0),58.0 if not tall else 50.0)
		"share":
			cap.a=""
		"end":
			if on(0) and m.scr: m.scr.visible=false
			if on(0) and m.hud and is_instance_valid(m.hud): m.hud.visible=false
			if on(0): Fest.look=""; m.world.apply_time(17.3); var s=load("res://src/spl.gd").new(); var c=CanvasLayer.new(); c.layer=30; m.add_child(c); c.add_child(s); s.ln=["JK Volleyball","JK Store પર"]; s.k=1.0; s.goal=1.0; s.info="ગુજરાતી  •  हिन्दी  •  English"; cap.a=""
			cc(Vector3(0,3,9),Vector3(0,2,0),50.0)
func run():
	m.fps_t=0.0; m.fps_n=0; root.scaling_3d_scale=1.0
	if m.state=="load": return
	if i<0 and cam==null and is_instance_valid(m.spl): return
	if i<0:
		if cam==null:
			cam=Camera3D.new(); cam.far=400; m.add_child(cam); var c=CanvasLayer.new(); c.layer=60; m.add_child(c); cap=Cap.new(); cap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cap.mouse_filter=Control.MOUSE_FILTER_IGNORE; c.add_child(cap); Cfg.d.lang="gu"; Cfg.d.gfx=2; Txt.lang="gu"; Cfg.d.vst=0; Cfg.d.tut=1; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.pts=15; Cfg.d.best=0; Cfg.d.lev=1; Cfg.d.hints=false; Cfg.d.s_kit=1; Cfg.d.s_court=1; Cfg.d.s_ball=0; Cfg.d.looks={}; Cfg.d.line=[2,3,1,0,4,5]; Cfg.d.emb={"sh":0,"sy":0,"c1":"0e7c86","c2":"f5a524","tx":"GP"}; Cfg.d.rep=true; Cfg.d.realwx=false; Cfg.d.subt=false; m.world.apply_time(17.3); m.world.set_weather(1); Style.apply(m.court,m.world); m.showcase(); m.home(); m.hub.opening=false; m.fly=-1.0; ph0=fr
			if tall: root.content_scale_size=Vector2i(1280,720); root.content_scale_factor=1.6
			if L[0]=="open": var s=load("res://src/spl.gd").new(); var c2=CanvasLayer.new(); c2.layer=20; m.add_child(c2); c2.add_child(s); s.ln=[Txt.t("gp"),"વોલીબોલ"]; m.spl=s
			return
		if m.ads.art.is_empty() or fr-ph0<30: return
		i=0; phase=0; f=-1; return
	if f<0:
		cap.a=""; root.disable_3d=true
		if m.mv: m.mv.want_rep=false
		if begin(L[i]): f=0; f0=fr; root.disable_3d=prev; print("MARK %s start %d"%[L[i],fr])
		else: return
	if prev:
		var N=[int(LEN[L[i]]*.18),int(LEN[L[i]]*.52),int(LEN[L[i]]*.88)]; var near=false
		for x in N: near=near or f>=x-2 and f<=x
		root.disable_3d=not near
		if f in N: snap("rl_%s_%s%d"%[A[0],L[i],N.find(f)])
	scene(L[i]); f+=1
	if f>=LEN[L[i]]:
		print("MARK %s end %d"%[L[i],fr]); f=-1; phase=0; i+=1
		if m.mv and D and D.on: D.done()
		if i>=L.size(): quit()
