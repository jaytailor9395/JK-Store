class_name Gfx extends Control
# The big moments on screen: smash, ace, block, save, change of ends, line-ups, a change of player, set, match and the best player.
# One at a time, drawn by hand, gone by itself. A touch never has to wait for it.
var hud; var q:=[]; var a:={}; var t:=0.0; var bits:=[]
const LEN:={"smash":2.0,"ace":2.1,"block":2.0,"save":1.15,"sides":3.2,"sub":2.4,"set":3.0,"match":3.4,"mvp":4.6,"lineup":3.6,"fault":1.8,"point":.9}
func _ready(): set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; visible=false; show_behind_parent=true # the buttons stay on top
func busy()->bool: return not a.is_empty()
func play(k:String,d:={}): # a new big one replaces a small one; the rest wait their turn
	d=d.duplicate(); d["k"]=k
	if a.is_empty() or a.k in ["save","point"]: start(d)
	elif k in ["save","point"]: return
	else:
		q.append(d)
		if q.size()>3: q.pop_front()
func start(d:Dictionary):
	a=d; t=0.0; visible=true; bits.clear(); seed_(d.k); queue_redraw()
func stop(): a={}; q.clear(); visible=false; queue_redraw()
func seed_(k:String):
	for i in {"smash":16,"ace":18,"block":14,"set":34,"match":60}.get(k,0): bits.append([randf(),randf(),randf(),randf(),randi()%5])
func _process(dt:float):
	if a.is_empty(): return
	t+=dt
	if t>=float(a.get("d",LEN[a.k])):
		if q.size(): start(q.pop_front())
		else: a={}; visible=false
	queue_redraw()
# ---------- small tools
func f8()->Font: return UiFont.f(800)
func f7()->Font: return UiFont.f(700)
func wd(s:String,z:int,f:Font)->float: return f.get_string_size(s,0,-1,z).x
func tx(p:Vector2,s:String,z:int,c:Color,al:=1,ol:=0,f:Font=null,oc:=Color(0,0,0,.7)):
	if f==null: f=f8()
	var x=p-Vector2([0.0,wd(s,z,f)*.5,wd(s,z,f)][al],0)
	if ol>0: draw_string_outline(f,x,s,0,-1,z,ol,Color(oc,oc.a*c.a))
	draw_string(f,x,s,0,-1,z,c)
func para(x:float,y:float,w:float,h:float,c:Color,sk:=.22): # the slanted plate of the whole game
	var s=h*sk*.5; draw_colored_polygon(PackedVector2Array([Vector2(x+s,y),Vector2(x+w+s,y),Vector2(x+w-s,y+h),Vector2(x-s,y+h)]),c)
static func out(x:float)->float: return 1.0-pow(1.0-clampf(x,0,1),3)
static func back(x:float)->float: x=clampf(x,0,1); return 1.0+2.4*pow(x-1.0,3)+1.4*pow(x-1.0,2)
static func ball(c:CanvasItem,p:Vector2,r:float,an:=0.0,al:=1.0): # a volleyball
	c.draw_circle(p,r,Color(.98,.96,.90,al)); var col=[Color(.96,.65,.14,al),Color(.055,.49,.525,al)]
	for i in 3:
		var u=an+TAU*i/3.0; var o=p+Vector2.from_angle(u)*r*.98
		for k in 2: c.draw_arc(o,r*(.62+.30*k),u+PI-.95+.18*k,u+PI+.95-.18*k,14,col[k],maxf(1.5,r*.16),true)
	c.draw_arc(p,r,0,TAU,30,Color(.05,.09,.12,.65*al),maxf(1.2,r*.07),true)
static func star(c:CanvasItem,p:Vector2,r:float,n:int,k:float,an:float,col:Color):
	if r<.8: return
	var P=PackedVector2Array()
	for i in n*2: P.append(p+Vector2.from_angle(an+PI*i/n)*(r if i%2==0 else r*k))
	c.draw_colored_polygon(P,col)
func word(p:Vector2,s:String,z:int,c:Color,e:Color,sc:float,al:float,rot:=0.0): # a big slanted word
	if sc<=0.01 or al<=0.0: return
	draw_set_transform_matrix(Transform2D(rot,p)*Transform2D(Vector2(sc,0),Vector2(-.16*sc,sc),Vector2.ZERO)); var f=f8(); var w=wd(s,z,f); draw_string_outline(f,Vector2(-w*.5+5,z*.36+6),s,0,-1,z,16,Color(0,0,0,.45*al)); draw_string_outline(f,Vector2(-w*.5,z*.36),s,0,-1,z,16,Color(e,al)); draw_string(f,Vector2(-w*.5,z*.36),s,0,-1,z,Color(c,al)); draw_set_transform_matrix(Transform2D.IDENTITY)
func fitz(s:String,z:int,w:float)->int:
	while z>30 and wd(s,z,f8())>w: z-=2
	return z
func plate(p:Vector2,k:float,al:float): # who did it
	var n=str(a.get("num","")); var s=str(a.get("n","")); if s=="": return
	var w1=wd(n,34,f8())+34 if n!="" else 0.0; var w=w1+wd(s,32,f8())+48; var x=p.x-w*.5*k
	para(x,p.y,w*k,46,Color(UI.NAVY,.94*al)); if n!="": para(x,p.y,w1*k,46,Color(UI.AMB,al)); tx(Vector2(x+w1*.5,p.y+35),n,34,Color(UI.NAVY,al*k))
	if k>.6: tx(Vector2(x+w1+20,p.y+34),s,32,Color(1,1,1,al),0)
func dial(p:Vector2,r:float,v:float,s:String,l:String,al:float): # a round meter with its number inside
	draw_circle(p,r+6,Color(UI.NAVY,.94*al)); draw_arc(p,r-3,0,TAU,40,Color(1,1,1,.16*al),7,true); if v>.005: draw_arc(p,r-3,-PI*.5,-PI*.5+TAU*v,40,Color(UI.AMB if v<.5 else Color("4fd08a"),al),7,true)
	tx(p+Vector2(0,10),s,int(r*.62),Color(1,1,1,al)); tx(p+Vector2(0,r+26),l,17,Color(1,1,1,al),1,5,f7())
func gauge(p:Vector2,al:float,k:float): # the speed gun: the number runs up
	var v=float(a.get("v",0.0)); if v<=0.0: return
	var s="%d"%int(round(v*k)); para(p.x,p.y,176,62,Color(UI.AMB,al)); tx(Vector2(p.x+104,p.y+49),s,52,Color(UI.NAVY,al),2); tx(Vector2(p.x+112,p.y+47),"km/h",23,Color(UI.NAVY,al),0)
# ---------- each moment
func _draw():
	if a.is_empty(): return
	var L=float(a.get("d",LEN[a.k])); var o=clampf((L-t)/.28,0,1); var C:Color=a.get("c",UI.TEAL); var W=size.x; var H=size.y
	call("d_"+a.k,L,o,C,W,H)
func d_smash(_L:float,o:float,C:Color,W:float,H:float):
	var c=Vector2(W*.5,H*.31); var e=out(t/.16); var hit=.16
	para(-40+(1.0-e)*-W,c.y-62,W+80,124,Color(C.darkened(.45),.60*o)); para(-40+(1.0-e)*W,c.y-62,W+80,7,Color(UI.AMB,o)); para(-40+(1.0-e)*-W,c.y+55,W+80,7,Color(UI.AMB,o))
	for b in bits: # speed streaks
		var u=fposmod(b[0]+t*(1.1+b[1]*1.4),1.0); var l=120+b[2]*260; para(W*1.25*u-l,c.y-54+b[3]*104,l,3+b[1]*5,Color(1,1,1,(.10+.30*b[2])*o*e))
	var bp=Vector2(lerpf(W*.92,c.x+270,out(t/hit)),lerpf(-30,c.y-14,out(t/hit)))
	if t<hit+.05:
		for i in 7: ball(self,bp+Vector2(26,-20)*i*.9,30-i*3,t*30,.34-.045*i)
	elif t<hit+.42: var u=(t-hit)/.42; star(self,bp,150*out(u*1.4),11,.42,.3,Color(1,.93,.62,(1.0-u)*.95)); draw_arc(bp,240*out(u),0,TAU,60,Color(1,1,1,(1.0-u)*.85),10*(1.0-u)+1,true)
	else: bp+=Vector2(sin(t*9)*2,0)
	if t>=hit: ball(self,bp,30,.4+t*2,o)
	var j=Vector2(randf()-.5,randf()-.5)*14*clampf(1.0-(t-.10)/.32,0,1); word(c+Vector2(-60,-4)+j,str(a.get("w","SMASH!")),fitz(str(a.get("w","SMASH!")),124,470),Color.WHITE,C.darkened(.25),lerpf(2.3,1.0,back(t/.24)),o*clampf(t/.08,0,1))
	var k=out((t-.30)/.25)
	if k>0: plate(Vector2(c.x-110,c.y+72),k,o); gauge(Vector2(c.x+110,c.y+64),o*k,out((t-.30)/.55)); if a.get("pct",-1)>=0: dial(Vector2(c.x+400,c.y+6),44,float(a.pct)/100.0*k,"%d%%"%int(a.pct*k),Txt.p("સ્મેશ સફળ","स्मैश सफल"),o*k)
func d_ace(_L:float,o:float,C:Color,W:float,H:float):
	var c=Vector2(W*.5,H*.31); var e=out(t/.30); var x0=c.x-W*.36; var x1=c.x+W*.36; var bx=lerpf(x0-160,x1,out(t/.42)); var by=c.y-6-sin(clampf(t/.42,0,1)*PI)*46
	para(x0,c.y-58,(x1-x0)*e,116,Color(C.darkened(.5),.72*o)); para(x0,c.y+52,(x1-x0)*e,6,Color(UI.AMB,o))
	for i in 3: # the target where it landed
		var u=fmod(t*.8+i*.33,1.0); draw_arc(Vector2(x1,c.y+4),24+u*92,0,TAU,48,Color(1,.86,.35,(1.0-u)*.8*o),5*(1.0-u)+1,true)
	if t<.5:
		for i in 12: draw_circle(Vector2(bx-i*22,by+i*1.5),30-i*2.2,Color(1,.80,.30,.36-.03*i))
	else: draw_circle(Vector2(x1,c.y+4),15,Color(UI.RED,o))
	# the word is written behind the ball
	var s=str(a.get("w","ACE!")); var f=f8(); var z=fitz(s,132,520); var w=wd(s,z,f); var g=c.x-w*.5-70; var shown=clampf((bx-g)/w,0,1)
	if shown>0.02:
		for l in 2: draw_string_outline(f,Vector2(g+(6 if l==0 else 0),c.y+36+(7 if l==0 else 0)),s,0,w*shown+2 if shown<1.0 else -1.0,z,16,Color(0,0,0,.45*o) if l==0 else Color(C.darkened(.3),o),TextServer.JUSTIFICATION_NONE)
		draw_string(f,Vector2(g,c.y+36),s,0,w*shown+2 if shown<1.0 else -1.0,z,Color(Color.WHITE.lerp(Color(1,.92,.55),.5+.5*sin(t*14)) if t<.8 else Color.WHITE,o),TextServer.JUSTIFICATION_NONE)
	ball(self,Vector2(bx,by),34,t*22 if t<.45 else 1.0+t*1.5,o)
	for b in bits: # sparkles
		var u=clampf((t-.40-b[0]*.25)/.9,0,1); if u<=0.0 or u>=1.0: continue
		var p=Vector2(x1,c.y)+Vector2.from_angle(b[1]*TAU)*(40+b[2]*240)*out(u); star(self,p,(7+b[3]*13)*(1.0-u),4,.28,b[0]*3+t*2,Color(1,.93,.6,(1.0-u)*o))
	var k=out((t-.45)/.25); if k>0: plate(Vector2(c.x-150,c.y+68),k,o); gauge(Vector2(c.x+90,c.y+62),o*k,out((t-.45)/.5))
func d_block(_L:float,o:float,C:Color,W:float,H:float):
	var c=Vector2(W*.5,H*.31); var n=7; var bw=66.0; var x0=c.x-n*bw*.5; var hit=.30; var kick=clampf((t-hit)/.30,0,1); var push=sin(kick*PI)*-16
	para(c.x-W*.34,c.y-60,W*.68*out(t/.2),120,Color(UI.NAVY,.66*o))
	for i in n: # a wall goes up, plank by plank
		var u=back((t-.02*absi(i-3))/.20); var h=150.0*u; var col=C.lightened(.10 if i%2==0 else 0.0); para(x0+i*bw+push,c.y+74-h,bw-5,h,Color(col.darkened(.12),.95*o),.10); para(x0+i*bw+push,c.y+74-h,bw-5,7,Color(1,1,1,.55*o),.0)
	var from=Vector2(c.x+W*.44,c.y-150); var at=Vector2(x0+n*bw+30,c.y-24); var bp=from.lerp(at,pow(clampf(t/hit,0,1),.8)) if t<hit else at+Vector2(230,150)*out((t-hit)/.55)+Vector2(0,-90*sin(clampf((t-hit)/.55,0,1)*PI))
	if t<hit:
		for i in 6: ball(self,bp+(from-at).normalized()*24*i,28-i*3,t*24,.32-.05*i)
	elif t<hit+.40: var u=(t-hit)/.40; star(self,at,130*out(u*1.5),9,.40,.2,Color(1,1,.86,1.0-u)); draw_arc(at,200*out(u),PI*.5,PI*1.5,40,Color(1,1,1,1.0-u),9*(1.0-u)+1,true)
	ball(self,bp,28,-t*9,o*clampf((hit+.95-t)/.2,0,1) if t>hit else 1.0)
	for b in bits: # splinters
		var u=clampf((t-hit)/.8,0,1); if u<=0.0 or u>=1.0: continue
		var p=at+Vector2(-1,0).rotated((b[0]-.5)*2.6)*(60+b[1]*230)*out(u)+Vector2(0,190*u*u); draw_set_transform(p,b[2]*9*u,Vector2.ONE); draw_rect(Rect2(-6-b[3]*7,-4,12+b[3]*14,8),Color(C.lightened(.3),(1.0-u)*o)); draw_set_transform(Vector2.ZERO)
	var sc=lerpf(1.9,1.0,back((t-.22)/.18)) if t>.22 else 0.0; word(c+Vector2(0,4)+Vector2(push,0),str(a.get("w","BLOCK!")),fitz(str(a.get("w","BLOCK!")),118,430),Color.WHITE,C.darkened(.45),sc,o)
	var k=out((t-.45)/.22); if k>0: plate(Vector2(c.x,c.y+84),k,o)
func d_save(_L:float,o:float,C:Color,W:float,H:float): # the rally goes on: small, high, out of the way
	var c=Vector2(W*.5,H*.265); var s=str(a.get("w","SAVE!")); var e=out(t/.18); var w=wd(s,46,f8())+130; para(c.x-w*.5*e,c.y-32,w*e,58,Color(C.darkened(.35),.86*o)); var u=clampf(t/.5,0,1); var p=Vector2(lerpf(c.x-w*.5+6,c.x-w*.5+34,u),c.y+20-sin(u*PI*.9)*56)
	draw_arc(Vector2(c.x-w*.5+30,c.y+30),46*e,PI*1.05,PI*1.65,20,Color(1,1,1,.7*(1.0-u)*o),4,true); ball(self,p,17,t*8,o); if e>.5: tx(Vector2(c.x+22,c.y+14),s,46,Color(1,1,1,o),1,8); if a.get("n","")!="": tx(Vector2(c.x+22,c.y+46),str(a.n),21,Color(UI.AMB,o),1,6)
func d_point(_L:float,_o:float,C:Color,W:float,H:float): # one more, on its way to the score
	var tm=int(a.get("tm",0)); var from:Vector2=a.get("at",Vector2(W*.5,H*.5)); var to=Vector2(W*.5+(-44 if tm==0 else 44),44); var u=clampf(t/.62,0,1); var e=u*u*(3-2*u); var p=from.lerp(to,e)+Vector2(0,-70*sin(e*PI)); var al=1.0 if u<1.0 else clampf(1.0-(t-.62)/.25,0,1); var r=30.0 if u<1.0 else 30+90*(t-.62)/.28
	if u<1.0: draw_circle(p,r,Color(C,.95)); tx(p+Vector2(0,14),"+%d"%int(a.get("pts",1)),36,Color.WHITE)
	else: draw_arc(to,r,0,TAU,40,Color(UI.AMB,al),6,true)
func d_fault(_L:float,o:float,_C:Color,W:float,H:float): # a hand on the net, a foot over the line
	var c=Vector2(W*.5,H*.31); var e=back(t/.22); var w=430.0*e; para(c.x-w*.5,c.y-58,w,116,Color(UI.RED.darkened(.1),.94*o)); var ic=Vector2(c.x-150,c.y); var bl=.5+.5*sin(t*14)
	if e<.7: return
	if a.get("f","net")=="net": # net and a hand
		for i in 5: draw_line(ic+Vector2(-34+i*17,-34),ic+Vector2(-34+i*17,34),Color(1,1,1,.75*o),2); draw_line(ic+Vector2(-34,-34+i*17),ic+Vector2(34,-34+i*17),Color(1,1,1,.75*o),2)
		draw_circle(ic+Vector2(6,2),13,Color(1,.86,.35,o)); draw_arc(ic+Vector2(6,2),22+bl*8,0,TAU,30,Color(1,.86,.35,o*(1.0-bl*.6)),4,true)
	else: # a line and a shoe
		draw_rect(Rect2(ic.x-36,ic.y+16,72,9),Color(1,1,1,o)); draw_colored_polygon(PackedVector2Array([ic+Vector2(-20,-22),ic+Vector2(-2,-22),ic+Vector2(4,-4),ic+Vector2(28,2),ic+Vector2(30,14),ic+Vector2(-20,14)]),Color(1,.86,.35,o)); draw_arc(ic+Vector2(10,18),24+bl*9,0,TAU,30,Color(1,.86,.35,o*(1.0-bl*.6)),4,true)
	tx(Vector2(c.x-96,c.y+2),str(a.get("w","")),40,Color(1,1,1,o),0,6); tx(Vector2(c.x-96,c.y+36),str(a.get("n","")),24,Color(1,1,1,.92*o),0)
func shirt(p:Vector2,s:float,c1:Color,c2:Color,n:String,al:=1.0):
	var P=PackedVector2Array([Vector2(-.30,-.5),Vector2(-.12,-.5),Vector2(0,-.40),Vector2(.12,-.5),Vector2(.30,-.5),Vector2(.56,-.24),Vector2(.40,-.06),Vector2(.31,-.14),Vector2(.31,.5),Vector2(-.31,.5),Vector2(-.31,-.14),Vector2(-.40,-.06),Vector2(-.56,-.24)]); for i in P.size(): P[i]=p+P[i]*s
	draw_colored_polygon(P,Color(c1,al)); draw_colored_polygon(PackedVector2Array([p+Vector2(-.31,.36)*s,p+Vector2(.31,.36)*s,p+Vector2(.31,.5)*s,p+Vector2(-.31,.5)*s]),Color(c2,al)); P.append(P[0]); draw_polyline(P,Color(1,1,1,.55*al),maxf(1.0,s*.03),true); tx(p+Vector2(0,s*.24),n,int(s*.50),Color(1,1,1,al),1,int(s*.09))
func d_sub(_L:float,o:float,C:Color,W:float,H:float): # one off, one on
	var c=Vector2(W*.5,H*.30); var e=out(t/.25); var w=640.0*e; para(c.x-w*.5,c.y-64,w,128,Color(UI.NAVY,.94*o)); para(c.x-w*.5,c.y-64,w,7,Color(UI.AMB,o)); if e<.6: return
	var c2:Color=a.get("c2",UI.NAVY); var u=out((t-.15)/.45)
	for s in [-1,1]:
		var x=c.x+s*170; var al=o*u; var nm=str(a.out if s<0 else a.n); var no=str(a.onum if s<0 else a.num); var y=c.y-2+(1.0-u)*26*s; shirt(Vector2(x-86,y),74,C if s>0 or not a.get("lib",false) else C,c2,no,al*(.62 if s<0 else 1.0)); tx(Vector2(x-34,c.y+4),nm,30,Color(1,1,1,al),0); tx(Vector2(x-34,c.y+34),Txt.p("બહાર","बाहर") if s<0 else Txt.p("અંદર","अंदर"),20,Color("ff8a6a",al) if s<0 else Color("6fe0a0",al),0)
		var ax=Vector2(x+118,c.y+6); var d=Vector2(0,1) if s<0 else Vector2(0,-1); var m=ax-d*4+d*fmod(t*22,9); draw_colored_polygon(PackedVector2Array([m+d*22,m+d*2+Vector2(17,0),m+d*2+Vector2(6,0),m-d*18+Vector2(6,0),m-d*18+Vector2(-6,0),m+d*2+Vector2(-6,0),m+d*2+Vector2(-17,0)]),Color("ff6a4a",al) if s<0 else Color("45c983",al))
	tx(Vector2(c.x,c.y-36),str(a.get("w",Txt.p("બદલી","बदली"))),22,Color(UI.AMB,o))
func half(r:Rect2,al:float): # a little court, net in the middle
	draw_style_box(UI.sb(Color(.72,.50,.31,.95*al),8,0),r); draw_rect(r.grow(-7),Color(1,1,1,.9*al),false,2.5); draw_line(Vector2(r.position.x+r.size.x*.5,r.position.y-6),Vector2(r.position.x+r.size.x*.5,r.end.y+6),Color(UI.NAVY,al),5)
func d_sides(_L:float,o:float,_C:Color,W:float,H:float): # the teams change ends
	var c=Vector2((W-470.0)*.5+96.0,H*.34); var e=out(t/.25); draw_style_box(UI.sb(Color(UI.NAVY,.94*o),16,0,2,Color(UI.AMB,o)),Rect2(c.x-250*e,c.y-132,500*e,268)); if e<.8: return
	tx(Vector2(c.x,c.y-96),Txt.p("સાઇડ બદલો","साइड बदलो"),32,Color(UI.AMB,o)); var r=Rect2(c.x-170,c.y-58,340,150); half(r,o); var u=smoothstep(.55,2.0,t); var K=a.kits
	for tm in 2:
		var d=-1 if tm==0 else 1; var ctr=c+Vector2(0,17)
		for i in 6: var p=Vector2(d*(48+(i%2)*62),(i/2-1)*42.0); var lp=clampf(u*1.25-i*.04,0,1); var arc=sin(lp*PI); var g=Vector2(lerpf(p.x,-p.x,lp),lerpf(p.y,d*88.0,arc)); draw_circle(ctr+g,13,Color(K[tm][0],o)); draw_arc(ctr+g,13,0,TAU,20,Color(1,1,1,.9*o),2,true)
func paper(o:float,W:float,H:float): # coloured paper from above
	var K=[Color("f5a524"),Color("c8321a"),Color("0e7c86"),Color("fff4dc"),Color("ff4f9a")]
	for b in bits: var y=fmod(b[1]+t*(.22+.25*b[2]),1.15)*H-30; var x=b[0]*W+sin(t*3+b[3]*9)*26; draw_set_transform(Vector2(x,y),t*(3+b[3]*5)+b[0]*6,Vector2(1,absf(cos(t*6+b[3]*7))*.8+.2)); draw_rect(Rect2(-8,-5,16,10),Color(K[b[4]],.95*o)); draw_set_transform(Vector2.ZERO)
static func cup(c:CanvasItem,p:Vector2,s:float,g:Color,al:float,sh:=0.0): # a cup, s high
	var P=[[-.30,-.5],[.30,-.5],[.27,-.22],[.17,.02],[.05,.10],[.05,.26],[.17,.32],[.20,.42],[-.20,.42],[-.17,.32],[-.05,.26],[-.05,.10],[-.17,.02],[-.27,-.22]]; var V=PackedVector2Array(); for q in P: V.append(p+Vector2(q[0],q[1])*s)
	for d in [-1,1]: c.draw_arc(p+Vector2(d*.30,-.30)*s,.13*s,-PI*.55 if d>0 else PI*.45,PI*.55 if d>0 else PI*1.55,18,Color(g.darkened(.12),al),.055*s,true)
	c.draw_colored_polygon(V,Color(g,al)); c.draw_colored_polygon(PackedVector2Array([p+Vector2(-.22,-.46)*s,p+Vector2(-.13,-.46)*s,p+Vector2(-.09,-.08)*s,p+Vector2(-.15,-.14)*s]),Color(1,1,1,.42*al)); c.draw_style_box(UI.sb(Color(.10,.16,.20,al),4,0),Rect2(p.x-.26*s,p.y+.42*s,.52*s,.12*s))
	var x=lerpf(-.30,.30,fmod(sh,1.0)); c.draw_line(p+Vector2(x,-.46)*s,p+Vector2(x*.55,-.02)*s,Color(1,1,1,.55*al*sin(fmod(sh,1.0)*PI)),.05*s,true); star(c,p+Vector2(0,-.27)*s,.11*s,5,.45,-PI*.5,Color(1,1,1,.92*al))
func rays(p:Vector2,r:float,c:Color,al:float):
	for i in 14: var u=TAU*i/14.0+t*.35; draw_colored_polygon(PackedVector2Array([p,p+Vector2.from_angle(u)*r,p+Vector2.from_angle(u+.20)*r]),Color(c,.16*al))
func d_set(_L:float,o:float,C:Color,W:float,H:float):
	var c=Vector2(W*.5,H*.36); var e=back(t/.35); paper(o*.9,W,H); para(c.x-330*out(t/.25),c.y-70,660*out(t/.25),140,Color(C.darkened(.45),.92*o)); para(c.x-330*out(t/.25),c.y-70,660*out(t/.25),7,Color(UI.AMB,o)); rays(Vector2(c.x-215,c.y-6),130*e,Color(1,.86,.4),o); cup(self,Vector2(c.x-215,c.y-8),150*e,Color("d9dfe4"),o,t*.7)
	tx(Vector2(c.x-105,c.y-8),str(a.get("w","")),50,Color(1,1,1,o),0,8); tx(Vector2(c.x-105,c.y+38),"%s   %s"%[a.get("n",""),a.get("s","")],30,Color(UI.AMB,o),0,6)
func d_match(_L:float,o:float,C:Color,W:float,H:float):
	var c=Vector2(W*.5,H*.42); var e=back(t/.45); draw_rect(Rect2(0,0,W,H),Color(.01,.04,.06,.45*o*clampf(t/.3,0,1))); rays(c-Vector2(0,70),430*e,Color(1,.84,.35),o); paper(o,W,H); cup(self,c-Vector2(0,78+sin(t*2.4)*5),270*e,Color("f2b531"),o,t*.6); var s=str(a.get("w","")); word(c+Vector2(0,118),s,84,Color.WHITE,C.darkened(.3),lerpf(.3,1.0,back((t-.25)/.3)) if t>.25 else 0.0,o); var k=out((t-.55)/.3); if k>0: para(c.x-280*k,c.y+176,560*k,52,Color(UI.AMB,o)); if k>.7: tx(Vector2(c.x,c.y+213),"%s   %s"%[a.get("n",""),a.get("s","")],30,Color(UI.NAVY,o))
func d_mvp(_L:float,o:float,C:Color,W:float,H:float): # the best player, with what he did
	var e=out(t/.35); var x=W-(462*e); var y=H*.17; draw_style_box(UI.sb(Color(.03,.10,.125,.95*o),14,0,2,Color(UI.AMB,o)),Rect2(x,y,430,H*.66)); para(x+16,y+18,398,54,Color(UI.AMB,o)); tx(Vector2(x+215,y+57),str(a.w),31,Color(UI.NAVY,o)); shirt(Vector2(x+92,y+158),130,a.c1,a.c2,str(a.num),o); tx(Vector2(x+178,y+146),str(a.n),40,Color(1,1,1,o),0); tx(Vector2(x+178,y+184),str(a.r),23,Color(1,1,1,.72*o),0); var S=a.st
	for i in S.size(): var k=out((t-.30-i*.10)/.45); if k>0: var gy=y+248+i*42; tx(Vector2(x+26,gy+22),S[i][0],22,Color(1,1,1,.85*o),0,0,f7()); draw_style_box(UI.sb(Color(1,1,1,.13*o),6,0),Rect2(x+176,gy+6,170,16)); draw_style_box(UI.sb(Color(UI.AMB if i%2==0 else UI.TEAL.lightened(.2),o),6,0),Rect2(x+176,gy+6,maxf(12,170*S[i][2]*k),16)); tx(Vector2(x+406,gy+24),S[i][3]%int(round(S[i][1]*k)),24,Color(1,1,1,o),2)
	var g=Vector2(x+366,y+158); draw_circle(g,38,Color(Color("2fae6a"),o)); tx(g+Vector2(0,13),"%.1f"%(a.rate*out((t-.3)/.8)),34,Color(1,1,1,o))
func d_lineup(_L:float,o:float,_C:Color,W:float,H:float): # who starts, and where
	var e=out(t/.40)
	for tm in 2:
		var T=a.teams[tm]; var w=430.0; var x=(24-(1.0-e)*(w+60)) if tm==0 else W-24-w+(1.0-e)*(w+60); var y=H*.16; var h=H*.60; draw_style_box(UI.sb(Color(.03,.10,.125,.90*o),14,0,2,Color(T.k[0].lightened(.2),o)),Rect2(x,y,w,h)); para(x+16,y+14,w-32,50,Color(T.k[0].darkened(.1),o)); tx(Vector2(x+w*.5,y+50),T.n,29,Color(1,1,1,o),1,6); var G=Rect2(x+22,y+80,w-44,h-98); draw_style_box(UI.sb(Color(.66,.45,.27,.95*o),8,0),G); draw_rect(G.grow(-7),Color(1,1,1,.85*o),false,2.5); draw_line(Vector2(G.position.x-6,G.position.y+4),Vector2(G.end.x+6,G.position.y+4),Color(UI.NAVY,o),6); draw_line(Vector2(G.position.x+8,G.position.y+G.size.y*.36),Vector2(G.end.x-8,G.position.y+G.size.y*.36),Color(1,1,1,.6*o),2)
		var n=T.p.size()
		for i in n:
			var k=back((t-.35-i*.09-tm*.12)/.28); if k<=0.02: continue
			var P=[Vector2(.82,.74),Vector2(.82,.26),Vector2(.5,.18),Vector2(.18,.26),Vector2(.18,.74),Vector2(.5,.70)][i] if n==6 else Vector2(.5+(.32 if i%2==0 else -.32)*(1 if n>1 else 0),.28+.44*(i/2)/maxf(1.0,ceilf(n/2.0)-1.0)); var c=G.position+G.size*P; var q=T.p[i]; var L=q.role=="L"; shirt(c-Vector2(0,10),62*k,T.k[0] if not L else T.lk[0],T.k[2] if not L else T.lk[1],q.num,o); tx(c+Vector2(0,40),q.name,19,Color(1,1,1,o*k),1,6)
		if T.get("lib","")!="": tx(Vector2(x+w*.5,y+h-8),"%s: %s"%[Txt.p("લિબેરો","लिबेरो"),T.lib],18,Color(UI.AMB,o),1,5)
	var m=Vector2(W*.5,H*.40); var s=back((t-.25)/.3); if s>.05: draw_circle(m,48*s,Color(UI.RED,o)); draw_arc(m,48*s,0,TAU,40,Color(1,1,1,o),4,true); tx(m+Vector2(0,16),"VS",44,Color(1,1,1,o)); tx(Vector2(m.x,H*.115),Txt.p("શરૂઆત ની ટીમ","शुरुआती टीम"),32,Color(1,1,1,o),1,8)
