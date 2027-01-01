extends Control
# One advertisement made from a few words: name, line, offer, phone, a sign and two colours. Nobody has to draw anything.
# kind 0 = 2:1 (buildings, screens, cards), 1 = 4:1 (boards round the court, banners), 2 = 3:2 (flags). Everything is measured from the size, so a small preview looks the same.
var a:={}; var pic:Texture2D; var kind:=0; var ic:Texture2D
const SIGNS=[["star","ચાલુ","आम"],["shop","દુકાન","दुकान"],["phone","મોબાઇલ","मोबाइल"],["tower","નેટવર્ક","नेटवर्क"],["food","ખાવાનું","खाना"],["tea","ચા-કોફી","चाय-कॉफ़ी"],["shirt","કપડાં","कपड़े"],["book","ક્લાસ","क्लास"],["plus","મેડિકલ","मेडिकल"],["cut","સલૂન","सैलून"],["wheel","ગાડી","गाड़ी"],["gem","ઝવેરાત","ज़ेवर"],["gym","જિમ","जिम"],["home","મકાન","मकान"],["party","ઇવેન્ટ","इवेंट"],["tool","રિપેર","रिपेयर"]]
const STYLES=[["band","પટ્ટો","पट्टी"],["rays","કિરણ","किरण"],["card","કાર્ડ","कार्ड"],["bold","મોટું નામ","बड़ा नाम"]]
const PAIRS=[["0e7c86","f5a524"],["b3261e","ffd34d"],["1849a9","ffc12e"],["0f6b3c","f7e35a"],["5b2a86","ffb13d"],["101a24","35d0c0"],["f2a100","7a1414"],["f7f3ea","c8321a"]]
static func style_of(d:Dictionary)->String: # not chosen: the name decides, so neighbours look different
	var s=str(d.get("st","")); var K=STYLES.map(func(q): return q[0]); return s if s in K else K[absi(hash(str(d.get("name",""))))%K.size()]
func _ready(): clip_contents=true; mouse_filter=Control.MOUSE_FILTER_IGNORE
var W:=0.0; var H:=0.0; var c1:Color; var c2:Color; var ink:Color; var ink2:Color
static func on(c:Color)->Color: return Color("10202a") if c.get_luminance()>.50 else Color("fffaf0")
func fit(s:String,z:float,w:float,wt:=800)->int:
	var f=UiFont.f(wt); var q=int(z)
	while q>6 and f.get_string_size(s,0,-1,q).x>w: q-=1 if q<40 else 2
	return q
func tx(s:String,x:float,y:float,z:float,w:float,c:Color,al:=1,wt:=800,sh:=0.0)->float: # as big as fits; y is the middle of the letters. Returns the width
	if s=="": return 0.0
	var f=UiFont.f(wt); var q=fit(s,z,w,wt); var l=f.get_string_size(s,0,-1,q).x; var p=Vector2(x-[0.0,l*.5,l][al],y+q*.34)
	if sh>0.0: draw_string(f,p+Vector2(q*.035,q*.055)*sh,s,0,-1,q,Color(0,0,0,.34))
	draw_string(f,p,s,0,-1,q,c); return l
func name_(s:String,x:float,y:float,h:float,w:float,c:Color,al:=1,sh:=1.0): # a long name takes two lines when that makes it bigger
	var one=fit(s,h,w); var P=s.split(" ",false)
	if P.size()>1 and one<h*.66:
		var best=0; var bi=1
		for i in range(1,P.size()):
			var q=mini(fit(" ".join(P.slice(0,i)),h*.52,w),fit(" ".join(P.slice(i)),h*.52,w)); if q>best: best=q; bi=i
		if best>one*1.15: tx(" ".join(P.slice(0,bi)),x,y-best*.50,best,w,c,al,800,sh); tx(" ".join(P.slice(bi)),x,y+best*.54,best,w,c,al,800,sh); return
	tx(s,x,y,h,w,c,al,800,sh)
func box(r:Rect2,c:Color,rad:float): draw_style_box(UI.sb(c,int(rad),0),r)
func poly(P:Array,c:Color): draw_colored_polygon(PackedVector2Array(P),c)
func burst(p:Vector2,r:float,s:String,c:Color): # the offer on a star
	var P=[]; for i in 32: P.append(p+Vector2.from_angle(TAU*i/32.0)*(r if i%2==0 else r*.86))
	var Q=P.map(func(v): return v+Vector2(r*.05,r*.07)); poly(Q,Color(0,0,0,.30)); poly(P,c); draw_arc(p,r*.76,0,TAU,40,Color(on(c),.55),r*.035,true); var T=s.split(" ",false)
	if T.size()>1: tx(T[0],p.x,p.y-r*.22,r*.66,r*1.30,on(c)); tx(" ".join(T.slice(1)),p.x,p.y+r*.32,r*.42,r*1.26,on(c))
	else: tx(s,p.x,p.y,r*.66,r*1.36,on(c))
func call_row(x:float,y:float,h:float,s:String,bg:Color,al:=1): # the telephone number on a pill
	var f=UiFont.f(800); var z=int(h*.66); var l=f.get_string_size(s,0,-1,z).x+h*1.5; var x0=x-[0.0,l*.5,l][al]; box(Rect2(x0,y-h*.5,l,h),bg,h*.5); var c=on(bg); mark(self,"call",Vector2(x0+h*.62,y),h*.30,c,bg); draw_string(f,Vector2(x0+h*1.08,y+z*.35),s,0,-1,z,c)
func badge(p:Vector2,r:float,bg:Color,c:Color): # the sign in a circle; the shop's own small picture if there is one
	draw_circle(p+Vector2(r*.05,r*.07),r,Color(0,0,0,.26)); draw_circle(p,r,bg,true,-1.0,true)
	if ic: draw_texture_rect(ic,Rect2(p-Vector2(r,r)*.72,Vector2(r,r)*1.44),false)
	else: mark(self,str(a.get("ic","star")),p,r*.62,c,bg)
func _draw():
	W=size.x; H=size.y; c1=Color(str(a.get("c1","0e7c86"))); c2=Color(str(a.get("c2","f5a524"))); ink=on(c1); ink2=on(c2); var nm=str(a.get("name","")); var ln=str(a.get(Txt.lang,a.get("line",""))); if ln=="": ln=str(a.get("line",""))
	var off=str(a.get("off","")); var ph=str(a.get("ph","")); var st=style_of(a)
	if pic: picture(nm,ln,off,ph)
	else:
		ground(st); [wide,strip,flag][kind].call(st,nm,ln,off,ph)
	if a.get("real",false) and kind==0: var q=Rect2(W*.853,H*.905,W*.135,H*.072); box(q,Color(0,0,0,.50),H*.02); tx(Txt.p("સ્પોન્સર","स्पॉन्सर"),q.get_center().x,q.get_center().y,H*.050,q.size.x*.9,Color.WHITE,1,700)
func ground(st:String):
	var d=c1.darkened(.30); draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(W,0),Vector2(W,H),Vector2(0,H)]),PackedColorArray([c1.lightened(.05),c1,d,c1.darkened(.14)]))
	match st:
		"band": var k=[.66,.79,.72][kind]; var s=H*.34; poly([Vector2(W*k+s*.5,0),Vector2(W,0),Vector2(W,H),Vector2(W*k-s*.5,H)],c2); poly([Vector2(W*k+s*.5-W*.030,0),Vector2(W*k+s*.5-W*.014,0),Vector2(W*k-s*.5-W*.014,H),Vector2(W*k-s*.5-W*.030,H)],Color(ink,.92))
		"rays":
			var o=Vector2(W*.5,H*.46)
			for i in 14: var u=TAU*i/14.0; poly([o,o+Vector2.from_angle(u)*W,o+Vector2.from_angle(u+.20)*W],Color(c2 if i%2==0 else ink,.17 if i%2==0 else .08))
			draw_rect(Rect2(0,0,W,H*.035),c2); draw_rect(Rect2(0,H*.965,W,H*.035),c2)
		"card": draw_rect(Rect2(0,0,W,H),c2); for i in 12: poly([Vector2(W*(i/6.0-.2),H),Vector2(W*(i/6.0-.12),H),Vector2(W*(i/6.0-.12)+H,0),Vector2(W*(i/6.0-.2)+H,0)],Color(c2.darkened(.12),.6))
		"bold":
			for j in 7:
				for i in 16: var r=H*.040*(1.0-float(j)/7.0)*(1.0 if kind==0 else .7); if r>.5: draw_circle(Vector2(W*(i+(j%2)*.5)/15.0,H-j*H*.062),r,Color(c2,.42))
			poly([Vector2(0,0),Vector2(W*.20,0),Vector2(0,H*.42)],c2); poly([Vector2(W,H),Vector2(W*.82,H),Vector2(W,H*.62)],c2)
func wide(st:String,nm:String,ln:String,off:String,ph:String): # 2:1
	var low=ph!=""; var y=H*(.40 if ln!="" or low else .50)
	match st:
		"band":
			name_(nm,W*.335,y,H*.36,W*.56,ink); tx(ln,W*.335,H*(.685 if not low else .645),H*.135,W*.49,Color(ink,.95),1,700); if low: call_row(W*.335,H*.855,H*.145,ph,c2)
			badge(Vector2(W*.845,H*(.50 if off=="" else .66)),H*(.25 if off=="" else .20),c1 if off=="" else c1,ink); if off!="": burst(Vector2(W*.845,H*.27),H*.235,off,Color("c8321a") if c2.get_luminance()>.3 else Color("ffd34d"))
		"rays":
			name_(nm,W*(.59 if off=="" else .49),y+H*.02,H*.36,W*(.74 if off=="" else .58),ink,1,1.4)
			if ln!="": var f=UiFont.f(700); var z=fit(ln,H*.125,W*.74,700); var l=f.get_string_size(ln,0,-1,z).x+H*.16; var yy=H*(.72 if not low else .675); poly([Vector2(W*.5-l*.5+H*.03,yy-H*.085),Vector2(W*.5+l*.5+H*.03,yy-H*.085),Vector2(W*.5+l*.5-H*.03,yy+H*.085),Vector2(W*.5-l*.5-H*.03,yy+H*.085)],c2); tx(ln,W*.5,yy,z,W*.74,ink2,1,700)
			if low: call_row(W*.5,H*.865,H*.13,ph,Color("fffaf0") if ink.r>.5 else Color("10202a"))
			badge(Vector2(W*.105,H*.30),H*.15,c2,ink2); if off!="": burst(Vector2(W*.885,H*.27),H*.225,off,c2)
		"card":
			var r=Rect2(W*.045,H*.085,W*.91,H*.83); box(Rect2(r.position+Vector2(H*.015,H*.02),r.size),Color(0,0,0,.25),H*.07); box(r,Color("fffdf7"),H*.07); var d=c1 if c1.get_luminance()<.62 else c1.darkened(.55); badge(Vector2(W*.185,H*(.50 if not low else .44)),H*.205,c1,ink)
			name_(nm,W*.60,y,H*.32,W*.60,d,1,0.0); tx(ln,W*.60,H*(.66 if not low else .625),H*.125,W*.60,Color("29363d"),1,700); if low: call_row(W*.60,H*.80,H*.135,ph,c1)
			if off!="": burst(Vector2(W*.915,H*.16),H*.165,off,Color("c8321a") if c1.r<.6 else Color("0f6b3c"))
		"bold":
			name_(nm,W*.5,y+H*.01,H*.50,W*(.90 if off=="" else .70),ink,1,1.6); tx(ln,W*.5,H*(.735 if not low else .69),H*.14,W*.80,c2 if absf(c2.get_luminance()-c1.get_luminance())>.22 else ink,1,700); if low: call_row(W*.5,H*.865,H*.13,ph,c2)
			badge(Vector2(W*.075,H*.155),H*.115,c1,ink); if off!="": burst(Vector2(W*.90,H*.25),H*.22,off,c2)
func strip(st:String,nm:String,ln:String,off:String,ph:String): # 4:1, read while running past: the name first
	var two=ln!="" or ph!=""; var s2=ln if ln!="" else ph; var r=H*.36
	if st=="card": box(Rect2(W*.016,H*.07,W*.968,H*.86),Color("fffdf7"),H*.12)
	var d=ink if st!="card" else (c1 if c1.get_luminance()<.62 else c1.darkened(.55)); var x0=H*.95 if st!="band" else W*.03; var x1=W*(.97 if st!="band" else .74)
	if off!="" and st!="band": x1=W-H*1.08
	name_(nm,(x0+x1)*.5,H*(.36 if two else .5),H*(.56 if two else .74),x1-x0,d,1,0.0 if st=="card" else 1.0) if not two else tx(nm,(x0+x1)*.5,H*.35,H*.53,x1-x0,d,1,800,0.0 if st=="card" else 1.0)
	if two: tx(s2,(x0+x1)*.5,H*.80,H*.27,(x1-x0)*(.93 if st=="band" else 1.0),Color("29363d") if st=="card" else Color(ink,.96),1,700)
	if st=="band": badge(Vector2(W*.895,H*.5),r,c1,ink) if off=="" else burst(Vector2(W*.89,H*.5),H*.47,off,Color("c8321a") if c2.get_luminance()>.3 else Color("ffd34d"))
	else:
		badge(Vector2(H*.52,H*.5),r,c1 if st=="card" else c2,ink if st=="card" else ink2); if off!="": burst(Vector2(W-H*.55,H*.5),H*.46,off,Color("c8321a") if st=="card" else c2)
func flag(st:String,nm:String,_ln:String,off:String,_ph:String):
	if st=="card": box(Rect2(W*.05,H*.07,W*.90,H*.86),Color("fffdf7"),H*.08)
	var d=ink if st!="card" else (c1 if c1.get_luminance()<.62 else c1.darkened(.55)); var x=W*(.36 if st=="band" else .5)
	badge(Vector2(x,H*.29),H*.19,c2 if st!="card" else c1,ink2 if st!="card" else ink); name_(nm,x,H*.71,H*.40,W*(.52 if st=="band" else .84),d,1,0.0 if st=="card" else 1.0); if off!="" and st=="band": burst(Vector2(W*.86,H*.5),H*.20,off,Color("c8321a"))
func picture(nm:String,ln:String,off:String,ph:String): # the sponsor's own picture, never stretched
	var s=pic.get_size(); var k=minf(W/s.x,H/s.y); draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(W,0),Vector2(W,H),Vector2(0,H)]),PackedColorArray([c1,c1,c1.darkened(.25),c1.darkened(.25)]))
	if kind!=1 or s.x/s.y>2.7: draw_texture_rect(pic,Rect2((size-s*k)*.5,s*k),false); return
	var h=H*.86; var z=Vector2(h*s.x/s.y,h); if z.x>W*.42: z*=W*.42/z.x
	var r=Rect2(Vector2(W*.985-z.x-H*.05,(H-z.y)*.5),z); box(r.grow(H*.035),Color("fffdf7"),H*.08); draw_texture_rect(pic,r,false); var w=r.position.x-W*.045; var s2=ln if ln!="" else ph; tx(nm,w*.5+W*.015,H*(.38 if s2!="" else .5),H*(.58 if s2!="" else .72),w-W*.03,ink,1,800,1.0); tx(s2,w*.5+W*.015,H*.79,H*.26,w-W*.03,Color(ink,.96),1,700)
	if off!="": burst(Vector2(r.position.x-H*.10,H*.25),H*.24,off,c2)
# ---------- small signs, drawn with a few lines each: c on a ground of colour b
static func mark(o:CanvasItem,k:String,p:Vector2,r:float,c:Color,b:Color):
	var L=func(P:Array,w:=.16):
		var V=PackedVector2Array(P.map(func(v): return p+v*r)); o.draw_polyline(V,c,r*w,true)
		for v in [V[0],V[-1]]: o.draw_circle(v,r*w*.5,c,true,-1.0,true)
	var F=func(P:Array,q:=c): o.draw_colored_polygon(PackedVector2Array(P.map(func(v): return p+v*r)),q)
	var R=func(x:float,y:float,w:float,h:float,q:=c,rad:=.12): o.draw_style_box(UI.sb(q,int(maxf(1.0,rad*r)),0),Rect2(p+Vector2(x,y)*r,Vector2(w,h)*r))
	var C=func(x:float,y:float,q:float,col:=c): o.draw_circle(p+Vector2(x,y)*r,q*r,col,true,-1.0,true)
	match k:
		"shop": R.call(-.78,-.05,1.56,.90,c,.05); R.call(-.50,.25,.42,.60,b,.03); R.call(.08,.22,.46,.34,b,.03); for i in 4: F.call([Vector2(-.95+i*.475,-.10),Vector2(-.475+i*.475,-.10),Vector2(-.40+i*.40,-.80),Vector2(-.80+i*.40,-.80)],c if i%2==0 else c.lerp(b,.45))
		"phone": R.call(-.48,-.95,.96,1.90,c,.18); R.call(-.37,-.72,.74,1.30,b,.05); C.call(0,.76,.09,b)
		"tower":
			L.call([Vector2(-.42,.92),Vector2(0,-.25),Vector2(.42,.92)],.15); L.call([Vector2(-.22,.38),Vector2(.22,.38)],.13); C.call(0,-.42,.15)
			for i in 2:
				for s in [0.0,PI]: o.draw_arc(p+Vector2(0,-.42)*r,r*(.42+i*.32),s-.75,s+.75,14,c,r*.14,true)
		"food": L.call([Vector2(-.45,-.90),Vector2(-.45,.90)],.17); L.call([Vector2(-.70,-.28),Vector2(-.20,-.28)],.12); L.call([Vector2(.45,.90),Vector2(.45,-.10)],.17); F.call([Vector2(.45,-.95),Vector2(.72,-.60),Vector2(.68,.05),Vector2(.36,.05),Vector2(.36,-.9)]); for i in 3: L.call([Vector2(-.70+i*.25,-.90),Vector2(-.70+i*.25,-.30)],.10)
		"tea": R.call(-.72,-.25,1.10,.95,c,.25); o.draw_arc(p+Vector2(.44,.14)*r,r*.26,-PI*.5,PI*.5,12,c,r*.14,true); for i in 3: L.call([Vector2(-.45+i*.28,-.42),Vector2(-.38+i*.28,-.62),Vector2(-.48+i*.28,-.80),Vector2(-.40+i*.28,-.98)],.09)
		"shirt": F.call([Vector2(-.30,-.80),Vector2(.30,-.80),Vector2(.98,-.42),Vector2(.72,.02),Vector2(.52,-.10),Vector2(.52,.88),Vector2(-.52,.88),Vector2(-.52,-.10),Vector2(-.72,.02),Vector2(-.98,-.42)]); o.draw_circle(p+Vector2(0,-.84)*r,r*.24,b,true,-1.0,true)
		"book": F.call([Vector2(-.95,-.62),Vector2(-.06,-.42),Vector2(-.06,.72),Vector2(-.95,.52)]); F.call([Vector2(.95,-.62),Vector2(.06,-.42),Vector2(.06,.72),Vector2(.95,.52)]); for i in 2: o.draw_line(p+Vector2(.24,-.10+i*.28)*r,p+Vector2(.78,-.22+i*.28)*r,b,r*.08,true); o.draw_line(p+Vector2(-.24,-.10+i*.28)*r,p+Vector2(-.78,-.22+i*.28)*r,b,r*.08,true)
		"plus": R.call(-.28,-.88,.56,1.76,c,.10); R.call(-.88,-.28,1.76,.56,c,.10)
		"cut": L.call([Vector2(-.42,.42),Vector2(.62,-.86)],.15); L.call([Vector2(.42,.42),Vector2(-.62,-.86)],.15); for s in [-1,1]: o.draw_arc(p+Vector2(s*.52,.62)*r,r*.28,0,TAU,20,c,r*.15,true)
		"wheel": o.draw_arc(p,r*.76,0,TAU,32,c,r*.28,true); C.call(0,0,.20); for i in 5: var v=Vector2.from_angle(TAU*i/5-PI*.5); L.call([v*.18,v*.66],.11)
		"gem": F.call([Vector2(-.55,-.62),Vector2(.55,-.62),Vector2(.95,-.16),Vector2(0,.90),Vector2(-.95,-.16)]); o.draw_line(p+Vector2(-.90,-.16)*r,p+Vector2(.90,-.16)*r,b,r*.07,true); for s in [-1,1]: o.draw_line(p+Vector2(s*.30,-.16)*r,p+Vector2(0,.84)*r,b,r*.06,true)
		"gym": R.call(-.55,-.10,1.10,.20,c,.02); for s in [-1,1]: R.call(s*.52-.13,-.62,.26,1.24,c,.08); R.call(s*.82-.10,-.38,.20,.76,c,.08)
		"home": F.call([Vector2(0,-.92),Vector2(1.0,-.02),Vector2(-1.0,-.02)]); R.call(-.66,-.06,1.32,.92,c,.03); R.call(-.20,.28,.40,.58,b,.03)
		"party": for q in [[-.45,-.35,.36],[.42,-.45,.40],[0,.05,.34]]: C.call(q[0],q[1],q[2]); o.draw_line(p+Vector2(q[0],q[1]+q[2])*r,p+Vector2(0,.95)*r,c,r*.06,true)
		"tool": L.call([Vector2(-.62,.66),Vector2(.28,-.24)],.30); o.draw_arc(p+Vector2(.46,-.44)*r,r*.38,-.15,PI*1.62,20,c,r*.22,true)
		"call": L.call([Vector2(-.62,-.72),Vector2(-.50,-.05),Vector2(-.05,.50),Vector2(.72,.62)],.34); C.call(-.55,-.62,.30); C.call(.64,.55,.30)
		_:
			var P=[]
			for i in 10: P.append(Vector2.from_angle(-PI*.5+PI*i/5.0)*(1.0 if i%2==0 else .44))
			F.call(P)
# ---------- one picture gives way to the next: k 0..1. The same seven ways as on the boards (adboard.gdshader)
const WAYS=[["slide","સરકે","सरके"],["roll","ઉપર જાય","ऊपर जाए"],["flip","પટ્ટી ફરે","पट्टी घूमे"],["fade","ધીમે બદલાય","धीरे बदले"],["wipe","ત્રાંસું કપાય","तिरछा कटे"],["open","વચ્ચે થી ખૂલે","बीच से खुले"],["tiles","ખાના","खाने"]]
static func way(d:Dictionary)->int: var K=WAYS.map(func(q): return q[0]); var i=K.find(str(d.get("tr",""))); return i if i>=0 else absi(hash(str(d.get("name",""))+"w"))%K.size()
static func swap(o:CanvasItem,r:Rect2,A:Texture2D,B:Texture2D,k:float,ty:int,al:=1.0):
	var M=Color(1,1,1,al); if k<=0.0 or A==B or B==null: o.draw_texture_rect(A,r,false,M); return
	if k>=1.0 or A==null: o.draw_texture_rect(B,r,false,M); return
	var sa=A.get_size(); var sb=B.get_size()
	var part=func(T:Texture2D,s:Vector2,to:Rect2,fr:Rect2,m:Color): # both in parts of the whole, 0..1
		if to.size.x>.002 and to.size.y>.002: o.draw_texture_rect_region(T,Rect2(r.position+to.position*r.size,to.size*r.size),Rect2(fr.position*s,fr.size*s),m)
	match ty:
		0: part.call(A,sa,Rect2(0,0,1.0-k,1),Rect2(k,0,1.0-k,1),M); part.call(B,sb,Rect2(1.0-k,0,k,1),Rect2(0,0,k,1),M)
		1: part.call(A,sa,Rect2(0,0,1,1.0-k),Rect2(0,k,1,1.0-k),M); part.call(B,sb,Rect2(0,1.0-k,1,k),Rect2(0,0,1,k),M)
		2:
			for i in 12:
				var x=i/12.0; var q=clampf(k*1.5-i*.5/12.0,0,1); var w=(1.0-q)/12.0; part.call(A,sa,Rect2(x,0,w,1),Rect2(x,0,1.0/12.0,1),Color(1.0-q*.5,1.0-q*.5,1.0-q*.5,al)); part.call(B,sb,Rect2(x+w,0,q/12.0,1),Rect2(x,0,1.0/12.0,1),Color(.5+q*.5,.5+q*.5,.5+q*.5,al))
		4:
			o.draw_texture_rect(A,r,false,M); var X=func(y:float): return k*1.35-.35*y
			var P=[Vector2(0,0),Vector2(clampf(X.call(0.0),0,1),0)]
			if X.call(0.0)>1.0 and X.call(1.0)<1.0: P.append(Vector2(1,(k*1.35-1.0)/.35))
			P.append(Vector2(clampf(X.call(1.0),0,1),1)); P.append(Vector2(0,1)); if P[1].x<.01: return
			if P[-2].x<.01: P.remove_at(P.size()-2); P[-1]=Vector2(0,clampf(k*1.35/.35,.02,1))
			o.draw_polygon(PackedVector2Array(P.map(func(v): return r.position+v*r.size)),PackedColorArray([M]),PackedVector2Array(P),B)
		5: o.draw_texture_rect(A,r,false,M); part.call(B,sb,Rect2(.5-k*.5,0,k,1),Rect2(.5-k*.5,0,k,1),M)
		6:
			o.draw_texture_rect(A,r,false,M)
			for j in 4:
				for i in 8: if fposmod(sin(i*12.9898+j*78.233)*43758.5453,1.0)<k: part.call(B,sb,Rect2(i/8.0,j/4.0,.125,.25),Rect2(i/8.0,j/4.0,.125,.25),M)
		_: o.draw_texture_rect(A,r,false,M); o.draw_texture_rect(B,r,false,Color(1,1,1,al*k))
class Show extends Control: # the pictures of all sponsors, one after the other
	var T:=[]; var L:=[]; var t:=0.0; var per:=2.6
	func _process(d:float): t+=d; if T.size()>1: queue_redraw()
	func _draw():
		if T.is_empty(): return
		var i=int(t/per); var n=T.size(); var k=(i+1)%n; var me=load("res://src/adart.gd"); me.swap(self,Rect2(Vector2.ZERO,size),T[i%n],T[k],smoothstep(.72,1.0,fposmod(t/per,1.0)) if n>1 else 0.0,me.way(L[k]) if k<L.size() else 0)
