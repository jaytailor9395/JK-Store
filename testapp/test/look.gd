extends Node
# Every thing of the game from close: turn it with the finger, then "right" or "wrong"
const Orbit=preload("res://test/orbit.gd"); const S0:=Vector3(0,0,3.6)
var o; var L:=[]; var st:={}; var i:=0; var on:=false; var made:Node3D; var orb; var lab_:Label; var cnt:Label; var hr:=-1.0; var wx:=-1; var vi:=0; var vb:Button; var keep:={}; var who; var hint:Label
const CLIP=[["idle","ઊભો"],["ready","તૈયાર"],["run","દોડે"],["sprint","ઝડપથી દોડે"],["walk","ચાલે"],["shuf_l","ડાબે ખસે"],["toss","બોલ ઉછાળે"],["serve","સર્વ"],["bump","રિસીવ"],["set","સેટ"],["spike","સ્મેશ"],["tip","ટિપ"],["block","બ્લોક"],["dig","ડિગ"],["dive","ડાઇવ"],["pancake","પેનકેક"],["sprawl","જમીન પર"],["huddle","ટોળું"],["drink","પાણી પીએ"],["eat","ખાય"],["five","તાળી"],["cheer1","ખુશી ૧"],["cheer3","ખુશી ૩"],["flex","બાવડાં"],["garba","ગરબા"],["dance1","ડાન્સ ૧"],["dance2","ડાન્સ ૨"],["dance3","ડાન્સ ૩"],["plane","વિમાન"],["namaste","નમસ્તે"],["salute","સલામ"],["tired","થાકેલો"],["hurt","વાગ્યું"],["scold","ખિજાય"],["sad","દુઃખી"]]
const KC=[["idle","ઊભો"],["talk","વાત કરે"],["talk2","સમજાવે"],["clap","તાળી"],["u_serve","સર્વનો ઇશારો"],["u_left","ડાબે પોઇન્ટ"],["u_right","જમણે પોઇન્ટ"],["walk","ચાલે"]]
func _ready():
	st=o.rd("look.json")
	for k in 14: L.append({"k":"p%d"%k,"g":"ખેલાડી","n":"%s (%s)"%[GD.HOME[k][0],GD.HOME[k][1]],"c":S0+Vector3(0,1.05,0),"d":3.1,"mk":player.bind(k,false),"v":CLIP,"sv":clip,"vt":"હલનચલન"})
	for k in 8: L.append({"k":"a%d"%k,"g":"સામેની ટીમ","n":"સામેનો ખેલાડી %d"%(k+1),"c":S0+Vector3(0,1.05,0),"d":3.1,"mk":player.bind(14+k,true),"v":CLIP,"sv":clip,"vt":"હલનચલન"})
	for k in 4: L.append({"k":"k%d"%k,"g":"કોચ, અમ્પાયર, ડોક્ટર","n":["કોચ / અમ્પાયર ૧","કોચ / અમ્પાયર ૨","કોચ / અમ્પાયર ૩","ડોક્ટર"][k],"c":S0+Vector3(0,1.05,0),"d":3.1,"mk":man.bind(k),"v":KC,"sv":clip,"vt":"હલનચલન"})
	for k in 8: L.append({"k":"c%d"%k,"g":"પબ્લિક","n":"પબ્લિક %d થી %d"%[k*3+1,k*3+3],"c":S0+Vector3(0,.9,0),"d":3.4,"mk":crowd.bind(k*3)})
	L.append({"k":"w","g":"પબ્લિક","n":"કેમેરામેન અને ફોટોગ્રાફર","c":Vector3(7.7,.9,-11.1),"d":3.4,"y":-.6})
	L.append({"k":"cr2","g":"પબ્લિક","n":"પબ્લિક ખુરશી પર (મેદાનમાં)","c":Vector3(-9.2,.9,1.0),"d":4.5,"y":1.5})
	L.append({"k":"cr3","g":"પબ્લિક","n":"પબ્લિક બાલ્કનીમાં","c":Vector3(-4.6,7.4,-20.9),"d":6.5,"y":0.0,"p":.0})
	L.append_array([{"k":"ball","g":"બોલ અને નેટ","n":"બોલ","c":S0+Vector3(0,.108,0),"d":.62,"p":.35,"mk":ball,"v":names(Style.BALL),"sv":style.bind("s_ball"),"vt":"બોલ"},
		{"k":"net","g":"બોલ અને નેટ","n":"નેટ વચ્ચેથી","c":Vector3(0,1.95,0),"d":2.2,"p":.02,"v":names(Style.NET),"sv":style.bind("s_net"),"vt":"નેટ"},{"k":"pole","g":"બોલ અને નેટ","n":"પોલ, એન્ટેના, દોરડાં","c":Vector3(5.2,1.5,0),"d":3.0,"y":.5},{"k":"ump","g":"બોલ અને નેટ","n":"અમ્પાયરની ખુરશી","c":Vector3(-6.1,1.3,.1),"d":3.2,"y":.7},
		{"k":"sand","g":"જમીન","n":"માટી","c":Vector3(0,0,5.0),"d":1.6,"p":.8,"v":names(Style.COURT),"sv":style.bind("s_court"),"vt":"મેદાન"},{"k":"line","g":"જમીન","n":"મેદાનની લાઇન અને ખૂણો","c":Vector3(4.5,0,9.0),"d":2.4,"p":.7,"y":.5},{"k":"all","g":"જમીન","n":"આખું મેદાન ઉપરથી","c":Vector3(0,0,0),"d":19.0,"p":1.0},{"k":"edge","g":"જમીન","n":"મેદાનની કિનારી અને બહારની ફરસ","c":Vector3(-11.5,0,8.0),"d":5.0,"p":.5,"y":.9},
		{"k":"bl","g":"બિલ્ડિંગ","n":"ડાબી બિલ્ડિંગ","c":Vector3(-18,5.0,-3.0),"d":13.0,"y":1.3,"p":.0},{"k":"bb","g":"બિલ્ડિંગ","n":"સામેની બિલ્ડિંગ","c":Vector3(2,5.0,-20.5),"d":13.0,"y":0.0,"p":.0},{"k":"br","g":"બિલ્ડિંગ","n":"જમણી બિલ્ડિંગ","c":Vector3(18,5.0,2.0),"d":13.0,"y":-1.3,"p":.0},{"k":"bw","g":"બિલ્ડિંગ","n":"દીવાલ, બારી, બાલ્કની નજીકથી","c":Vector3(-18.6,4.6,-7.6),"d":2.6,"y":1.5,"p":.0},{"k":"bf","g":"બિલ્ડિંગ","n":"રોડ પારની બિલ્ડિંગ","c":Vector3(0,5.0,27.0),"d":5.6,"y":PI,"p":-.2},{"k":"cloth","g":"બિલ્ડિંગ","n":"સુકાતાં કપડાં અને જાળી","c":Vector3(-18.2,4.2,-8.0),"d":4.0,"y":1.4,"p":.05},
		{"k":"tr1","g":"ઝાડ","n":"ઝાડ ડાબી બાજુ","c":Vector3(-14.6,3.0,-8.0),"d":7.0,"y":1.2,"p":.05},{"k":"tr2","g":"ઝાડ","n":"ઝાડ જમણી બાજુ","c":Vector3(14.8,3.0,4.0),"d":7.0,"y":-1.2,"p":.05},{"k":"tr3","g":"ઝાડ","n":"પાન અને થડ નજીકથી","c":Vector3(-14.9,2.2,-17.0),"d":2.6,"y":.7,"p":-.1},
		{"k":"gate","g":"ગેટ અને રોડ","n":"ગોવિંદ પાર્કનો ગેટ","c":Vector3(0,2.3,17.8),"d":8.5,"p":.05},{"k":"cabin","g":"ગેટ અને રોડ","n":"ચોકીદારની કેબિન અને નોટિસ બોર્ડ","c":Vector3(-7.0,1.3,18.2),"d":4.6,"y":.25,"p":.1},{"k":"park","g":"ગેટ અને રોડ","n":"પાર્કિંગ: એક્ટિવા અને બાઇક","c":Vector3(8.2,.8,18.3),"d":4.6,"y":.3,"p":.2},
		{"k":"v_rick","g":"ગેટ અને રોડ","n":"રિક્ષા, ડ્રાઇવર અને બેઠેલા","c":Vector3(16.4,.95,24.0),"d":4.0,"y":PI-.5,"p":.15},{"k":"v_sedan","g":"ગેટ અને રોડ","n":"કાર","c":Vector3(-10.4,.7,20.0),"d":5.0,"y":.5,"p":.2},{"k":"v_hatch","g":"ગેટ અને રોડ","n":"નાની કાર","c":Vector3(-15.4,.7,19.98),"d":4.0,"y":.1,"p":.2},
		{"k":"v_all","g":"ગેટ અને રોડ","n":"બધાં વાહન એક સાથે","c":S0+Vector3(0,.7,0),"d":6.5,"p":.2,"mk":cars.bind(0),"v":[["rick","રિક્ષા"],["activa","એક્ટિવા"],["bike","બાઇક"],["hatch","નાની કાર"],["sedan","કાર"],["muv","મોટી કાર"],["van","વાન"]],"sv":car,"vt":"વાહન"},
		{"k":"road","g":"ગેટ અને રોડ","n":"રોડ, કિનારી, બમ્પ","c":Vector3(-5.4,0,21.9),"d":6.0,"p":.45,"y":.3},{"k":"tea","g":"ગેટ અને રોડ","n":"ચાની લારી","c":Vector3(17.8,1.2,18.4),"d":4.2,"y":.2,"p":.1},{"k":"pole2","g":"ગેટ અને રોડ","n":"લાઇટનો થાંભલો અને વાયર","c":Vector3(-12.6,4.0,18.72),"d":7.5,"y":.6,"p":-.1},
		{"k":"th1","g":"લારી","n":"દાણા-ચણાની લારી","c":Vector3(-10.9,1.0,-11.9),"d":3.6,"y":-.5,"p":.15},{"k":"th2","g":"લારી","n":"પોપકોર્ન અને વેફરની લારી","c":Vector3(-12.75,1.0,-10.1),"d":3.4,"y":1.05,"p":.15},{"k":"th3","g":"લારી","n":"ઠંડા પીણાંની લારી","c":Vector3(11.75,1.0,11.2),"d":3.2,"y":-1.3,"p":.15},
		{"k":"led","g":"બોર્ડ","n":"મોટી સ્ક્રીન","c":Vector3(5.9,4.75,-15.55),"d":6.5,"y":-.18,"p":.0},{"k":"ring","g":"બોર્ડ","n":"મેદાન ફરતે જાહેરાતનાં બોર્ડ","c":Vector3(0,.5,-11.7),"d":4.2,"p":.1},{"k":"wall","g":"બોર્ડ","n":"બિલ્ડિંગ પરનું બોર્ડ","c":Vector3(-8.2,7.95,-20.1),"d":8.0,"p":-.1},{"k":"flag","g":"બોર્ડ","n":"ધજા અને બેનર (હાથમાં)","c":Vector3(8.6,1.9,7.5),"d":4.5,"y":-1.4,"p":.05},
		{"k":"lamp","g":"લાઇટ અને આકાશ","n":"મેદાનની લાઇટ","c":Vector3(-9.6,8.4,-10.6),"d":5.0,"y":.7,"p":-.25},{"k":"sky","g":"લાઇટ અને આકાશ","n":"આકાશ અને વાદળ","c":Vector3(0,9.0,-6),"d":9.0,"p":-.55},
		{"k":"cup","g":"નાની વસ્તુ","n":"ટ્રોફી અને ઇનામનું ટેબલ","c":S0+Vector3(0,.95,0),"d":2.2,"p":.15,"mk":cup},{"k":"bot","g":"નાની વસ્તુ","n":"પાણીની બોટલ અને ડોક્ટરની બેગ","c":S0+Vector3(0,.2,0),"d":1.5,"p":.4,"mk":bits}])
static func names(T:Array)->Array: return T.map(func(q): return [q[0],q[0]])
func done()->int: return L.filter(func(q): return st.has(q.k)).size()
# ---------- the things that are made for a look
func stand()->Node3D: made=Node3D.new(); made.position=S0; o.m.add_child(made); return made
func player(h:int,away:bool):
	var a=Athlete.new(); stand().add_child(a)
	if away: var T=GD.TEAMS[(h*3)%GD.TEAMS.size()]; a.setup("b1",h,GD.kit(T.c),str(h-9),"RAJU",1.0)
	else: var d=GD.ply(h,GD.HOME[h][4]); a.setup("b0",d.head,GD.home_kit(),d.num,d.nm,d.h,d.look); a.set_meta("who","%s (%s)"%[GD.HOME[h][0],GD.HOME[h][1]])
	who=a; a.ap.play("idle")
func man(k:int): var a=Athlete.new(); stand().add_child(a); a.setup_coach(k); who=a; a.ap.play("idle")
func clip(n:int,T:Array):
	if who==null or not is_instance_valid(who): return
	cl=T[n][0]; gap=0.0; who.ap.stop(); who.ap.play(cl,0.0)
var cl:="idle"; var gap:=0.0; var zi:=0
func _process(dt:float): # a movement that ends starts again after a moment
	if who==null or not is_instance_valid(who) or who.ap.is_playing(): return
	gap+=dt; if gap>.5: gap=0.0; who.ap.stop(); who.ap.play(cl,0.0)
func crowd(f:int):
	var g=stand(); var z=range(27).filter(func(q): return not q in [10,11,24]).slice(f,f+3)
	for k in z.size(): var h=Node3D.new(); g.add_child(h); h.position=Vector3(-.85+k*.85,0,0); var n0=h.get_child_count(); o.m.street.fare(h,[z[k]]); var q=h.get_child(n0); q.position=Vector3.ZERO; q.rotation.y=0; q.scale=Vector3.ONE; (q.material_override as ShaderMaterial).set_shader_parameter("dim",1.0); o.m.street.fares.pop_back()
func ball(): o.m.court.ballp.position=S0+Vector3(0,.108,0); o.m.court.ballp.visible=true; stand()
func style(n:int,_T,k:String): Cfg.d[k]=n; Style.apply(o.m.court,o.m.world)
func cars(_a): stand(); car(0,[["rick",""]])
func car(n:int,T:Array):
	for c in made.get_children(): c.queue_free()
	o.m.street.put(T[n][0],Vector3.ZERO,0.0,["green","red","black","blue","white","grey","silver"][n],.4,made,"GJ05 2604")
func cup(): Prizes.build(stand(),Vector3.ZERO,0.0)
func bits(): var g=stand(); Prop.crate(g,Vector3(-.3,0,0)); Prop.kit(g,Vector3(.35,0,0))
# ---------- the page
func open(): begin(first())
func first()->int:
	for k in L.size(): if not st.has(L[k].k): return k
	return 0
func begin(k:int):
	var m=o.m; if m.room: m.leave_room()
	o.shut(); o.thaw(false); m.state="home"; m.drop_match(); m.clear(); m.home(); m.clear(); get_tree().paused=false; m.state="test"; on=true; keep={"s_ball":Cfg.d.get("s_ball",0),"s_net":Cfg.d.get("s_net",0),"s_court":Cfg.d.get("s_court",0),"h":m.world.hour,"wx":m.world.wx,"ui":m.ui.visible}; m.ui.visible=false
	if m.show_n: m.show_n.queue_free(); m.show_n=null
	if m.hub_n and is_instance_valid(m.hub_n): m.hub_n.queue_free(); m.hub_n=null
	m.court.mark.visible=false; m.court.aim.visible=false; RenderingServer.global_shader_parameter_set("cut_k",0.0); hr=16.6; wx=1; m.world.set_weather(1); m.world.apply_time(hr); i=k; show_()
func end():
	on=false; un()
	for k in ["s_ball","s_net","s_court"]: Cfg.d[k]=keep[k]
	Style.apply(o.m.court,o.m.world)
	var m=o.m; m.ui.visible=keep.ui; m.world.set_weather(maxi(1,int(keep.wx))); m.world.apply_time(keep.h); m.court.ballp.position=Vector3(.66,.108,5.05); m.state="home"; o.shut(); o.thaw(false); m.home(); o.bar.visible=true
func un():
	who=null
	if made and is_instance_valid(made): made.queue_free()
	made=null
func show_(rot:=true):
	var q=L[i]; un(); if q.has("mk"): (q.mk as Callable).call()
	elif o.m.court.ballp.position.distance_to(S0)<.3: o.m.court.ballp.position=Vector3(.66,.108,5.05)
	vi=0; zi=0; cl="idle"; var p=o.blank(end); o.hidden=false; orb=Orbit.new(); orb.set_anchors_preset(Control.PRESET_FULL_RECT); p.add_child(orb)
	if rot: orb.at(q.c,q.d,q.get("y",.35 if q.has("v") and q.g!="બોલ અને નેટ" and q.g!="જમીન" else .0),q.get("p",.08))
	var t=HBoxContainer.new(); t.add_theme_constant_override("separation",10); t.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); t.offset_left=36; t.offset_right=-36; t.offset_top=12; p.add_child(t); t.add_child(o.b("‹ બંધ",end)); var n=UI.lab("%s: %s"%[q.g,q.n],26,Color.WHITE,800); n.add_theme_constant_override("outline_size",10); n.add_theme_color_override("font_outline_color",Color(0,0,0,.75)); n.size_flags_horizontal=Control.SIZE_EXPAND_FILL; n.clip_text=true; t.add_child(n); t.add_child(o.b("યાદી  %d/%d"%[done(),L.size()],list,Color("2c3843"),22)); t.add_child(o.b(["સવાર","બપોર","સાંજ","રાત"][part()],func(): hr=[13.0,17.6,20.6,7.8][part()]; o.m.world.apply_time(hr); show_(false),Color("2c3843"),22,100)); t.add_child(o.b("વરસાદ" if wx==3 else "તડકો",func(): wx=1 if wx==3 else 3; o.m.world.set_weather(wx); o.m.world.apply_time(hr); show_(false),Color("2c3843"),22,100))
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",10); h.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); h.offset_top=-76; h.offset_bottom=-14; h.offset_left=36; h.offset_right=-36; p.add_child(h); h.add_child(o.b("‹",func(): go(-1),Color("2c3843"),30,70)); h.add_child(o.b("›",func(): go(1),Color("2c3843"),30,70))
	if q.has("v"): vb=o.b("%s: %s"%[q.vt,q.v[0][1]],func(): vi=(vi+1)%q.v.size(); q.sv.call(vi,q.v); vb.text="%s: %s"%[q.vt,q.v[vi][1]],Color("2c3843"),22); h.add_child(vb)
	if who:
		var nb=o.b("નજીક: આખું",Callable(),Color("2c3843"),22); h.add_child(nb); nb.pressed.connect(func(): zi=(zi+1)%4; var z=[[1.05,3.1,"આખું"],[1.64*who.scale.y,.85,"મોઢું"],[1.25,1.3,"છાતી અને હાથ"],[.35,1.3,"પગ"]][zi]; orb.at(S0+Vector3(0,z[0],0),z[1],orb.yaw,orb.pitch); nb.text="નજીક: "+z[2])
		var sl=o.b("ધીમું",Callable(),Color("2c3843"),22); sl.pressed.connect(func(): if is_instance_valid(who): who.ap.speed_scale=.2 if who.ap.speed_scale>.5 else 1.0; sl.text="ધીમું" if who.ap.speed_scale>.5 else "સામાન્ય"); h.add_child(sl)
	var sp=Control.new(); sp.size_flags_horizontal=Control.SIZE_EXPAND_FILL; sp.mouse_filter=Control.MOUSE_FILTER_IGNORE; h.add_child(sp); var v=str(st.get(q.k,"")); h.add_child(o.b("ખોટું",bad,o.RED if v!="ok" else Color("2c3843"),27,150)); h.add_child(o.b("બરાબર",good,o.OKC,27,160))
func part()->int: return 0 if hr<10.0 else 1 if hr<16.0 else 2 if hr<19.0 else 3
func go(k:int): i=posmod(i+k,L.size()); show_()
func good(): st[L[i].k]="ok"; o.wr("look.json",st); nxt()
func bad():
	var q=L[i]; st[q.k]="bad"; o.wr("look.json",st); var w="%s: %s"%[q.g,q.n]+(" ("+str(q.v[vi][1])+")" if q.has("v") else ""); o.freeze(); o.keep.st="test"; var im=await o.photo(); var c=orb.cam; c.reparent(self); c.make_current()
	o.ink(im,c,func(): c.queue_free(); o.thaw(); nxt(),w,[])
func nxt():
	for k in L.size(): var j=(i+1+k)%L.size(); if not st.has(L[j].k): i=j; show_(); return
	list()
func list():
	var w=o.sheet("ટેક્સચર અને વસ્તુ: %d માંથી %d જોઈ"%[L.size(),done()],show_); var g="" ; var f:HFlowContainer
	for k in L.size():
		if L[k].g!=g: g=L[k].g; w.add_child(UI.lab(g,22,UI.AMB,800)); f=HFlowContainer.new(); f.add_theme_constant_override("h_separation",8); f.add_theme_constant_override("v_separation",8); w.add_child(f)
		var v=str(st.get(L[k].k,"")); var x=o.b(L[k].n,func(): i=k; show_(),o.OKC.darkened(.2) if v=="ok" else o.RED if v=="bad" else Color("2c3843"),20); x.custom_minimum_size.y=48; f.add_child(x)
	w.add_child(o.b("બધું ફરીથી જુઓ",func(): st={}; o.wr("look.json",st); i=0; show_(),Color("2c3843"),22))
