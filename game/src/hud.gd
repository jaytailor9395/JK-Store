class_name Hud extends Control
# On-screen score, stick, buttons, timing ring and messages
signal pause; signal skip; signal angle
var sim:Sim; var mv:MatchView; var stick:=Vector2.ZERO; var js_id:=-1; var js_o:=Vector2.ZERO; var js_p:=Vector2.ZERO; var m_id:=-1; var s_id:=-1; var bm:=Vector2.ZERO; var bs:=Vector2.ZERO; var RM:=74.0; var RS:=46.0; const RJ:=88.0; var cine:=false; var tut:=false; var focus:=""; var ang:=""
var pops:=[]; var ban:={}; var opp:="amroli"; var okit:=[]; var replay:=false; var hint:=""; var hint_t:=0.0; var flash:=0.0; var pulse:=0.0; var intro:=false; var fb:Font; var fm:Font; var rl:=0
func _ready(): set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; fb=UiFont.f(800); fm=UiFont.f(700)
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
			if replay or intro or cine: skip.emit(); return
			if p.distance_to(Vector2(size.x-46,44))<38: pause.emit(); return
			if p.distance_to(bm)<RM*1.35 and m_id<0: m_id=e.index; sim.press(); pulse=1.0; buzz(12)
			elif (Cfg.d.b2 or sim.ph==Sim.AIM) and p.distance_to(bs)<RS*1.4 and s_id<0: s_id=e.index; sim.press2(); buzz(12)
			elif Cfg.d.joy and (p.x>size.x*.5 if Cfg.d.swap else p.x<size.x*.5) and js_id<0: js_id=e.index; js_o=Vector2(clampf(p.x,size.x*.55 if Cfg.d.swap else RJ+14,size.x-RJ-14 if Cfg.d.swap else size.x*.45),clampf(p.y,size.y*.3,size.y-RJ-10)); js_p=p; upd()
		else:
			if e.index==m_id: m_id=-1; sim.release()
			if e.index==s_id: s_id=-1
			if e.index==js_id: js_id=-1; stick=Vector2.ZERO
	elif e is InputEventScreenDrag and e.index==js_id: js_p=get_global_transform_with_canvas().affine_inverse()*e.position; upd()
	elif e is InputEventKey and not e.echo:
		if e.keycode==KEY_SPACE: 
			if e.pressed: sim.press() 
			else: sim.release()
		elif e.keycode==KEY_SHIFT and e.pressed: sim.press2()
func buzz(ms:int):
	if Cfg.d.vib: Input.vibrate_handheld(ms)
func upd(): 
	var d=(js_p-js_o)*[.68,1.0,1.55][clampi(int(Cfg.d.sens),0,2)]; var L=d.length(); d=d/RJ if L<RJ else d/L; stick=Vector2(d.x,-d.y)
	if stick.length()<.14: stick=Vector2.ZERO
func _process(dt:float):
	if not sim: return
	lay(); var k=Vector2(Input.get_axis("ui_left","ui_right"),Input.get_axis("ui_down","ui_up")); sim.mv=stick if stick!=Vector2.ZERO else k.limit_length(1); pulse=move_toward(pulse,0,dt*5); hint_t-=dt; flash=move_toward(flash,0,dt*2.2)
	for p in pops: p.t+=dt
	pops=pops.filter(func(p): return p.t<1.0)
	if ban.has("t"):
		ban.t+=dt
		if ban.t>ban.d: ban={}
	queue_redraw()
func pop(tx:String,c:Color,pos:Vector3,sz:=40): pops.append({"x":tx,"c":c,"p":pos,"t":0.0,"s":sz})
func banner(a:String,b:String,c:Color,d:=2.0): ban={"a":a,"b":b,"c":c,"t":0.0,"d":d}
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
func _draw():
	if not sim: return
	if intro: tx(Vector2(size.x-30,size.y-34),Txt.t("skip"),22,Color(1,1,1,.8),fm,2,6); return
	if cine:
		draw_rect(Rect2(0,0,size.x,64),Color(0,0,0,.9)); draw_rect(Rect2(0,size.y-64,size.x,64),Color(0,0,0,.9))
		if ban.has("a"): draw_ban()
		tx(Vector2(size.x-30,size.y-22),Txt.t("skip"),20,Color(1,1,1,.6),fm,2); return
	if replay: draw_rect(Rect2(0,0,size.x,20),Color(0,0,0,.85)); draw_rect(Rect2(0,size.y-14,size.x,14),Color(0,0,0,.85))
	if not tut: score_bar()
	if replay:
		rr(Rect2(28,size.y-74,150,46),UI.RED,12); draw_circle(Vector2(52,size.y-51),7,Color.WHITE); tx(Vector2(112,size.y-41),Txt.t("replay"),26,Color.WHITE,fb); tx(Vector2(size.x-30,size.y-42),Txt.t("skip"),22,Color(1,1,1,.8),fm,2,6)
		var q=arect(); rr(q,Color(.035,.075,.11,.88),16,2,Color(1,1,1,.25)); tx(q.get_center()+Vector2(0,9),Txt.t("c_"+mv.rep_mode)+"   ›",25,UI.AMB,fb)
		var vd=mv.verdict()
		if vd!="": var o=clampf((mv.rep_i-mv.rep_land)*.12,0,1); var ce=Vector2(size.x/2,size.y*.27); rr(Rect2(ce.x-170*o,ce.y-52,340*o,104),Color(UI.TEAL if vd=="in" else UI.RED,.94),18); tx(ce+Vector2(0,22),Txt.t("in" if vd=="in" else "out"),64,Color(1,1,1,o),fb,1,6)
		return
	markers(); controls(); popups()
	if ban.has("a"): draw_ban()
	if hint_t>0.0 and hint!="": var a=clampf(hint_t*2,0,1); var s=Txt.t(hint); var w=fm.get_string_size(s,0,-1,24).x+44; rr(Rect2(size.x/2-w/2,104,w,44),Color(.03,.07,.10,.78*a),14); tx(Vector2(size.x/2,134),s,24,Color(1,1,1,a),fm)
func score_bar():
	var cx=size.x/2; var y=14.0; var w=250.0; var kh=GD.home_kit(); rr(Rect2(cx-w-58,y,w*2+116,58),Color(.035,.075,.11,.86),18,1,Color(1,1,1,.12))
	draw_colored_polygon(PackedVector2Array([Vector2(cx-w-46,y+10),Vector2(cx-w-38,y+10),Vector2(cx-w-38,y+48),Vector2(cx-w-46,y+48)]),kh[0]); draw_colored_polygon(PackedVector2Array([Vector2(cx+w+38,y+10),Vector2(cx+w+46,y+10),Vector2(cx+w+46,y+48),Vector2(cx+w+38,y+48)]),okit[0] if okit.size() else UI.RED)
	tx(Vector2(cx-w-26,y+38),Txt.t("gp"),27,UI.WHITE,fb,0); tx(Vector2(cx+w+26,y+38),Txt.t(opp),27,UI.WHITE,fb,2)
	rr(Rect2(cx-86,y-2,172,62),UI.WHITE,14); tx(Vector2(cx-44,y+45),str(sim.score[0]),46,UI.NAVY,fb); tx(Vector2(cx+44,y+45),str(sim.score[1]),46,UI.NAVY,fb); draw_line(Vector2(cx,y+10),Vector2(cx,y+48),Color(0,0,0,.18),2)
	var sv=-1 if sim.serving==0 else 1; draw_circle(Vector2(cx+sv*100,y+29),7,UI.AMB)
	if sim.best_of>1:
		for tm in 2:
			for i in (sim.best_of/2+1): draw_circle(Vector2(cx+(tm*2-1)*(16+i*17),y+72),5.5,UI.AMB if i<sim.sets[tm] else Color(1,1,1,.28))
	var p=Vector2(size.x-46,44); draw_circle(p,25,Color(.035,.075,.11,.8)); draw_rect(Rect2(p.x-9,p.y-10,6,20),UI.WHITE); draw_rect(Rect2(p.x+3,p.y-10,6,20),UI.WHITE)
	if sim.ph==Sim.RALLY and sim.rally_len>=6: tx(Vector2(cx,y+(106 if sim.best_of>1 else 92)),"%s %d"%[Txt.t("rally"),sim.rally_len],24,UI.AMB,fb,1,6)
func scr(p:Vector3)->Vector2: return mv.cam.unproject_position(p)*size/get_viewport_rect().size
func markers():
	if sim.ctl<0 or sim.human<0 or sim.ph in [Sim.DEAD,Sim.OVER]: return
	var a=mv.ath[sim.ctl]; var p=a.position+Vector3.UP*(2.05*a.height)
	if not mv.cam.is_position_behind(p):
		var q=scr(p); var b=sin(sim.t*6.0)*3.0; draw_colored_polygon(PackedVector2Array([q+Vector2(-11,-16+b),q+Vector2(11,-16+b),q+Vector2(0,-2+b)]),UI.AMB); tx(q+Vector2(0,-22+b),sim.pl[sim.ctl].name,20,Color.WHITE,fm,1,6)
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
	if hot: ring(bm,RM+4,Color(.25,1,.6),7)
	tx(bm+Vector2(0,13),Txt.t(cx[0]),34 if Txt.t(cx[0]).length()<6 else 29,Color(1,1,1,1.0 if act else .6),fb)
	if id>0 and id-sim.t>-.1 and Cfg.d.ring: var k=clampf((id-sim.t)/.8,0,1); ring(bm,RM+4+k*58,Color(1,.85,.3,1.0-k*.7),5)
	if cx[0]=="b_serve" and sim.charge_t>=0: # power dial
		var q=sim.power_now(); ring(bm,RM+16,Color(0,0,0,.45),14,-PI*.5,PI*1.5); ring(bm,RM+16,Color(.25,.95,.5,.9),14,-PI*.5+TAU*.69,-PI*.5+TAU*.83); ring(bm,RM+16,Color(.95,.3,.2,.8),14,-PI*.5+TAU*.88,-PI*.5+TAU*.995); var an=-PI*.5+TAU*q; ring(bm,RM+16,Color(1,1,1,.95),6,-PI*.5,an); draw_circle(bm+Vector2(cos(an),sin(an))*(RM+16),10,Color.WHITE)
	if focus!="": var fc={"main":bm,"second":bs,"stick":js_o}[focus]; var fr={"main":RM,"second":RS,"stick":RJ}[focus]; var pu=.5+.5*sin(Time.get_ticks_msec()*.008); ring(fc,fr+12+10*pu,Color(1,.85,.2,.95-.4*pu),7)
	if cx[1]!="": draw_circle(bs+Vector2(0,4),RS,Color(0,0,0,.35)); draw_circle(bs,RS,Color(.055,.49,.525,.92)); ring(bs,RS-2,Color(1,1,1,.7),3); tx(bs+Vector2(0,8),Txt.t(cx[1]),22 if Txt.t(cx[1]).length()<6 else 18,Color.WHITE,fb)
func popups():
	for p in pops:
		if mv.cam.is_position_behind(p.p): continue
		var q=scr(p.p); var a=clampf(3.0*(1.0-p.t),0,1); var s=p.s*(1.0+.5*exp(-p.t*16)); tx(q+Vector2(0,-p.t*46),p.x,int(s),Color(p.c,a),fb,1,10)
func draw_ban():
	var k=1.0-pow(1.0-clampf(ban.t/.22,0,1),3); var o=clampf((ban.d-ban.t)/.25,0,1); var a=k*o; var c=Vector2(size.x/2,size.y*(.80 if cine else .27)); var w=maxf(fb.get_string_size(ban.a,0,-1,58).x,fm.get_string_size(ban.b,0,-1,28).x)+110; w*=k; var h=112.0 if ban.b!="" else 84.0
	draw_colored_polygon(PackedVector2Array([c+Vector2(-w/2+18,-h/2),c+Vector2(w/2+18,-h/2),c+Vector2(w/2-18,h/2),c+Vector2(-w/2-18,h/2)]),Color(ban.c,.92*a)); tx(c+Vector2(0,20 if ban.b=="" else 4),ban.a,58,Color(1,1,1,a),fb,1,6)
	if ban.b!="": tx(c+Vector2(0,42),ban.b,28,Color(1,1,1,a*.95),fm)
