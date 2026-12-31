class_name Stats extends Control
# The match in numbers: the two teams side by side, every player, where the smashes and serves fell, the block along the net, the length of the rallies
var m; var book:Book; var tab:=0; var col:=[Color.TEAL,Color.RED]; var na:=""; var nb:=""; var body:Control; var tabs:HBoxContainer; var from_ph:=-1
static func T(g:String,h:String)->String: return Txt.p(g,h)
static func open(main,layer:Node,t:=0)->Stats:
	var s=Stats.new(); s.m=main; s.book=main.book; s.tab=t; s.na=main.hud.na; s.nb=main.hud.nb; s.col=[GD.home_kit()[0],main.hud.okit[0]]; s.from_ph=main.sim.ph if main.state=="match" else -1; layer.add_child(s); return s
func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme=Theme.new(); for i in 2: if col[i].get_luminance()<.12: col[i]=col[i].lightened(.25)
	var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.72); sh.set_anchors_preset(PRESET_FULL_RECT); add_child(sh); var p=UI.sheet(); p.set_anchors_and_offsets_preset(PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,14); add_child(p); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",10); p.add_child(v); tabs=HBoxContainer.new(); tabs.add_theme_constant_override("separation",10); v.add_child(tabs); body=Control.new(); body.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(body); body.draw.connect(paint); body.resized.connect(body.queue_redraw); fill()
func fill():
	for c in tabs.get_children(): c.queue_free()
	var c=UI.chips([T("સરખામણી","तुलना"),T("ખેલાડી","खिलाड़ी"),T("સ્મેશ નો નકશો","स्मैश का नक्शा"),T("સર્વિસ નો નકશો","सर्विस का नक्शा"),T("બ્લોક ની દિવાલ","ब्लॉक की दीवार"),T("રૈલી","रैली")],tab,func(i): tab=i; m.sfx.click(); body.queue_redraw(),20); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; tabs.add_child(c); var x=UI.btn("✕",close,26,UI.RED); x.custom_minimum_size=Vector2(64,48); tabs.add_child(x)
func close(): m.sfx.click(); m.stats_=null; queue_free()
func _process(_dt:float): if from_ph==Sim.BREAK and (m.sim==null or m.sim.ph!=Sim.BREAK): close() # play goes on: out of the way
func tx(p:Vector2,s:String,z:int,c:Color,al:=1,w:=800): var f=UiFont.f(w); var l=f.get_string_size(s,0,-1,z).x; body.draw_string(f,p-Vector2([0.0,l*.5,l][al],0),s,0,-1,z,c)
func rr(r:Rect2,c:Color,rad:=10): body.draw_style_box(UI.sb(c,rad,0),r)
func paint(): [duel,players,func(): maps(book.atk,"att"),func(): maps(book.srv,"srv"),wall,rallies][tab].call()
func head(tm:int,r:Rect2): rr(r,Color(col[tm].darkened(.15),.95),8); tx(r.get_center()+Vector2(0,9),na if tm==0 else nb,24,UI.WHITE)
func duel():
	var W=body.size.x; var H=body.size.y; var D=book.duel(); var N={"pt":T("કુલ પોઇન્ટ","कुल पॉइंट"),"pct":T("સ્મેશ સફળ %","स्मैश सफल %"),"kill":Txt.t("s_kill"),"blk":Txt.t("s_block"),"ace":Txt.t("s_ace"),"dig":Txt.t("s_dig"),"err":T("ભૂલ","गलती"),"vv":T("સૌથી ઝડપી સ્મેશ (km/h)","सबसे तेज़ स्मैश (km/h)"),"vs":T("સૌથી ઝડપી સર્વિસ (km/h)","सबसे तेज़ सर्विस (km/h)")}; var cx=W*.5; var bw=W*.5-190; head(0,Rect2(cx-190-bw,0,bw,40)); head(1,Rect2(cx+190,0,bw,40)); var rh=minf(46.0,(H-150)/D.size())
	for i in D.size():
		var q=D[i]; var y=52+i*rh; var mx=maxf(1.0,maxf(q[1],q[2])); tx(Vector2(cx,y+rh*.62),N[q[0]],21,Color(1,1,1,.9),1,700)
		for tm in 2:
			var v=float(q[1+tm]); var l=(bw-70)*v/mx; var best=v>float(q[2-tm]) if q[3] else v<float(q[2-tm]); var x=cx-190-l if tm==0 else cx+190.0; rr(Rect2(cx-190-(bw-70) if tm==0 else cx+190,y+rh*.24,bw-70,rh*.46),Color(1,1,1,.07),6); if l>8: rr(Rect2(x,y+rh*.24,l,rh*.46),Color(col[tm],1.0 if best else .55),6)
			tx(Vector2(cx-190-bw+30 if tm==0 else cx+190+bw-30,y+rh*.66),str(int(v)),26,UI.AMB if best else UI.WHITE)
	# momentum of the whole match: above the line ours, below theirs
	var P=book.pts; var y0=H-46.0; tx(Vector2(4,H-84),T("મેચ નો જોર","मैच का ज़ोर"),17,UI.AMB,0,700); body.draw_line(Vector2(0,y0),Vector2(W,y0),Color(1,1,1,.25),1.5); if P.size()<2: return
	var dx=W/float(P.size()); var last=0.0
	for i in P.size():
		var a=float(P[i+1].m0) if i+1<P.size() else book.mom; var h=a*36.0; body.draw_rect(Rect2(i*dx+1,y0-maxf(h,0.0),maxf(1.5,dx-2),absf(h)+1.0),Color(col[0 if a>=0 else 1].lightened(.12),.95)); last=a
		if i>0 and P[i].set!=P[i-1].set: body.draw_line(Vector2(i*dx,y0-40),Vector2(i*dx,y0+40),UI.AMB,2)
func players():
	var W=body.size.x; var H=body.size.y; var K=[["srv",T("સર્વિસ","सर्विस")],["ace",Txt.t("s_ace")],["att",T("હુમલા","हमले")],["kill",Txt.t("s_kill")],["pct","%"],["blk",Txt.t("s_block")],["dig",Txt.t("s_dig")],["err",T("ભૂલ","गलती")],["vv","km/h"],["jump","cm"]]
	for tm in 2:
		var x=tm*(W*.5+8); var w=W*.5-8; head(tm,Rect2(x,0,w,36)); var L=book.pt.values().filter(func(r): return r.team==tm); L.sort_custom(func(a,b): return a.kill*3+a.blk*3+a.ace*3+a.dig-a.err>b.kill*3+b.blk*3+b.ace*3+b.dig-b.err); var c0=x+150; var cw=(w-150)/K.size()
		for i in K.size(): var z=15; while UiFont.f(700).get_string_size(K[i][1],0,-1,z).x>cw-3 and z>9: z-=1
		for i in K.size(): fitx(Vector2(c0+cw*(i+.5),62),K[i][1],cw-3)
		var rh=minf(50.0,(H-74)/maxf(6.0,L.size()))
		for j in L.size():
			var r=L[j]; var y=72+j*rh; rr(Rect2(x,y,w,rh-5),Color(1,1,1,.10 if j==0 else .055),8); tx(Vector2(x+10,y+rh*.62),r.num,21,UI.AMB,0); tx(Vector2(x+46,y+rh*.62),r.name,19,UI.WHITE,0)
			for i in K.size():
				var v=int(round(100.0*mini(r.kill,r.att)/r.att)) if K[i][0]=="pct" and r.att>0 else 0 if K[i][0]=="pct" else int(round(r[K[i][0]])); tx(Vector2(c0+cw*(i+.5),y+rh*.62),str(v) if v>0 else "-",20,UI.WHITE if v>0 else Color(1,1,1,.32))
func fitx(p:Vector2,s:String,w:float):
	var z=15
	while UiFont.f(700).get_string_size(s,0,-1,z).x>w and z>8: z-=1
	tx(p,s,z,Color(1,1,1,.66),1,700)
const RES:={"kill":"4fe08a","ace":"4fe08a","dug":"ffd34d","in":"ffd34d","out":"ff5a45","net":"ff5a45","block":"4aa3ff"}
static func court(c:CanvasItem,r:Rect2,L:Array,k:Color,al:=1.0,heat:=false,own:=99.0): # whole court from above, the attacker at the bottom. L: shots
	var hor=r.size.x>r.size.y; own=minf(own,Sim.HL+1.3); var ln=Sim.HL+1.3+own; var sc=minf(r.size.x/(Sim.HW*2+2.4),r.size.y/ln) # own: how much of the attacker's half is shown
	if hor: sc=minf(r.size.y/(Sim.HW*2+2.0),r.size.x/ln)
	var mid=(own-Sim.HL-1.3)*.5; var o=r.get_center()-(Vector2(-mid,0) if hor else Vector2(0,mid))*sc; var at=func(p:Vector2)->Vector2: return o+(Vector2(-p.y,p.x) if hor else p)*sc # lying down when there is more room that way: the attack goes to the right
	var h=Vector2(Sim.HW,Sim.HL); var box=func(a:Vector2,b:Vector2)->Rect2: return Rect2(at.call(a),Vector2.ZERO).expand(at.call(b))
	c.draw_style_box(UI.sb(Color(.50,.33,.20,.95*al),6,0),box.call(-h-Vector2(.9,1.2),Vector2(h.x+.9,own))); c.draw_rect(box.call(-h,Vector2(h.x,minf(h.y,own))),Color(.74,.52,.33,al)); if heat: zones(c,L,at,box,al)
	c.draw_rect(box.call(-h,Vector2(h.x,minf(h.y,own))),Color(1,1,1,.92*al),false,2.0)
	for z in [-3.0,3.0]: if Sim.HL>8.0 and z<own: c.draw_line(at.call(Vector2(-h.x,z)),at.call(Vector2(h.x,z)),Color(1,1,1,.6*al),1.4)
	c.draw_line(at.call(Vector2(-h.x-.6,0)),at.call(Vector2(h.x+.6,0)),Color(UI.NAVY,al),4.0)
	for q in L:
		if not q.has("b"): continue
		var a=at.call(q.a.clamp(-h-Vector2(.8,1.1),Vector2(h.x+.8,own-.1))); var b=at.call(q.b.clamp(-h-Vector2(.8,1.1),h+Vector2(.8,1.1))); var cc=Color(RES.get(q.res,"ffffff"))
		if L.size()<=14: c.draw_line(a,b,Color(cc,(.95 if L.size()==1 else .45)*al),3.0 if L.size()==1 else 2.0,true); c.draw_circle(a,3.0,Color(k,al))
		var rd=6.0 if L.size()<=14 else 5.0
		if q.res in ["out","net"]: c.draw_line(b-Vector2(rd,rd),b+Vector2(rd,rd),Color(cc,al),3,true); c.draw_line(b-Vector2(rd,-rd),b+Vector2(rd,-rd),Color(cc,al),3,true)
		else: c.draw_circle(b,rd+1.5,Color(.05,.09,.12,.8*al)); c.draw_circle(b,rd,Color(cc,al))
static func zones(c:CanvasItem,L:Array,at:Callable,box:Callable,al:float): # the six places: how much fell in each
	var n={}; var all=0
	for q in L:
		if q.has("b") and q.b.y<0.0 and not q.res in ["out","net","block"]: var z=Book.zone(q.b); n[z]=n.get(z,0)+1; all+=1
	var X=Sim.HW/3.0; var fz=Sim.HL/3.0; var R={2:[-Sim.HW,-fz,0],3:[-X,-fz,0],4:[X,-fz,0],1:[-Sim.HW,-Sim.HL,-fz],6:[-X,-Sim.HL,-fz],5:[X,-Sim.HL,-fz]}
	for z in R: var q=R[z]; var r:Rect2=box.call(Vector2(q[0],q[1]),Vector2(q[0]+X*2,q[2])); var k=float(n.get(z,0))/maxf(1.0,all); c.draw_rect(r,Color(.86,.20,.10,.72*minf(1.0,k*2.2)*al)); c.draw_rect(r,Color(1,1,1,.22*al),false,1); var f=UiFont.f(800); var s="%d%%"%int(round(k*100)) if all>0 else str(z); c.draw_string(f,r.position+Vector2(6,20),str(z),0,-1,16,Color(1,1,1,.6*al)); var w=f.get_string_size(s,0,-1,22).x; if all>0: c.draw_string_outline(f,r.get_center()+Vector2(-w*.5,8),s,0,-1,22,6,Color(0,0,0,.55*al)); c.draw_string(f,r.get_center()+Vector2(-w*.5,8),s,0,-1,22,Color(1,1,1,al))
func maps(A:Array,k:String):
	var W=body.size.x; var H=body.size.y
	for tm in 2:
		var L=A.filter(func(q): return q.t==tm); var x=tm*(W*.5+8); var w=W*.5-8; head(tm,Rect2(x,0,w,36)); court(body,Rect2(x,46,w,H-122),L,col[tm],1.0,true,3.6 if k=="att" else 99.0); var ok=L.filter(func(q): return q.get("res","") in ["kill","ace"]).size(); var bad=L.filter(func(q): return q.get("res","") in ["out","net"]).size(); var bl=L.filter(func(q): return q.get("res","")=="block").size(); var y=H-56; var it=[["4fe08a",T("પોઇન્ટ","पॉइंट") if k=="att" else Txt.t("s_ace"),ok],["ffd34d",T("ઉપાડ્યો","उठाया") if k=="att" else T("રમ્યો","खेला"),L.size()-ok-bad-bl],["ff5a45",T("બહાર / નેટ","बाहर / नेट"),bad]]; if k=="att": it.append(["4aa3ff",Txt.t("s_block"),bl])
		var cw=w/it.size()
		for i in it.size(): body.draw_circle(Vector2(x+i*cw+14,y+14),8,Color(it[i][0])); tx(Vector2(x+i*cw+28,y+21),"%s %d"%[it[i][1],it[i][2]],19,UI.WHITE,0,700)
		var sp=0.0; for q in L: sp+=q.v
		if L.size(): tx(Vector2(x+w*.5,y+50),T("%d માંથી %d સફળ, સરેરાશ %d km/h","%d में से %d सफल, औसत %d km/h")%[L.size(),ok,int(sp/L.size())],17,Color(1,1,1,.7),1,700)
func wall(): # the net from the front: where the blocks met the ball
	var W=body.size.x; var H=body.size.y; var hh=(H-20)*.5
	for tm in 2:
		var y=tm*(hh+12); var L=book.blk.filter(func(q): return q.t==tm); head(tm,Rect2(0,y,230,36)); var ok=L.filter(func(q): return q.res=="stuff").size(); tx(Vector2(8,y+66),T("બ્લોક પોઇન્ટ: %d","ब्लॉक पॉइंट: %d")%book.sum(tm,"blk"),20,UI.WHITE,0,700); tx(Vector2(8,y+94),T("હાથ લાગ્યો: %d","हाथ लगा: %d")%L.size(),18,Color(1,1,1,.75),0,700); tx(Vector2(8,y+120),T("હાથ થી બહાર: %d","हाथ से बाहर: %d")%L.filter(func(q): return q.res=="tool").size(),18,Color(1,1,1,.75),0,700)
		var x0=270.0; var w=W-x0-20; var ny=y+hh*.60; var nh=hh*.34; var c=Color(1,1,1,.30)
		for i in 41: body.draw_line(Vector2(x0+w*i/40.0,ny),Vector2(x0+w*i/40.0,ny+nh),c,1)
		for i in 7: body.draw_line(Vector2(x0,ny+nh*i/6.0),Vector2(x0+w,ny+nh*i/6.0),c,1)
		body.draw_rect(Rect2(x0,ny-5,w,8),UI.WHITE); for d in [0.0,1.0]: body.draw_rect(Rect2(x0+w*d-3,ny-hh*.5,6,hh*.5+nh+12),UI.RED if true else UI.WHITE)
		var bars=[]; bars.resize(9); bars.fill(0)
		for q in L: bars[clampi(int((q.x/Sim.HW*.5+.5)*9),0,8)]+=1
		var mx=maxi(1,bars.max()); for i in 9: var h=hh*.44*bars[i]/mx; if h>0: rr(Rect2(x0+w*(i+.12)/9.0,ny-5-h,w*.76/9.0,h),Color(col[tm],.42),6)
		for q in L: var p=Vector2(x0+w*(clampf(q.x/Sim.HW,-1.05,1.05)*.5+.5),ny-5-clampf((q.y-Sim.NET)*hh*.62,-10,hh*.46)); body.draw_circle(p,8,Color(.05,.09,.12,.9)); body.draw_circle(p,6,Color("4fe08a") if q.res=="stuff" else Color("ff5a45") if q.res=="tool" else Color("ffd34d"))
func rallies(): # every rally as a column, coloured by who won it
	var W=body.size.x; var H=body.size.y; var P=book.pts; if P.is_empty(): tx(Vector2(W*.5,H*.5),T("હજી એક પણ પોઇન્ટ નથી","अभी एक भी पॉइंट नहीं"),26,Color(1,1,1,.7)); return
	var mx=4; var sm=0; for q in P: mx=maxi(mx,q.r); sm+=q.r
	tx(Vector2(0,28),T("સૌથી લાંબી રૈલી: %d વાર અડ્યા    સરેરાશ: %.1f","सबसे लंबी रैली: %d बार छुआ    औसत: %.1f")%[mx if P.any(func(q): return q.r==mx) else sm,float(sm)/P.size()],23,UI.WHITE,0); var y0=H-34; var h=H-96; var dx=minf(34.0,W/float(P.size()))
	for g in range(0,mx+1,5): body.draw_line(Vector2(0,y0-h*g/mx),Vector2(W,y0-h*g/mx),Color(1,1,1,.10),1); tx(Vector2(W-4,y0-h*g/mx-4),str(g),14,Color(1,1,1,.45),2,700)
	for i in P.size():
		var q=P[i]; rr(Rect2(i*dx+2,y0-h*q.r/mx,maxf(3,dx-4),h*q.r/mx),col[q.w],4); if dx>17: tx(Vector2(i*dx+dx*.5,y0+18),str(q.s[q.w]),13,Color(1,1,1,.6),1,700)
		if i>0 and q.set!=P[i-1].set: body.draw_line(Vector2(i*dx,y0-h),Vector2(i*dx,y0+8),UI.AMB,2)
