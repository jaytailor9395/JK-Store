class_name Hud extends Control
# On-screen score, stick, buttons, timing ring and messages
signal pause; signal skip; signal angle; signal act(k:String,i:int); signal keep_it
var kept:=false; var can_keep:=false; var drama:=""; var bub:={}; var words:=false; var wall:Wall; var spon:={}; var spon_l:=[]; var spon_w:=[]; var spon_t:=0.0; var tag:=[]; const Art=preload("res://src/adart.gd"); var sayer; var bd:Board; var gx:Gfx; var rv_end:=false; var rf:=0
func bubble(i:int,t:String,d:=2.2): bub[i]={"x":t,"t":d}
func words_rect(i:int)->Rect2: var w=(size.x-120)/3.0; return Rect2(60+(i%3)*w+6,118+(i/3)*92,w-12,80)
func wlist()->Array: # what can be said: twelve ready lines in the chosen way of speaking, then the player's own
	var o=[]
	for i in 12: o.append(Say.tx("m_%d"%i))
	for x in Cfg.d.get("msgs",[]): o.append(str(x))
	return o.slice(0,15)
var na:=""; var nb:=""; var clock:=-1.0; var goal:=""; var tip:=""; var tip_t:=0.0; var wheel:=false; var rvk:=""; var keep:=[]; var watch:=false; var wind_on:=false; var netinfo:=""; var talk:=false; var mic:=false; var who:={} # who: person's name over each player in a room
func acts()->Array: # small buttons between rallies: review, time-out, change, emote
	var o=[]
	if watch or tut or not sim or replay or intro or cine or rvk!="" or sim.ph==Sim.BREAK or drama!="" or sim.ph==Sim.OVER and gx.busy() and gx.a.k in ["match","mvp"]: return o
	var tm=maxi(sim.human,0); var L=sim.last_call
	if sim.ph in [Sim.DEAD,Sim.OVER] and sim.drs and sim.reviews[tm]>0 and L.has("undo") and not L.has("used") and L.get("win",tm)!=tm: o.append(["review","%s %d"%[Txt.t("a_review"),sim.reviews[tm]],UI.AMB])
	if sim.ph in [Sim.DEAD,Sim.SETUP]:
		if sim.touts[tm]>0 and not sim.noscore and not sim.set_over: o.append(["timeout","%s %d"%[Txt.t("a_timeout"),sim.touts[tm]],Color(.035,.075,.11,.88)])
		if sim.bench[tm].size()>0 and sim.subs[tm]>0 and sim.seats.is_empty(): o.append(["sub",Txt.t("a_sub"),Color(.035,.075,.11,.88)])
	if sim.ph!=Sim.RALLY and sim.ph!=Sim.TOSS: o.append(["emote",Txt.t("a_emote"),Color(.035,.075,.11,.88)]); o.append(["words",Txt.p("બોલો","बोलो"),Color(.035,.075,.11,.88)])
	if mv and sim.ph in [Sim.DEAD,Sim.SETUP] and mv.can_again(): o.append(["again",Txt.p("ફરી જુઓ","फिर देखो"),Color(.035,.075,.11,.88)])
	if mv and mv.view>0: o.append(["snap",Txt.p("ફોટો પાડો","फ़ोटो खींचो"),UI.RED])
	var D=mv.drama if mv else null
	if D and D.level()>0 and D.bad>=0 and sim.ph==Sim.DEAD and sim.t-D.bad_t<2.9 and sim.pl[D.bad].team==tm and D.bad!=sim.ctl and sim.ctl>=0 and not D.used.has("btn%d"%int(D.bad_t)): o.append(["tapli",Txt.p("ટપલી","टपली"),UI.AMB]); o.append(["pat",Txt.p("શાબાશ","शाबाश"),UI.TEAL])
	return o
var vd:={}; var vname_t:=0.0
func cam_on()->bool: return Cfg.d.get("camb",true) and not tut and not intro and mv!=null
func cam_at()->Vector2: return Vector2(size.x-(178.0 if talk else 112.0),44)
static func vname(i:int)->String: return [Txt.p("રમત નો કેમેરા","खेल का कैमरा"),Txt.p("ફોટોગ્રાફર ની નજર","फ़ोटोग्राफ़र की नज़र"),Txt.p("ટીવી કેમેરામેન","टीवी कैमरामैन"),Txt.p("હાથ માં કેમેરા","हाथ में कैमरा"),Txt.p("ઉપર થી","ऊपर से"),Txt.p("આંગળી થી ફેરવો","उँगली से घुमाओ")][i]
func act_rect(i:int)->Rect2: return Rect2(size.x-176 if not Cfg.d.swap else 24.0,92+i*56,152,48)
func wheel_pos(i:int)->Vector2: return Vector2(size.x*.5,size.y*.52)+Vector2.from_angle(-PI/2+TAU*i/8.0)*Vector2(230,175)
var sim:Sim; var mv:MatchView; var stick:=Vector2.ZERO; var js_id:=-1; var js_o:=Vector2.ZERO; var js_p:=Vector2.ZERO; var m_id:=-1; var s_id:=-1; var bm:=Vector2.ZERO; var bs:=Vector2.ZERO; var RM:=74.0; var RS:=46.0; const RJ:=88.0; var cine:=false; var tut:=false; var focus:=""; var ang:=""
var pops:=[]; var ban:={}; var opp:="amroli"; var okit:=[]; var replay:=false; var hint:=""; var hint_t:=0.0; var flash:=0.0; var pulse:=0.0; var intro:=false; var fb:Font; var fm:Font; var rl:=0
func _ready(): set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; fb=UiFont.f(800); fm=UiFont.f(700); bd=Board.new(); bd.hud=self; add_child(bd); gx=Gfx.new(); gx.hud=self; add_child(gx)
func lay():
	var z=[.84,1.0,1.20][clampi(int(Cfg.d.bsz),0,2)]; RM=74.0*z; RS=46.0*z; bm=Vector2(size.x-54-RM,size.y-44-RM); bs=bm+Vector2(-RM-14-RS,RM-RS+6)
	if js_id<0: js_o=Vector2(150,size.y-140); js_p=js_o
	if Cfg.d.swap: bm.x=size.x-bm.x; bs.x=size.x-bs.x; js_o.x=size.x-150.0 if js_id<0 else js_o.x; js_p.x=js_o.x if js_id<0 else js_p.x
func _input(e:InputEvent):
	if not visible or not sim: return
	if e is InputEventScreenTouch:
		var p=get_global_transform_with_canvas().affine_inverse()*e.position
		if e.pressed:
			if replay and arect().grow(10).has_point(p): angle.emit(); return
			if replay and grect().grow(8).has_point(p): act.emit("again",1); return
			if rv_end and grect().grow(8).has_point(p): act.emit("rvagain",0); return
			if replay and can_keep and krect().grow(10).has_point(p):
				if not kept: kept=true; keep_it.emit()
				return
			if replay or intro or cine or rvk!="" or drama!="": skip.emit(); return
			if words:
				words=false; var W=wlist()
				for i in W.size():
					if words_rect(i).has_point(p): act.emit("words",i); return
				return
			if wheel:
				wheel=false
				for i in 8:
					if p.distance_to(wheel_pos(i))<62: act.emit("emote",i); return
				return
			var AC=acts()
			for i in AC.size():
				if act_rect(i).grow(4).has_point(p):
					buzz(12)
					if AC[i][0]=="emote": wheel=true
					elif AC[i][0]=="words": words=true
					else: act.emit(AC[i][0],0)
					return
			if cam_on() and p.distance_to(cam_at())<33: act.emit("view",0); return
			if talk and p.distance_to(Vector2(size.x-112,44))<34: mic=not mic; act.emit("mic",1 if mic else 0); return
			if watch and p.distance_to(Vector2(size.x-46,44))>=38:
				if mv.view==5: vd[e.index]=p
				else: act.emit("watchcam",0)
				return
			if p.distance_to(Vector2(size.x-46,44))<38: pause.emit(); return
			if p.distance_to(bm)<RM*1.35 and m_id<0: m_id=e.index; down.call(); pulse=1.0; buzz(12)
			elif (Cfg.d.b2 or sim.ph==Sim.AIM) and p.distance_to(bs)<RS*1.4 and s_id<0: s_id=e.index; down2.call(); buzz(12)
			elif Cfg.d.joy and (p.x>size.x*.5 if Cfg.d.swap else p.x<size.x*.5) and js_id<0: js_id=e.index; js_o=Vector2(clampf(p.x,size.x*.55 if Cfg.d.swap else RJ+14,size.x-RJ-14 if Cfg.d.swap else size.x*.45),clampf(p.y,size.y*.3,size.y-RJ-10)); js_p=p; upd()
			elif mv.view==5: vd[e.index]=p
		else:
			vd.erase(e.index)
			if e.index==m_id: m_id=-1; up.call()
			if e.index==s_id: s_id=-1
			if e.index==js_id: js_id=-1; stick=Vector2.ZERO
	elif e is InputEventScreenDrag and vd.has(e.index): # free camera: one finger turns it, two fingers bring it near
		var c=mv.vc; var p1=get_global_transform_with_canvas().affine_inverse()*e.position
		if vd.size()<2: c.yaw-=e.relative.x*.006; c.pitch=clampf(c.pitch+e.relative.y*.005,-.02,1.45)
		else:
			var o=null
			for k in vd: if k!=e.index: o=vd[k]
			c.d=clampf(c.d*vd[e.index].distance_to(o)/maxf(p1.distance_to(o),10.0),2.2,22.0)
		vd[e.index]=p1
	elif e is InputEventScreenDrag and e.index==js_id: js_p=get_global_transform_with_canvas().affine_inverse()*e.position; upd()
	elif e is InputEventKey and not e.echo:
		if e.keycode==KEY_SPACE: 
			if e.pressed: down.call()
			else: up.call()
		elif e.keycode==KEY_SHIFT and e.pressed: down2.call()
	elif e is InputEventJoypadButton: # Bluetooth controller
		if e.pressed and (replay or intro or cine or rvk!=""): skip.emit(); return
		match e.button_index:
			JOY_BUTTON_A,JOY_BUTTON_RIGHT_SHOULDER:
				if e.pressed: down.call(); pulse=1.0
				else: up.call()
			JOY_BUTTON_B,JOY_BUTTON_X,JOY_BUTTON_LEFT_SHOULDER:
				if e.pressed: down2.call()
			JOY_BUTTON_START:
				if e.pressed: pause.emit()
			JOY_BUTTON_Y:
				if e.pressed:
					for a in acts():
						if a[0]!="emote": act.emit(a[0],0); break
			JOY_BUTTON_BACK:
				if e.pressed: act.emit("emote",randi()%8)
var down:=func(): sim.press()
var up:=func(): sim.release()
var down2:=func(): sim.press2()
func buzz(ms:int):
	if Cfg.d.vib: Input.vibrate_handheld(ms)
func upd(): 
	var d=(js_p-js_o)*[.68,1.0,1.55][clampi(int(Cfg.d.sens),0,2)]; var L=d.length(); d=d/RJ if L<RJ else d/L; stick=Vector2(d.x,-d.y)
	if stick.length()<.14: stick=Vector2.ZERO
func _process(dt:float):
	if not sim: return
	lay(); var k=Vector2(Input.get_axis("ui_left","ui_right"),Input.get_axis("ui_down","ui_up")); var jv=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),-Input.get_joy_axis(0,JOY_AXIS_LEFT_Y)); k=jv if jv.length()>.2 else k; sim.mv=stick if stick!=Vector2.ZERO else k.limit_length(1); pulse=move_toward(pulse,0,dt*5); hint_t-=dt; tip_t-=dt; flash=move_toward(flash,0,dt*2.2)
	for p in pops: p.t+=dt
	pops=pops.filter(func(p): return p.t<1.0); spon_t-=dt; vname_t-=dt
	for i in bub.keys():
		bub[i].t-=dt
		if bub[i].t<=0.0: bub.erase(i)
	if wall: wall.open("replay" if replay else "review" if rvk!="" else "drama" if drama=="medical" else "break" if sim.ph==Sim.BREAK and not watch else "")
	rv_end=rvk!="" and mv!=null and mv.rv_stay and not mv.rv.is_empty() and mv.rv.t>6.3
	if ban.has("t"):
		ban.t+=dt
		if ban.t>ban.d: ban={}
	rf+=1
	if Engine.get_frames_per_second()<75 or rf%2==0: queue_redraw() # on a 120 Hz screen the marks are drawn every second picture
func pop(tx:String,c:Color,pos:Vector3,sz:=40): pops.append({"x":tx,"c":c,"p":pos,"t":0.0,"s":sz})
func banner(a:String,b:String,c:Color,d:=2.0): ban={"a":a,"b":b,"c":c,"t":0.0,"d":d}
func krect()->Rect2: return Rect2(size.x/2+166,size.y-78,190,52)
func grect()->Rect2: return Rect2(size.x/2-336 if rvk=="" else size.x/2+150,size.y-78 if rvk=="" else size.y-69,170,52)
func arect()->Rect2: return Rect2(size.x/2-150,size.y-78,300,52)
func say_hint(k:String):
	if not Cfg.d.hints: return
	var n=int(Cfg.d.seen.get(k,0))
	if n<4 and hint!=k or (n<4 and hint_t<=0): hint=k; hint_t=2.6; Cfg.d.seen[k]=n+1
func tx(p:Vector2,s:String,sz:int,c:Color,f:Font,al:=1,ol:=0): # al 0 left 1 centre 2 right
	var w=f.get_string_size(s,0,-1,sz).x; var q=p-Vector2([0.0,w*.5,w][al],0)
	if ol>0: draw_string_outline(f,q,s,0,-1,sz,ol,Color(0,0,0,.65*c.a))
	draw_string(f,q,s,0,-1,sz,c)
func rr(r:Rect2,c:Color,rad:=14,bw:=0,bc:=Color.WHITE): draw_style_box(UI.sb(c,rad,0,bw,bc),r)
func sponsors_(q:Rect2,u:float,a:float): # one after the other, each with its own way of turning
	var n=spon_l.size(); var x=clampf(u,0,.999)*n; var i=int(x); var k=mini(i+1,n-1); Art.swap(self,q,spon_l[i],spon_l[k],smoothstep(.78,1.0,x-i) if k!=i else 0.0,spon_w[k],a)
func _draw():
	if not sim: return
	if intro:
		tx(Vector2(size.x-30,size.y-34),Txt.t("skip"),22,Color(1,1,1,.8),fm,2,6)
		if spon_t>2.6 and spon_l.size(): # who pays for today's match
			var a=clampf((spon_t-2.6)*3.0,0,1); var e=1.0-pow(1.0-clampf((6.0-spon_t)/.5,0,1),3); var w=420.0; var q=Rect2(40-(1.0-e)*480,size.y-300,w,w*.5); rr(q.grow(8),Color(UI.WHITE,a),14); sponsors_(q,(6.0-spon_t)/3.4,a); rr(Rect2(q.position.x-8,q.position.y-54,330,40),Color(UI.AMB,a),10); tx(Vector2(q.position.x+157,q.position.y-26),Txt.p("આજ ની મેચ ના સ્પોન્સર","आज के मैच के स्पॉन्सर"),21,Color(UI.NAVY,a),fb)
		captions(); return
	if cine:
		draw_rect(Rect2(0,0,size.x,64),Color(0,0,0,.9)); draw_rect(Rect2(0,size.y-64,size.x,64),Color(0,0,0,.9))
		if ban.has("a"): draw_ban()
		tx(Vector2(size.x-30,size.y-22),Txt.t("skip"),20,Color(1,1,1,.6),fm,2); return
	if drama!="":
		draw_rect(Rect2(0,0,size.x,14),Color(0,0,0,.85)); draw_rect(Rect2(0,size.y-60,size.x,60),Color(0,0,0,.80)); bubbles(); var nm={"medical":Txt.p("મેડિકલ ટાઇમ આઉટ","मेडिकल टाइम आउट")}.get(drama,"")
		if nm!="": rr(Rect2(28,size.y-52,300,44),Color("1d8a4e"),12); rr(Rect2(44,size.y-34,20,8),UI.WHITE,2); rr(Rect2(50,size.y-40,8,20),UI.WHITE,2); tx(Vector2(192,size.y-22),nm,22,UI.WHITE,fb)
		captions(); tx(Vector2(size.x-30,size.y-22),Txt.t("skip"),20,Color(1,1,1,.7),fm,2); return
	if replay: draw_rect(Rect2(0,size.y-14,size.x,14),Color(0,0,0,.85))
	if rvk!="": review_view(); return
	if replay:
		rr(Rect2(28,size.y-74,150,46),UI.RED,12); draw_circle(Vector2(52,size.y-51),7,Color.WHITE); tx(Vector2(112,size.y-41),Txt.t("replay"),26,Color.WHITE,fb); tx(Vector2(size.x-30,size.y-42),Txt.t("skip"),22,Color(1,1,1,.8),fm,2,6)
		var q=arect(); rr(q,Color(.035,.075,.11,.88),16,2,Color(1,1,1,.25)); tx(q.get_center()+Vector2(0,9),Txt.t("c_"+mv.rep_mode)+"   ›",25,UI.AMB,fb)
		var g=grect(); rr(g,Color(UI.TEAL,.92),16,2,Color(1,1,1,.25)); tx(g.get_center()+Vector2(0,9),"↺  "+Txt.p("ફરી","फिर से"),25,UI.WHITE,fb)
		if can_keep: var kr=krect(); rr(kr,Color(UI.TEAL,.92) if kept else Color(.035,.075,.11,.88),16,2,Color(1,1,1,.25)); tx(kr.get_center()+Vector2(0,9),Txt.p("સાચવ્યું","सेव हुआ") if kept else Txt.p("સાચવો","सेव करो"),25,UI.WHITE,fb)
		var vd=mv.verdict()
		if vd!="": var o=clampf((mv.rep_i-mv.rep_land)*.12,0,1); var ce=Vector2(size.x/2,size.y*.27); rr(Rect2(ce.x-170*o,ce.y-52,340*o,104),Color(UI.TEAL if vd=="in" else UI.RED,.94),18); tx(ce+Vector2(0,22),Txt.t("in" if vd=="in" else "out"),64,Color(1,1,1,o),fb,1,6)
		return
	if mv.view>0: finder()
	if watch: tx(Vector2(size.x/2,size.y-30),Txt.t("watching"),24,Color(1,1,1,.8),fm,1,6)
	elif sim.ph!=Sim.BREAK and sim.ph!=Sim.OVER: markers(); controls()
	popups(); names(); bubbles(); extras(); captions()
	if ban.has("a") and not gx.busy(): draw_ban()
	if hint_t>0.0 and hint!="": var a=clampf(hint_t*2,0,1); var s=Txt.t(hint); var w=fm.get_string_size(s,0,-1,24).x+44; rr(Rect2(size.x/2-w/2,168,w,44),Color(.03,.07,.10,.78*a),14); tx(Vector2(size.x/2,198),s,24,Color(1,1,1,a),fm)
func fit(s:String,z:int,w:float)->int: # the biggest letters that go in
	while z>12 and fb.get_string_size(s,0,-1,z).x>w: z-=1
	return z
func scr(p:Vector3)->Vector2: return mv.cam.unproject_position(p)*size/get_viewport_rect().size
func markers():
	if sim.ctl<0 or sim.human<0 or sim.ph in [Sim.DEAD,Sim.OVER]: return
	var a=mv.ath[sim.ctl]; var p=a.position+Vector3.UP*(2.05*a.height)
	if not mv.cam.is_position_behind(p):
		var q=scr(p); var b=sin(sim.t*6.0)*3.0; draw_colored_polygon(PackedVector2Array([q+Vector2(-11,-16+b),q+Vector2(11,-16+b),q+Vector2(0,-2+b)]),UI.AMB); tx(q+Vector2(0,-22+b),sim.pl[sim.ctl].name,20,Color.WHITE,fm,1,6)
		if sim.stamina and not tut: bar(q+Vector2(-26,2+b),52,sim.pl[sim.ctl].sta)
	if sim.ph==Sim.RALLY and not sim.plan.is_empty() and sim.plan.get("p",-1)==sim.ctl and sim.plan.type=="set" and sim.touches==1: # who can hit
		var hs=sim.hitters(sim.human); hs.erase("x"); var ch=""
		if sim.mv.length()>.35:
			var an=rad_to_deg(atan2(sim.mv.x,sim.mv.y)); ch="L" if an<-35 and an>-140 else "R" if an>35 and an<140 else "M" if absf(an)<=35 else "B"
		for k in hs:
			if hs[k]==sim.ctl: continue
			var h=mv.ath[hs[k]]; var q=scr(h.position+Vector3.UP*2.35); var on=k==ch; draw_circle(q,19 if on else 15,UI.AMB if on else Color(0,0,0,.55)); var dr={"L":Vector2(-1,0),"R":Vector2(1,0),"M":Vector2(0,-1),"B":Vector2(0,1)}[k]; var n=Vector2(-dr.y,dr.x); draw_colored_polygon(PackedVector2Array([q+dr*9,q-dr*6+n*8,q-dr*6-n*8]),UI.NAVY if on else Color.WHITE)
func ring(c:Vector2,r:float,col:Color,w:float,a0:=0.0,a1:=TAU): draw_arc(c,r,a0,a1,56,col,w,true)
func controls():
	var cx=sim.context(); var on=js_id>=0
	if Cfg.d.joy: joystick(on)
	buttons(cx)
func joystick(on:bool):
	draw_circle(js_o,RJ,Color(.03,.07,.10,.34 if on else .22)); ring(js_o,RJ,Color(1,1,1,.5 if on else .28),3); var kn=js_o+Vector2(stick.x,-stick.y)*RJ*.62; draw_circle(kn,36,Color(1,1,1,.92 if on else .55)); draw_circle(kn,28,Color(.055,.49,.525,.9 if on else .5))
func buttons(cx:Array):
	if not Cfg.d.b2 and cx[0]!="b_serve": cx[1]=""
	var id=sim.ideal(); var act=id>0 or cx[0]=="b_serve"; var col=UI.RED if act else Color(.12,.17,.22); var hot=id>0 and absf(id-sim.t)<.12
	draw_circle(bm+Vector2(0,5),RM,Color(0,0,0,.35)); draw_circle(bm,RM*(1.0-.07*pulse),Color(col,.94 if act else .55)); ring(bm,RM-3,Color(1,1,1,.85 if act else .35),4)
	if hot: ring(bm,RM+4,Style.good(),7)
	tx(bm+Vector2(0,13),Txt.t(cx[0]),34 if Txt.t(cx[0]).length()<6 else 29,Color(1,1,1,1.0 if act else .6),fb)
	if id>0 and id-sim.t>-.1 and Cfg.d.ring: var k=clampf((id-sim.t)/.8,0,1); ring(bm,RM+4+k*58,Color(1,.85,.3,1.0-k*.7),5)
	if cx[0]=="b_serve" and sim.charge_t>=0: # power dial
		var q=sim.power_now(); ring(bm,RM+16,Color(0,0,0,.45),14,-PI*.5,PI*1.5); ring(bm,RM+16,Color(.25,.95,.5,.9),14,-PI*.5+TAU*.69,-PI*.5+TAU*.83); ring(bm,RM+16,Color(.95,.3,.2,.8),14,-PI*.5+TAU*.88,-PI*.5+TAU*.995); var an=-PI*.5+TAU*q; ring(bm,RM+16,Color(1,1,1,.95),6,-PI*.5,an); draw_circle(bm+Vector2(cos(an),sin(an))*(RM+16),10,Color.WHITE)
	if focus!="": var fc={"main":bm,"second":bs,"stick":js_o}[focus]; var fr={"main":RM,"second":RS,"stick":RJ}[focus]; var pu=.5+.5*sin(Time.get_ticks_msec()*.008); ring(fc,fr+12+10*pu,Color(1,.85,.2,.95-.4*pu),7)
	if cx[1]!="": draw_circle(bs+Vector2(0,4),RS,Color(0,0,0,.35)); draw_circle(bs,RS,Color(.055,.49,.525,.92)); ring(bs,RS-2,Color(1,1,1,.7),3); tx(bs+Vector2(0,8),Txt.t(cx[1]),22 if Txt.t(cx[1]).length()<6 else 18,Color.WHITE,fb)
func bar(p:Vector2,w:float,v:float): draw_rect(Rect2(p,Vector2(w,5)),Color(0,0,0,.55)); draw_rect(Rect2(p,Vector2(w*clampf(v,0,1),5)),Style.good() if v>.55 else Color("ffd34d") if v>.3 else Style.bad())
func finder(): # what a camera shows its owner: corners, focus, clock
	var c=Color(1,1,1,.85); var m=34.0; var L=46.0; var w=mv.view
	if w!=5:
		for q in [[Vector2(m,m+62),1,1],[Vector2(size.x-m,m+62),-1,1],[Vector2(m,size.y-m),1,-1],[Vector2(size.x-m,size.y-m),-1,-1]]: draw_line(q[0],q[0]+Vector2(L*q[1],0),c,3); draw_line(q[0],q[0]+Vector2(0,L*q[2]),c,3)
	if w==1: var b=scr(mv.vl_).clamp(Vector2(120,140),size-Vector2(120,120)); draw_rect(Rect2(b-Vector2(38,30),Vector2(76,60)),Color("7dff9a"),false,2.0); tx(Vector2(m+60,size.y-m-10),"1/1000   f2.8   ISO %d"%(400 if sim.t>=0 and mv.night<.3 else 3200),17,c,fm,0,4)
	elif w in [2,3]: draw_circle(Vector2(m+66,m+88),7,Color("ff3b2a") if fmod(sim.t,1.0)<.6 else Color(.5,.1,.08)); var s=int(mv.vt); tx(Vector2(m+82,m+95),"%02d:%02d"%[s/60,s%60],20,c,fb,0,5)
	if vname_t>0.0: var a=clampf(vname_t*2.0,0,1); var s=vname(w); var z=fb.get_string_size(s,0,-1,28).x+60; rr(Rect2(size.x*.5-z*.5,size.y*.70,z,50),Color(.03,.10,.13,.85*a),14,2,Color(UI.AMB,a)); tx(Vector2(size.x*.5,size.y*.70+35),s,28,Color(1,1,1,a),fb)
func ache(p:Ply,x:float,y:float): # small signs: a stinging hand, a sore knee, glucose still working
	if p.hand>.42: var r=.55+.45*sin(sim.t*7.0); draw_rect(Rect2(x,y-2,9,9),Color(Style.bad(),r)); for k in 4: draw_rect(Rect2(x+k*2.4,y-8+absf(k-1.5),1.8,7),Color(Style.bad(),r)); x+=17
	if p.knee>.42: draw_arc(Vector2(x+5,y+1),6,-PI*.5,PI*.6,10,Color("ffb02e"),4,true); x+=17
	if p.zip>0.0: draw_colored_polygon(PackedVector2Array([Vector2(x+6,y-8),Vector2(x,y+2),Vector2(x+4,y+2),Vector2(x+2,y+9),Vector2(x+10,y-2),Vector2(x+5,y-2)]),Color("ffe14a"))
func names(): # in a room everybody sees who is who
	for i in who:
		if i==sim.ctl or i>=mv.ath.size() or not mv.ath[i].visible: continue
		var p=mv.ath[i].position+Vector3.UP*2.1
		if mv.cam.is_position_behind(p): continue
		tx(scr(p),who[i],17,Color("ffe7ad") if i<6 else Color("ffc9bd"),fm,1,5)
	for i in mv.emo:
		if not mv.emo[i].has("l") or not Txt.D.has("e_"+mv.emo[i].c) or bub.has(i): continue
		var p=mv.ath[i].position+Vector3.UP*2.45
		if not mv.cam.is_position_behind(p): var q=scr(p); var s=Txt.t("e_"+mv.emo[i].c); var w=fb.get_string_size(s,0,-1,20).x+26; rr(Rect2(q.x-w/2,q.y-34,w,34),UI.WHITE,12); tx(q+Vector2(0,-10),s,20,UI.NAVY,fb)
func extras():
	var AC=acts()
	for i in AC.size():
		var r=act_rect(i); rr(r,AC[i][2],14,1,Color(1,1,1,.22))
		if AC[i][0]=="review": var k=clampf(sim.ask_left(maxi(sim.human,0))/(sim.dead_time+Sim.DRS_T),0,1); if k>0.0: draw_rect(Rect2(r.position.x+10,r.end.y-7,(r.size.x-20)*k,4),UI.RED)
		tx(r.get_center()+Vector2(0,8),AC[i][1],22 if AC[i][1].length()<10 else 18,UI.NAVY if AC[i][2]==UI.AMB else UI.WHITE,fb)
	if cam_on(): # the camera button: a different pair of eyes with every tap
		var q=cam_at(); draw_circle(q,25,Color(UI.TEAL,.95) if mv.view>0 else Color(.035,.075,.11,.8)); rr(Rect2(q.x-14,q.y-8,28,19),UI.WHITE,5); draw_rect(Rect2(q.x-6,q.y-12,12,5),UI.WHITE); draw_circle(q+Vector2(0,1.5),6.5,UI.TEAL if mv.view>0 else UI.NAVY); draw_circle(q+Vector2(0,1.5),3.0,UI.WHITE)
	if talk: var mp=Vector2(size.x-112,44); draw_circle(mp,25,UI.RED if mic else Color(.035,.075,.11,.8)); rr(Rect2(mp.x-5,mp.y-13,10,16),UI.WHITE,5); draw_arc(mp+Vector2(0,-1),10,0.1,PI-.1,14,UI.WHITE,2.5,true); draw_line(mp+Vector2(0,9),mp+Vector2(0,14),UI.WHITE,2.5)
	var y=92.0; var lx=24.0 if not Cfg.d.swap else size.x-24-124
	if Cfg.d.mini: # the whole court from above
		var r=Rect2(lx,y,96,168); rr(r,Color(.05,.10,.13,.62),10,1,Color(1,1,1,.2)); var k=Vector2(84/(Sim.HW*2),156/(Sim.HL*2)); var c=r.get_center(); var hs=Vector2(Sim.HW,Sim.HL)*k; draw_rect(Rect2(c-hs,hs*2),Color(1,1,1,.55),false,1.5); draw_line(c-Vector2(hs.x+3,0),c+Vector2(hs.x+3,0),UI.WHITE,2)
		var fl=-1.0 if mv.flip else 1.0
		for p in sim.pl:
			if not p.off: draw_circle(c+Vector2(p.pos.x,p.pos.y).clamp(Vector2(-5.2,-11),Vector2(5.2,11))*k*fl,5.0 if p.i==sim.ctl else 3.6,UI.AMB if p.i==sim.ctl else GD.home_kit()[0].lightened(.25) if p.team==0 else (okit[0].lightened(.15) if okit.size() else UI.RED))
		draw_circle(c+Vector2(clampf(sim.bp.x,-5.2,5.2),clampf(sim.bp.z,-11,11))*k*fl,3.2+sim.bp.y*.35,Color(1,1,.75,.95)); y+=178
	if sim.stamina and Cfg.d.stab and not tut and sim.ph!=Sim.BREAK:
		var tm=maxi(sim.human,0)
		for i in sim.on[tm]: var p=sim.pl[i]; rr(Rect2(lx,y,84,20),Color(.035,.075,.11,.62),6); tx(Vector2(lx+6,y+16),p.num,15,UI.AMB if i==sim.ctl else UI.WHITE,fb,0); bar(Vector2(lx+30,y+8),48,p.sta); ache(p,lx+92,y+10); y+=23
	if wind_on: var c=Vector2(size.x/2+400,44); var a=Vector2(sim.wind.x,sim.wind.z)*8.0; draw_circle(c,24,Color(.035,.075,.11,.75)); draw_line(c-a,c+a,Color("9fe0ff"),4,true); var n=a.normalized(); draw_colored_polygon(PackedVector2Array([c+a+n*7,c+a+Vector2(-n.y,n.x)*7,c+a-Vector2(-n.y,n.x)*7]),Color("9fe0ff"))
	if tip_t>0.0 and tip!="": var a=clampf(tip_t*2,0,1); var w=fm.get_string_size(tip,0,-1,22).x+92; var r=Rect2(size.x/2-w/2,size.y-64,w,46); rr(r,Color(.03,.07,.10,.86*a),14,2,Color(UI.AMB,.7*a)); tx(Vector2(r.position.x+16,r.position.y+31),Txt.t("coach"),19,Color(UI.AMB,a),fb,0); tx(Vector2(r.end.x-16,r.position.y+31),tip,22,Color(1,1,1,a),fm,2)
	if netinfo!="": tx(Vector2(24,size.y-14),netinfo,15,Color(1,1,1,.6),fm,0,4)
	if vname_t>0.0 and mv.view==0: finder()
	if words: word_sheet()
	if wheel:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,.45)); tx(Vector2(size.x*.5,size.y*.52+10),Txt.t("a_emote"),30,UI.AMB,fb,1,6)
		for i in 8: var q=wheel_pos(i); draw_circle(q,58,Color(.05,.12,.16,.95)); ring(q,57,Color(1,1,1,.4),2.5); tx(q+Vector2(0,8),Txt.t("e_"+Style.EMOTE[i]),22,UI.WHITE,fb)
func folds(s:String,z:int,w:float)->Array: # words into lines
	var L=[]; var c=""
	for q in s.split(" "):
		var n=q if c=="" else c+" "+q
		if fb.get_string_size(n,0,-1,z).x>w and c!="": L.append(c); c=q
		else: c=n
	L.append(c); return L
func bubbles(): # speech bubbles over the players
	for i in bub:
		if i<0 or i>=mv.ath.size(): continue
		var p=mv.ath[i].bone_pos("Head")+Vector3.UP*.34
		if mv.cam.is_position_behind(p): continue
		var q=scr(p); var a=clampf(bub[i].t*4.0,0,1); var L=folds(bub[i].x,22,250.0); var w=0.0
		for s in L: w=maxf(w,fb.get_string_size(s,0,-1,22).x)
		w+=34; var h=L.size()*28+18; var x=clampf(q.x-w*.5,12,size.x-w-12); var y=clampf(q.y-h-12,86,size.y-h-80); rr(Rect2(x,y,w,h),Color(UI.WHITE,a),16); var tq=clampf(q.x,x+24,x+w-24); draw_colored_polygon(PackedVector2Array([Vector2(tq-10,y+h-2),Vector2(tq+10,y+h-2),Vector2(tq,y+h+13)]),Color(UI.WHITE,a))
		for k in L.size(): tx(Vector2(x+w*.5,y+30+k*28),L[k],22,Color(UI.NAVY,a),fb)
func captions(): # what the umpire, the commentator or the coach is saying
	if not Cfg.d.get("subt",true) or sayer==null or sayer.cap_t<=0.0 or sayer.cap=="": return
	var a=clampf(sayer.cap_t*3.0,0,1); var s=sayer.cap; var z=21; var w1=fm.get_string_size(sayer.cap_who,0,-1,16).x+20; var w=minf(fb.get_string_size(s,0,-1,z).x,size.x-w1-60); var y=size.y-(24.0 if drama!="" or intro else 78.0 if tip_t>0.0 else 26.0); var x=(size.x-w-w1-(300.0 if sim.ph==Sim.BREAK else 0.0))*.5; rr(Rect2(x-10,y-27,w+w1+22,38),Color(.02,.06,.09,.72*a),12); tx(Vector2(x,y-2),sayer.cap_who,16,Color(UI.AMB,a),fm,0); draw_string(fb,Vector2(x+w1,y),s,0,size.x-w1-60,z,Color(1,1,1,a))
func review_view():
	draw_rect(Rect2(0,size.y-86,size.x,86),Color(.02,.05,.08,.88)); rr(Rect2(28,size.y-68,300,50),UI.AMB,12); tx(Vector2(178,size.y-34),Txt.t("rv_"+rvk),27,UI.NAVY,fb); var f=mv.rv_frame()
	if f!="": tx(Vector2(size.x/2,size.y-34),"%s %s"%[Txt.t("frame"),f],26,UI.WHITE,fb)
	var ve=mv.rv.get("res","") if not mv.rv.is_empty() else ""
	if ve!="": verdict_card(ve)
	if rv_end: var g=grect(); rr(g,UI.TEAL,14,2,Color(1,1,1,.3)); tx(g.get_center()+Vector2(0,9),"↺  "+Txt.p("ફરી","फिर से"),25,UI.WHITE,fb); tx(Vector2(size.x-30,size.y-34),"%s  %d"%[Txt.p("આગળ વધો","आगे बढ़ो"),maxi(0,ceili(mv.rv_until-mv.rv.t))],23,UI.AMB,fb,2)
	else: tx(Vector2(size.x-30,size.y-34),Txt.t("skip"),20,Color(1,1,1,.7),fm,2)
	if ban.has("a") and ve=="": draw_ban()
func verdict_card(ve:String): # the answer stays on the screen until the player has seen it
	var e=mv.rv.e; var u=Gfx.out((mv.rv.t-5.4)/.3); var c=Vector2(size.x*.5,size.y*.24); var line=e.kind=="line" and e.line; var ok=ve=="over"; var good=e["in"] if line else ok; var w=560.0*u; rr(Rect2(c.x-w*.5,c.y-66,w,138),Color(UI.TEAL if good else UI.RED,.95),16,3,Color(1,1,1,.8)); if u<.9: return
	tx(c+Vector2(0,-4),Txt.t("in" if e["in"] else "out") if line else Txt.t("rv_over" if ok else "rv_stands"),62 if line else 44,UI.WHITE,fb,1,8); var L=Txt.t("rv_"+ve)
	if line: L+="   •   %.1f cm"%(absf(float(e.m))*100.0)
	tx(c+Vector2(0,34),L,24,UI.WHITE,fb); tx(c+Vector2(0,61),Txt.p("રીવ્યૂ બાકી: %d","रिव्यू बाकी: %d")%int(e.left),18,Color(1,1,1,.85),fm)
func word_sheet():
	draw_rect(Rect2(Vector2.ZERO,size),Color(.01,.05,.07,.72)); tx(Vector2(size.x*.5,92),"%s: %s"%[Txt.p("બોલો","बोलो"),Style.nm(Say.NAMES[Say.ST.find(Say.st())])],30,UI.AMB,fb); var W=wlist()
	for i in W.size():
		var q=words_rect(i); rr(q,Color(.05,.14,.18,.96) if i<12 else Color(.30,.17,.05,.96),14,1,Color(1,1,1,.25)); var L=folds(W[i],21,q.size.x-26)
		for k in mini(2,L.size()): tx(q.get_center()+Vector2(0,8+(k-(mini(2,L.size())-1)*.5)*27),L[k],21,UI.WHITE,fb)
func say_tip(s:String,t:=5.0): tip=s; tip_t=t
func popups():
	for p in pops:
		if mv.cam.is_position_behind(p.p): continue
		var q=scr(p.p); var a=clampf(3.0*(1.0-p.t),0,1); var s=p.s*(1.0+.5*exp(-p.t*16)); tx(q+Vector2(0,-p.t*46),p.x,int(s),Color(p.c,a),fb,1,10)
func draw_ban():
	var k=1.0-pow(1.0-clampf(ban.t/.22,0,1),3); var o=clampf((ban.d-ban.t)/.25,0,1); var a=k*o; var c=Vector2(size.x/2,size.y*(.80 if cine else .33)); var w=maxf(fb.get_string_size(ban.a,0,-1,58).x,fm.get_string_size(ban.b,0,-1,28).x)+110; w*=k; var h=112.0 if ban.b!="" else 84.0
	draw_colored_polygon(PackedVector2Array([c+Vector2(-w/2+18,-h/2),c+Vector2(w/2+18,-h/2),c+Vector2(w/2-18,h/2),c+Vector2(-w/2-18,h/2)]),Color(ban.c,.92*a)); tx(c+Vector2(0,20 if ban.b=="" else 4),ban.a,58,Color(1,1,1,a),fb,1,6)
	if ban.b!="": tx(c+Vector2(0,42),ban.b,28,Color(1,1,1,a*.95),fm)
