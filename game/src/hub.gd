class_name Hub extends Control
# The front page is the ground itself. Six places stand round the court; a swipe carries the camera from one to the next.
# The big round button is always where the smash button is in a match. Below, the ball rolls along the net to show where we are.
var m; var u:=0.0; var goal:=0; var drag:=-1; var x0:=Vector2.ZERO; var u0:=0.0; var moved:=false; var vel:=0.0; var tm:=0.0; var born:=0.0; var subs:=[]; var main_b:Button; var opening:=false; var ot:=0.0; var press_:=0.0; var hint:=0.0; var cards:=[]; var last:=-1
static var _bt:Texture2D
static func bt()->Texture2D:
	if _bt==null: _bt=load("res://ui/ball.png")
	return _bt
static var place:=0 # where we were the last time
# camera position, what it looks at, lens
const CAM=[[Vector3(.62,1.42,9.0),Vector3(.62,1.16,4.4),38.0],[Vector3(2.2,2.1,-3.6),Vector3(6.6,4.1,-15.5),44.0],[Vector3(3.7,1.50,2.6),Vector3(7.3,1.08,3.1),40.0],[Vector3(.5,1.75,7.6),Vector3(.6,2.15,17.4),46.0],[Vector3(-3.0,1.55,6.0),Vector3(-6.4,.92,6.5),40.0],[Vector3(-.6,1.32,5.0),Vector3(-3.3,1.02,1.2),38.0]]
func T(g:String,h:String)->String: return Txt.p(g,h)
func info(i:int)->Dictionary:
	var pg=m.pg
	match i:
		0: return {"n":T("મેદાન","मैदान"),"d":T("સીધા રમવા ઊતરો","सीधे खेलने उतरो"),"main":[Txt.t("play"),"ball",func(): m.setup_screen() if int(Cfg.d.tut)>0 else m.ask_tutor()],"s":[[T("રમત ના પ્રકાર","खेल के तरीके"),"star",pg.modes],[T("ટુર્નામેન્ટ","टूर्नामेंट"),"trophy",func(): pg.cup()],[Txt.t("team"),"shirt",m.team_screen]]}
		1: return {"n":T("સ્ક્રીન","स्क्रीन"),"d":T("તમારા રીપ્લે અને ફોટા","आपके रीप्ले और फ़ोटो"),"main":[T("હાઇલાઇટ","हाइलाइट"),"play",func(): pg.stats(4)],"s":[[T("રેકોર્ડ","रिकॉर्ड"),"table",func(): pg.stats(0)],[T("જૂની મેચ","पुराने मैच"),"mix",func(): pg.stats(1)],[T("સ્પોન્સર","स्पॉन्सर"),"hands",func(): pg.sponsors()]]}
		2: return {"n":T("કોચ ની પાઠશાળા","कोच की पाठशाला"),"d":T("શીખો, પછી સામેવાળા ને શીખવો","सीखो, फिर सामने वाले को सिखाओ"),"main":[T("શીખો","सीखो"),"target",pg.drills],"s":[[Txt.t("settings"),"gear",func(): m.settings_screen(m.home,0)],[T("અવાજ, બોલી","आवाज़, बोली"),"horn",func(): m.settings_screen(m.home,1)],[T("મદદ, સૂચન","मदद, सुझाव"),"hands",func(): m.settings_screen(m.home,4)]]}
		3: return {"n":T("ગેટ પર મિત્રો","गेट पर दोस्त"),"d":T("બોલાવો, ભેગા રમો","बुलाओ, साथ खेलो"),"main":[T("રૂમ","रूम"),"room",pg.room_page],"s":[[T("ક્લાન, મિત્રો","क्लान, दोस्त"),"hands",func(): pg.club.hub(),m.soc.unread()],[T("દુનિયા ની યાદી","दुनिया की सूची"),"table",func(): pg.club.hub(2)],[T("મિત્ર લાવો","दोस्त लाओ"),"gift",func(): pg.jkpass(3)]]}
		4: return {"n":T("ઇનામ","इनाम"),"d":T("રમો, ખોલો, જીતો","खेलो, खोलो, जीतो"),"main":[T("JK પાસ","JK पास"),"gift",func(): pg.jkpass()],"s":[[T("ટ્રોફી","ट्रॉफ़ी"),"trophy",func(): pg.stats(3)],[T("આજ ના કામ","आज के काम"),"star",func(): pg.jkpass(0)],[T("સોસાયટી કપ","सोसायटी कप"),"table",func(): pg.cup("cup")]]}
		_: return {"n":T("સ્ટાઇલ","स्टाइल"),"d":T("જર્સી, બોલ, મેદાન: તમારી રીતે","जर्सी, बॉल, मैदान: अपने हिसाब से"),"main":[T("ડિઝાઇન","डिज़ाइन"),"mix",func(): pg.locker()],"s":[[T("જર્સી","जर्सी"),"shirt",func(): pg.locker(1)],[T("ખેલાડી","खिलाड़ी"),"hands",func(): pg.locker(6)],[T("લોગો","लोगो"),"star",func(): pg.locker(7)]]}
class Round extends Button: # the smash button, here for whatever is the main thing at this place
	var a:=""; var ic:=""; var k:=0.0; var hub
	func _ready():
		focus_mode=Control.FOCUS_NONE
		for q in ["normal","hover","pressed","disabled"]: add_theme_stylebox_override(q,StyleBoxEmpty.new())
	func _draw():
		var c=size*.5; var r=size.x*.5-16.0; var p=.5+.5*sin(k*2.4); draw_circle(c+Vector2(0,7),r,Color(0,0,0,.34)); draw_circle(c,r*(.95 if button_pressed or is_pressed() else 1.0),UI.RED); draw_arc(c,r-5,0,TAU,64,Color(1,1,1,.92),5,true); draw_arc(c,r+5+p*8,0,TAU,64,Color(UI.AMB,.75-.6*p),4,true)
		if ic=="ball": draw_texture_rect(Hub.bt(),Rect2(c+Vector2(-30,-62),Vector2(60,60)),false)
		elif ic=="play": draw_colored_polygon(PackedVector2Array([c+Vector2(-15,-56),c+Vector2(-15,-14),c+Vector2(23,-35)]),Color.WHITE)
		else: Icon.draw(self,ic,c+Vector2(0,-34),25.0,Color("ffd68a"),Color.WHITE)
		var f=UiFont.f(800); var z=40
		while f.get_string_size(a,0,-1,z).x>r*1.62: z-=2
		draw_string(f,c+Vector2(-f.get_string_size(a,0,-1,z).x*.5,38),a,0,-1,z,Color.WHITE)
class Plate extends Button: # a number plate: slanted like the stripe on the shirt
	var a:=""; var ic:=""; var tag:=0
	func _ready():
		focus_mode=Control.FOCUS_NONE
		for q in ["normal","hover","pressed","disabled"]: add_theme_stylebox_override(q,StyleBoxEmpty.new())
	func _draw():
		var W=size.x; var H=size.y; var s=16.0; var on=is_pressed(); draw_colored_polygon(PackedVector2Array([Vector2(s,4),Vector2(W,4),Vector2(W-s,H+4),Vector2(0,H+4)]),Color(0,0,0,.30)); draw_colored_polygon(PackedVector2Array([Vector2(s,0),Vector2(W,0),Vector2(W-s,H),Vector2(0,H)]),Color(.06,.20,.24,.96) if on else Color(.035,.105,.135,.93)); draw_colored_polygon(PackedVector2Array([Vector2(s,0),Vector2(s+72,0),Vector2(72,H),Vector2(0,H)]),UI.TEAL if not on else UI.AMB); Icon.draw(self,ic,Vector2(s*.5+36,H*.5),21.0,Color("ffd68a"),Color.WHITE); var f=UiFont.f(800); var z=25
		while f.get_string_size(a,0,-1,z).x>W-s-72-32: z-=1
		draw_string(f,Vector2(s+72+12,H*.5+z*.36),a,0,-1,z,Color("f7f3ea"))
		if tag>0: draw_circle(Vector2(W-26,14),14,UI.RED); draw_string(f,Vector2(W-31,21),str(mini(tag,9)),0,-1,19,Color.WHITE)
func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; u=float(place); goal=place; main_b=Round.new(); main_b.hub=self; main_b.pressed.connect(func(): tap_(-1)); add_child(main_b)
	for i in 3: var b=Plate.new(); var j=i; b.pressed.connect(func(): tap_(j)); add_child(b); subs.append(b)
	fill(); lay()
func tap_(j:int):
	if moved or opening or absf(off())>.4: return
	m.sfx.click(); place=goal; var I=info(goal); var c:Callable=I.main[2] if j<0 else I.s[j][2]; c.call()
func fill():
	var I=info(goal); main_b.text=""; main_b.a=I.main[0]; main_b.ic=I.main[1]; main_b.tooltip_text=""; last=goal
	for i in 3: subs[i].a=I.s[i][0]; subs[i].ic=I.s[i][1]; subs[i].tag=int(I.s[i][3]) if I.s[i].size()>3 else 0; subs[i].queue_redraw()
	main_b.queue_redraw()
func off()->float: var d=fposmod(u-goal+3.0,6.0)-3.0; return d
func lay():
	var o=off(); var a=clampf(1.0-absf(o)*2.6,0.0,1.0)*(1.0 if not opening else clampf((ot-1.5)*2.2,0,1)); var sh=-o*size.x*.9+(1.0-clampf((ot-1.5)*2.2,0,1) if opening else 0.0)*260.0
	main_b.size=Vector2(212,212); main_b.position=Vector2(size.x-248+sh*.55,size.y-268); main_b.modulate.a=a; main_b.k=tm; main_b.queue_redraw()
	for i in 3: var b=subs[i]; b.size=Vector2(318,64); b.position=Vector2(size.x-594-i*15+15+sh*(.75+.22*i),size.y-276+i*74); b.modulate.a=a
	for b in subs+[main_b]: b.mouse_filter=MOUSE_FILTER_STOP if a>.6 else MOUSE_FILTER_IGNORE
func to(i:int): goal=posmod(i,6); hint=99.0; m.sfx.one(m.sfx.ui,"ui",-14); fill()
func _input(e:InputEvent):
	if opening or not is_visible_in_tree(): return
	var inv=get_global_transform_with_canvas().affine_inverse()
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index==1 and not DisplayServer.is_touchscreen_available():
		var id=e.index if e is InputEventScreenTouch else 0
		if e.pressed:
			if drag<0: drag=id; x0=inv*e.position; u0=u; moved=false; vel=0.0
		elif id==drag:
			drag=-1; var p=inv*e.position
			if moved: # let go: carry on to the place we are heading for
				var t=u+clampf(vel*.16,-.75,.75); var g=roundi(t)
				if g==roundi(u0) and absf(u-u0)>.22: g=roundi(u0)+(1 if u>u0 else -1)
				g=clampi(g,roundi(u0)-1,roundi(u0)+1) if absf(u-u0)<1.2 else g; to(g); get_tree().create_timer(.06).timeout.connect(func(): moved=false)
			else: # a tap on the net line or on the arrows at the edge
				for i in 6:
					if p.distance_to(knot(i))<44: to(i)
				if p.x<64 and absf(p.y-size.y*.5)<70: to(goal-1)
				elif p.x>size.x-52 and absf(p.y-size.y*.42)<60: to(goal+1)
	elif (e is InputEventScreenDrag and e.index==drag) or (e is InputEventMouseMotion and drag==0 and not DisplayServer.is_touchscreen_available()):
		var d=(inv*e.position-x0).x
		if not moved and absf(d)>18.0: moved=true
		if moved: var n=u0-d/size.x*1.25; vel=lerpf(vel,(n-u)/maxf(get_process_delta_time(),.001),.4); u=n
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_RIGHT: to(goal+1)
		elif e.keycode==KEY_LEFT: to(goal-1)
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index==JOY_BUTTON_DPAD_RIGHT: to(goal+1)
		elif e.button_index==JOY_BUTTON_DPAD_LEFT: to(goal-1)
		elif e.button_index==JOY_BUTTON_A: main_b.pressed.emit()
func open_(): opening=true; ot=0.0
func _process(dt:float):
	tm+=dt; hint+=dt; dt=minf(dt,.05)
	if opening:
		ot+=dt
		if ot>2.2: opening=false
	if drag<0 or not moved: u=lerpf(u,goal+roundf((u-goal)/6.0)*6.0,1.0-exp(-5.2*dt))
	elif posmod(roundi(u),6)!=goal: goal=posmod(roundi(u),6); fill()
	lay(); queue_redraw()
func knot(i:int)->Vector2: var w=minf(560.0,size.x*.40); return Vector2(72+w*i/5.0,size.y-34)
func cam()->Array: # where the camera is for this value of u: over the players' heads from place to place, like a drone
	var i=floori(u); var t=u-i; var A=CAM[posmod(i,6)]; var B=CAM[posmod(i+1,6)]; var e=t*t*(3.0-2.0*t); var d0:Vector3=A[1]-A[0]; var d1:Vector3=B[1]-B[0]; var p:Vector3=A[0].lerp(B[0],e)+Vector3.UP*sin(e*PI)*(2.5 if posmod(i,6) in [0,1] else 1.2); var d=d0.normalized().slerp(d1.normalized(),e)*lerpf(d0.length(),d1.length(),e)
	var s=sin(tm*.32)*.22; p+=Vector3(cos(atan2(d.x,d.z)),0,-sin(atan2(d.x,d.z)))*s; return [p,p+d-Vector3(cos(atan2(d.x,d.z)),0,-sin(atan2(d.x,d.z)))*s*.7,lerpf(A[2],B[2],e)]
func _draw():
	var f=UiFont.f(800); var g=UiFont.f(700); var o=off(); var a=clampf(1.0-absf(o)*2.4,0,1); var oa=clampf((ot-1.2)*2.0,0,1) if opening else 1.0; a*=oa; var sh=-o*size.x*.5; var I=info(goal)
	# soft dark foot so the words can always be read
	for i in 12: draw_rect(Rect2(0,size.y-240+i*20,size.x,20),Color(.01,.05,.07,.055*i*oa))
	for i in 10: draw_rect(Rect2(i*size.x*.052,size.y-250,size.x*.052,250),Color(.01,.05,.07,(.34-.034*i)*oa))
	var nm:String=I.n if goal>0 else m.club(); var z=66
	while f.get_string_size(nm,0,-1,z).x>size.x*.46: z-=2
	var y=size.y-150.0; draw_colored_polygon(PackedVector2Array([Vector2(44+sh,y-z*.80),Vector2(53+sh,y-z*.80),Vector2(43+sh,y+46),Vector2(34+sh,y+46)]),Color(UI.AMB,a)); draw_string_outline(f,Vector2(66+sh,y),nm,0,-1,z,10,Color(0,0,0,.35*a)); draw_string(f,Vector2(66+sh,y),nm,0,-1,z,Color(1,1,1,a)); draw_string_outline(g,Vector2(66+sh*1.25,y+36),I.d,0,-1,23,6,Color(0,0,0,.45*a)); draw_string(g,Vector2(66+sh*1.25,y+36),I.d,0,-1,23,Color(UI.AMB.lightened(.35),a))
	# the net and the rolling ball
	var p0=knot(0); var p1=knot(5); draw_rect(Rect2(p0.x-22,p0.y-3,p1.x-p0.x+44,6),Color(.96,.94,.88,.85*oa))
	for i in 23: var x=lerpf(p0.x-14,p1.x+14,i/22.0); draw_line(Vector2(x,p0.y+3),Vector2(x,p0.y+19),Color(1,1,1,.20*oa),1.5)
	draw_line(Vector2(p0.x-22,p0.y+12),Vector2(p1.x+22,p0.y+12),Color(1,1,1,.20*oa),1.5)
	for i in 6: draw_circle(knot(i),7,Color(.05,.13,.16,oa)); draw_circle(knot(i),4.5,Color(UI.AMB if i==goal else Color(1,1,1),oa))
	var v=fposmod(u,6.0); var bx=lerpf(knot(5).x,knot(0).x,v-5.0) if v>5.0 else lerpf(p0.x,p1.x,v/5.0); var by=p0.y-21.0-(absf(sin((v-floorf(v))*PI))*(60.0 if v>5.0 else 12.0)); draw_set_transform(Vector2(bx,by),u*2.6,Vector2.ONE); draw_texture_rect(Hub.bt(),Rect2(-18,-18,36,36),false,Color(1,1,1,oa)); draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	for s in [-1.0,1.0]: # arrows: there is more on both sides
		var c=Vector2(28 if s<0 else size.x-24,size.y*(.5 if s<0 else .42)); var k=sin(tm*3.0)*4.0*(1.0 if hint<9.0 else .4); draw_polyline(PackedVector2Array([c+Vector2(-7*s+k*s,-17),c+Vector2(7*s+k*s,0),c+Vector2(-7*s+k*s,17)]),Color(1,1,1,.75*oa),5,true)
