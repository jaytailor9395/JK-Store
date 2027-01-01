class_name Board extends Control
# Everything on the screen that stands still: score, point after point, momentum, three touches, speed gun, rotation, the last shot.
# It is drawn again only when something in it changes, so it costs nothing while the ball is in the air.
var hud; var book:Book; var sig:=""; var hot:=0.0; var fb:Font; var fm:Font; var sc_t:=[-9.0,-9.0]; var old:=[0,0]; var tm_:=0.0
func _ready(): set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; show_behind_parent=true; fb=UiFont.f(800); fm=UiFont.f(700)
func S()->Sim: return hud.sim
func level()->int: return int(Cfg.d.get("brd",1)) # 0 the score only, 1 more between the rallies, 2 always
func live()->bool: return S().ph in [Sim.RALLY,Sim.TOSS]
func rich()->bool: return level()>0 and not S().noscore and not hud.replay and hud.rvk=="" and hud.drama=="" and S().ph!=Sim.BREAK
func _process(dt:float):
	tm_+=dt; var s=S(); if s==null or not hud.visible: return
	visible=not hud.intro and not hud.cine and not hud.tut; if not visible: return
	if book: book.tick()
	var sc=hud.keep if hud.keep.size()==2 else s.score
	for i in 2:
		if sc[i]!=old[i]:
			if sc[i]>old[i]: sc_t[i]=tm_
			old[i]=sc[i]
	var moving=tm_-maxf(sc_t[0],sc_t[1])<.6 or book and (s.t-book.rot_t<1.0 or gun_on()) or need()!=0
	var k="%d %d %s %s %d %d %d %d %s %d %d %s %s %s %d %d %d %s"%[sc[0],sc[1],str(s.sets),str(s.set_scores),s.serving,ceili(hud.clock),s.ph,s.touches if live() else 0,hud.goal,s.poss,s.rally_len if live() else 0,hud.na,hud.nb,str(hud.replay)+hud.rvk+hud.drama,book.seq if book else 0,level(),s.best_of,str(size)]
	k+=str(s.reviews)+("1" if s.t-(book.gun.spike.t if book else 0.0)<6.0 else "0")+("s" if shot_on() else "")
	if k!=sig or moving or hot>0.0: sig=k; queue_redraw()
	hot=.05 if moving else hot-dt
func gun_on()->bool: var t=S().t; return t-maxf(book.gun.serve.t,maxf(book.gun.spike.t,book.gun.jump.t))<.9
func need()->int: # 0 nothing, 1 set point, 2 match point
	var s=S(); if s.noscore or hud.clock>=0.0 or s.ph in [Sim.OVER,Sim.BREAK] or s.set_over: return 0
	var g=s.set_target()
	for h in 2:
		if s.score[h]>=g-1 and s.score[h]>s.score[1-h]: return 2 if s.sets[h]==s.best_of/2 else 1
	return 0
func shot_on()->bool: return book!=null and S().ph==Sim.DEAD and book.last.size()>0 and S().t-S().ph_t>.5
func tx(p:Vector2,s:String,z:int,c:Color,f:Font=null,al:=1,ol:=0):
	if f==null: f=fb
	var w=f.get_string_size(s,0,-1,z).x; var q=p-Vector2([0.0,w*.5,w][al],0)
	if ol>0: draw_string_outline(f,q,s,0,-1,z,ol,Color(0,0,0,.65*c.a))
	draw_string(f,q,s,0,-1,z,c)
func rr(r:Rect2,c:Color,rad:=14,bw:=0,bc:=Color.WHITE): draw_style_box(UI.sb(c,rad,0,bw,bc),r)
const DARK=Color(.035,.075,.11,.88)
func _draw():
	var s=S(); if s==null: return
	if hud.replay:
		draw_rect(Rect2(0,0,size.x,12),Color(0,0,0,.85))
		if hud.tag.size(): # whose replay this is
			var q=Rect2(18,70,252,63); var i=int(hud.sim.t/5.0)%hud.tag.size(); draw_style_box(UI.sb(Color(UI.WHITE,.96),8,0),q.grow(5)); draw_texture_rect(hud.tag[i],q,false); rr(Rect2(13,40,150,26),UI.AMB,6); tx(Vector2(88,59),Txt.p("રીપ્લે સ્પોન્સર","रीप्ले स्पॉन्सर"),16,UI.NAVY)
	score(s); if book==null: return
	if rich():
		if not live() or level()==2: strip(s)
		if live() or s.ph==Sim.AIM: three(s)
		elif s.ph!=Sim.OVER: chips(s)
		if s.ph!=Sim.OVER and cam0(): meters(s)
		if not cam0(): pass
		elif shot_on(): shot(s)
		elif s.ph in [Sim.SETUP,Sim.AIM] and s.cnt(0)==6: rota(s)
	elif not s.noscore and level()>0 and hud.rvk=="" and hud.drama=="" and s.ph!=Sim.BREAK: strip(s)
func col(tm:int)->Color: var c:Color=GD.home_kit()[0] if tm==0 else hud.okit[0] if hud.okit.size() else UI.RED; return c.lightened(.22) if c.get_luminance()<.12 else c
# ---------- the score
func score(s:Sim):
	var cx=size.x/2; var y=14.0; var w=290.0; var kh=GD.home_kit(); rr(Rect2(cx-w-58,y,w*2+116,58),Color(.035,.075,.11,.88),18,1,Color(1,1,1,.12))
	for q in [[-1,kh[0]],[1,hud.okit[0] if hud.okit.size() else UI.RED]]: var x=cx+q[0]*(w+42); draw_colored_polygon(PackedVector2Array([Vector2(x-4,y+10),Vector2(x+4,y+10),Vector2(x+4,y+48),Vector2(x-4,y+48)]),q[1])
	var many=s.best_of>1; var inn=158.0 if many else 126.0; Style.emblem(self,Vector2(cx-w-12,y+29),21,Cfg.d.emb); tx(Vector2(cx-w+16,y+38),hud.na,hud.fit(hud.na,27,w-16-inn),UI.WHITE,fb,0); tx(Vector2(cx+w+26,y+38),hud.nb,hud.fit(hud.nb,27,w+26-inn),UI.WHITE,fb,2)
	rr(Rect2(cx-86,y-2,172,62),UI.WHITE,14); var sc=hud.keep if hud.keep.size()==2 else s.score
	for tm in 2: # a new point jumps
		var u=clampf((tm_-sc_t[tm])/.5,0,1); var k=1.0+.55*sin(u*PI)*(1.0-u); var c=Vector2(cx+(tm*2-1)*44,y+29); if u<1.0: draw_circle(c,34*(1.0-u*.4),Color(UI.AMB,.75*(1.0-u)))
		tx(c+Vector2(0,16*k),str(sc[tm]),int(46*k),UI.NAVY,fb)
	draw_line(Vector2(cx,y+10),Vector2(cx,y+48),Color(0,0,0,.18),2)
	if many:
		for tm in 2: var x=cx+(tm*2-1)*106; rr(Rect2(x-15,y+12,30,34),UI.AMB if s.sets[tm]>s.sets[1-tm] else Color(1,1,1,.20),7); tx(Vector2(x,y+39),str(s.sets[tm]),26,UI.NAVY if s.sets[tm]>s.sets[1-tm] else UI.WHITE,fb)
	Gfx.ball(self,Vector2(cx+(-1 if s.serving==0 else 1)*(136 if many else 104),y+29),9.0,.3)
	if hud.clock>=0.0: var cs="%d:%02d"%[int(hud.clock)/60,int(hud.clock)%60]; rr(Rect2(cx-52,y+64,104,40),UI.RED if hud.clock<20.0 else DARK,12); tx(Vector2(cx,y+94),cs,28,UI.WHITE,fb)
	if hud.goal!="": var gw=fm.get_string_size(hud.goal,0,-1,20).x+30; var gy=y+(108.0 if hud.clock>=0 or strip_on() else 66.0); rr(Rect2(cx-gw/2,gy,gw,34),Color(.035,.075,.11,.80),10); tx(Vector2(cx,gy+24),hud.goal,20,UI.AMB,fm)
	if book and level()>0 and not s.noscore and book.pts.size()>0: # who has the wind behind them
		var m=book.mom*(1 if s.human!=1 else 1); var L=w+40.0; var by=y+54.0; draw_rect(Rect2(cx-L,by,L*2,4),Color(1,1,1,.14)); var c=col(0 if m>=0 else 1); draw_rect(Rect2(cx-86-(L-86)*m if m>0 else cx+86,by,(L-86)*absf(m),4),c.lightened(.15))
	var p=Vector2(size.x-46,44); draw_circle(p,25,Color(.035,.075,.11,.8)); draw_rect(Rect2(p.x-9,p.y-10,6,20),UI.WHITE); draw_rect(Rect2(p.x+3,p.y-10,6,20),UI.WHITE)
func strip_on()->bool: return book!=null and level()>0 and not S().noscore and (not live() or level()==2) and book.pts.size()>0 and hud.rvk=="" and hud.drama=="" and S().ph!=Sim.BREAK
const WC:={"kill":"f5a524","tool":"f5a524","ace":"35c27a","block":"4aa3ff"} # how the point was won; grey: a mistake
func strip(s:Sim): # every point of this set, one after another
	var P=book.this_set(); if P.is_empty() or hud.clock>=0.0: return
	var cx=size.x/2; var cw=26.0; var n=mini(P.size(),24); P=P.slice(P.size()-n); var w=n*cw+14; var x=cx-w*.5; var y=77.0; rr(Rect2(x,y,w,45),Color(.035,.075,.11,.80),10); draw_line(Vector2(x+8,y+22.5),Vector2(x+w-8,y+22.5),Color(1,1,1,.16),1)
	for i in n:
		var q=P[i]; var c=Vector2(x+7+cw*(i+.5),y+(11.5 if q.w==0 else 33.5)); var k=1.0
		if i==n-1: k=1.0+.5*(1.0-clampf((tm_-maxf(sc_t[0],sc_t[1]))/.5,0,1))
		rr(Rect2(c.x-11.5*k,c.y-9.5*k,23*k,19*k),Color(WC.get(q.why,"6b7780")),6); tx(c+Vector2(0,5.8*k),str(q.s[q.w]),int(16*k),UI.NAVY if WC.has(q.why) else UI.WHITE,fb); draw_circle(Vector2(c.x,y+(33.5 if q.w==0 else 11.5)),1.8,Color(1,1,1,.30))
	var S2=s.set_scores
	for i in S2.size(): # the sets that are over
		if i>=s.set_no-1 and not s.ph==Sim.OVER: continue
		var bx=x+w+8+i*66; if bx+60>size.x-150: break
		rr(Rect2(bx,y+6,60,32),Color(.035,.075,.11,.80),8,1,Color(col(0 if S2[i][0]>S2[i][1] else 1),.9)); tx(Vector2(bx+30,y+29),"%d-%d"%[S2[i][0],S2[i][1]],19,UI.WHITE,fb)
func three(s:Sim): # one, two, three touches: pass, set, smash
	var cx=size.x/2; var y=(128.0 if strip_on() else 82.0); if hud.goal!="": y+=40
	if s.ph==Sim.RALLY and s.rally_len>=3: rr(Rect2(cx-62,y,124,32),Color(.035,.075,.11,.72),10); tx(Vector2(cx,y+23),"%s %d"%[Txt.t("rally"),s.rally_len],20,UI.AMB if s.rally_len<10 else Color("ff7a4a"),fb)
	if s.ph!=Sim.RALLY: return
	var tm=s.poss; var x=cx+(-1 if tm==0 else 1)*208.0; rr(Rect2(x-72,y-2,144,38),Color(.035,.075,.11,.72),12); var on=s.touches if s.last_team==tm else 0
	for i in 3:
		var c=Vector2(x-46+i*46,y+17); var a=i<on; draw_circle(c,15,(UI.AMB if i<2 else UI.RED) if a else Color(1,1,1,.13)); var k=UI.NAVY if a and i<2 else Color(1,1,1,1.0 if a else .55)
		match i: # hands under the ball; hands above it; the arm that hits
			0: draw_line(c+Vector2(-8,5),c+Vector2(0,1),k,3,true); draw_line(c+Vector2(8,5),c+Vector2(0,1),k,3,true); draw_circle(c+Vector2(0,-6),4,k)
			1: draw_line(c+Vector2(-6,8),c+Vector2(-4,-1),k,3,true); draw_line(c+Vector2(6,8),c+Vector2(4,-1),k,3,true); draw_circle(c+Vector2(0,-7),4,k)
			2: draw_line(c+Vector2(-7,8),c+Vector2(2,-3),k,3.5,true); draw_circle(c+Vector2(5,-7),4,k); draw_line(c+Vector2(4,3),c+Vector2(9,9),k,2,true)
func chips(s:Sim): # points in a row, set point, match point
	var cx=size.x/2; var y=128.0 if strip_on() else 82.0; if hud.goal!="": y+=40
	for tm in 2:
		if book.run[tm]>=3:
			var t=Txt.p("સળંગ %d પોઇન્ટ","लगातार %d पॉइंट")%book.run[tm]; var w=fb.get_string_size(t,0,-1,20).x+52; var x=cx+(-1 if tm==0 else 1)*188.0; rr(Rect2(x-w*.5,y,w,34),Color(col(tm).darkened(.25),.92),11,1,Color(1,1,1,.3)); var f=Vector2(x-w*.5+21,y+18); draw_colored_polygon(PackedVector2Array([f+Vector2(0,-12),f+Vector2(7,-2),f+Vector2(7,6),f+Vector2(0,11),f+Vector2(-7,6),f+Vector2(-6,-1),f+Vector2(-2,-4)]),Color("ffb02e")); draw_circle(f+Vector2(0,5),3.4,Color("fff1b0")); tx(Vector2(x+13,y+24),t,20,UI.WHITE,fb)
	var nd=need()
	if nd>0 and not hud.ban.has("a"): var t=Txt.t("matchpt" if nd==2 else "setpt"); var b=.5+.5*sin(tm_*7.0); var w=fb.get_string_size(t,0,-1,24).x+44; rr(Rect2(cx-w*.5,y,w,38),(UI.RED if nd==2 else UI.AMB).lerp(Color.WHITE,.18*b),12,2,Color(1,1,1,.35+.5*b)); tx(Vector2(cx,y+27),t,24,UI.WHITE if nd==2 else UI.NAVY,fb)
# ---------- left side: speeds that stay, rotation, last shot
func px()->float: return size.x-362.0 if Cfg.d.swap else 136.0 if hud.sim.stamina and Cfg.d.stab or Cfg.d.mini else 24.0
func cam0()->bool: return hud.mv==null or hud.mv.view==0 # a camera view keeps its picture clear
func meters(s:Sim):
	var x=px(); var y=92.0; var G=[["serve",Txt.p("સર્વિસ","सर्विस"),"km/h"],["spike",Txt.p("સ્મેશ","स्मैश"),"km/h"],["jump",Txt.p("કૂદકો","छलाँग"),"cm"]]; var L=G.filter(func(g): return book.gun[g[0]].t>-90.0); if live() and level()<2: L=L.filter(func(g): return s.t-book.gun[g[0]].t<6.0)
	if L.is_empty(): return
	rr(Rect2(x,y,214,L.size()*33+8),Color(.035,.075,.11,.78),12,1,Color(1,1,1,.14))
	for i in L.size():
		var g=book.gun[L[i][0]]; var a=s.t-g.t; var yy=y+5+i*33; var hot_=a<1.6
		if hot_: rr(Rect2(x+3,yy,208,31),Color(col(g.tm).darkened(.2),.85*clampf((1.6-a)*2.0,0,1)),9)
		var v=int(round(g.v*clampf(a/.35,0,1))); tx(Vector2(x+10,yy+21),L[i][1],16,Color(1,1,1,.85),fm,0); tx(Vector2(x+128,yy+24),str(v),25,UI.AMB if hot_ else UI.WHITE,fb,2); tx(Vector2(x+132,yy+23),L[i][2],13,Color(1,1,1,.75),fm,0)
		if g.m>0.0: var k=clampf(g.v/g.m,0,1); draw_rect(Rect2(x+10,yy+27,194*k,2.5),Color(UI.AMB,.8)); tx(Vector2(x+206,yy+11),"max",10,Color(1,1,1,.55),fm,2); tx(Vector2(x+206,yy+25),str(int(round(g.m))),15,Color(1,1,1,.85),fm,2)
func rota(s:Sim): # six places; after a side-out everybody moves one on
	var tm=book.rot_tm if s.t-book.rot_t<4.0 else maxi(s.human,0); var x=px(); var y=202.0; var w=214.0; var h=150.0; rr(Rect2(x,y,w,h),Color(.035,.075,.11,.80),12,1,Color(1,1,1,.14)); tx(Vector2(x+10,y+21),Txt.p("રોટેશન","रोटेशन"),16,UI.AMB,fm,0); tx(Vector2(x+w-10,y+21),hud.na if tm==0 else hud.nb,hud.fit(hud.na if tm==0 else hud.nb,15,95.0),Color(1,1,1,.8),fm,2)
	var P=[Vector2(.82,.75),Vector2(.82,.27),Vector2(.5,.27),Vector2(.18,.27),Vector2(.18,.75),Vector2(.5,.75)]; var G=Rect2(x+8,y+28,w-16,h-36); rr(G,Color(.62,.42,.25,.95),6); draw_rect(G.grow(-3),Color(1,1,1,.8),false,1.5); draw_line(Vector2(G.position.x-3,G.position.y+2),Vector2(G.end.x+3,G.position.y+2),UI.WHITE,3); var u=smoothstep(0.0,.9,s.t-book.rot_t) if tm==book.rot_tm else 1.0
	for i in 6:
		var p=s.pl[s.rot[tm][i]]; var a:Vector2=P[(i+1)%6].lerp(P[i],u); var c=G.position+G.size*a; var lb=p.role=="L"; var sv=s.serving==tm and i==0; draw_circle(c,16,Color("ffe14a") if lb else col(tm)); draw_arc(c,16,0,TAU,24,UI.AMB if sv else Color(1,1,1,.85),3.5 if sv else 2.0,true); tx(c+Vector2(0,6),p.num,17,UI.NAVY if lb else UI.WHITE,fb,1,0 if lb else 4)
	if u<1.0: var m=G.get_center(); draw_arc(m,16,-PI*.4,PI*1.2,24,UI.AMB,3,true); var e=m+Vector2.from_angle(PI*1.2)*16; draw_colored_polygon(PackedVector2Array([e+Vector2(-7,2),e+Vector2(7,0),e+Vector2(-1,-10)]),UI.AMB)
func shot(s:Sim): # where the last ball went
	var q=book.last; var x=px(); var y=202.0; var w=214.0; var h=176.0; rr(Rect2(x,y,w,h),Color(.035,.075,.11,.84),12,1,Color(1,1,1,.14)); tx(Vector2(x+10,y+21),{"serve":Txt.p("સર્વિસ","सर्विस"),"spike":Txt.p("સ્મેશ","स्मैश"),"tip":Txt.p("ટિપ","टिप"),"roll":Txt.p("રોલ","रोल")}.get(q.k,""),16,UI.AMB,fm,0); tx(Vector2(x+w-10,y+21),str(q.n),hud.fit(str(q.n),15,92.0),Color(1,1,1,.85),fm,2)
	Stats.court(self,Rect2(x+12,y+28,w-24,h-60),[q],col(q.t),1.0,false,99.0 if q.k=="serve" else 5.0); var L=s.last_call; var t=Txt.p("ઝોન %d","ज़ोन %d")%Book.zone(q.b) if q.res in ["kill","ace","dug","in"] else {"out":Txt.t("out"),"net":Txt.t("net"),"block":Txt.t("block")}.get(q.res,"")
	if L.get("type","")=="line" and q.res in ["kill","ace","out"] and absf(L.m)<2.0: t+="   %d cm"%int(absf(L.m)*100.0)
	tx(Vector2(x+w*.5,y+h-10),t,18,UI.WHITE,fb)
