class_name Style
# Everything the player can change about how the game looks. Nothing here changes the rules. Third-from-last value: level that opens it.
const BALL=[["ક્લાસિક","क्लासिक","f4f0de","f5ad1f","0e7c86",1],["સૂરત","सूरत","f7f3ea","c8321a","16283c",1],["લેધર","लेदर","c98a4b","a8652f","7a4522",3],["લીંબુ","नींबू","e8f24a","3fa34d","f7f7e8",5],["ગુલાબી","गुलाबी","ffd1e3","ff4f9a","7b2cbf",7],["દરિયો","समुंदर","d9f3ff","2aa9e0","0b3c6f",10],["કાળો સોનું","काला सोना","d9a520","1a1a1a","3a2f10",14],["આગ","आग","ffd23f","ff5a1f","8b0f0f",18],["નિયોન","नियॉन","39ff88","ff2fd0","101018",23],["હીરો","हीरा","e8fbff","8fe3ff","b58cff",30],["ક્રિકેટ બોલ","क्रिकेट बॉल","a3161c","8e1016","f4ead2","ball_cricket"],["સીઝન ૧","सीज़न 1","fff2c4","d9a520","0b3f46","ball_s1"]]
const KIT=[["ગોવિંદ પાર્ક","गोविंद पार्क","0E7C86","16283c","F5A524","ffffff",1],["લાલ","लाल","c8321a","20242c","ffffff","ffffff",1],["વાદળી","नीला","1f5fbf","0d1b36","ffffff","ffffff",2],["લીલી","हरी","1f8a4c","0f2d1c","f2c21b","ffffff",4],["કેસરી","केसरी","e8761a","2a1a10","fff4dc","ffffff",6],["જાંબલી","बैंगनी","5a2a82","1c1030","f0b429","ffffff",8],["ગુલાબી","गुलाबी","e0457f","2b1230","ffffff","ffffff",11],["કાળી સોનું","काली सोना","17181c","0c0c10","d9a520","f5d67a",15],["સફેદ","सफ़ेद","f1f1ec","26324a","c8321a","c8321a",17],["આકાશ","आसमानी","58c4e8","10405c","ffffff","0d1b26",20],["મરૂન","मैरून","7a1428","1d0a10","e8c36a","ffffff",25],["મારી પસંદ","मेरी पसंद","","","","",2],["લુડો","लूडो","1f5fbf","c8321a","f2c21b","ffffff","kit_ludo"],["સીઝન ૧","सीज़न 1","0b3f46","06181c","e6b325","ffe9a8","kit_s1"]]
const COURT=[["માટી","मिट्टी","","","ede9da",1],["વાદળી મેટ","नीली मैट","1f6fb5","d9772b","ffffff",2],["લીલું ઘાસ","हरी घास","3f8f3a","2f6e2c","ffffff",5],["લાલ માટી","लाल मिट्टी","b4492a","8f3a22","fff3dc",9],["સિમેન્ટ","सीमेंट","8d9298","6f757b","ffd23f",12],["જાંબલી મેટ","बैंगनी मैट","5b3fa0","1f8a8a","ffffff",16],["રાત નિયોન","रात नियॉन","14202e","0d141e","39ff88",22]]
const NET=[["ટીલ","टील","0E7C86","f5f2e6","F5A524",1],["લાલ","लाल","b8281a","fff3dc","ff8a3c",3],["પીળો","पीला","e0a51a","ffffff","ffd23f",6],["વાદળી","नीला","1f5fbf","ffffff","5bb8ff",9],["ગુલાબી","गुलाबी","e0457f","ffffff","ff7fb0",13],["લીલો","हरा","1f8a4c","fffbe6","7ee06a",19]]
const LIGHT=[["સફેદ","सफ़ेद","fff5e0",1],["ગરમ પીળી","गरम पीली","ffc36b",4],["ઠંડી વાદળી","ठंडी नीली","9fc9ff",8],["જાંબલી","बैंगनी","c79bff",13],["ગુલાબી","गुलाबी","ff9fc6",18],["લીલી","हरी","a6ffb8",24]]
const TRAIL=[["સફેદ","सफ़ेद","ffedbf",1],["પીળી","पीली","ffc21f",3],["આગ","आग","ff5a1f",7],["વાદળી","नीली","3fb4ff",11],["લીલી","हरी","39ff88",16],["ગુલાબી","गुलाबी","ff5ac0",21],["રંગબેરંગી","रंगबिरंगी","rainbow",28],["ગાડી ની લાઈટ","गाड़ी की लाइट","ff2a1a","trail_car"],["સીઝન ૧","सीज़न 1","e6b325","trail_s1"]]
const CELE=[["fist","મુઠ્ઠી","मुट्ठी",1],["cheer1","કૂદકો","छलांग",1],["cheer3","હાથ ઊંચા","हाथ ऊपर",1],["thumb","અંગૂઠો","अंगूठा",1],["flex","બાવડાં","डोले",2],["namaste","નમસ્તે","नमस्ते",2],["garba","ગરબા","गरबा",3],["plane","વિમાન","विमान",5],["pointname","નામ બતાવો","नाम दिखाओ",7],["salute","સલામ","सलाम",9],["arrow","તીર","तीर",11],["dance1","ડાન્સ ૧","डांस 1",13],["dance2","ડાન્સ ૨","डांस 2",17],["dance3","ડાન્સ ૩","डांस 3",21],["laugh","હસવું","हँसी",24]]
const EMOTE=["thumb","clap","wave","namaste","flex","garba","laugh","shrug"]
const EMB_SH=["shield","circle","hex","diamond"]; const EMB_SY=["ball","star","bolt","crown","flame","GP","peak","heart"]
static func nm(L:Array)->String: return Txt.p(L[0],L[1])
static func names(T:Array)->Array: return T.map(func(q): return nm(q))
static func pick(T:Array,k:String)->Array: return T[clampi(int(Cfg.d.get(k,0)),0,T.size()-1)]
static func home_kit()->Array:
	var k=pick(KIT,"s_kit")
	if k[2]=="": var c=Cfg.d.ckit; return [Color(c[0]),Color(c[1]),Color(c[2]),Color(c[3])]
	return [Color(k[2]),Color(k[3]),Color(k[4]),Color(k[5])]
static func away_kit(c:Array)->Array: # never two teams in the same colour; colour-blind mode: always dark against light
	var a=[Color(c[0]),Color(c[1]),Color(c[2]),Color(c[3])]; var h=home_kit()
	if Cfg.d.cb: return [Color("ffd400"),Color("111111"),Color("111111"),Color("111111")] if h[0].get_luminance()<.45 else [Color("10243f"),Color("10243f"),Color("ffd400"),Color("ffffff")]
	var d=absf(a[0].r-h[0].r)+absf(a[0].g-h[0].g)+absf(a[0].b-h[0].b)
	if d>=.55:
		if near(a[1],h[0]) and near(a[0],h[1]): a[1]=Color("f1f1ec") if a[0].get_luminance()<.6 else Color("16283c") # the same two colours the other way round
		return a
	var e=absf(a[1].r-h[0].r)+absf(a[1].g-h[0].g)+absf(a[1].b-h[0].b); var b=a[1] if e>=.55 else Color("f1f1ec") if h[0].get_luminance()<.6 else Color("16283c") # clash: their second colour, or plain white or navy
	return [b,b.darkened(.35),a[2] if absf(a[2].get_luminance()-b.get_luminance())>.25 else Color("f5a524"),Color.WHITE if b.get_luminance()<.5 else Color("0d1b26")]
static func near(a:Color,b:Color)->bool: return absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)<.55
static func good()->Color: return Color("4db8ff") if Cfg.d.cb else Color("35f08a")
static func bad()->Color: return Color("ff9d2e") if Cfg.d.cb else Color("ff5a4a")
static func apply(court:Court,world:World):
	var b=pick(BALL,"s_ball")
	for i in 3: court.bm.set_shader_parameter("c%d"%(i+1),Color(b[2+i]))
	court.bm.set_shader_parameter("metal",.8 if str(b[5]) in ["14","30","ball_s1"] else 0.0); court.bm.set_shader_parameter("glow",.32 if str(b[5])=="23" else .10)
	var n=pick(NET,"s_net"); court.padm.albedo_color=Color(n[2]); court.tapem.albedo_color=Color(n[3]); UI.AMB=Color(n[4])
	var t=pick(TRAIL,"s_trail"); court.trailc=Color(1,1,1) if t[2]=="rainbow" else Color(t[2]); court.rainbow=t[2]=="rainbow"
	var g=pick(COURT,"s_court"); var m=world.mats.sand; m.set_shader_parameter("tin",Color(Color(g[2]),.86) if g[2]!="" else Color(1,1,1,0)); m.set_shader_parameter("tout",Color(Color(g[3]),.80) if g[3]!="" else Color(1,1,1,0)); m.set_shader_parameter("lines",Color(g[4]))
	var l=Color(pick(LIGHT,"s_light")[2])
	for s in world.spotsl: s.light_color=l
	world.lamp_mat.emission=l
static func ground(world:World): world.mats.sand.set_shader_parameter("hs",Vector2(Sim.HW,Sim.HL))
# ---------- club emblem, drawn from simple shapes
static func emblem(ci:CanvasItem,c:Vector2,r:float,e:Dictionary):
	var a=Color(e.get("c1","0e7c86")); var b=Color(e.get("c2","f5a524")); var P=PackedVector2Array()
	match EMB_SH[int(e.get("sh",0))]:
		"shield": P=PackedVector2Array([Vector2(-.82,-.92),Vector2(0,-1.02),Vector2(.82,-.92),Vector2(.84,.05),Vector2(.62,.52),Vector2(.30,.82),Vector2(0,1.02),Vector2(-.30,.82),Vector2(-.62,.52),Vector2(-.84,.05)])
		"circle":
			for i in 36: P.append(Vector2.from_angle(TAU*i/36.0))
		"hex":
			for i in 6: P.append(Vector2.from_angle(TAU*i/6.0+PI/6)*1.03)
		"diamond": P=PackedVector2Array([Vector2(0,-1.08),Vector2(.94,0),Vector2(0,1.08),Vector2(-.94,0)])
	var f=func(k:float)->PackedVector2Array:
		var q=PackedVector2Array()
		for p in P: q.append(c+p*r*k)
		return q
	ci.draw_colored_polygon(f.call(1.0),Color("fff4dc")); ci.draw_colored_polygon(f.call(.90),a); var s=r*.52
	match EMB_SY[int(e.get("sy",0))]:
		"ball": ci.draw_circle(c,s,b); ci.draw_arc(c,s,0,TAU,40,Color("fff4dc"),r*.06,true); ci.draw_arc(c+Vector2(s*.95,s*.35),s*.95,PI*.62,PI*1.30,20,a,r*.06,true); ci.draw_arc(c+Vector2(-s*.80,s*.72),s*.95,-PI*.72,-PI*.03,20,a,r*.06,true); ci.draw_arc(c+Vector2(-s*.18,-s*1.05),s*.95,PI*.04,PI*.72,20,a,r*.06,true)
		"star": ci.draw_colored_polygon(star(c,s*1.15,5,.42),b)
		"bolt": ci.draw_colored_polygon(poly(c,s,[Vector2(.25,-1.1),Vector2(-.62,.18),Vector2(-.05,.18),Vector2(-.30,1.12),Vector2(.65,-.22),Vector2(.08,-.22)]),b)
		"crown": ci.draw_colored_polygon(poly(c,s,[Vector2(-1,.7),Vector2(-1.05,-.6),Vector2(-.5,.0),Vector2(0,-.95),Vector2(.5,.0),Vector2(1.05,-.6),Vector2(1,.7)]),b)
		"flame": ci.draw_colored_polygon(poly(c,s,[Vector2(0,-1.2),Vector2(.45,-.45),Vector2(.80,.10),Vector2(.66,.72),Vector2(.2,1.05),Vector2(-.3,1.03),Vector2(-.72,.65),Vector2(-.75,.05),Vector2(-.42,-.30),Vector2(-.25,.05)]),b)
		"peak": ci.draw_colored_polygon(poly(c,s,[Vector2(-1.1,.75),Vector2(-.35,-.7),Vector2(0,-.1),Vector2(.38,-.95),Vector2(1.1,.75)]),b)
		"heart": ci.draw_circle(c+Vector2(-s*.46,-s*.28),s*.54,b); ci.draw_circle(c+Vector2(s*.46,-s*.28),s*.54,b); ci.draw_colored_polygon(poly(c,s,[Vector2(-.95,-.05),Vector2(.95,-.05),Vector2(0,1.05)]),b)
		"GP": var F=UiFont.f(800); var t:String=e.get("tx","GP"); var z=int(r*(.86 if t.length()<3 else .62)); ci.draw_string(F,c+Vector2(-F.get_string_size(t,0,-1,z).x*.5,z*.36),t,0,-1,z,b)
static func poly(c:Vector2,s:float,L:Array)->PackedVector2Array:
	var q=PackedVector2Array()
	for p in L: q.append(c+p*s)
	return q
static func star(c:Vector2,r:float,n:int,k:float)->PackedVector2Array:
	var q=PackedVector2Array()
	for i in n*2: q.append(c+Vector2.from_angle(-PI/2+PI*i/n)*r*(1.0 if i%2==0 else k))
	return q
class Emb extends Control:
	var e:={}
	func _draw(): Style.emblem(self,size/2,minf(size.x,size.y)*.46,e)
static func emb_node(e:Dictionary,px:float)->Control:
	var n=Emb.new(); n.e=e; n.custom_minimum_size=Vector2(px,px); n.mouse_filter=Control.MOUSE_FILTER_IGNORE; return n
static func emb_tex(host:Node,e:Dictionary)->Texture2D: # the same emblem as a texture, for the flags
	var vp=SubViewport.new(); vp.size=Vector2i(128,128); vp.transparent_bg=true; vp.disable_3d=true; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; var n=emb_node(e,128); n.size=Vector2(128,128); vp.add_child(n); host.add_child(vp)
	var tm=Timer.new(); tm.wait_time=.6; tm.one_shot=true; tm.autostart=true; vp.add_child(tm); tm.timeout.connect(func(): vp.render_target_update_mode=SubViewport.UPDATE_DISABLED); return vp.get_texture()
