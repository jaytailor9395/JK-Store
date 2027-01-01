class_name Ads extends Node3D
# Boards on the buildings, boards round the court, flags and banners in people's hands, the card at the start of a match.
# The list is one small file in the store's GitHub folder; pictures are kept on the phone. No tracking, nothing about the player is sent.
const BASE="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/com.jk.volleyball/"; const DIR="user://spon/"
var m; var world:World; var real:=[]; var list:=[]; var info:={}; var art:=[]; var holder:Node3D; var cloth:=[]; var tm:=0.0; var ex:=.2; var fans:Texture2D; var busy:=false; var redo:=false
signal painted
const Art=preload("res://src/adart.gd")
var demo:={}; var rows:=[]; var keys:={}; var late:=false; var rot:=0; var rt:=0.0; var held:=[]; var plan_t:ImageTexture; var led_r:=[0,0,0]; var brk_r:=0; var mb:ShaderMaterial; var ms:ShaderMaterial; var chk:=0.0; var count:={}; var spots:=[] # demo: an ad somebody is just trying out; rows: who is on a board, four seconds at a time, one row for every mixture of sponsors
const WHERE=["wall","ring","floor","led","hand","flag","ump","gate","start","break","replay","result"] # a sponsor's "at" names the places that were paid for: ["gate","wall:2"]; without it, all of them
static func stamp()->String: var d=Prog.date(); return "%04d-%02d-%02dT%02d:%02d"%[d.year,d.month,d.day,d.hour,d.minute]
static func live(a:Dictionary,t:String)->bool: # "2027-01-31" is the whole day, "2027-01-31T10:00" until that minute (India time)
	var f=str(a.get("from","")); var e=str(a.get("to","")); if f.length()==10: f+="T00:00"
	if e.length()==10: e+="T23:59"
	return (f=="" or f<=t) and (e=="" or t<e or e.ends_with("T23:59") and t<=e)
class Fan extends Control: # what people have painted on cardboard: four to a sheet
	func _draw():
		var f=UiFont.f(800); var L=GD.HOME[int(Cfg.d.line[0])]; var me=GD.HOME[clampi(int(Cfg.d.me),0,13)]; var T=[["#"+me[1],me[0]],["GP","1"],[L[0],"#"+L[1]],[Txt.p("જીતશે!","जीतेंगे!"),"GP"]]; var B=[Color("fff7dc"),Color("ffd84a"),Color("ffffff"),Color("bfe9f2")]; var I=[Color("c8321a"),Color("0b2f36"),Color("0e7c86"),Color("8b1d10")]
		for i in 4:
			var o=Vector2((i%2)*256,(i/2)*180); draw_rect(Rect2(o,Vector2(256,180)),B[i]); draw_rect(Rect2(o+Vector2(8,8),Vector2(240,164)),I[i],false,6)
			for j in 2:
				var s=str(T[i][j]); var z=78 if j==0 else 46
				while f.get_string_size(s,0,-1,z).x>220: z-=2
				draw_string(f,o+Vector2(128-f.get_string_size(s,0,-1,z).x*.5,88 if j==0 else 148),s,0,-1,z,I[i])
func house()->Array: return [{"name":"JK Store","gu":"ગેમ અને એપ, સીધા આપણા સ્ટોર માંથી","hi":"गेम और ऐप, सीधे अपने स्टोर से","en":"Games and apps from our own store","c1":"0b3f46","c2":"f5a524","jk":1,"st":"band"},{"name":"JK Cricket","gu":"ગલી ક્રિકેટ. JK Store માં","hi":"गली क्रिकेट। JK Store में","en":"Street cricket. On JK Store","c1":"8e1016","c2":"f4ead2","jk":1},{"name":Txt.p("તમારી જાહેરાત અહીં","आपका विज्ञापन यहाँ"),"gu":"દુકાન, ક્લાસ, હોટલ: બધા ને દેખાશે","hi":"दुकान, क्लास, होटल: सबको दिखेगा","en":"Your shop, class or cafe, seen by all","c1":"fff4dc","c2":"0e7c86","ic":"shop"},{"name":"JK Ludo","gu":"ઘર ના બધા સાથે. JK Store માં","hi":"घर के सब साथ। JK Store में","en":"With the whole family. On JK Store","c1":"1f5fbf","c2":"f2c21b","jk":1}]
func _ready(): world.lit.connect(night); DirAccess.make_dir_recursive_absolute(DIR); read(); build()
func night(k:float):
	for q in [mb,ms]: if q: q.set_shader_parameter("night",k)
func read():
	var f=FileAccess.open(DIR+"list.json",FileAccess.READ); var j=JSON.parse_string(f.get_as_text()) if f else null; take(j if j is Dictionary else {})
func take(j:Dictionary):
	info=j; real=[]; var t=stamp()
	for a in j.get("list",[]):
		if a is Dictionary and str(a.get("name",""))!="" and live(a,t): var b=a.duplicate(); b["real"]=true; real.append(b)
	real=real.slice(0,6)
	if not demo.is_empty(): real=[demo]
	list=real.duplicate(); var H=house(); var n=0; var least=maxi(4,real.size()+1) if real.any(func(a): return a.has("at")) else 4 # somebody has to stand where nobody has paid
	while list.size()<least and n<H.size(): list.append(H[n if real.is_empty() else (n+2)%4]); n+=1
	rows=[]; keys={}; row(range(real.size()))
func has(a:Dictionary,k:String,n:int)->int: # on how many of the n boards of this place
	var L=a.get("at",null)
	if not L is Array: return n
	for x in L:
		var q=str(x).split(":"); if q[0]==k: return clampi(int(q[1]),1,n) if q.size()>1 else n
	return 0
func who(k:String)->Array: return range(real.size()).filter(func(i): return has(real[i],k,1)>0) # the sponsors of one place
func share(k:String,n:int,first:=[])->Array: # for each of the n boards of a place: whose it is
	var O=[]; var L=[]
	for i in n: O.append([]); L.append(0)
	var P=first if first.size()==n else range(n)
	for a in real.size():
		var q=has(real[a],k,n)
		if q>=n:
			for o in O: o.append(a)
		else:
			for z in q:
				var b=-1
				for i in P:
					if not O[i].has(a) and (b<0 or L[i]<L[b]): b=i
				O[b].append(a); L[b]+=1
	return O
func row(S:Array)->int: # a sponsor is on the boards most of the time; our own come in between
	var k=str(S); if keys.has(k): return keys[k]
	var R=S.size(); var H=range(real.size(),list.size()); var q=[]
	if R==0:
		for h in H: q.append_array([h,h])
	elif R==1:
		for h in maxi(1,mini(2,H.size())): q.append_array([S[0],S[0],S[0],H[h]] if H.size() else [S[0]])
	else:
		for i in S: q.append_array([i,i])
		if H.size(): q.append(H[0])
	if q.is_empty(): q=[0]
	rows.append([PackedInt32Array(q.slice(0,32)),PackedInt32Array(q.slice(0,32).map(func(i): return Art.way(list[i])))]); keys[k]=rows.size()-1; return keys[k]
func paper(): # the rows as a tiny picture, which is how the boards read them
	var im=Image.create(32,maxi(1,rows.size()),false,Image.FORMAT_RGBA8)
	for y in rows.size():
		var q=rows[y][0]
		for x in q.size(): im.set_pixel(x,y,Color8(q[x],rows[y][1][x],q.size(),255))
	plan_t=ImageTexture.create_from_image(im)
	for q in [mb,ms]:
		if q: q.set_shader_parameter("plan",plan_t)
func again(): take(info); await build()
func now(off:=0.0,step:=0,y:=0)->Array: # what the screens show: this picture, the next one, how far it has turned, and which way
	if art.is_empty() or rows.is_empty(): return []
	var seq=rows[mini(y,rows.size()-1)][0]; var ways=rows[mini(y,rows.size()-1)][1]; var t=(tm-off)/4.0; var n=int(floorf(t)); var c=seq.size(); var i=posmod(n+step,c); var k=posmod(n+step+1,c); var a=mini(seq[i],art.size()-1); var b=mini(seq[k],art.size()-1); return [art[a][0],art[b][0],0.0 if a==b else smoothstep(4.0-.85,4.0,(t-floorf(t))*4.0),ways[k]]
func fetch(): # the newest list, a few seconds after the game is open
	if OS.has_feature("emu") and not OS.has_environment("SPON") or OS.has_environment("NOFETCH"): return
	var r=HTTPRequest.new(); r.timeout=10.0; add_child(r); if r.request(BASE+"sponsors.json")!=OK: r.queue_free(); return
	var a=await r.request_completed; r.queue_free(); if a[0]!=0 or a[1]!=200: return
	var s=a[3].get_string_from_utf8(); var j=JSON.parse_string(s); if not j is Dictionary or not j.get("list",[]) is Array: return
	for x in j.list:
		var p=str(x.get("img","")).get_file(); if p=="" or FileAccess.file_exists(DIR+p): continue
		var q=HTTPRequest.new(); q.timeout=25.0; q.body_size_limit=3000000; add_child(q); if q.request(BASE+"sponsors/"+p.uri_encode())!=OK: q.queue_free(); continue
		var b=await q.request_completed; q.queue_free(); if b[0]==0 and b[1]==200: var w=FileAccess.open(DIR+p,FileAccess.WRITE); if w: w.store_buffer(b[3])
	var old=JSON.stringify(info); if JSON.stringify(j)==old: return
	var f=FileAccess.open(DIR+"list.json",FileAccess.WRITE); if f: f.store_string(s)
	if m and m.state=="home": take(j); build()
	else: info=j; late=true # not in the middle of a match
func pic(a:Dictionary)->Texture2D:
	var p=DIR+str(a.get("img","")).get_file(); if str(a.get("img",""))=="" or not FileAccess.file_exists(p): return null
	var b=FileAccess.get_file_as_bytes(p); var i=Image.new(); var e=i.load_png_from_buffer(b) if b.size()>4 and b[1]==0x50 else i.load_jpg_from_buffer(b) if b.size()>4 and b[0]==0xff else i.load_webp_from_buffer(b); return ImageTexture.create_from_image(i) if e==OK and not i.is_empty() else null
func paint(n:Control,s:Vector2i)->Texture2D:
	var vp=SubViewport.new(); vp.size=s; vp.disable_3d=true; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; n.size=Vector2(s); vp.add_child(n); add_child(vp); await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var im=vp.get_texture().get_image(); vp.queue_free(); im.generate_mipmaps(); var tx=ImageTexture.create_from_image(im); tx.set_meta("im",im); return tx
func build():
	if busy: redo=true; return
	busy=true; redo=false; var ic=load("res://ui/jkstore.png"); var A=[]
	for a in list.duplicate():
		var p=pic(a); var o={"a":a}
		for k in 3: var n=Art.new(); n.a=a; n.pic=p; n.kind=k; n.ic=ic if int(a.get("jk",0))==1 else null; o[k]=await paint(n,[Vector2i(1024,512),Vector2i(1024,256),Vector2i(640,426)][k])
		A.append(o)
	fans=await paint(Fan.new(),Vector2i(512,360)); busy=false
	if not is_instance_valid(world): return
	if redo: await build(); return
	art=A; place(); painted.emit()
func place():
	if holder: holder.queue_free()
	holder=Node3D.new(); add_child(holder); cloth.clear(); mb=null; ms=null; if art.is_empty(): return
	var B=[[-8.2,7.95,-20.15,0.0,6.0],[8.2,7.95,-20.15,0.0,6.0],[-18.2,7.6,-7.0,PI/2,5.4],[18.2,7.6,-2.5,-PI/2,5.4],[-18.2,7.6,6.5,PI/2,5.4],[18.2,7.6,9.5,-PI/2,5.4]]; var X=[]; var K=share("wall",B.size())
	for i in B.size(): # hoardings on the buildings
		var b=B[i]; var w=float(b[4]); var q=Transform3D(Basis(Vector3.UP,b[3]),Vector3(b[0],b[1],b[2])); X.append([q,w,w*.5,i*.45,0 if K[i].size() else i*2,row(K[i])]); var g=Node3D.new(); holder.add_child(g); g.transform=q; var f=Prop.new(); f.c(Color("23292f"))
		for s in [-1.0,1.0]: f.box(Vector3(.12,w*.5+.24,.14),Vector3(s*(w*.5+.06),0,-.05)); f.box(Vector3(w+.24,.12,.14),Vector3(0,s*(w*.25+.06),-.05)); f.box(Vector3(.05,.05,.7),Vector3(s*w*.3,w*.25+.12,.30)); f.c(Color("fff3cf")).box(Vector3(.34,.07,.10),Vector3(s*w*.3,w*.25+.12,.62)).c(Color("23292f"))
		f.box(Vector3(w,w*.5,.05),Vector3(0,0,-.09)); f.node(g)
	count["wall"]=B.size()
	K=share("gate",2)
	for s in [-1.0,1.0]: # two beside the gate, seen on the way in
		var q=Transform3D(Basis(Vector3.UP,0.0),Vector3(s*5.15,3.05,17.72)); var gk=K[0 if s<0.0 else 1]; X.append([q,2.5,1.25,s*.2+.2,0 if gk.size() else int(s+1.0),row(gk)]); var f=Prop.new(); f.c(Color("23292f")).box(Vector3(2.62,1.37,.06),Vector3(0,0,-.05)).box(Vector3(.07,1.7,.07),Vector3(-1.0,-1.2,-.10)).box(Vector3(.07,1.7,.07),Vector3(1.0,-1.2,-.10)); f.node(holder,q.origin,0.0)
	count["gate"]=2; mb=stack(0,X,1.0); var S=[]; X=[]
	for k in 5: S.append([Vector3(-5.8+k*2.9,.40,-11.75),0.0])
	for z in [-9.4,-6.5,3.7,6.6,9.5]: S.append([Vector3(-8.32,.40,z),PI/2]); S.append([Vector3(8.32,.40,z),-PI/2])
	if world.quality<1: S=S.slice(0,11)
	K=share("ring",S.size(),[2,1,3,0,4]+range(5,S.size()))
	for i in S.size(): # boards round the court: a new picture runs from board to board like on the screens of a big stadium
		X.append([Transform3D(Basis(Vector3.UP,S[i][1]),S[i][0]),2.78,.70,i*.09,0 if K[i].size() else i*2,row(K[i])]); var f=Prop.new(); f.c(Color("20262d")).box(Vector3(2.86,.78,.05),Vector3(0,0,-.04)).box(Vector3(.05,.10,.45),Vector3(-1.2,-.36,-.2)).box(Vector3(.05,.10,.45),Vector3(1.2,-.36,-.2)); f.node(holder,S[i][0],S[i][1])
	count["ring"]=S.size(); X.append([Transform3D(Basis(Vector3.UP,0.0),Vector3(-6.1,1.20,.47)),1.16,.29,.3,0,row(who("ump"))]); count["ump"]=1; K=share("floor",4); var fl=0
	for q in [[-6.45,-5.6],[6.45,-5.6],[-6.45,2.5],[6.45,2.5]]: # painted on the ground beside the court, drawn out so that it reads right from where we stand
		X.append([Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(q[0],.018,q[1])),3.0,1.35,.5,0 if K[fl].size() else fl*2,row(K[fl])]); fl+=1
	count["floor"]=4; ms=stack(1,X,1.0); led_r=share("led",3,[1,2,0]).map(row); brk_r=row(who("break")); paper()
	hands(); if m and m.crew and m.crew.led: m.crew.led.ads=self
	count["led"]=3; night(world.night)
func stack(kind:int,X:Array,br:float)->ShaderMaterial: # all boards of one shape are one thing for the phone to draw
	var I:Array[Image]=[]; for o in art: I.append(o[kind].get_meta("im"))
	var T=Texture2DArray.new(); T.create_from_images(I); var q=QuadMesh.new(); q.size=Vector2.ONE; var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.mesh=q; mm.instance_count=X.size()
	for i in X.size(): var x=X[i]; mm.set_instance_transform(i,Transform3D(x[0].basis.scaled_local(Vector3(x[1],x[2],1.0)),x[0].origin)); mm.set_instance_custom_data(i,Color(x[3],x[4],x[5],0))
	var a=ShaderMaterial.new(); a.shader=load("res://shaders/adboard.gdshader"); a.set_shader_parameter("tex",T); a.set_shader_parameter("bright",br); var mi=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=a; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; holder.add_child(mi); return a
func give(): # what is printed on the cloth; with more sponsors than cloths they are handed on after a while
	var H=range(real.size(),mini(list.size(),art.size())); var F=who("flag"); var n=real.size(); var W=[-1,-1,-1,-1]; var T=[]; var i=0; var z=rot*4; var idle=0
	for a in n: T.append(has(real[a],"hand",4))
	while i<4 and n>0 and idle<n: # round and round, until everybody has what was paid for
		var a=z%n; z+=1; idle+=1
		if T[a]>0: W[i]=a; T[a]-=1; i+=1; idle=0
	for h in held:
		var k=-1
		if h[1]=="hand": k=W[h[2]]
		elif F.size()>0 and (h[2]<2 or F.size()>2): k=F[(h[2]+rot*2)%F.size()]
		if k<0: k=H[h[2]%H.size()] if H.size() else h[2]%art.size()
		h[0].set_shader_parameter("tex",art[mini(k,art.size()-1)][h[4]])
func hands(): # flags and long banners, held by people in the front rows
	var F=World.flag_mesh(); var r=RandomNumberGenerator.new(); r.seed=11; var front=[]
	for s in world.blob_r:
		if s[1]<.6 and s[5]<.60: front.append(s)
	var nr=who("flag").size(); count["flag"]=0; spots=[]; held=[]
	for k in mini(art.size(),3): # one kind of flag for each sponsor; with few sponsors the same one comes again
		var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/adcloth.gdshader"); held.append([mt,"flag",k,3,2]); cloth.append(mt); var mm=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=true; mm.mesh=F; var c=[2,3,4][clampi(world.quality,0,2)]; mm.instance_count=c; if nr==0 or k<2: count.flag+=c
		for i in c:
			var s=front[(7+k*13+i*(front.size()/c+3))%front.size()]; var f=Vector3(sin(s[3]),0,cos(s[3]))
			if k==0: spots.append(Vector3(s[0],s[1]+1.05,s[2])+f*.22)
			mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,s[3]+r.randf_range(-.25,.25)).scaled(Vector3.ONE*r.randf_range(.92,1.08)),Vector3(s[0],s[1]+1.05,s[2])+f*.22)); mm.set_instance_custom_data(i,Color(r.randf(),r.randf(),0,0))
		var mi=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.material_override=mt; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin=2.0; holder.add_child(mi)
	var H=[[-4.9,-12.72,0.0],[5.1,-12.72,0.0],[-8.28,-3.7,PI/2],[8.28,1.9,-PI/2]]; var bn=banner(2.5,.62)
	for i in H.size(): # two people, one banner
		var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/adcloth.gdshader"); held.append([mt,"hand",i,H.size(),1]); mt.set_shader_parameter("mode",1.0); cloth.append(mt); var q=MeshInstance3D.new(); q.mesh=bn; q.material_override=mt; q.position=Vector3(H[i][0],1.36,H[i][1]); q.rotation.y=H[i][2]; q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.extra_cull_margin=1.0; holder.add_child(q)
	spots=spots.slice(0,2); count["hand"]=H.size(); give(); var P=card(); var pm=ShaderMaterial.new(); pm.shader=load("res://shaders/adcloth.gdshader"); pm.set_shader_parameter("tex",fans); pm.set_shader_parameter("mode",0.0); pm.set_shader_parameter("wind",0.0); pm.set_shader_parameter("uvs",Vector2(.5,.5)); cloth.append(pm); var mp=MultiMesh.new(); mp.transform_format=MultiMesh.TRANSFORM_3D; mp.use_custom_data=true; mp.mesh=P; mp.instance_count=8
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
	tm+=dt; ex=lerpf(ex,world.ex.x if is_instance_valid(world) else .2,.1)
	for c in cloth: c.set_shader_parameter("tm",tm); c.set_shader_parameter("ex",ex)
	for q in [mb,ms]: if q: q.set_shader_parameter("tm",tm)
	chk+=dt; rt+=dt
	if rt>40.0:
		rt=0.0
		if who("flag").size()>2 or who("hand").size()>4: rot+=1; give()
	if chk>20.0: # somebody's time is over, or has come: between two matches the boards are painted again
		chk=0.0; if busy or not demo.is_empty() or m==null or m.state!="home": return
		var t=stamp(); var n=0
		for a in info.get("list",[]): if a is Dictionary and live(a,t): n+=1
		if late or mini(n,6)!=real.size(): late=false; again()
func pick(i:int)->Array: # the card of one break: its sponsors first
	if art.is_empty(): return []
	var W=who("break"); var k=W[posmod(i,W.size())] if W.size()>0 else real.size()+posmod(i,maxi(1,art.size()-real.size())); k=mini(k,art.size()-1); return [art[k].a,art[k][0]]
func main_()->Dictionary: var W=who("start"); return real[W[0]] if W.size() else {} # today's first sponsor, if there is one
func of(at:="")->Array: return (who(at) if at!="" else range(real.size())).filter(func(a): return a<art.size())
func faces(k:=0,at:="")->Array: return of(at).map(func(a): return art[a][k]) # the pictures of all real sponsors, or of those of one place
func way_of(at:String)->Array: return of(at).map(func(a): return Art.way(real[a]))
