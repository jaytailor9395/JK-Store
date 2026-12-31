class_name Ads extends Node3D
# Boards on the buildings, boards round the court, flags and banners in people's hands, the card at the start of a match.
# The list is one small file in the store's GitHub folder; pictures are kept on the phone. No tracking, nothing about the player is sent.
const BASE="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/com.jk.volleyball/"; const DIR="user://spon/"
var m; var world:World; var real:=[]; var list:=[]; var info:={}; var art:=[]; var holder:Node3D; var cloth:=[]; var tm:=0.0; var ex:=.2; var bands:=[]; var turn_t:=0.0; var shift:=0; var ready_:=false; var fans:Texture2D; var strips:=[]; var busy:=false
static func today()->String: var d=Prog.date(); return "%04d-%02d-%02d"%[d.year,d.month,d.day]
class Art extends Control: # one advertisement: wide (hoarding), strip (court board) or flag
	var a:={}; var pic:Texture2D; var kind:=0; var ic:Texture2D
	func tx(p:Vector2,s:String,z:int,c:Color,w:float,wt:=800)->float: # as big as fits
		var f=UiFont.f(wt)
		while z>14 and f.get_string_size(s,0,-1,z).x>w: z-=2
		draw_string(f,p-Vector2(f.get_string_size(s,0,-1,z).x*.5,0),s,0,-1,z,c); return z
	func _draw():
		var c1=Color(a.get("c1","0e7c86")); var c2=Color(a.get("c2","f5a524")); var W=size.x; var H=size.y; var lt=c1.get_luminance()>.55; var ink=Color("10202a") if lt else Color("fffaf0"); draw_rect(Rect2(Vector2.ZERO,size),c1)
		if pic and kind==0: # the sponsor's own picture, never stretched
			var s=pic.get_size(); var k=minf(W/s.x,H/s.y); var z=s*k; draw_texture_rect(pic,Rect2((size-z)*.5,z),false)
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(W*.80,0),Vector2(W,0),Vector2(W,H),Vector2(W*.68,H)]),c2); draw_colored_polygon(PackedVector2Array([Vector2(W*.765,0),Vector2(W*.785,0),Vector2(W*.665,H),Vector2(W*.645,H)]),Color(ink,.9)); var x=W*.36; var tw=W*.60; var im=pic if pic else ic
			if im: var q=H*(.62 if kind==1 else .44); draw_texture_rect(im,Rect2(W*.83-q*.5+W*.02,H*.5-q*.5,q,q),false)
			var nm=str(a.get("name","")); var ln=str(a.get(Txt.lang,a.get("line",""))); if kind==1: tx(Vector2(x,H*(.66 if ln=="" else .54)),nm,int(H*.50),ink,tw); if ln!="": tx(Vector2(x,H*.86),ln,int(H*.24),Color(ink,.92),tw,700)
			if kind!=1: tx(Vector2(x,H*.50),nm,int(H*.30),ink,tw); tx(Vector2(x,H*.74),ln,int(H*.135),Color(ink,.92),tw,700)
		if a.get("real",false) and kind==0: draw_style_box(UI.sb(Color(0,0,0,.55),8,0),Rect2(W-150,H-40,140,30)); tx(Vector2(W-80,H-18),Txt.p("સ્પોન્સર","स्पॉन्सर"),20,Color.WHITE,130,700)
class Fan extends Control: # what people have painted on cardboard: four to a sheet
	func _draw():
		var f=UiFont.f(800); var L=GD.HOME[int(Cfg.d.line[0])]; var me=GD.HOME[clampi(int(Cfg.d.me),0,13)]; var T=[["#"+me[1],me[0]],["GP","1"],[L[0],"#"+L[1]],[Txt.p("જીતશે!","जीतेंगे!"),"GP"]]; var B=[Color("fff7dc"),Color("ffd84a"),Color("ffffff"),Color("bfe9f2")]; var I=[Color("c8321a"),Color("0b2f36"),Color("0e7c86"),Color("8b1d10")]
		for i in 4:
			var o=Vector2((i%2)*256,(i/2)*180); draw_rect(Rect2(o,Vector2(256,180)),B[i]); draw_rect(Rect2(o+Vector2(8,8),Vector2(240,164)),I[i],false,6)
			for j in 2:
				var s=str(T[i][j]); var z=78 if j==0 else 46
				while f.get_string_size(s,0,-1,z).x>220: z-=2
				draw_string(f,o+Vector2(128-f.get_string_size(s,0,-1,z).x*.5,88 if j==0 else 148),s,0,-1,z,I[i])
func house()->Array: return [{"name":"JK Store","gu":"ગેમ અને એપ, સીધા આપણા સ્ટોર માંથી","hi":"गेम और ऐप, सीधे अपने स्टोर से","en":"Games and apps from our own store","c1":"0b3f46","c2":"f5a524","ic":1},{"name":"JK Cricket","gu":"ગલી ક્રિકેટ. JK Store માં","hi":"गली क्रिकेट। JK Store में","en":"Street cricket. On JK Store","c1":"8e1016","c2":"f4ead2","ic":1},{"name":Txt.p("તમારી જાહેરાત અહીં","आपका विज्ञापन यहाँ"),"gu":"દુકાન, ક્લાસ, હોટલ: બધા ને દેખાશે","hi":"दुकान, क्लास, होटल: सबको दिखेगा","en":"Your shop, class or cafe, seen by all","c1":"fff4dc","c2":"0e7c86","ic":0},{"name":"JK Ludo","gu":"ઘર ના બધા સાથે. JK Store માં","hi":"घर के सब साथ। JK Store में","en":"With the whole family. On JK Store","c1":"1f5fbf","c2":"f2c21b","ic":1}]
func _ready(): world.lit.connect(night); DirAccess.make_dir_recursive_absolute(DIR); read(); build()
func read():
	var f=FileAccess.open(DIR+"list.json",FileAccess.READ); var j=JSON.parse_string(f.get_as_text()) if f else null; take(j if j is Dictionary else {})
func take(j:Dictionary):
	info=j; real=[]; var t=today()
	for a in j.get("list",[]):
		if a is Dictionary and str(a.get("name",""))!="" and str(a.get("from","0"))<=t and t<=str(a.get("to","9999")): var b=a.duplicate(); b["real"]=true; real.append(b)
	real=real.slice(0,6); list=real.duplicate(); var H=house(); var n=0
	while list.size()<4 and n<H.size(): list.append(H[n if real.is_empty() else (n+2)%4]); n+=1
func fetch(): # the newest list, a few seconds after the game is open
	if OS.has_feature("emu") and not OS.has_environment("SPON"): return
	var r=HTTPRequest.new(); r.timeout=10.0; add_child(r); if r.request(BASE+"sponsors.json")!=OK: r.queue_free(); return
	var a=await r.request_completed; r.queue_free(); if a[0]!=0 or a[1]!=200: return
	var s=a[3].get_string_from_utf8(); var j=JSON.parse_string(s); if not j is Dictionary or not j.get("list",[]) is Array: return
	for x in j.list:
		var p=str(x.get("img","")).get_file(); if p=="" or FileAccess.file_exists(DIR+p): continue
		var q=HTTPRequest.new(); q.timeout=25.0; q.body_size_limit=3000000; add_child(q); if q.request(BASE+"sponsors/"+p.uri_encode())!=OK: q.queue_free(); continue
		var b=await q.request_completed; q.queue_free(); if b[0]==0 and b[1]==200: var w=FileAccess.open(DIR+p,FileAccess.WRITE); if w: w.store_buffer(b[3])
	var old=JSON.stringify(info); if JSON.stringify(j)==old: return
	var f=FileAccess.open(DIR+"list.json",FileAccess.WRITE); if f: f.store_string(s)
	take(j); if m and m.state=="home": build()
func pic(a:Dictionary)->Texture2D:
	var p=DIR+str(a.get("img","")).get_file(); if str(a.get("img",""))=="" or not FileAccess.file_exists(p): return null
	var b=FileAccess.get_file_as_bytes(p); var i=Image.new(); var e=i.load_png_from_buffer(b) if b.size()>4 and b[1]==0x50 else i.load_jpg_from_buffer(b) if b.size()>4 and b[0]==0xff else i.load_webp_from_buffer(b); return ImageTexture.create_from_image(i) if e==OK and not i.is_empty() else null
func paint(n:Control,s:Vector2i)->Texture2D:
	var vp=SubViewport.new(); vp.size=s; vp.disable_3d=true; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; n.size=Vector2(s); vp.add_child(n); add_child(vp); await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var im=vp.get_texture().get_image(); vp.queue_free(); im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func build():
	if busy: return
	busy=true; art=[]; var ic=load("res://ui/jkstore.png")
	for a in list:
		var p=pic(a); var o={"a":a}
		for k in 3: var n=Art.new(); n.a=a; n.pic=p; n.kind=k; n.ic=ic if int(a.get("ic",0))==1 else null; o[k]=await paint(n,[Vector2i(1024,512),Vector2i(1024,256),Vector2i(640,426)][k])
		art.append(o)
	fans=await paint(Fan.new(),Vector2i(512,360)); busy=false
	if not is_instance_valid(world): return
	place()
func place():
	if holder: holder.queue_free()
	holder=Node3D.new(); add_child(holder); cloth.clear(); strips.clear(); if art.is_empty(): return
	var n=art.size(); var B=[[-8.2,7.95,-20.15,0.0,6.0],[8.2,7.95,-20.15,0.0,6.0],[-18.2,7.6,-7.0,PI/2,5.4],[18.2,7.6,-2.5,-PI/2,5.4],[-18.2,7.6,6.5,PI/2,5.4],[18.2,7.6,9.5,-PI/2,5.4]]
	for i in B.size(): # hoardings on the buildings
		var b=B[i]; var g=Node3D.new(); holder.add_child(g); g.position=Vector3(b[0],b[1],b[2]); g.rotation.y=b[3]; var w=float(b[4]); var q=MeshInstance3D.new(); var h=QuadMesh.new(); h.size=Vector2(w,w*.5); q.mesh=h; q.material_override=mat(art[i%n][0],1.0); q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(q); var f=Prop.new(); f.c(Color("23292f"))
		for s in [-1.0,1.0]: f.box(Vector3(.12,w*.5+.24,.14),Vector3(s*(w*.5+.06),0,-.05)); f.box(Vector3(w+.24,.12,.14),Vector3(0,s*(w*.25+.06),-.05)); f.box(Vector3(.05,.05,.7),Vector3(s*w*.3,w*.25+.12,.30)); f.c(Color("fff3cf")).box(Vector3(.34,.07,.10),Vector3(s*w*.3,w*.25+.12,.62)).c(Color("23292f"))
		f.box(Vector3(w,w*.5,.05),Vector3(0,0,-.09)); f.node(g)
	var S=[]
	for k in 5: S.append([Vector3(-5.8+k*2.9,.40,-11.75),0.0])
	for z in [-9.4,-6.5,3.7,6.6,9.5]: S.append([Vector3(-8.32,.40,z),PI/2]); S.append([Vector3(8.32,.40,z),-PI/2])
	if world.quality<1: S=S.slice(0,11)
	for i in S.size(): # boards round the court, changed round every half a minute
		var q=MeshInstance3D.new(); var h=QuadMesh.new(); h.size=Vector2(2.78,.70); q.mesh=h; q.position=S[i][0]; q.rotation.y=S[i][1]; q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; holder.add_child(q); strips.append(q); var f=Prop.new(); f.c(Color("20262d")).box(Vector3(2.86,.78,.05),Vector3(0,0,-.04)).box(Vector3(.05,.10,.45),Vector3(-1.2,-.36,-.2)).box(Vector3(.05,.10,.45),Vector3(1.2,-.36,-.2)); f.node(holder,S[i][0],S[i][1])
	for o in art: o["m"]=mat(o[1],.8)
	turn(); hands(); if m and m.crew and m.crew.led: m.crew.led.face.art=art[0][0]; m.crew.led.arts=art.map(func(o): return o[0])
	night(world.night)
func mat(t:Texture2D,e:float)->StandardMaterial3D:
	var a=StandardMaterial3D.new(); a.albedo_texture=t; a.roughness=.6; a.emission_enabled=true; a.emission_texture=t; a.emission_energy_multiplier=0.0; a.set_meta("e",e); bands.append(a); return a
func night(k:float):
	for b in bands: b.emission_energy_multiplier=lerpf(.10,.75,k)*float(b.get_meta("e"))
func turn():
	shift+=1
	for i in strips.size():
		if is_instance_valid(strips[i]): strips[i].material_override=art[(i+shift)%art.size()].m
func hands(): # flags and long banners, held by people in the front rows
	var F=World.flag_mesh(); var r=RandomNumberGenerator.new(); r.seed=11; var front=[]
	for s in world.blob_r:
		if s[1]<.6 and s[5]<.60: front.append(s)
	for k in mini(art.size(),3): # one kind of flag for each sponsor
		var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/adcloth.gdshader"); mt.set_shader_parameter("tex",art[k][2]); cloth.append(mt); var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.mesh=F; var c=[2,3,4][clampi(world.quality,0,2)]; mm.instance_count=c
		for i in c: var s=front[(7+k*13+i*(front.size()/c+3))%front.size()]; var f=Vector3(sin(s[3]),0,cos(s[3])); mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,s[3]+r.randf_range(-.25,.25)).scaled(Vector3.ONE*r.randf_range(.92,1.08)),Vector3(s[0],s[1]+1.05,s[2])+f*.22)); mm.set_instance_custom_data(i,Color(r.randf(),r.randf(),0,0))
		var mi=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin=2.0; holder.add_child(mi)
	var H=[[-4.9,-12.72,0.0],[5.1,-12.72,0.0],[-8.28,-3.7,PI/2],[8.28,1.9,-PI/2]]; var bn=banner(2.5,.62)
	for i in H.size(): # two people, one banner
		var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/adcloth.gdshader"); mt.set_shader_parameter("tex",art[i%art.size()][1]); mt.set_shader_parameter("mode",1.0); cloth.append(mt); var q=MeshInstance3D.new(); q.mesh=bn; q.material_override=mt; q.position=Vector3(H[i][0],1.36,H[i][1]); q.rotation.y=H[i][2]; q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.extra_cull_margin=1.0; holder.add_child(q)
	var P=card(); var pm=ShaderMaterial.new(); pm.shader=load("res://shaders/adcloth.gdshader"); pm.set_shader_parameter("tex",fans); pm.set_shader_parameter("mode",0.0); pm.set_shader_parameter("wind",0.0); pm.set_shader_parameter("uvs",Vector2(.5,.5)); cloth.append(pm); var mp=MultiMesh.new(); mp.transform_format=MultiMesh.TRANSFORM_3D; mp.use_custom_data=true; mp.mesh=P; mp.instance_count=8
	for i in 8: var s=front[(3+i*(front.size()/8))%front.size()]; var f=Vector3(sin(s[3]),0,cos(s[3])); mp.set_instance_transform(i,Transform3D(Basis(Vector3.UP,s[3]),Vector3(s[0],s[1]+1.50,s[2])+f*.20)); mp.set_instance_custom_data(i,Color(r.randf(),r.randf(),float(i%2),float((i/2)%2)))
	var pi_=MultiMeshInstance3D.new(); pi_.multimesh=mp; pi_.material_override=pm; pi_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pi_.extra_cull_margin=1.0; holder.add_child(pi_)
static func grid(P,N,U,I,o:Vector3,w:float,h:float,nx:int):
	var b=P.size()
	for j in 3:
		for i in nx+1: P.append(o+Vector3(w*i/nx,-h*j/2.0,0)); N.append(Vector3(0,0,1)); U.append(Vector2(float(i)/nx,j/2.0))
	for j in 2:
		for i in nx: var a=b+j*(nx+1)+i; I.append_array([a,a+1,a+nx+1,a+1,a+nx+2,a+nx+1])
static func mk(P,N,U,I)->ArrayMesh: var A=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=P; A[Mesh.ARRAY_NORMAL]=N; A[Mesh.ARRAY_TEX_UV]=U; A[Mesh.ARRAY_INDEX]=I; var q=ArrayMesh.new(); q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); return q
static func pole(P,N,U,I,x:float,y0:float,y1:float):
	for k in 2:
		var b=P.size(); var d=Vector3(.016,0,0) if k==0 else Vector3(0,0,.016)
		for v in [Vector3(x,y0,0)-d,Vector3(x,y0,0)+d,Vector3(x,y1,0)-d,Vector3(x,y1,0)+d]: P.append(v); N.append(Vector3(0,0,1) if k==0 else Vector3(1,0,0)); U.append(Vector2(-1,0))
		I.append_array([b,b+1,b+2,b+1,b+3,b+2])
static func banner(w:float,h:float)->ArrayMesh:
	var P=PackedVector3Array(); var N=PackedVector3Array(); var U=PackedVector2Array(); var I=PackedInt32Array(); grid(P,N,U,I,Vector3(-w*.5,h*.5,0),w,h,14); pole(P,N,U,I,-w*.5,-.62,h*.5+.06); pole(P,N,U,I,w*.5,-.62,h*.5+.06); return mk(P,N,U,I)
static func card()->ArrayMesh:
	var P=PackedVector3Array(); var N=PackedVector3Array(); var U=PackedVector2Array(); var I=PackedInt32Array(); grid(P,N,U,I,Vector3(-.31,.82,0),.62,.44,2); pole(P,N,U,I,0.0,-.1,.42); return mk(P,N,U,I)
func _process(dt:float):
	tm+=dt; turn_t+=dt; ex=lerpf(ex,world.ex.x if is_instance_valid(world) else .2,.1)
	for c in cloth: c.set_shader_parameter("tm",tm); c.set_shader_parameter("ex",ex)
	if turn_t>30.0 and art.size()>1: turn_t=0.0; turn()
func pick(i:int)->Array: return [art[posmod(i,art.size())].a,art[posmod(i,art.size())][0]] if art.size() else [] # one board for one break
func main_()->Dictionary: return real[0] if real.size() else {} # today's first sponsor, if there is one
