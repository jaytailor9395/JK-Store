extends Control
# Walks round the ground and shows every place where an advertisement is seen, one after the other, with its name and how many there are.
const Art=preload("res://src/adart.gd")
var m; var ads; var back:Callable; var i:=0; var t:=0.0; var cam:Camera3D; var old:Camera3D; var S:=[]; var bar:HBoxContainer; var per:=4.2; var hold:=false; var clean:=false; var was_ex:=.2; var film:=false
static func T(g:String,h:String)->String: return Txt.p(g,h)
static func open(main,back_:Callable):
	var q=load("res://src/adtour.gd").new(); q.m=main; q.ads=main.ads; q.back=back_; main.screen(); main.scr.add_child(q); return q
func places()->Array: # name, how many, when; from where and to where the camera moves; what is drawn over it
	var c=ads.count; var n=func(k:String): return T("%d જગ્યા","%d जगह")%int(c.get(k,0))
	var f=func(a:float,k:float)->Vector3: # a flag of the first sponsor, and a place to look at it from
		var p=ads.spots[0] if ads.spots.size() else Vector3(9.4,2.0,0); var d=Vector3(-p.x,0,-p.z).normalized().rotated(Vector3.UP,a); return p+Vector3(0,1.35,0)+d*k+Vector3(0,.06*k,0)
	return [
	[T("બિલ્ડિંગ પર મોટા બોર્ડ","बिल्डिंग पर बड़े बोर्ड"),n.call("wall"),T("આખી મેચ","पूरा मैच"),Vector3(-4.6,8.3,-7.4),Vector3(-8.2,7.9,-20.1),Vector3(-6.0,7.6,-1.0),Vector3(-18.2,7.6,-6.4),44.0,""],
	[T("મેદાન ની ચારે બાજુ","मैदान के चारों ओर"),n.call("ring"),T("આખી મેચ","पूरा मैच"),Vector3(-3.6,1.5,-5.2),Vector3(-2.6,.55,-11.7),Vector3(3.4,1.7,-4.6),Vector3(3.2,.55,-11.7),46.0,""],
	[T("મેદાન ની જમીન પર","मैदान की ज़मीन पर"),n.call("floor"),T("આખી મેચ","पूरा मैच"),Vector3(4.4,3.0,8.0),Vector3(6.2,.2,2.5),Vector3(3.4,3.4,7.4),Vector3(6.0,.2,1.0),48.0,""],
	[T("મોટી સ્ક્રીન","बड़ी स्क्रीन"),n.call("led"),T("બે રેલી ની વચ્ચે","दो रैली के बीच"),Vector3(1.2,3.6,-4.6),Vector3(5.9,4.6,-15.5),Vector3(4.2,3.9,-6.2),Vector3(5.9,4.7,-15.5),44.0,""],
	[T("પબ્લિક ના હાથ માં બેનર","पब्लिक के हाथ में बैनर"),n.call("hand"),T("આખી મેચ","पूरा मैच"),Vector3(-6.6,1.95,-8.7),Vector3(-4.9,1.30,-12.7),Vector3(-3.5,1.95,-8.9),Vector3(-4.9,1.30,-12.7),38.0,""],
	[T("પબ્લિક ના ઝંડા","पब्लिक के झंडे"),n.call("flag"),T("આખી મેચ","पूरा मैच"),f.call(-.34,5.2),f.call(0.0,0.0),f.call(.30,4.5),f.call(0.0,0.0),44.0,""],
	[T("અમ્પાયર પાસે","अंपायर के पास"),n.call("ump"),T("આખી મેચ","पूरा मैच"),Vector3(-4.4,1.7,4.2),Vector3(-6.1,1.35,.4),Vector3(-5.2,1.5,3.1),Vector3(-6.1,1.3,.4),38.0,""],
	[T("ગેટ પાસે","गेट के पास"),n.call("gate"),T("અંદર આવતાં","अंदर आते समय"),Vector3(-3.0,1.9,25.6),Vector3(-1.4,2.9,17.6),Vector3(2.6,1.9,24.4),Vector3(1.6,2.9,17.6),50.0,""],
	[T("મેચ શરૂ થાય ત્યારે","मैच शुरू होने पर"),T("આખા કાર્ડ માં","पूरे कार्ड में"),T("દરેક મેચ","हर मैच"),Vector3(0,4.5,14.3),Vector3(0,1.25,-1.4),Vector3(0,4.7,13.6),Vector3(0,1.25,-1.4),54.0,"start"],
	[T("ટાઇમ આઉટ માં","टाइम आउट में"),T("કાર્ડ અને 3 સ્ક્રીન","कार्ड और 3 स्क्रीन"),T("દરેક બ્રેક","हर ब्रेक"),Vector3(4.6,2.6,11.6),Vector3(.6,2.2,-4),Vector3(3.6,2.7,11.0),Vector3(1.4,2.3,-4),50.0,"break"],
	[T("રીપ્લે માં","रीप्ले में"),T("ઉપર નો પટ્ટો","ऊपर की पट्टी"),T("દરેક રીપ્લે","हर रीप्ले"),Vector3(-5.4,2.2,5.2),Vector3(0,1.9,-1.0),Vector3(-4.8,2.4,4.4),Vector3(.6,1.9,-1.4),44.0,"replay"],
	[T("મેચ પૂરી થાય ત્યારે","मैच ख़त्म होने पर"),T("રિઝલ્ટ ના પાના પર","रिज़ल्ट के पन्ने पर"),T("દરેક મેચ","हर मैच"),Vector3(3.4,2.4,7.6),Vector3(-.4,1.6,-2),Vector3(2.4,2.5,7.0),Vector3(0,1.6,-2),50.0,"result"]]
func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_STOP; S=places(); old=get_viewport().get_camera_3d(); cam=Camera3D.new(); cam.far=400; m.add_child(cam); cam.make_current(); was_ex=m.world.ex.x; m.world.excite(.75,.25)
	if m.show_n and is_instance_valid(m.show_n): m.show_n.visible=false
	if m.hub_n and is_instance_valid(m.hub_n): m.hub_n.visible=false
	bar=HBoxContainer.new(); bar.add_theme_constant_override("separation",12); add_child(bar); bar.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); bar.grow_horizontal=GROW_DIRECTION_BEGIN; bar.grow_vertical=GROW_DIRECTION_BEGIN; bar.offset_right=-22; bar.offset_bottom=-18; bar.offset_left=-22; bar.offset_top=-18
	bar.add_child(UI.btn("‹",func(): step(-1),30,Color(0,0,0,.55))); bar.add_child(UI.btn("›",func(): step(1),30,Color(0,0,0,.55))); bar.add_child(UI.btn(T("ફોટો મોકલો","फ़ोटो भेजो"),photo,23,Color("1f8a4c"))); bar.add_child(UI.btn(T("પાછા","वापस"),leave,23,UI.RED)); move()
func _exit_tree():
	if is_instance_valid(cam): cam.queue_free()
	if is_instance_valid(old): old.make_current()
	if m and is_instance_valid(m) and m.show_n and is_instance_valid(m.show_n): m.show_n.visible=true
func leave(): m.sfx.back(); back.call()
func step(d:int): m.sfx.click(); i=posmod(i+d,S.size()); t=0.0; hold=true; move(); queue_redraw()
func move():
	var q=S[i]; var u=clampf(t/per,0,1); u=u*u*(3.0-2.0*u); cam.fov=q[7]; cam.look_at_from_position(q[3].lerp(q[5],u),q[4].lerp(q[6],u))
func _process(d:float):
	t+=d
	if t>=per: if not hold: i=(i+1)%S.size(); t=0.0
	move(); queue_redraw()
func tx(s:String,x:float,y:float,z:int,c:Color,al:=0,w:=9999.0,wt:=800)->float:
	var f=UiFont.f(wt)
	while z>10 and f.get_string_size(s,0,-1,z).x>w: z-=1
	var l=f.get_string_size(s,0,-1,z).x; draw_string(f,Vector2(x-[0.0,l*.5,l][al],y),s,0,-1,z,c); return l
func ad(r:Rect2,k:int,at:=""):
	var P=ads.art
	if P.is_empty(): return
	draw_style_box(UI.sb(Color(UI.WHITE,.97),12,0),r.grow(7))
	var I=ads.of(at) # the cards belong to those who pay; our own ads only when there is nobody
	if I.is_empty(): I=range(ads.real.size(),P.size())
	if I.is_empty(): I=range(P.size())
	var F=I.map(func(o): return P[o][k]); var n=F.size(); var x=t/2.1; var j=int(x)%n; var q=(j+1)%n; Art.swap(self,r,F[j],F[q],smoothstep(.72,1.0,fposmod(x,1.0)) if n>1 else 0.0,Art.way(P[I[q]].a))
func _draw():
	var q=S[i]; var W=size.x; var H=size.y; var e=1.0-pow(1.0-clampf(t/.35,0,1),3.0)
	match q[8]: # what the player sees on the glass at that moment
		"start": var w=minf(440.0,W*.42); var r=Rect2(44-(1.0-e)*520,H*.5-w*.25-30,w,w*.5); ad(r,0,"start"); draw_style_box(UI.sb(UI.AMB,10,0),Rect2(r.position.x-7,r.position.y-50,320,38)); tx(T("આજ ની મેચ ના સ્પોન્સર","आज के मैच के स्पॉन्सर"),r.position.x+153,r.position.y-24,20,UI.NAVY,1,300)
		"break": var w=minf(360.0,W*.36); var r=Rect2(44-(1.0-e)*520,H*.5-w*.25,w,w*.5); ad(r,0,"break"); draw_style_box(UI.sb(Color(.03,.10,.125,.93),12,0),Rect2(W-390,96,350,H-240)); tx(T("ટાઇમ આઉટ","टाइम आउट"),W-215,150,30,UI.WHITE,1); tx(str(18-int(t*2.0)),W-215,230,64,UI.AMB,1)
		"replay": draw_rect(Rect2(0,0,W,12),Color(0,0,0,.85)); draw_rect(Rect2(0,H-90,W,90),Color(0,0,0,.45)); var r=Rect2(24-(1.0-e)*380,218,300,75); ad(r,1,"replay"); draw_style_box(UI.sb(UI.AMB,6,0),Rect2(r.position.x-5,184,170,27)); tx(T("રીપ્લે સ્પોન્સર","रीप्ले स्पॉन्सर"),r.position.x+80,204,17,UI.NAVY,1)
		"result": var w=minf(620.0,W*.56); var r=Rect2(W*.5-w*.5,H*.24,w,H*.48); draw_style_box(UI.sb(Color(.03,.10,.125,.93),14,0),r); tx(Txt.t("won"),W*.5,r.position.y+66,46,UI.AMB,1); tx("2 - 0",W*.5,r.position.y+118,34,UI.WHITE,1); var a=minf(w*.70,(r.size.y-165)*3.4); ad(Rect2(W*.5-a*.5,r.end.y-a*.25-26,a,a*.25),1,"result")
	# the plate with the name of the place
	var nm="%d.  %s"%[i+1,q[0]]; var f=UiFont.f(800); var z=40
	while z>20 and f.get_string_size(nm,0,-1,z).x>W*.62: z-=1
	var l=f.get_string_size(nm,0,-1,z).x+70; var x=24-(1.0-e)*(l+40); draw_colored_polygon(PackedVector2Array([Vector2(x+14,18),Vector2(x+l+14,18),Vector2(x+l-4,84),Vector2(x-4,84)]),Color(UI.TEAL,.96)); draw_colored_polygon(PackedVector2Array([Vector2(x,18),Vector2(x+9,18),Vector2(x-9,84),Vector2(x-18,84)]),UI.AMB); draw_string(f,Vector2(x+34,51+z*.36),nm,0,-1,z,UI.WHITE)
	var s2="%s   •   %s"%[q[1],q[2]]; var f2=UiFont.f(700); var l2=f2.get_string_size(s2,0,-1,22).x+32; draw_rect(Rect2(x+6,88,l2,36),Color(.02,.07,.09,.84)); draw_string(f2,Vector2(x+22,113),s2,0,-1,22,Color("ffd68a"))
	var O=ads.who(ads.WHERE[i]); var s3=T("અહીં: ","यहाँ: ")+", ".join(O.map(func(o): return str(ads.real[o].name))) if O.size() else T("આ જગ્યા ખાલી છે","यह जगह ख़ाली है") # who is here, or that it can be had
	if not clean: var l3=minf(W*.7,f2.get_string_size(s3,0,-1,20).x+32); draw_rect(Rect2(x+2,128,l3,33),Color(UI.TEAL,.92) if O.size() else Color(UI.RED,.92)); tx(s3,x+18,152,20,UI.WHITE,0,l3-30,700)
	for k in S.size(): draw_circle(Vector2(34+k*22,H-38),7.0 if k==i else 4.5,UI.AMB if k==i else Color(1,1,1,.55),true,-1.0,true)
	if clean: var g=Rect2(W-222,18,200,44); draw_style_box(UI.sb(Color(.02,.07,.09,.84),10,0),g); tx("JK Volleyball",g.get_center().x,g.position.y+30,22,UI.WHITE,1)
func photo(): # this place as a picture for the sponsor
	hold=true; clean=true; bar.visible=false; queue_redraw(); await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var im=get_viewport().get_texture().get_image(); bar.visible=true; clean=false; m.sfx.click(); DirAccess.make_dir_recursive_absolute("user://share"); var p="user://share/ad.jpg"; im.save_jpg(p,.9)
	if not Phone.share(p,"image/jpeg","JK Volleyball: %s"%S[i][0]): m.pg.note(T("ફોટો સાચવ્યો","फ़ोटो सहेजी"))
