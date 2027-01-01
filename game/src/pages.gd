class_name Pages extends Node
# All the menu pages around the match. m is the main node: it owns the screen, the world and the sounds.
var m; var club:Club; const P=preload("res://src/prog.gd")
static func T(g:String,h:String)->String: return Txt.p(g,h)
func sp(v:Control,big:=true)->Control:
	var z=Control.new()
	if big: z.size_flags_vertical=Control.SIZE_EXPAND_FILL
	v.add_child(z); return z
func pill(t:String,c:Color)->PanelContainer:
	var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(c,11,14)); var l=UI.lab(t,19,UI.NAVY if c==UI.AMB else UI.WHITE,800); p.add_child(l); return p
func row(v:Control,t:String,c:Control,w:=190):
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",16); var l=UI.lab(t,23,Color(1,1,1,.78)); l.custom_minimum_size=Vector2(w,42); l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; h.add_child(l); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(c); v.add_child(h)
func opt(v:Control,t:String,k:String,L:Array,cb:=Callable(),w:=190,sz:=21): # a setting kept as a number
	row(v,t,UI.chips(L,int(Cfg.d[k]),func(i): Cfg.d[k]=i; m.sfx.click(); if cb.is_valid(): cb.call(i),sz),w)
func fit_text(l:Label,z:int): # long lines get smaller letters instead of being cut
	var f=l.get_theme_font("font")
	while z>14 and f.get_string_size(l.text,0,-1,z).x>l.size.x-2.0: z-=1
	if l.get_theme_font_size("font_size")!=z: l.add_theme_font_size_override("font_size",z)
func onoff(v:Control,t:String,k:String,cb:=Callable(),w:=190): # one line, the ball switch at its end
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",12); h.size_flags_horizontal=Control.SIZE_EXPAND_FILL; var l=UI.lab(t,23,Color(1,1,1,.86)); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; l.custom_minimum_size=Vector2(0,46); l.clip_text=true; h.add_child(l); var g=UI.Tog.new(); g.on=bool(Cfg.d.get(k,true)); h.add_child(g); v.add_child(h); l.resized.connect(fit_text.bind(l,23))
	g.pressed.connect(func(): g.on=not g.on; Cfg.d[k]=g.on; m.sfx.tick(); if cb.is_valid(): cb.call(g.on))
func scroll(v:Control)->VBoxContainer:
	var s=ScrollContainer.new(); s.size_flags_vertical=Control.SIZE_EXPAND_FILL; s.size_flags_horizontal=Control.SIZE_EXPAND_FILL; s.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s); var b=VBoxContainer.new(); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; b.add_theme_constant_override("separation",10); s.add_child(b); return b
func text(v:Control,t:String,z:=22,c:=UI.WHITE,al:=0,wrap:=true)->Label:
	var l=UI.lab(t,z,c); l.horizontal_alignment=al as HorizontalAlignment
	if wrap: l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l); return l
func bar(v:float,w:=0.0,c:=UI.AMB,h:=12.0)->ProgressBar:
	var b=ProgressBar.new(); b.show_percentage=false; b.max_value=1.0; b.step=0.001; b.value=v; b.custom_minimum_size=Vector2(w,h); b.size_flags_vertical=Control.SIZE_SHRINK_CENTER; b.add_theme_stylebox_override("background",UI.sb(Color(0,0,0,.42),6,0)); b.add_theme_stylebox_override("fill",UI.sb(c,6,0))
	if w<=0: b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return b
func tabs(v:Control,L:Array,i:int,cb:Callable,sz:=21): var h=UI.chips(L,i,func(k): m.sfx.click(); cb.call(k),sz); h.alignment=FlowContainer.ALIGNMENT_CENTER; v.add_child(h)
func note(t:String): # a short message at the bottom of any page
	var p=pill(t,UI.AMB); m.ui.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); p.grow_horizontal=Control.GROW_DIRECTION_BOTH; p.grow_vertical=Control.GROW_DIRECTION_BEGIN; p.offset_bottom=-24; p.offset_top=-66; var tw=p.create_tween(); tw.tween_interval(2.6); tw.tween_property(p,"modulate:a",0.0,.5); tw.tween_callback(p.queue_free)
func edit(t:String,n:int,cb:Callable)->LineEdit:
	var e=LineEdit.new(); e.text=t; e.max_length=n; e.add_theme_font_override("font",UiFont.f(700)); e.add_theme_font_size_override("font_size",24); e.custom_minimum_size=Vector2(200,46); e.context_menu_enabled=false
	for k in ["normal","focus"]: e.add_theme_stylebox_override(k,UI.sb(Color(1,1,1,.12),12,16,1,Color(1,1,1,.25) if k=="normal" else UI.AMB))
	e.text_changed.connect(cb); return e
# ---------- top of the front page: level, coins, rank, season
func badge()->Control:
	var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(Color(.04,.09,.13,.80),18,16,1,Color(1,1,1,.12))); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",14); p.add_child(h); h.add_child(Style.emb_node(Cfg.d.emb,54)); var v=VBoxContainer.new(); v.add_theme_constant_override("separation",2); h.add_child(v); var d=P.P(); var lv=P.level(); var a=HBoxContainer.new(); a.add_theme_constant_override("separation",12); v.add_child(a); a.add_child(UI.lab("%s %d"%[T("લેવલ","लेवल"),lv],22,UI.WHITE,800)); var t=P.TIERS[P.tier()]; a.add_child(pill(tier_name(P.tier()),Color(t[2]).darkened(.25))); a.add_child(Coin.new()); a.add_child(UI.lab(str(int(d.coins)),22,UI.AMB,800)); v.add_child(bar(float(int(d.xp)-P.need(lv))/maxf(1.0,P.need(lv+1)-P.need(lv)),250.0,UI.AMB,8)); return p
class Coin extends Control:
	func _init(): custom_minimum_size=Vector2(20,30)
	func _draw(): var c=Vector2(10,16); draw_circle(c,10,Color("b87a10")); draw_circle(c,8,Color("f5b93a")); draw_arc(c,5,0,TAU,16,Color("b87a10"),1.6,true)
func tier_name(i:int)->String: return [T("બ્રોન્ઝ","ब्रॉन्ज़"),T("સિલ્વર","सिल्वर"),T("ગોલ્ડ","गोल्ड"),T("પ્લેટિનમ","प्लैटिनम"),T("ડાયમંડ","डायमंड")][i]
const TASK={"play":["%d મેચ રમો","%d मैच खेलो"],"kill":["%d સ્મેશ પોઇન્ટ","%d स्मैश पॉइंट"],"block":["%d બ્લોક પોઇન્ટ","%d ब्लॉक पॉइंट"],"ace":["%d એસ","%d एस"],"dig":["%d બચાવ","%d बचाव"],"win":["%d મેચ જીતો","%d मैच जीतो"],"rally":["%d ની રૈલી","%d की रैली"],"set":["%d સેટ આપો","%d सेट दो"],"perfect":["%d પરફેક્ટ","%d परफ़ेक्ट"]}
const REC={"rally":["સૌથી લાંબી રૈલી","सबसे लंबी रैली",""],"spike":["સૌથી ઝડપી સ્મેશ","सबसे तेज़ स्मैश"," km/h"],"serve":["સૌથી ઝડપી સર્વ","सबसे तेज़ सर्व"," km/h"],"kills":["એક મેચ માં સ્મેશ","एक मैच में स्मैश",""],"blocks":["એક મેચ માં બ્લોક","एक मैच में ब्लॉक",""],"streak":["સળંગ જીત","लगातार जीत",""],"time":["૩ મિનિટ માં પોઇન્ટ","3 मिनट में पॉइंट",""],"d_serve":["સર્વ ડ્રિલ","सर्व ड्रिल","/100"],"d_smash":["સ્મેશ ડ્રિલ","स्मैश ड्रिल","/100"],"d_recv":["રિસીવ ડ્રિલ","रिसीव ड्रिल","/100"],"d_block":["બ્લોક ડ્રિલ","ब्लॉक ड्रिल","/100"]}
const TROPHY={"first":["પહેલી જીત","पहली जीत"],"ten":["૧૦ જીત","10 जीत"],"fifty":["૫૦ જીત","50 जीत"],"smash100":["૧૦૦ સ્મેશ","100 स्मैश"],"smash500":["૫૦૦ સ્મેશ","500 स्मैश"],"wall50":["૫૦ બ્લોક","50 ब्लॉक"],"ace25":["૨૫ એસ","25 एस"],"dig200":["૨૦૦ બચાવ","200 बचाव"],"play100":["૧૦૦ મેચ","100 मैच"],"hard":["અઘરા માં જીત","कठिन में जीत"],"rally20":["૨૦ ની રૈલી","20 की रैली"],"streak5":["સળંગ ૫ જીત","लगातार 5 जीत"],"cup":["કપ જીત્યા","कप जीते"],"league":["લીગ જીત્યા","लीग जीते"],"clean":["સેટ ૦ થી જીત્યા","सेट 0 से जीते"],"daily7":["૭ દિવસ સળંગ","लगातार 7 दिन"],"friend":["મિત્ર સાથે રમ્યા","दोस्त के साथ खेले"],"drill":["ડ્રિલ માં ૭૦+","ड्रिल में 70+"]}
func pr(D:Dictionary,k:String)->String: return Txt.p(D[k][0],D[k][1]) if D.has(k) else k
func prog_line(o:Array)->String:
	match o[0]:
		"xp": return "XP +%d"%o[2]
		"coins": return "%s +%d"%[T("સિક્કા","सिक्के"),o[2]]
		"rank": return "%s %+d"%[tier_name(P.tier()),o[2]]
		"streak": return T("સળંગ %s જીત","लगातार %s जीत")%o[1]
		"weekend": return T("શનિ-રવિ: ડબલ XP","शनि-रवि: डबल XP")
		"record": return "%s: %s"%[T("નવો રેકોર્ડ","नया रिकॉर्ड"),pr(REC,o[1])]
		"trophy": return "%s: %s"%[T("ટ્રોફી","ट्रॉफ़ी"),pr(TROPHY,o[1])]
		"task": var q=pr(TASK,o[1]); return "%s: %s"%[T("કામ પૂરું","काम पूरा"),(q%0).replace("0 ","")]
		"season": return T("સીઝન ઇનામ","सीज़न इनाम")+(" +%d"%o[2] if o[1]=="coins" else "")
		"level": return T("લેવલ %s!","लेवल %s!")%o[1]
		"stake": return "%s %+d"%[T("દાવ","दाँव"),o[2]]
		"challenge": return T("ચેલેન્જ પૂરી! +150 XP","चैलेंज पूरा! +150 XP")
		"goal": return T("લક્ષ્ય પૂરું!","लक्ष्य पूरा!")
		"goalno": return T("લક્ષ્ય બાકી રહ્યું","लक्ष्य बाकी रहा")
		"text": return str(o[1])
	return ""
func icon_btn(ic:String,cb:Callable,z:=58.0)->Button: # a round button with only a picture on it
	var b=IcB.new(); b.ic=ic; b.custom_minimum_size=Vector2(z,z); b.pressed.connect(func(): m.sfx.click(); cb.call()); return b
class IcB extends Button:
	var ic:=""
	func _ready():
		focus_mode=Control.FOCUS_NONE; size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		for k in ["normal","hover","pressed"]: add_theme_stylebox_override(k,UI.sb(Color(.035,.105,.135,.90) if k!="pressed" else UI.TEAL,30,0,2,Color(1,1,1,.16)))
	func _draw(): Icon.draw(self,ic,size*.5,size.x*.27)
# ---------- modes
class Card extends Button: # a big tappable card: title, one line under it, a small picture drawn by hand
	var a:=""; var b:=""; var ic:=""; var c:=Color(1,1,1,.09); var tag:=""
	func _ready():
		focus_mode=Control.FOCUS_NONE; mouse_filter=Control.MOUSE_FILTER_PASS; size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for k in ["normal","hover"]: add_theme_stylebox_override(k,UI.sb(c,18,10,1,Color(1,1,1,.12)))
		add_theme_stylebox_override("pressed",UI.sb(c.lightened(.1),18,10,2,UI.AMB)); add_theme_stylebox_override("disabled",UI.sb(Color(1,1,1,.04),18,10))
	func _draw():
		var f=UiFont.f(800); var g=UiFont.f(500); var x=18.0
		if ic!="": Icon.draw(self,ic,Vector2(44,size.y*.5),25.0); x=86.0
		var z=27 if f.get_string_size(a,0,-1,27).x<size.x-x-14 else 22; draw_string(f,Vector2(x,size.y*.5-3 if b!="" else size.y*.5+10),a,0,-1,z,Color.WHITE); if b!="": draw_multiline_string(g,Vector2(x,size.y*.5+21),b,0,size.x-x-14,17,2,Color(1,1,1,.72))
		if tag!="": var w=f.get_string_size(tag,0,-1,16).x+20; draw_style_box(UI.sb(UI.AMB,9,0),Rect2(size.x-w-8,8,w,26)); draw_string(f,Vector2(size.x-w+2,27),tag,0,-1,16,UI.NAVY)
func card(a:String,b:String,ic:String,cb:Callable,h:=104.0,tag:="",c:=Color(1,1,1,.09))->Card:
	var x=Card.new(); x.a=a; x.b=b; x.ic=ic; x.tag=tag; x.c=c; x.custom_minimum_size=Vector2(0,h); x.pressed.connect(func(): m.sfx.click(); cb.call()); return x
func grid(v:Control,n:int)->GridContainer:
	var g=GridContainer.new(); g.columns=n; g.size_flags_horizontal=Control.SIZE_EXPAND_FILL; g.add_theme_constant_override("h_separation",14); g.add_theme_constant_override("v_separation",14); v.add_child(g); return g
func modes():
	m.state="page"; var v=m.card(T("રમત ના પ્રકાર","खेल के तरीके"),m.home); var g=grid(scroll(v),3); var c=P.challenge(); var done=P.P().day.ch and P.P().day.d==P.dkey(); var cu=P.P().cup; var r=P.P().rec
	g.add_child(card(T("સાદી મેચ","साधारण मैच"),T("ટીમ, પોઇન્ટ, સમય તમે પસંદ કરો","टीम, पॉइंट, समय आप चुनो"),"ball",m.setup_screen,104,"",Color(UI.RED,.55)))
	g.add_child(card(T("આજ ની ચેલેન્જ","आज का चैलेंज"),chal_text(c),"star",func(): m.start_match(chal_spec(c)),104,T("પૂરી","पूरा") if done else "+150 XP"))
	g.add_child(card(T("૨ સામે ૨","2 बनाम 2"),T("નાનું મેદાન, નીચું નેટ","छोटा मैदान, नीची नेट"),"two",func(): m.start_match({"mode":"mini","n":2,"n2":2,"best":1}),104))
	g.add_child(card(T("૩ મિનિટ","3 मिनट"),T("ઘડિયાળ સામે. રેકોર્ડ: %d","घड़ी के सामने। रिकॉर्ड: %d")%int(r.get("time",0)),"clock",func(): m.start_match({"mode":"time","clock":180.0,"rank":false}),104))
	g.add_child(card(T("પોતાને હરાવો","खुद को हराओ"),T("તમારો જ રેકોર્ડ તોડો","अपना ही रिकॉर्ड तोड़ो"),"up",beat,104))
	g.add_child(card(T("મિક્સ મોડ","मिक्स मोड"),T("નિયમ તમે બનાવો","नियम आप बनाओ"),"mix",mix,104))
	g.add_child(card(T("સોસાયટી કપ","सोसायटी कप"),T("૮ ટીમ, હાર્યા એટલે બહાર","8 टीम, हारे तो बाहर") if cu.is_empty() or cu.done or cu.kind!="ko" else T("ચાલુ છે","चालू है"),"cup",func(): cup("ko"),104))
	g.add_child(card(T("સોસાયટી લીગ","सोसायटी लीग"),T("૬ ટીમ, બધા સાથે એક મેચ","6 टीम, सबके साथ एक मैच") if cu.is_empty() or cu.done or cu.kind!="lg" else T("ચાલુ છે","चालू है"),"table",func(): cup("lg"),104))
	g.add_child(card(T("પ્રેક્ટિસ","प्रैक्टिस"),T("સર્વ, સ્મેશ, રિસીવ, બ્લોક","सर्व, स्मैश, रिसीव, ब्लॉक"),"target",drills,104))
	g.add_child(card(T("ગોવિંદ પાર્ક ૧ સામે ૨","गोविंद पार्क 1 बनाम 2"),T("૧૪ માંથી બે ટીમ, આપણી જ વચ્ચે","14 में से दो टीम, आपस में"),"swap",gp12,104))
	g.add_child(card(T("મેચ જુઓ","मैच देखो"),T("કોમ્પ્યુટર સામે કોમ્પ્યુટર","कंप्यूटर बनाम कंप्यूटर"),"eye",func(): m.start_match({"mode":"watch","watch":true,"rank":false,"lev":2}),104))
	g.add_child(card(T("રૂમ","रूम"),T("મિત્રો સાથે, ૧ ફોન = ૧ ખેલાડી","दोस्तों के साथ, 1 फ़ोन = 1 खिलाड़ी"),"room",room_page,104,"",Color(UI.TEAL,.45)))
func chal_text(c:Dictionary)->String:
	var k=c.m; var a=""
	if k.has("grav"): a=T("બોલ હલકો છે","बॉल हल्की है") if k.grav<1 else T("બોલ ભારે છે","बॉल भारी है")
	elif k.has("smash2"): a=T("સ્મેશ ના ૨ પોઇન્ટ","स्मैश के 2 पॉइंट")
	elif k.has("wind"): a=T("જોરદાર પવન","तेज़ हवा")
	elif k.has("n"): a=T("%d સામે %d","%d बनाम %d")%[k.n,k.n]
	elif k.has("noblock"): a=T("બ્લોક બંધ","ब्लॉक बंद")
	elif k.has("net"): a=T("નીચું નેટ","नीची नेट") if k.net<2.43 else T("ઊંચું નેટ","ऊँची नेट")
	elif k.has("power"): a=T("જોરદાર સ્મેશ","ज़ोरदार स्मैश")
	elif k.has("wx"): a=T("વરસાદ માં","बारिश में")
	var g=m.goal_name(c.g); return a+". "+((g%c.g[1]) if "%d" in g else g)
func chal_spec(c:Dictionary)->Dictionary:
	var s=c.m.duplicate(); s["mode"]="daily"; s["goal"]=c.g; s["best"]=1; s["pts"]=15; if s.has("n"): s["n2"]=s.n
	return s
func beat():
	m.state="page"; var v=m.card(T("પોતાને હરાવો","खुद को हराओ"),modes); text(v,T("તમારો જૂનો રેકોર્ડ તોડવા નું લક્ષ્ય આખી મેચ ઉપર દેખાશે.","अपना पुराना रिकॉर्ड तोड़ने का लक्ष्य पूरे मैच में ऊपर दिखेगा।"),21,Color(1,1,1,.75),1); sp(v); var g=grid(v,2); var r=P.P().rec
	for q in [["rally","rally","up",6],["kills","kill","star",3],["blocks","block","wall",1],["spike","spike","bolt",55]]:
		var old=int(r.get(q[0],0)); var need=maxi(q[3],old+1); g.add_child(card(pr(REC,q[0]),(T("રેકોર્ડ %d. હવે %d કરો","रिकॉर्ड %d। अब %d करो")%[old,need]) if old>0 else T("પહેલું લક્ષ્ય: %d","पहला लक्ष्य: %d")%need,q[2],func(): m.start_match({"mode":"beat","goal":[q[1],need],"best":1}),120))
	sp(v)
func gp12(): # the society against itself
	m.state="page"; var v=m.card(T("ગોવિંદ પાર્ક ૧ સામે ૨","गोविंद पार्क 1 बनाम 2"),modes); var L=Cfg.d.get("gp2",[]).map(func(x): return int(x)); var me=int(Cfg.d.me)
	if L.size()!=6 or L.any(func(i): return i in Cfg.d.line): L=range(14).filter(func(i): return not i in Cfg.d.line).slice(0,6); Cfg.d["gp2"]=L
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",30); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(h)
	for tm in 2:
		var a=VBoxContainer.new(); a.add_theme_constant_override("separation",7); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(a); text(a,T("ગોવિંદ પાર્ક %d","गोविंद पार्क %d")%(tm+1),28,UI.AMB if tm==0 else Color("ff9d7a"),1,false)
		var K=Cfg.d.line if tm==0 else L
		for i in K: var r=m.StaRow.new(); r.num=GD.HOME[i][1]; r.nm=GD.HOME[i][0]; r.role=GD.HOME[i][4]; r.sta=1.0; r.on=i==me; r.custom_minimum_size=Vector2(0,48); a.add_child(r)
	var f=HBoxContainer.new(); f.alignment=BoxContainer.ALIGNMENT_CENTER; f.add_theme_constant_override("separation",16); v.add_child(f); f.add_child(UI.btn(T("ગમે તેમ વહેંચો","ऐसे ही बाँटो"),func():
		m.sfx.click(); var q=range(14); q.shuffle(); q.erase(me); q.push_front(me); Cfg.d.line=order6(q.slice(0,6)); Cfg.d["gp2"]=order6(q.slice(6,12)); gp12(),24,Color(1,1,1,.12)))
	var b=UI.btn(Txt.t("start"),func(): m.sfx.click(); m.start_match({"mode":"gp12","gp2":Cfg.d.gp2,"rank":false}),30,UI.RED); b.custom_minimum_size=Vector2(330,66); f.add_child(b)
static func order6(q:Array)->Array: # put people where they play best: setter, outside, middle, opposite, outside, middle
	var o=[]; var left=q.duplicate(); var key={"S":9,"OH":8,"MB":10,"OP":7}
	for r in ["S","MB","OP","OH","MB","OH"]:
		if left.is_empty(): break
		var b=left[0]; var bs=-1.0
		for i in left: var s=float(GD.HOME[i][key[r]])+(.2 if GD.HOME[i][4]==r else 0.0); if s>bs: bs=s; b=i
		left.erase(b); o.append([r,b])
	var out=[]
	for r in ["S","OH","MB","OP","OH","MB"]:
		for k in o.size():
			if o[k][0]==r: out.append(o[k][1]); o.remove_at(k); break
	for k in o: out.append(k[1])
	return out
# ---------- mix: your own rules
const MIXK=[["n",6],["n2",6],["grav",1.0],["net",2.43],["power",1.0],["jump",1.0],["smash2",false],["noblock",false],["wind",false]]
func mix():
	m.state="page"; var v=m.card(T("મિક્સ મોડ","मिक्स मोड"),modes); var M=Cfg.d.mix
	for k in MIXK: if not M.has(k[0]): M[k[0]]=k[1]
	var f0=HFlowContainer.new(); f0.alignment=FlowContainer.ALIGNMENT_CENTER; f0.add_theme_constant_override("h_separation",8); v.add_child(f0)
	for q in [[T("ચાંદ પર","चाँद पर"),{"grav":.45,"jump":1.25}],[T("રોકેટ","रॉकेट"),{"power":1.35,"smash2":true}],[T("૧ સામે ૧","1 बनाम 1"),{"n":1,"n2":1}],[T("૩ સામે ૬","3 बनाम 6"),{"n":3,"n2":6}],[T("તોફાન","तूफ़ान"),{"wind":true}],[T("દીવાલ વગર","बिना दीवार"),{"noblock":true}]]: f0.add_child(UI.btn(q[0],func():
		for k in MIXK: M[k[0]]=q[1].get(k[0],k[1])
		m.sfx.click(); mix(),20,Color(UI.TEAL,.8),UI.WHITE,12))
	for i in Cfg.d.mixes.size(): var q=Cfg.d.mixes[i]; f0.add_child(UI.btn("★ "+str(q.nm),func(): Cfg.d.mix=q.m.duplicate(); m.sfx.click(); mix(),20,Color(UI.AMB,.85),UI.NAVY,12))
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",30); v.add_child(h); var a=VBoxContainer.new(); var b=VBoxContainer.new()
	for x in [a,b]: x.size_flags_horizontal=Control.SIZE_EXPAND_FILL; x.add_theme_constant_override("separation",8); h.add_child(x)
	var num=func(p,t,k,L,V):
		var at=0
		for i in V.size(): if absf(float(V[i])-float(M[k]))<.001: at=i
		row(p,t,UI.chips(L,at,func(i): M[k]=V[i]; m.sfx.click(),18),150)
	num.call(a,T("આપણા ખેલાડી","हमारे खिलाड़ी"),"n",["1","2","3","4","5","6"],[1,2,3,4,5,6]); num.call(b,T("સામે ખેલાડી","सामने खिलाड़ी"),"n2",["1","2","3","4","5","6"],[1,2,3,4,5,6]); num.call(a,T("બોલ નું વજન","बॉल का वज़न"),"grav",[T("ચાંદ","चाँद"),T("હલકો","हल्का"),T("સાદો","सादा"),T("ભારે","भारी")],[.45,.7,1.0,1.3]); num.call(b,T("નેટ ની ઊંચાઈ","नेट की ऊँचाई"),"net",["2.24 m","2.43 m","2.60 m"],[2.24,2.43,2.6]); num.call(a,T("સ્મેશ નું જોર","स्मैश का ज़ोर"),"power",[T("ઓછું","कम"),T("સાદું","सादा"),T("વધારે","ज़्यादा")],[.8,1.0,1.35]); num.call(b,T("કૂદકો","छलांग"),"jump",[T("ઓછો","कम"),T("સાદો","सादा"),T("વધારે","ज़्यादा")],[.8,1.0,1.25])
	for q in [[a,T("સ્મેશ ના ૨ પોઇન્ટ","स्मैश के 2 पॉइंट"),"smash2"],[b,T("બ્લોક બંધ","ब्लॉक बंद"),"noblock"],[a,T("જોરદાર પવન","तेज़ हवा"),"wind"]]: row(q[0],q[1],UI.chips([Txt.t("off"),Txt.t("on")],1 if M[q[2]] else 0,func(i): M[q[2]]=i==1; m.sfx.click(),20),230)
	sp(v); var f=HBoxContainer.new(); f.alignment=BoxContainer.ALIGNMENT_CENTER; f.add_theme_constant_override("separation",16); v.add_child(f); var e=edit("",14,func(_t): pass); e.placeholder_text=T("નામ આપો","नाम दो"); f.add_child(e); f.add_child(UI.btn(T("સાચવો","सेव करो"),func():
		m.sfx.click(); var nm=e.text.strip_edges(); if nm=="": nm="Mix %d"%(Cfg.d.mixes.size()+1)
		Cfg.d.mixes=Cfg.d.mixes.filter(func(q): return q.nm!=nm); Cfg.d.mixes.append({"nm":nm,"m":M.duplicate()}); if Cfg.d.mixes.size()>6: Cfg.d.mixes.pop_front()
		Cfg.save(); mix(),24,Color(1,1,1,.12)))
	if Cfg.d.mixes.size(): f.add_child(UI.btn(T("છેલ્લું કાઢો","आख़िरी हटाओ"),func(): Cfg.d.mixes.pop_back(); Cfg.save(); m.sfx.click(); mix(),20,Color(1,1,1,.08)))
	var go=UI.btn(Txt.t("start"),func():
		m.sfx.click(); Cfg.save(); var s=M.duplicate(); s["mode"]="mix"; s["rank"]=false; s.n=int(s.n); s.n2=int(s.n2); m.start_match(s),30,UI.RED); go.custom_minimum_size=Vector2(300,64); f.add_child(go)
# ---------- cup and league
func cup(kind:=""):
	m.state="page"; var c=P.P().cup
	if kind!="" and (c.is_empty() or c.done or c.kind!=kind):
		if not c.is_empty() and not c.done and c.kind!=kind: # another one is still running
			var v0=m.card(T("ટુર્નામેન્ટ","टूर्नामेंट"),modes); sp(v0); text(v0,T("બીજી ટુર્નામેન્ટ ચાલુ છે. એ છોડી ને નવી શરૂ કરવી?","दूसरा टूर्नामेंट चल रहा है। उसे छोड़कर नया शुरू करें?"),26,UI.WHITE,1); var h0=HBoxContainer.new(); h0.alignment=BoxContainer.ALIGNMENT_CENTER; h0.add_theme_constant_override("separation",18); v0.add_child(h0); h0.add_child(UI.btn(T("નવી શરૂ કરો","नया शुरू करो"),func(): P.new_cup(kind); m.sfx.click(); cup(),27,UI.RED)); h0.add_child(UI.btn(T("જૂની ચાલુ રાખો","पुराना जारी रखो"),func(): m.sfx.click(); cup(),27)); sp(v0); return
		P.new_cup(kind); c=P.P().cup
	if c.is_empty(): return modes()
	var v=m.card(T("સોસાયટી કપ","सोसायटी कप") if c.kind=="ko" else T("સોસાયટી લીગ","सोसायटी लीग"),modes); var nx=P.cup_next()
	if c.kind=="ko": var b=Bracket.new(); b.c=c; b.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(b)
	else:
		var g=grid(v,6); g.add_theme_constant_override("v_separation",6)
		for t in ["#",T("ટીમ","टीम"),T("મેચ","मैच"),T("જીત","जीत"),T("પોઇન્ટ","पॉइंट"),"+/-"]: text(g,t,19,Color(1,1,1,.6),0,false)
		var i=0
		for k in P.cup_table():
			i+=1; var q=c.tab[k]; var col=UI.AMB if k=="gp" else UI.WHITE
			for t in [str(i),tname(k),str(int(q[0])),str(int(q[1])),str(int(q[2])),"%+d"%int(q[2]-q[3])]: var l=text(g,t,25,col,0,false); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		sp(v)
	var f=HBoxContainer.new(); f.alignment=BoxContainer.ALIGNMENT_CENTER; f.add_theme_constant_override("separation",18); v.add_child(f)
	if nx!="":
		text(f,"%s: %s"%[T("હવે ની મેચ","अगला मैच"),tname(nx)],26,UI.WHITE,0,false); var b2=UI.btn(Txt.t("start"),func(): m.sfx.click(); m.start_match({"mode":"cup","opp":GD.team_i(nx),"best":1,"pts":15,"lev":clampi(int(Cfg.d.lev)+(1 if c.kind=="ko" and int(c.round)>=2 else 0),0,3)}),30,UI.RED); b2.custom_minimum_size=Vector2(300,64); f.add_child(b2)
	else:
		var win=(c.slots[-1][0] if c.kind=="ko" else P.cup_table()[0]); text(f,"%s: %s"%[T("ચેમ્પિયન","चैंपियन"),tname(win)],30,UI.AMB,0,false); f.add_child(UI.btn(T("નવી ટુર્નામેન્ટ","नया टूर्नामेंट"),func(): m.sfx.click(); var k=c.kind; P.new_cup(k); cup(),26,UI.RED))
func tname(k:String)->String: return m.club() if k=="gp" else Txt.t(k)
class Bracket extends Control:
	var c:={}
	func _draw():
		var f=UiFont.f(700); var n=c.slots.size(); var W=size.x/4.0; var S=c.slots
		for r in 4:
			var cnt=[8,4,2,1][r]; var h=size.y/cnt
			for i in cnt:
				var y=h*(i+.5); var x=W*r+8; var have=r<n and i<S[r].size(); var k=S[r][i] if have else ""; var out=have and r+1<n and S[r+1][i/2]!=k; var bh=minf(44.0,h-6)
				draw_style_box(UI.sb(Color(UI.AMB,.9) if r==3 and have else Color(UI.TEAL,.75) if k=="gp" else Color(1,1,1,.05 if out else .13),10,0),Rect2(x,y-bh/2,W-40,bh)); var t=""
				if have: t=Txt.t(k) if k!="gp" else (Txt.t("gp") if Cfg.d.club in ["","ગોવિંદ પાર્ક"] else str(Cfg.d.club))
				draw_string(f,Vector2(x+12,y+7),t,0,W-90,20,UI.NAVY if r==3 and have else Color(1,1,1,.45 if out else 1.0))
				if have and r<c.log.size() and i/2<c.log[r].size(): draw_string(f,Vector2(x+W-76,y+7),str(int(c.log[r][i/2][i%2])),0,-1,19,Color(1,1,1,.8))
				if r<3: var ny=size.y/[8,4,2,1][r+1]*(i/2+.5); draw_polyline(PackedVector2Array([Vector2(x+W-40,y),Vector2(x+W-24,y),Vector2(x+W-24,ny),Vector2(x+W-8,ny)]),Color(1,1,1,.3),2.0)
func drills():
	m.state="page"; var v=m.card(T("પ્રેક્ટિસ","प्रैक्टिस"),modes); text(v,T("દરેક માં ૧૦ બોલ. નિશાન ની જેટલું નજીક, એટલા વધારે ગુણ.","हर एक में 10 बॉल। निशाने के जितना पास, उतने ज़्यादा अंक।"),21,Color(1,1,1,.75),1); sp(v); var g=grid(v,3); var r=P.P().rec
	for q in [["serve",T("સર્વ નું નિશાન","सर्व का निशाना"),"target"],["smash",T("સ્મેશ નું નિશાન","स्मैश का निशाना"),"bolt"],["recv",T("રિસીવ","रिसीव"),"hands"],["block",T("બ્લોક નો સમય","ब्लॉक का समय"),"wall"]]: g.add_child(card(q[1],T("રેકોર્ડ: %d / 100","रिकॉर्ड: %d / 100")%int(r.get("d_"+q[0],0)),q[2],func(): m.start_drill(q[0]),118))
	g.add_child(card(T("બધા બટન શીખો","सारे बटन सीखो"),T("૨ મિનિટ ની તાલીમ","2 मिनट की ट्रेनिंग"),"book",m.start_tutor,118)); g.add_child(card(T("ગુણ વગર ની રૈલી","बिना अंक की रैली"),T("કોઈ હારે નહીં, બસ રમો","कोई हारे नहीं, बस खेलो"),"ball",func(): m.start_match({"mode":"casual","casual":true,"rank":false,"lev":0}),118)); sp(v)
# ---------- design: everything about how it looks, with the players standing at the side to try it on
class Swatch extends Button:
	var kind:=""; var d:=[]; var on:=false; var lock:=""
	func _ready():
		focus_mode=Control.FOCUS_NONE; mouse_filter=Control.MOUSE_FILTER_PASS; custom_minimum_size=Vector2(132,116)
		for k in ["normal","hover","pressed","disabled"]: add_theme_stylebox_override(k,UI.sb(Color(UI.AMB,.22) if on else Color(1,1,1,.08),16,6,3 if on else 1,UI.AMB if on else Color(1,1,1,.12)))
	func _draw():
		var c=Vector2(size.x*.5,44); var f=UiFont.f(700); var A=func(i): return Color(d[i]) if str(d[i])!="" else Color(.76,.66,.5)
		match kind:
			"ball": draw_circle(c,30,A.call(2)); draw_arc(c+Vector2(27,10),27,PI*.62,PI*1.30,18,A.call(3),9,true); draw_arc(c+Vector2(-23,21),27,-PI*.72,-PI*.03,18,A.call(4),9,true); draw_arc(c,30,0,TAU,40,Color(0,0,0,.25),2,true)
			"kit": Icon.draw(self,"shirt",c,32,A.call(2) if d[2]!="" else Color(Cfg.d.ckit[0])); draw_rect(Rect2(c.x-16,c.y+8,32,6),A.call(4) if d[2]!="" else Color(Cfg.d.ckit[2])); var n="26"; draw_string(f,c+Vector2(-f.get_string_size(n,0,-1,20).x/2,4),n,0,-1,20,A.call(5) if d[2]!="" else Color(Cfg.d.ckit[3]))
			"court": draw_rect(Rect2(c.x-46,c.y-32,92,64),A.call(3)); draw_rect(Rect2(c.x-36,c.y-23,72,46),A.call(2)); draw_rect(Rect2(c.x-36,c.y-23,72,46),A.call(4),false,2.5); draw_line(c+Vector2(0,-26),c+Vector2(0,26),A.call(4),2.5)
			"net":
				for s in [-1,1]: draw_rect(Rect2(c.x+s*44-5,c.y-28,10,60),A.call(2))
				draw_rect(Rect2(c.x-40,c.y-22,80,7),A.call(3))
				for i in 6: draw_line(Vector2(c.x-40,c.y-10+i*5),Vector2(c.x+40,c.y-10+i*5),Color(1,1,1,.35),1)
				draw_rect(Rect2(c.x-40,c.y+20,80,4),A.call(4))
			"light":
				for i in 5: draw_circle(c,34-i*5,Color(A.call(2),.16+i*.14))
				draw_circle(c,11,Color.WHITE)
			"trail":
				for i in 12: draw_circle(c+Vector2(-40+i*7,16-i*2.6),2+i*.9,Color(A.call(2) if d[2]!="rainbow" else Color.from_hsv(i/12.0,.75,1),.15+i*.07))
				draw_circle(c+Vector2(46,-16),12,Color("f4f0de"))
		var n2=Style.nm(d) if lock=="" else lock; var z=18 if f.get_string_size(n2,0,-1,18).x<size.x-10 else 14; draw_string(f,Vector2(size.x*.5-f.get_string_size(n2,0,-1,z).x*.5,102),n2,0,-1,z,Color.WHITE if lock=="" else UI.AMB)
		if lock!="": draw_rect(Rect2(6,6,size.x-12,76),Color(.03,.07,.1,.62)); Icon.draw(self,"lock",c,17)
const TABS=["ball","kit","court","net","light","trail","player","logo"]
var ltab:=0; var pl_i:=0
func side_card(title:String,back:Callable,w:=.62)->VBoxContainer: # a page that leaves the right side of the picture free
	back_to=back; var s=m.screen(); var sh=ColorRect.new(); sh.color=Color(.02,.05,.07,.30); sh.mouse_filter=Control.MOUSE_FILTER_IGNORE; m.put(sh,0,0,w,1); var p=UI.sheet(); m.put(p,0,0,w,1,20,14,-8,-14); var o=VBoxContainer.new(); o.add_theme_constant_override("separation",10); p.add_child(o); o.add_child(m.head(title,back,30)); return o
func locker(tab:=-1):
	if tab>=0: ltab=tab
	m.state="page"; var k=TABS[ltab]; var v=side_card(T("ડિઝાઇન","डिज़ाइन"),func(): m.show_view=""; Cfg.save(); m.showcase(); m.home()); m.show_view={"court":"court","net":"net","light":"court","trail":"","ball":"ball"}.get(k,"player" if k=="player" else "")
	tabs(v,[T("બોલ","बॉल"),T("કપડાં","कपड़े"),T("મેદાન","मैदान"),T("નેટ","नेट"),T("લાઇટ","लाइट"),T("લકીર","लकीर"),T("ખેલાડી","खिलाड़ी"),T("લોગો","लोगो")],ltab,func(i): locker(i),18)
	if k!="player" and m.show_first>=0: m.showcase()
	if k=="player": return look_page(v)
	if k=="logo": return logo_page(v)
	var A={"ball":Style.BALL,"kit":Style.KIT,"court":Style.COURT,"net":Style.NET,"light":Style.LIGHT,"trail":Style.TRAIL}[k]; var g=HFlowContainer.new(); g.add_theme_constant_override("h_separation",10); g.add_theme_constant_override("v_separation",10); g.size_flags_horizontal=Control.SIZE_EXPAND_FILL; scroll(v).add_child(g)
	if k=="light": text(v,T("રાત ની મેચ માં દેખાશે.","रात के मैच में दिखेगी।"),19,Color(1,1,1,.7),1); if m.world.night<.5: m.world.apply_time(20.6)
	elif m.world.night>.5 and World.now_hour()<18.0 and int(Cfg.d.time)!=4: m.world.apply_time(m.hour())
	for i in A.size():
		var b=Swatch.new(); b.kind=k; b.d=A[i]; b.on=int(Cfg.d["s_"+k])==i; var open=P.open(A,i); b.lock="" if open else (T("સીઝન ઇનામ","सीज़न इनाम") if str(A[i][-1]).contains("_s") else {"ball_cricket":"JK Cricket","kit_ludo":"JK Ludo","trail_car":"JK Car Game"}.get(A[i][-1],"") if A[i][-1] is String else T("લેવલ %d","लेवल %d")%int(A[i][-1])); g.add_child(b); b.pressed.connect(func():
			m.sfx.click()
			if not open: note(T("મેચ રમો, XP ભેગા કરો એટલે ખૂલશે","मैच खेलो, XP जमा करो तो खुलेगा")); return
			Cfg.d["s_"+k]=i; Style.apply(m.court,m.world); if k=="kit": m.showcase()
			locker())
	if k=="kit" and Style.pick(Style.KIT,"s_kit")[2]=="":
		for q in 4: row(v,[T("શર્ટ","शर्ट"),T("ચડ્ડી","निकर"),T("પટ્ટી","पट्टी"),T("નંબર","नंबर")][q],colors(Cfg.d.ckit[q],func(c): Cfg.d.ckit[q]=c; m.showcase(); m.show_view=""),90)
const COL=["0e7c86","c8321a","1f5fbf","1f8a4c","e8761a","f2c21b","5a2a82","e0457f","7a1428","16283c","17181c","f1f1ec"]
func colors(cur:String,cb:Callable)->HBoxContainer:
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",7); var bs=[]
	for c in COL:
		var b=Button.new(); b.focus_mode=Control.FOCUS_NONE; b.custom_minimum_size=Vector2(42,38); bs.append(b); h.add_child(b)
		for k in ["normal","hover","pressed"]: b.add_theme_stylebox_override(k,UI.sb(Color(c),10,0,3 if c==cur else 1,Color.WHITE if c==cur else Color(1,1,1,.25)))
		b.pressed.connect(func():
			m.sfx.click()
			for i in bs.size():
				for k in ["normal","hover","pressed"]: bs[i].add_theme_stylebox_override(k,UI.sb(Color(COL[i]),10,0,3 if COL[i]==c else 1,Color.WHITE if COL[i]==c else Color(1,1,1,.25)))
			cb.call(c))
	return h
func look_page(v:Control):
	var key=str(pl_i); var L=Cfg.d.looks.get(key,{}); var base=GD.HOME[pl_i]; var put=func(k,x): L[k]=x; Cfg.d.looks[key]=L; m.showcase(pl_i); m.show_view="player"
	if m.show_first!=pl_i: m.showcase(pl_i); m.show_view="player"
	var names=HFlowContainer.new(); names.add_theme_constant_override("h_separation",6); names.add_theme_constant_override("v_separation",6); v.add_child(names)
	for i in 14: names.add_child(UI.btn(GD.HOME[i][0],func(): pl_i=i; m.sfx.click(); locker(),18,UI.AMB if i==pl_i else Color(1,1,1,.10),UI.NAVY if i==pl_i else UI.WHITE,10))
	var b=scroll(v); var stepn=func(t,k,n,cur):
		var h=HBoxContainer.new(); h.add_theme_constant_override("separation",10); var l=UI.lab(str(cur+1),24,UI.AMB,800); l.custom_minimum_size=Vector2(50,40); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; var st={"v":cur}; var ch=func(d): st.v=posmod(st.v+d,n); l.text=str(st.v+1); m.sfx.click(); put.call(k,st.v)
		h.add_child(UI.btn("‹",func(): ch.call(-1),26,Color(1,1,1,.14))); h.add_child(l); h.add_child(UI.btn("›",func(): ch.call(1),26,Color(1,1,1,.14))); row(b,t,h,170)
	stepn.call(T("ચહેરો","चेहरा"),"head",21,int(L.get("head",base[2]))); row(b,T("ચામડી નો રંગ","त्वचा का रंग"),UI.chips(["1","2","3","4","5"],int(L.get("skin",2)),func(i): put.call("skin",i); m.sfx.click(),19),170); row(b,T("વાળ","बाल"),UI.chips([T("સાદા","सादे"),T("કથ્થઈ","भूरे"),T("મહેંદી","मेहंदी"),T("સોનેરી","सुनहरे"),T("સફેદ","सफ़ेद"),T("લાલ","लाल"),T("વાદળી","नीले"),T("લીલા","हरे")],int(L.get("hair",0)),func(i): put.call("hair",i); m.sfx.click(),17),170); row(b,T("માથા ની પટ્ટી","सिर की पट्टी"),UI.chips([T("નહીં","नहीं"),T("સફેદ","सफ़ेद"),T("લાલ","लाल"),T("પીળી","पीली"),T("ટીલ","टील"),T("કાળી","काली"),T("ગુલાબી","गुलाबी")],int(L.get("band",0)),func(i): put.call("band",i); m.sfx.click(),17),170)
	var hs=HSlider.new(); hs.min_value=.94; hs.max_value=1.07; hs.step=.005; hs.value=float(L.get("h",base[3])); hs.custom_minimum_size=Vector2(200,40); var hl=UI.lab("%d cm"%int(hs.value*178),20); var hb=HBoxContainer.new(); hs.size_flags_horizontal=Control.SIZE_EXPAND_FILL; hs.size_flags_vertical=Control.SIZE_SHRINK_CENTER; hb.add_child(hs); hb.add_child(hl); hs.value_changed.connect(func(x): hl.text="%d cm"%int(x*178)); hs.drag_ended.connect(func(_c): put.call("h",hs.value)); row(b,T("ઊંચાઈ","ऊँचाई"),hb,170)
	var h2=HBoxContainer.new(); h2.add_theme_constant_override("separation",10); var e1=edit(str(L.get("nm",base[0])),10,func(_t): pass); var e2=edit(str(L.get("num",base[1])),2,func(_t): pass); e2.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER; e2.custom_minimum_size=Vector2(80,46); h2.add_child(e1); h2.add_child(e2); h2.add_child(UI.btn(Txt.t("done"),func(): m.sfx.click(); L["nm"]=e1.text.strip_edges(); L["num"]=e2.text.strip_edges() if e2.text.strip_edges().is_valid_int() else base[1]; put.call("nm",L.nm); note(T("શર્ટ પર છપાઈ ગયું. ફેરવી ને જુઓ","शर्ट पर छप गया। घुमाकर देखो")); m.show_spin=true,21)); row(b,T("શર્ટ પર નામ, નંબર","शर्ट पर नाम, नंबर"),h2,170)
	var cs=HFlowContainer.new(); cs.add_theme_constant_override("h_separation",7); cs.add_theme_constant_override("v_separation",7); var cc=str(L.get("cele",GD.ply(pl_i,base[4]).cele))
	for i in Style.CELE.size():
		var q=Style.CELE[i]; var open=P.open(Style.CELE,i); cs.add_child(UI.btn(Txt.p(q[1],q[2]) if open else "%s %d"%[T("લે.","ले."),q[3]],func():
			m.sfx.click(); if not open: note(T("લેવલ %d પર ખૂલશે","लेवल %d पर खुलेगा")%q[3]); return
			put.call("cele",q[0]); m.show_play(q[0]); locker.call_deferred(),17,UI.AMB if cc==q[0] else Color(1,1,1,.10 if open else .04),UI.NAVY if cc==q[0] else Color(1,1,1,1.0 if open else .45),10))
	row(b,T("જીત ની ખુશી","जीत की ख़ुशी"),cs,170); b.add_child(UI.btn(T("પહેલા જેવું કરો","पहले जैसा करो"),func(): Cfg.d.looks.erase(key); m.sfx.click(); m.showcase(pl_i); locker(),19,Color(1,1,1,.08)))
func logo_page(v:Control):
	var e=Cfg.d.emb; m.show_view=""; var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",30); v.add_child(h); var big=Style.emb_node(e,150); h.add_child(big); var re=func(): big.queue_redraw(); m.world.set_teams(GD.home_kit(),GD.home_kit())
	var a=VBoxContainer.new(); a.add_theme_constant_override("separation",10); h.add_child(a); text(a,T("ટીમ નું નામ","टीम का नाम"),20,Color(1,1,1,.7),0,false); var n=edit(m.club(),16,func(t): Cfg.d.club=t.strip_edges()); n.custom_minimum_size=Vector2(330,48); a.add_child(n)
	var b=scroll(v); var shp=UI.chips([T("ઢાલ","ढाल"),T("ગોળ","गोल"),T("છ ખૂણા","छह कोने"),T("હીરો","हीरा")],int(e.sh),func(i): e.sh=i; m.sfx.click(); re.call(),19); row(b,T("આકાર","आकार"),shp,120)
	row(b,T("નિશાન","निशान"),UI.chips([T("બોલ","बॉल"),T("તારો","तारा"),T("વીજળી","बिजली"),T("તાજ","ताज"),T("આગ","आग"),T("અક્ષર","अक्षर"),T("પર્વત","पर्वत"),T("દિલ","दिल")],int(e.sy),func(i): e.sy=i; m.sfx.click(); re.call(),19),120); row(b,T("અક્ષર","अक्षर"),edit(str(e.tx),3,func(t): e.tx=t.strip_edges(); re.call()),120); row(b,T("રંગ ૧","रंग 1"),colors(e.c1,func(c): e.c1=c; re.call()),120); row(b,T("રંગ ૨","रंग 2"),colors(e.c2,func(c): e.c2=c; re.call()),120); text(b,T("આ લોગો સ્કોર માં, તમારા ઝંડા પર અને સ્કોરકાર્ડ માં દેખાશે.","यह लोगो स्कोर में, आपके झंडों पर और स्कोरकार्ड में दिखेगा।"),18,Color(1,1,1,.65))
# ---------- JK Pass
var ptab:=0; var pass_seen:=false
func jkpass(tab:=-1):
	if tab>=0: ptab=tab
	m.state="page"
	if tab<0 and P.season().id<1 and not pass_seen: pass_seen=true; ptab=1
	var v=m.card(T("JK પાસ: બધું ફ્રી","JK पास: सब फ़्री"),m.home); var d=P.P(); var got=P.settle(); got.append_array(P.s_claim().map(func(r): return ["season",r.k,r.v])); if got.size(): note(", ".join(got.map(func(o): return prog_line(o)))); Cfg.save()
	tabs(v,[T("આજ ના કામ","आज के काम"),T("સીઝન","सीज़न"),T("રેન્ક","रैंक"),T("મિત્ર લાવો","दोस्त लाओ")],ptab,func(i): jkpass(i))
	match ptab:
		0:
			var h=HBoxContainer.new(); h.add_theme_constant_override("separation",30); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(h)
			for wk in [false,true]:
				var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; a.add_theme_constant_override("separation",8); h.add_child(a); text(a,T("આ અઠવાડિયું","इस हफ़्ते") if wk else T("આજે","आज"),26,UI.AMB,0,false)
				for q in P.tasks(wk): var r=PanelContainer.new(); r.add_theme_stylebox_override("panel",UI.sb(Color(.10,.45,.36,.7) if q.got else Color(1,1,1,.08),14,18)); a.add_child(r); var b=VBoxContainer.new(); r.add_child(b); var t=HBoxContainer.new(); b.add_child(t); var l=text(t,pr(TASK,q.k)%q.n,22,UI.WHITE,0,false); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; text(t,T("મળી ગયા","मिल गए") if q.got else "+%d XP"%q.xp,20,UI.AMB,0,false); var bb=HBoxContainer.new(); b.add_child(bb); bb.add_child(bar(float(q.have)/q.n)); text(bb," %d/%d"%[q.have,q.n],18,Color(1,1,1,.8),0,false)
			text(v,T("રોજ આવો, રોજ વધારે સિક્કા","रोज़ आओ, रोज़ ज़्यादा सिक्के"),20,Color(1,1,1,.7),1); var c=HBoxContainer.new(); c.alignment=BoxContainer.ALIGNMENT_CENTER; c.add_theme_constant_override("separation",10); v.add_child(c); var n=(int(d.cal.n)-1)%7+1 if int(d.cal.n)>0 else 0
			for i in 7: var x=PanelContainer.new(); x.add_theme_stylebox_override("panel",UI.sb(UI.AMB if i+1==n else Color(.10,.45,.36,.8) if i<n else Color(1,1,1,.08),14,18)); x.custom_minimum_size=Vector2(118,72); var y=VBoxContainer.new(); y.alignment=BoxContainer.ALIGNMENT_CENTER; x.add_child(y); var co=UI.NAVY if i+1==n else UI.WHITE; text(y,T("દિવસ %d","दिन %d")%(i+1),17,co,1,false); text(y,"+%d"%P.CAL[i],25,co,1,false); c.add_child(x)
			if P.weekend(): text(v,T("આજે શનિ-રવિ: બધી મેચ માં ડબલ XP","आज शनि-रवि: हर मैच में डबल XP"),22,UI.AMB,1)
		1:
			var s=P.season()
			if s.id<1: return pass_soon(v)
			text(v,"%s %d    %s"%[T("સીઝન","सीज़न"),s.id,T("%d દિવસ બાકી","%d दिन बाकी")%s.left],27,UI.AMB,1); var b=HBoxContainer.new(); b.add_theme_constant_override("separation",14); v.add_child(b); text(b,str(s.tier),26,UI.WHITE,0,false); b.add_child(bar(float(s.xp%P.S_STEP)/P.S_STEP if s.tier<50 else 1.0,0,UI.AMB,16)); text(b,str(mini(50,s.tier+1)),26,UI.WHITE,0,false)
			var sc=ScrollContainer.new(); sc.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; sc.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(sc); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",10); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; sc.add_child(h)
			for i in range(1,51):
				var r=P.s_reward(i); var x=PanelContainer.new(); var done=i<=s.tier; x.add_theme_stylebox_override("panel",UI.sb(Color(.10,.45,.36,.8) if done else Color(UI.AMB,.25) if r.k=="item" else Color(1,1,1,.08),16,12,2 if r.k=="item" else 0,UI.AMB)); x.custom_minimum_size=Vector2(170 if r.k=="item" else 108,190); h.add_child(x); var y=VBoxContainer.new(); y.alignment=BoxContainer.ALIGNMENT_CENTER; x.add_child(y); text(y,str(i),22,Color(1,1,1,.7),1,false)
				if r.k=="coins": var cc=Coin.new(); cc.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; y.add_child(cc); text(y,"+%d"%r.v,24,UI.AMB,1,false)
				else: var kk=str(r.v).split("_")[0]; var sw=Swatch.new(); sw.kind=kk; var A={"ball":Style.BALL,"kit":Style.KIT,"trail":Style.TRAIL}[kk]; sw.d=A[-1]; y.add_child(sw)
				if done: text(y,T("મળી ગયું","मिल गया"),16,UI.WHITE,1,false)
			text(v,T("સીઝન પૂરી થાય એટલે એની વસ્તુ ફરી નહીં મળે. દર પગથિયે %d XP.","सीज़न ख़त्म होते ही उसकी चीज़ें फिर नहीं मिलेंगी। हर सीढ़ी %d XP।")%P.S_STEP,19,Color(1,1,1,.7),1)
		2:
			sp(v); var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",16); v.add_child(h); var ti=P.tier()
			for i in 5: var t=P.TIERS[i]; var x=PanelContainer.new(); x.add_theme_stylebox_override("panel",UI.sb(Color(Color(t[2]),.85 if i==ti else .25),20,20,3 if i==ti else 0,Color.WHITE)); x.custom_minimum_size=Vector2(190,150); var y=VBoxContainer.new(); y.alignment=BoxContainer.ALIGNMENT_CENTER; x.add_child(y); text(y,tier_name(i),29,UI.WHITE if i!=ti else UI.NAVY,1,false); text(y,"%d +"%t[1],21,Color(1,1,1,.8) if i!=ti else UI.NAVY,1,false); h.add_child(x)
			var nx=P.TIERS[mini(4,ti+1)][1]; text(v,"%s: %d%s"%[T("તમારા રેન્ક પોઇન્ટ","आपके रैंक पॉइंट"),int(d.rp),"" if ti==4 else T("    આગળ ના રેન્ક માટે %d બાકી","    अगले रैंक के लिए %d बाकी")%maxi(0,nx-int(d.rp))],25,UI.WHITE,1); text(v,"%s: %d"%[T("સળંગ જીત","लगातार जीत"),int(d.streak)],23,UI.AMB,1); text(v,T("જીતો તો +15 થી +40, હારો તો -12. એક વાર મળેલો રેન્ક જતો નથી.","जीतो तो +15 से +40, हारो तो -12। एक बार मिला रैंक जाता नहीं।"),20,Color(1,1,1,.7),1); sp(v)
		3: refer(v)
func pass_soon(v:Control): # before 1 January 2027: everything that is coming, to be looked at and tried today
	var u=Time.get_unix_time_from_datetime_string("2027-01-01T00:00:00")-P.now(); var top=HBoxContainer.new(); top.add_theme_constant_override("separation",26); v.add_child(top); var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; top.add_child(a); text(a,T("સીઝન ૧ આવી રહી છે","सीज़न 1 आ रहा है"),34,UI.WHITE,0,false); text(a,T("1 જાન્યુઆરી 2027 થી. રમવા નું ચાલુ કરો એટલે પગથિયાં ખૂલે. બધું ફ્રી.","1 जनवरी 2027 से। खेलना शुरू करो तो सीढ़ियाँ खुलें। सब फ़्री।"),21,Color(1,1,1,.8)); var cd=HBoxContainer.new(); cd.add_theme_constant_override("separation",8); top.add_child(cd); var lb=[]
	for i in 3: var x=PanelContainer.new(); x.add_theme_stylebox_override("panel",UI.slant(UI.AMB,16,.14)); var y=VBoxContainer.new(); x.add_child(y); var l=UI.lab("",38,UI.NAVY,800); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; y.add_child(l); var l2=UI.lab([T("દિવસ","दिन"),T("કલાક","घंटे"),T("મિનિટ","मिनट")][i],16,UI.NAVY); l2.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; y.add_child(l2); x.custom_minimum_size=Vector2(92,0); cd.add_child(x); lb.append(l)
	var tick=func(): var z=maxf(0.0,Time.get_unix_time_from_datetime_string("2027-01-01T00:00:00")-P.now()); lb[0].text=str(int(z/86400.0)); lb[1].text=str(int(fmod(z,86400.0)/3600.0)); lb[2].text=str(int(fmod(z,3600.0)/60.0))
	tick.call(); var tm=Timer.new(); tm.wait_time=5.0; tm.autostart=true; v.add_child(tm); tm.timeout.connect(tick); var b=scroll(v); b.add_child(UI.sect(T("ફક્ત સીઝન ૧ માં મળશે, પછી ક્યારેય નહીં","सिर्फ़ सीज़न 1 में, फिर कभी नहीं"))); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",12); b.add_child(h)
	for q in [["trail",Style.TRAIL,10],["ball",Style.BALL,25],["kit",Style.KIT,40]]:
		var i=-1
		for k in q[1].size():
			if str(q[1][k][-1])==q[0]+"_s1": i=k
		if i<0: continue
		var c=HBoxContainer.new(); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; c.add_theme_constant_override("separation",10); h.add_child(c); var sw=Swatch.new(); sw.kind=q[0]; sw.d=q[1][i]; c.add_child(sw); var y=VBoxContainer.new(); y.alignment=BoxContainer.ALIGNMENT_CENTER; c.add_child(y); text(y,T("પગથિયું %d","सीढ़ी %d")%q[2],20,UI.AMB,0,false); y.add_child(UI.btn(T("જોઈ લો","देख लो"),func(): m.sfx.click(); try_on(q[0],i),20,UI.TEAL))
	text(b,T("બાકી ના ૪૭ પગથિયે સિક્કા, અને છેલ્લે 1000 સિક્કા.","बाकी 47 सीढ़ियों पर सिक्के, और आख़िर में 1000 सिक्के।"),19,Color(1,1,1,.65)); b.add_child(UI.sect(T("2027 ના તહેવાર મેદાન માં","2027 के त्योहार मैदान में"))); var g=grid(b,2)
	for f in Fest.F: var d=str(f[1]).split("-"); var e=str(f[2]).split("-"); g.add_child(card("%s"%T(f[3],f[4]),"%d/%d - %d/%d   %s"%[int(d[2]),int(d[1]),int(e[2]),int(e[1]),T(f[5],f[6])],f[7],func(): fest_look(f[0]),96))
	text(b,T("તહેવાર પર અડો એટલે હમણાં જ મેદાન માં દેખાશે.","त्योहार छुओ तो अभी मैदान में दिखेगा।"),19,Color(1,1,1,.65),1); b.add_child(UI.sect(T("દર અઠવાડિયે","हर हफ़्ते"))); text(b,T("નવા કામ, ક્લાન ની પેટી, શનિ-રવિ ડબલ XP અને રેન્ક. આ બધું આજે પણ ચાલુ છે.","नए काम, क्लान की पेटी, शनि-रवि डबल XP और रैंक। ये सब आज भी चालू है।"),21)
func looking(t:String,back:Callable): # the page steps aside so the thing itself can be seen
	back_to=back; var s=m.screen(); var p=UI.sheet(); m.put(p,.5,1,.5,1,-330,-120,330,-20); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",18); p.add_child(h); var l=UI.lab(t,26,UI.WHITE,800); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; h.add_child(l); h.add_child(UI.btn(Txt.t("back"),func(): m.sfx.click(); back.call(),24,UI.RED))
func try_on(k:String,i:int):
	var o=Cfg.d["s_"+k]; Cfg.d["s_"+k]=i; m.showcase(); m.show_view="ball" if k in ["ball","trail"] else ""; Style.apply(m.court,m.world); looking(Style.nm({"ball":Style.BALL,"kit":Style.KIT,"trail":Style.TRAIL}[k][i]),func(): Cfg.d["s_"+k]=o; m.show_view=""; m.showcase(); jkpass(1)); Cfg.d["s_"+k]=o
func fest_look(k:String):
	Fest.look=k; var night=k in ["diwali","navratri"]; m.world.apply_time(20.6 if night else 17.0); m.showcase(); m.show_view="fest"; var f=Fest.info(k); looking(T(f[3],f[4]),func(): Fest.look=""; m.world.apply_time(m.hour()); m.show_view=""; m.showcase(); jkpass(1)); await get_tree().create_timer(.7).timeout
	for i in 6:
		if Fest.look!=k: return
		m.fest.point(false)
		if k=="diwali": m.sfx.fire()
		await get_tree().create_timer(1.3).timeout
func my_id()->String:
	if Cfg.d.me_id=="": Cfg.d.me_id="%06d"%(randi()%1000000); Cfg.save()
	return Cfg.d.me_id
static func sum(s:String)->int:
	var h=0
	for c in s+"JKVB": h=(h*31+c.unicode_at(0))%997
	return h
func ref_code()->String: var i=my_id(); return "JK%s%03d"%[i,sum(i)]
func use_ref(c:String)->String: # both sides win: the friend now, you when the friend plays a room with you
	c=c.strip_edges().to_upper(); var id=c.substr(2,6)
	if c.length()!=11 or not c.begins_with("JK") or not c.substr(2).is_valid_int() or int(c.substr(8))!=sum(id): return T("કોડ ખોટો છે","कोड ग़लत है")
	if id==my_id(): return T("આ તો તમારો જ કોડ છે","यह तो आपका ही कोड है")
	if P.P().refs.size()>0: return T("એક કોડ વાપરી ચૂક્યા છો","एक कोड इस्तेमाल कर चुके हो")
	P.P().refs.append(id); P.P().coins+=200; P.P().xp+=100; Cfg.save(); return ""
func refer(v:Control):
	sp(v); text(v,T("તમારો કોડ","आपका कोड"),22,Color(1,1,1,.7),1); text(v,ref_code(),54,UI.AMB,1); text(v,T("મિત્ર આ કોડ નાખે એટલે એને 200 સિક્કા. પછી એની સાથે એક રૂમ રમો એટલે તમને પણ 200.","दोस्त यह कोड डाले तो उसे 200 सिक्के। फिर उसके साथ एक रूम खेलो तो आपको भी 200।"),21,UI.WHITE,1); var b=UI.btn(T("WhatsApp પર મોકલો","WhatsApp पर भेजो"),func(): m.sfx.click(); Phone.whatsapp(T("ગોવિંદ પાર્ક વોલીબોલ રમો! JK Store માંથી લો અને મારો કોડ નાખો: %s","गोविंद पार्क वॉलीबॉल खेलो! JK Store से लो और मेरा कोड डालो: %s")%ref_code()),26,Color("1f8a4c")); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(b)
	if P.P().refs.is_empty(): var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",12); v.add_child(h); var e=edit("",11,func(_t): pass); e.placeholder_text=T("મિત્ર નો કોડ","दोस्त का कोड"); e.custom_minimum_size=Vector2(260,50); h.add_child(e); h.add_child(UI.btn(Txt.t("done"),func(): m.sfx.click(); var r=use_ref(e.text); note(r if r!="" else T("200 સિક્કા મળ્યા!","200 सिक्के मिले!")); if r=="": jkpass(3),24))
	sp(v)
# ---------- records, history, people, trophies
var stab:=0
func stats(tab:=-1):
	if tab>=0: stab=tab
	m.state="page"; var v=m.card(T("રેકોર્ડ","रिकॉर्ड"),m.home); var d=P.P(); tabs(v,[T("મારા રેકોર્ડ","मेरे रिकॉर्ड"),T("જૂની મેચ","पुराने मैच"),T("આપણા ખેલાડી","हमारे खिलाड़ी"),T("ટ્રોફી","ट्रॉफ़ी"),T("સાચવેલા રીપ્લે","सेव रीप्ले")],stab,func(i): stats(i))
	match stab:
		0:
			var b=scroll(v); var g=grid(b,4)
			for k in REC: var x=PanelContainer.new(); x.add_theme_stylebox_override("panel",UI.sb(Color(1,1,1,.08),14,18)); x.size_flags_horizontal=Control.SIZE_EXPAND_FILL; var y=VBoxContainer.new(); x.add_child(y); text(y,pr(REC,k),20,Color(1,1,1,.7),0,false); text(y,(str(snappedf(float(d.rec[k]),1)).trim_suffix(".0")+REC[k][2]) if d.rec.has(k) else "-",32,UI.AMB,0,false); g.add_child(x)
			var L=d.life; text(b,T("અત્યાર સુધી: %d મેચ, %d જીત, %d સ્મેશ, %d બ્લોક, %d એસ, %d બચાવ","अब तक: %d मैच, %d जीत, %d स्मैश, %d ब्लॉक, %d एस, %d बचाव")%[int(L.get("play",0)),int(L.get("win",0)),int(L.get("kill",0)),int(L.get("block",0)),int(L.get("ace",0)),int(L.get("dig",0))],22,UI.WHITE,1)
		1:
			var b=scroll(v); var W=m.week
			if not W.is_empty(): b.add_child(card(T("અઠવાડિયા ની મેચ: ","हफ़्ते का मैच: ")+str(W.get("a",""))+"  vs  "+str(W.get("b","")),"%s   %s   %s"%[W.get("s",""),W.get("hero",""),W.get("gu" if Txt.lang=="gu" else "hi","")],"star",func(): pass,88,T("JK Store","JK Store"),Color(UI.AMB,.25)))
			if Cfg.d.hist.size(): var q0=Cfg.d.hist[0]; b.add_child(UI.btn(T("છેલ્લી મેચ 'અઠવાડિયા ની મેચ' માટે મોકલો","आख़िरी मैच 'हफ़्ते का मैच' के लिए भेजो"),func(): m.sfx.click(); Phone.whatsapp("JK Volleyball, match of the week: %s vs %s, %s, hero %s, %s"%[q0.a,q0.b," ".join(q0.s.map(func(k): return "%d-%d"%[int(k[0]),int(k[1])])),q0.hero,q0.d]),19,Color(1,1,1,.10)))
			if Cfg.d.hist.is_empty(): text(b,T("હજી કોઈ મેચ નથી","अभी कोई मैच नहीं"),24,Color(1,1,1,.6),1)
			for q in Cfg.d.hist:
				var ss="  ".join(q.s.map(func(k): return "%d-%d"%[int(k[0]),int(k[1])])); var x=PanelContainer.new(); x.add_theme_stylebox_override("panel",UI.sb(Color(.10,.45,.36,.55) if q.w else Color(UI.RED,.35),12,16)); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",18); x.add_child(h); b.add_child(x); var a=text(h,"%s  %s"%[q.d,q.t],19,Color(1,1,1,.7),0,false); a.custom_minimum_size=Vector2(120,0); var c=text(h,"%s  vs  %s"%[q.a,q.b],22,UI.WHITE,0,false); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL; text(h,ss,23,UI.AMB,0,false); text(h,str(q.hero),19,Color(1,1,1,.7),0,false)
		2: # who does most for the society
			var b=scroll(v); var g=grid(b,9); g.add_theme_constant_override("v_separation",5)
			for t in ["#",T("ખેલાડી","खिलाड़ी"),T("મેચ","मैच"),T("જીત","जीत"),Txt.t("s_kill"),Txt.t("s_block"),Txt.t("s_ace"),Txt.t("s_dig"),Txt.t("rating")]: text(g,t,18,Color(1,1,1,.6),0,false)
			var A=GD.HOME.map(func(p): return p[0]); var av=func(n): return float(d.pl[n].r)/maxf(1,d.pl[n].m) if d.pl.has(n) else 0.0
			A.sort_custom(func(x,y): return av.call(x)*minf(5,d.pl.get(x,{"m":0}).m)>av.call(y)*minf(5,d.pl.get(y,{"m":0}).m)); var i=0
			for n in A:
				i+=1; var q=d.pl.get(n,{"m":0,"w":0,"kill":0,"block":0,"ace":0,"dig":0})
				for t in [str(i),n,str(int(q.m)),str(int(q.w)),str(int(q.kill)),str(int(q.block)),str(int(q.ace)),str(int(q.dig)),"%.1f"%av.call(n) if int(q.m)>0 else "-"]: var l=text(g,t,22,UI.AMB if i==1 and int(q.m)>0 else UI.WHITE,0,false); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		3:
			var g=grid(scroll(v),4)
			for k in TROPHY: var on=k in d.tro; var c=card(pr(TROPHY,k),T("મળી ગઈ","मिल गई") if on else T("બાકી છે","बाकी है"),"trophy" if on else "lock",func(): pass,92,"",Color(UI.AMB,.22) if on else Color(1,1,1,.05)); g.add_child(c)
		4: m.media.vault(v)
# ---------- the phone: backup, reminders, feedback
var back_to:=Callable()
func go_back():
	if back_to.is_valid(): back_to.call()
	else: m.home()
func backup_code()->String: var b=JSON.stringify(Cfg.d).to_utf8_buffer(); var z=b.compress(FileAccess.COMPRESSION_DEFLATE); return "JKVB1:%d:%s"%[b.size(),Marshalls.raw_to_base64(z)]
func restore(c:String)->bool:
	var p=c.strip_edges().split(":"); if p.size()!=3 or p[0]!="JKVB1": return false
	var n=int(p[1]); if n<10 or n>4000000: return false
	var z=Marshalls.base64_to_raw(p[2]).decompress(n,FileAccess.COMPRESSION_DEFLATE); var j=JSON.parse_string(z.get_string_from_utf8())
	if not j is Dictionary or not j.has("P"): return false
	for k in j: if Cfg.d.has(k) and typeof(j[k])==typeof(Cfg.d[k]) or Cfg.d.has(k) and typeof(Cfg.d[k]) in [TYPE_INT,TYPE_FLOAT]: Cfg.d[k]=j[k]
	var l=[]
	for x in Cfg.d.line: l.append(int(x))
	Cfg.d.line=l; Txt.lang=Cfg.d.lang; Cfg.save(); return true
func phone_page(v:Control,back:Callable):
	onoff(v,T("યાદ કરાવો","याद दिलाओ"),"note",func(on): if on: Phone.ask_notify(); reminders(); m.soc.sync()); text(v,T("રોજ ની ચેલેન્જ, સીઝન અને મિત્રો ના મેસેજ ની સૂચના.","रोज़ के चैलेंज, सीज़न और दोस्तों के मैसेज की सूचना।"),18,Color(1,1,1,.65)); var g=grid(v,2)
	g.add_child(card(T("બેકઅપ કોડ કોપી કરો","बैकअप कोड कॉपी करो"),T("નવા ફોન માં બધું પાછું લાવવા","नए फ़ोन में सब वापस लाने को"),"up",func(): DisplayServer.clipboard_set(backup_code()); note(T("કોપી થયો. WhatsApp માં પોતાને મોકલી રાખો","कॉपी हुआ। WhatsApp पर खुद को भेज रखो")),92))
	g.add_child(card(T("બેકઅપ પાછો લાવો","बैकअप वापस लाओ"),T("કોડ કોપી કરી ને અહીં અડો","कोड कॉपी करके यहाँ छुओ"),"swap",func(): var ok=restore(DisplayServer.clipboard_get()); note(T("બધું પાછું આવી ગયું","सब वापस आ गया") if ok else T("કોપી કરેલો કોડ બરાબર નથી","कॉपी किया कोड सही नहीं")); if ok: m.showcase_if(),92))
	g.add_child(card(T("ભૂલ કે સૂચન મોકલો","ग़लती या सुझाव भेजो"),T("ફોન ની માહિતી સાથે","फ़ोन की जानकारी के साथ"),"book",feedback.bind(back),92)); g.add_child(card(T("જન્મદિવસ","जन्मदिन"),Cfg.d.bday if Cfg.d.bday!="" else T("તારીખ નાખો, એ દિવસે સરપ્રાઇઝ","तारीख़ डालो, उस दिन सरप्राइज़"),"gift",bday.bind(back),92)); var f=HBoxContainer.new(); f.alignment=BoxContainer.ALIGNMENT_CENTER; f.add_theme_constant_override("separation",16); v.add_child(f); f.add_child(UI.btn(Txt.t("credits"),func(): m.sfx.click(); m.credits(back),20,Color(1,1,1,.10))); f.add_child(UI.btn(T("નિયમો, પ્રાઇવસી","नियम, प्राइवेसी"),func(): m.sfx.click(); club.legal(0,func(): m.settings_screen(back,4)),20,Color(1,1,1,.10))); f.add_child(UI.btn(T("અપડેટ અને પેચ","अपडेट और पैच"),func(): m.sfx.click(); club.history(0,func(): m.settings_screen(back,4)),20,UI.TEAL)); text(f,"JK Volleyball "+Gate.ver(),18,Color(1,1,1,.5),0,false)
func feedback(back:Callable):
	var v=m.card(T("ભૂલ કે સૂચન","ग़लती या सुझाव"),func(): m.settings_screen(back,4)); text(v,T("શું થયું એ લખો:","क्या हुआ लिखो:"),23); var e=TextEdit.new(); e.size_flags_vertical=Control.SIZE_EXPAND_FILL; e.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY; e.add_theme_font_override("font",UiFont.f(500)); e.add_theme_font_size_override("font_size",24); e.context_menu_enabled=false; v.add_child(e)
	for k in ["normal","focus"]: e.add_theme_stylebox_override(k,UI.sb(Color(1,1,1,.12),14,18,1,Color(1,1,1,.3)))
	var info=func(): return "%s\n\n[JK Volleyball %s | %s | %s | %s | gfx %d x%.2f | played %d]"%[e.text.strip_edges(),ProjectSettings.get_setting("application/config/version"),OS.get_model_name(),OS.get_version(),RenderingServer.get_video_adapter_name(),m.quality(),m.scale3d,int(Cfg.d.played)]
	var h=HBoxContainer.new(); h.alignment=BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",16); v.add_child(h); h.add_child(UI.btn(T("WhatsApp પર મોકલો","WhatsApp पर भेजो"),func(): m.sfx.click(); Phone.whatsapp(info.call()),26,Color("1f8a4c"))); h.add_child(UI.btn(T("GitHub પર લખો","GitHub पर लिखो"),func(): m.sfx.click(); OS.shell_open("https://github.com/jaytailor9395/JK-Store/issues/new?title=%s&body=%s"%["JK Volleyball: feedback".uri_encode(),info.call().uri_encode()]),24,Color(1,1,1,.12)))
func bday(back:Callable):
	var v=m.card(T("જન્મદિવસ","जन्मदिन"),func(): m.settings_screen(back,4)); var c={"d":1,"m":1}; if "/" in Cfg.d.bday: var p=Cfg.d.bday.split("/"); c.d=int(p[0]); c.m=int(p[1])
	sp(v); row(v,T("તારીખ","तारीख़"),m.stepper(c,"d",1,31,[]),200); row(v,T("મહિનો","महीना"),m.stepper(c,"m",1,12,[]),200); sp(v); var b=UI.btn(Txt.t("done"),func(): Cfg.d.bday="%d/%d"%[c.d,c.m]; Cfg.save(); m.sfx.click(); m.settings_screen(back,4),30,UI.RED); b.custom_minimum_size=Vector2(300,66); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(b)
func greet(): # birthday surprise, once a year
	var d=P.date(); var k="%d/%d"%[d.day,d.month]
	if Cfg.d.bday==k and str(P.P().bdone)!=str(d.year):
		P.P().bdone=str(d.year); P.P().coins+=500; Cfg.save(); var l=UI.lab(T("હેપ્પી બર્થડે!  +500 સિક્કા","हैप्पी बर्थडे!  +500 सिक्के"),52,UI.AMB,800); l.add_theme_constant_override("outline_size",16); l.add_theme_color_override("font_outline_color",Color(0,0,0,.6)); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; m.put(l,0,.5,1,.5,0,170,0,250); m.sfx.cr("cheer_big",-2); m.sfx.cr("dhol_hit",-2); var q=MatchView.new(); q.sim=null; m.show_n.add_child(q); q.event.connect(func(_e): m.sfx.fire()); q.party(1.0); for a in m.show_a: a.ap.play(["garba","dance1","dance2"][m.show_a.find(a)%3])
const AdArt=preload("res://src/adart.gd"); const AdTour=preload("res://src/adtour.gd")
func sponsors(): # who supports the ground, where it is seen, and how to join them
	m.state="page"; var v=m.card(T("સ્પોન્સર","स्पॉन्सर"),m.home); var A=m.ads; var b=scroll(v); var two=grid(b,2)
	two.add_child(card(T("જાહેરાત ક્યાં ક્યાં દેખાય","विज्ञापन कहाँ-कहाँ दिखे"),T("મેદાન માં ફરી ને 12 જગ્યા જુઓ","मैदान में घूमकर 12 जगह देखो"),"eye",func(): AdTour.open(m,sponsors),104,"",Color(UI.RED,.55)))
	two.add_child(card(T("જાહેરાત બનાવો","विज्ञापन बनाओ"),T("નામ લખો, તરત મેદાન માં જુઓ","नाम लिखो, तुरंत मैदान में देखो"),"photo",ad_make,104,"",Color(UI.TEAL,.75)))
	if A.real.is_empty(): text(b,T("હજી કોઈ સ્પોન્સર નથી. પહેલું બોર્ડ તમારું હોઈ શકે!","अभी कोई स्पॉन्सर नहीं। पहला बोर्ड आपका हो सकता है!"),25,UI.AMB,1)
	else: text(b,T("આજ ના સ્પોન્સર","आज के स्पॉन्सर"),23,UI.AMB)
	var g=grid(b,2)
	for i in mini(A.real.size(),A.art.size()):
		var a=A.art[i].a; var c=Button.new(); c.focus_mode=Control.FOCUS_NONE; c.icon=A.art[i][0]; c.expand_icon=true; c.custom_minimum_size=Vector2(0,230); c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for k in ["normal","hover","pressed"]: c.add_theme_stylebox_override(k,UI.sb(Color(1,1,1,.10),14,10))
		var l=str(a.get("link","")); c.pressed.connect(func(): m.sfx.click(); if l.begins_with("https://"): OS.shell_open(l)); g.add_child(c)
	text(b,T("દુકાન, ક્લાસ, હોટલ કે ઇવેન્ટ ની જાહેરાત મેદાન માં દેખાય: બિલ્ડિંગ પર, મેદાન ની આસપાસ, મોટી સ્ક્રીન પર, પબ્લિક ના હાથ માં ઝંડા અને બેનર પર, અને મેચ શરૂ થાય ત્યારે.","दुकान, क्लास, होटल या इवेंट का विज्ञापन मैदान में दिखे: बिल्डिंग पर, मैदान के चारों ओर, बड़ी स्क्रीन पर, पब्लिक के हाथ के झंडे और बैनर पर, और मैच शुरू होते समय।"),21,Color(1,1,1,.85)); text(b,T("રમત વચ્ચે ક્યારેય રોકાતી નથી, અને તમારા વિશે કોઈ માહિતી સ્પોન્સર ને જતી નથી.","खेल बीच में कभी नहीं रुकता, और आपके बारे में कोई जानकारी स्पॉन्सर को नहीं जाती।"),20,Color(1,1,1,.7))
	var c=A.info.get("contact",{}); if c is Dictionary and str(c.get("link","")).begins_with("https://"): var x=UI.btn(T("જાહેરાત આપવી છે","विज्ञापन देना है"),func(): m.sfx.click(); OS.shell_open(str(c.link)),27,UI.RED); x.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(x)
func ad_make(): # a few words, and the finished advertisement stands on the ground at once
	m.state="page"; var v=m.card(T("જાહેરાત બનાવો","विज्ञापन बनाओ"),sponsors); var d=Cfg.d.get("adp",{}); if not d is Dictionary or d.is_empty(): d={"name":T("તમારી દુકાન","आपकी दुकान"),"line":T("ઉત્રાણ, સુરત","उत्राण, सूरत"),"off":"","ph":"","ic":"shop","st":"band","c1":"0e7c86","c2":"f5a524","tr":"flip"}
	Cfg.d["adp"]=d; var h=HBoxContainer.new(); h.add_theme_constant_override("separation",22); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(h); var L=VBoxContainer.new(); L.size_flags_horizontal=Control.SIZE_EXPAND_FILL; L.size_flags_vertical=Control.SIZE_EXPAND_FILL; h.add_child(L); var f=scroll(L); var R=VBoxContainer.new(); R.add_theme_constant_override("separation",10); h.add_child(R); var P=[]
	for k in 2: var n=AdArt.new(); n.kind=k; n.a=d; n.custom_minimum_size=Vector2(460,[230,115][k]); R.add_child(n); P.append(n)
	var show=func(): d["gu"]=d.line; d["hi"]=d.line; d["en"]=d.line; for n in P: n.queue_redraw()
	show.call()
	for q in [["name",T("નામ","नाम"),28],["line",T("નાની લાઇન","छोटी लाइन"),44],["off",T("ઓફર (20% છૂટ)","ऑफ़र (20% छूट)"),14],["ph",T("ફોન નંબર","फ़ोन नंबर"),14]]:
		var e=edit(str(d.get(q[0],"")),q[2],func(t:String): d[q[0]]=t.replace("|"," ").strip_edges(); show.call()); if q[0]=="ph": e.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_PHONE
		e.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row(f,q[1],e,210)
	var pick=func(t:String,K:Array,key:String): # one line of slanted plates
		f.add_child(UI.sect(t)); var now_=maxi(0,K.map(func(q): return q[0]).find(str(d.get(key,"")))); f.add_child(UI.chips(K.map(func(q): return T(q[1],q[2])),now_,func(i): m.sfx.click(); d[key]=K[i][0]; show.call(),19))
	f.add_child(UI.sect(T("રંગ","रंग"))); var cs=HFlowContainer.new(); cs.add_theme_constant_override("h_separation",10); cs.add_theme_constant_override("v_separation",8); f.add_child(cs)
	for q in AdArt.PAIRS: var s=Pair.new(); s.c1=Color(q[0]); s.c2=Color(q[1]); s.d=d; s.k=q; s.pressed.connect(func(): m.sfx.click(); d.c1=q[0]; d.c2=q[1]; show.call(); for o in cs.get_children(): o.queue_redraw()); cs.add_child(s)
	pick.call(T("ડિઝાઇન","डिज़ाइन"),AdArt.STYLES,"st"); pick.call(T("નિશાન","निशान"),AdArt.SIGNS,"ic"); pick.call(T("કેવી રીતે બદલાય","कैसे बदले"),AdArt.WAYS,"tr")
	var big=UI.btn(T("મેદાન માં જુઓ","मैदान में देखो"),func():
		m.sfx.click(); if str(d.name)=="": note(T("પહેલા નામ લખો","पहले नाम लिखो")); return
		Cfg.save(); note(T("બોર્ડ રંગાય છે...","बोर्ड रंग रहे हैं...")); var A=m.ads; A.demo=d.duplicate(); A.demo["real"]=true; await A.again(); if m.state!="page" or m.ads!=A: A.demo={}; return
		AdTour.open(m,func(): A.demo={}; A.again(); ad_make()),27,UI.RED); big.custom_minimum_size=Vector2(460,62); R.add_child(big)
	var w=HBoxContainer.new(); w.add_theme_constant_override("separation",10); R.add_child(w); w.add_child(UI.btn(T("ફોટો મોકલો","फ़ोटो भेजो"),func(): m.sfx.click(); Cfg.save(); ad_photo(d),22,Color("1f8a4c"))); w.add_child(UI.btn(T("કોડ કોપી","कोड कॉपी"),func(): m.sfx.click(); Cfg.save(); DisplayServer.clipboard_set(ad_code(d)); note(T("કોડ કોપી થયો. GitHub ના ફોર્મ માં નાખો","कोड कॉपी हुआ। GitHub के फ़ॉर्म में डालो")),22,Color(1,1,1,.14)))
func ad_code(d:Dictionary)->String: return "JKAD|"+"|".join(["name","line","off","ph","ic","st","c1","c2","tr"].map(func(k): return str(d.get(k,"")).replace("|"," ")))
func ad_photo(d:Dictionary):
	var n=AdArt.new(); n.a=d.duplicate(); var t=await m.ads.paint(n,Vector2i(1280,640)); DirAccess.make_dir_recursive_absolute("user://share"); var p="user://share/ad.jpg"; t.get_meta("im").save_jpg(p,.92)
	if not Phone.share(p,"image/jpeg","JK Volleyball: %s"%str(d.name)): note(T("ફોટો સાચવ્યો","फ़ोटो सहेजी"))
class Pair extends Button: # two colours of one advertisement
	var c1:Color; var c2:Color; var d:={}; var k:=[]
	func _ready(): focus_mode=Control.FOCUS_NONE; custom_minimum_size=Vector2(62,44); for q in ["normal","hover","pressed"]: add_theme_stylebox_override(q,StyleBoxEmpty.new())
	func _draw():
		var on=d.get("c1","")==k[0] and d.get("c2","")==k[1]; draw_style_box(UI.sb(c1,10,0,4 if on else 2,Color.WHITE if on else Color(1,1,1,.25)),Rect2(Vector2.ZERO,size)); draw_colored_polygon(PackedVector2Array([Vector2(size.x*.62,5),Vector2(size.x-6,5),Vector2(size.x-6,size.y-5),Vector2(size.x*.44,size.y-5)]),c2)
func reminders(): # local reminders, made on the phone itself
	for i in [1,2,3]: Phone.unremind(i)
	if not Cfg.d.note: return
	var d=P.date(); var s=(19-d.hour)*3600-d.minute*60; if s<1800: s+=86400
	Phone.remind(1,"JK Volleyball",T("આજ ની ચેલેન્જ બાકી છે. મેદાન માં આવો!","आज का चैलेंज बाकी है। मैदान में आओ!"),s,true); var S=P.season(); if S.id>0 and S.left>7: Phone.remind(2,"JK Volleyball",T("સીઝન પૂરી થવા માં ૭ દિવસ બાકી","सीज़न ख़त्म होने में 7 दिन बाकी"),(S.left-7)*86400.0); if S.id>0 and S.left>1: Phone.remind(3,"JK Volleyball",T("કાલે સીઝન પૂરી. ઇનામ લઈ લો!","कल सीज़न ख़त्म। इनाम ले लो!"),(S.left-1)*86400.0)
# ---------- room pages
func last_room()->String: # a match this phone was thrown out of a short while ago
	var q=Cfg.d.get("lastroom",{}); return str(q.get("c","")) if q is Dictionary and Time.get_unix_time_from_system()-float(q.get("t",0))<2700.0 else ""
func offer_back():
	var c=last_room(); if c=="": return
	offer(T("રૂમ %s ની મેચ અધૂરી છે","रूम %s का मैच अधूरा है")%c,T("પાછા જાઓ","वापस जाओ"),func(): m.join_room(c))
func offer(t:String,b:String,cb:Callable,secs:=14.0): # a line with one button at the bottom of the screen
	var L=CanvasLayer.new(); L.layer=65; m.add_child(L); var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(Color(.03,.10,.13,.95),16,14,2,UI.AMB)); L.add_child(p); var h=HBoxContainer.new(); h.add_theme_constant_override("separation",16); p.add_child(h); h.add_child(UI.lab(t,23,UI.WHITE,800)); h.add_child(UI.btn(b,func(): m.sfx.click(); L.queue_free(); cb.call(),22,UI.RED)); h.add_child(UI.btn("✕",func(): L.queue_free(),22,Color(1,1,1,.12)))
	p.grow_horizontal=Control.GROW_DIRECTION_BOTH; p.grow_vertical=Control.GROW_DIRECTION_BEGIN; p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM,Control.PRESET_MODE_MINSIZE,24); await get_tree().create_timer(secs).timeout
	if is_instance_valid(L): L.queue_free()
func room_page(code:=""): # nearby rooms, a code, or open one
	m.state="page"; var v=m.card(T("રૂમ","रूम"),func(): stop_scan(); m.home()); m.world.excite(.2,.2)
	if m.room: m.room.quit(); m.room=null
	if scan==null: scan=Link.new(); add_child(scan); scan.scan()
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",26); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(h); var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; a.add_theme_constant_override("separation",12); h.add_child(a); a.add_child(card(T("નવો રૂમ ખોલો","नया रूम खोलो"),T("તમે હોસ્ટ: કોણ, કેટલા, કઈ ટીમ","आप होस्ट: कौन, कितने, कौन सी टीम"),"room",func(): stop_scan(); m.make_room(),110,"",Color(UI.RED,.6)))
	if last_room()!="" and code=="": var lr=last_room(); a.add_child(card(T("ચાલુ મેચ માં પાછા જાઓ","चालू मैच में वापस जाओ"),T("રૂમ %s: તમારી જગ્યા રાખેલી છે","रूम %s: आपकी जगह रखी है")%lr,"ball",func(): stop_scan(); m.join_room(lr),84,"",Color(UI.AMB,.4)))
	text(a,T("મિત્ર નો કોડ નાખો","दोस्त का कोड डालो"),22,Color(1,1,1,.75)); var r=HBoxContainer.new(); r.add_theme_constant_override("separation",10); a.add_child(r); var e=edit(code,5,func(_t): pass); e.placeholder_text="ABCDE"; e.add_theme_font_size_override("font_size",34); e.custom_minimum_size=Vector2(210,62); e.alignment=HORIZONTAL_ALIGNMENT_CENTER; r.add_child(e); e.text_changed.connect(func(t): var u=t.to_upper(); if u!=t: var k=e.caret_column; e.text=u; e.caret_column=k); var go=UI.btn(T("જોડાઓ","जुड़ो"),func(): m.sfx.click(); join_typed(e.text),28,UI.TEAL); go.custom_minimum_size=Vector2(170,62); r.add_child(go)
	r.add_child(UI.btn(T("પેસ્ટ","पेस्ट"),func(): m.sfx.click(); e.text=find_code(DisplayServer.clipboard_get()),22,Color(1,1,1,.12))); text(a,T("તમારું નામ (ખાલી રાખો તો ખેલાડી નું નામ)","आपका नाम (खाली रखो तो खिलाड़ी का नाम)"),18,Color(1,1,1,.6)); a.add_child(edit(str(Cfg.d.get("nick","")),12,func(t): Cfg.d["nick"]=t.strip_edges()))
	var b=VBoxContainer.new(); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; b.add_theme_constant_override("separation",10); h.add_child(b); text(b,T("આ WiFi પર ચાલુ રૂમ","इस WiFi पर चालू रूम"),24,UI.AMB); var L=VBoxContainer.new(); L.add_theme_constant_override("separation",8); b.add_child(L); var tm=Timer.new(); tm.wait_time=.7; tm.autostart=true; b.add_child(tm); var was=["x"]
	var fill=func():
		if scan==null: return
		var k=",".join(scan.found.keys().map(func(c): return c+str(scan.found[c].get("k",0))))
		if k==was[0]: return
		was[0]=k
		for c in L.get_children(): c.queue_free()
		for c in scan.found: var x=scan.found[c]; L.add_child(card(str(x.get("n","")),"%s   %s"%[c,T("%d જણ","%d लोग")%int(x.get("k",1))],"ball",func(): stop_scan(); m.join_room(c),78,T("ચાલુ","चालू") if x.get("on",false) else ""))
		if scan.found.is_empty(): text(L,T("શોધે છે... એક જ WiFi કે હોટસ્પોટ પર હો તો અહીં આપોઆપ દેખાશે.","ढूँढ रहा है... एक ही WiFi या हॉटस्पॉट पर हो तो यहाँ अपने आप दिखेगा।"),20,Color(1,1,1,.65))
	tm.timeout.connect(fill); fill.call(); var F=P.P().friends
	if F.size(): # friends by rank points
		text(b,T("મિત્રો નું લીડરબોર્ડ","दोस्तों का लीडरबोर्ड"),22,UI.AMB); var q=scroll(b); var A=F.keys().map(func(k): return F[k]); A.append({"n":T("તમે","आप"),"rp":P.P().rp,"g":-1,"w":0,"lv":P.level()}); A.sort_custom(func(x,y): return int(x.rp)>int(y.rp)); var i=0
		for f in A: i+=1; var t=HBoxContainer.new(); q.add_child(t); var l=text(t,"%d.  %s"%[i,f.n],21,UI.AMB if int(f.g)<0 else UI.WHITE,0,false); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; text(t,"%s %d"%[T("રેન્ક","रैंक"),int(f.rp)]+("" if int(f.g)<0 else T("   સાથે %d મેચ","   साथ %d मैच")%int(f.g)),19,Color(1,1,1,.7),0,false)
func join_typed(t:String):
	var c=t.strip_edges().to_upper()
	if c.length()==5: stop_scan(); m.join_room(c)
	else: note(T("કોડ ૫ અક્ષર નો હોય","कोड 5 अक्षर का होता है"))
var scan:Link
func stop_scan():
	if scan: scan.close(); scan=null
static func find_code(t:String)->String: # the code inside a copied invitation
	var r=RegEx.new(); r.compile("(?:room/|r=|: |^)([A-HJ-NP-Z2-9]{5})(?![A-Za-z0-9])"); var q=r.search(t.strip_edges()); return q.get_string(1) if q else ""
func lobby():
	var R=m.room; if R==null: return room_page()
	m.state="lobby"; var v=m.card(T("રૂમ ","रूम ")+R.code,func(): m.leave_room()); 
	if not R.host and R.M.is_empty(): sp(v); text(v,R.status if R.status!="" else T("જોડાય છે...","जुड़ रहा है..."),32,UI.AMB,1); sp(v); return
	var top=HBoxContainer.new(); top.alignment=BoxContainer.ALIGNMENT_CENTER; top.add_theme_constant_override("separation",14); v.add_child(top); text(top,R.code,44,UI.AMB,0,false); top.add_child(UI.btn(T("WhatsApp પર બોલાવો","WhatsApp पर बुलाओ"),func(): m.sfx.click(); Phone.whatsapp(invite(R.code)),23,Color("1f8a4c"))); top.add_child(UI.btn(T("મિત્ર ને બોલાવો","दोस्त को बुलाओ"),func(): m.sfx.click(); club.ask_in(),21,UI.TEAL)); top.add_child(UI.btn(T("કોપી","कॉपी"),func(): DisplayServer.clipboard_set(invite(R.code)); note(T("કોપી થયું","कॉपी हुआ")),21,Color(1,1,1,.12))); var mc=UI.btn(T("માઈક: ચાલુ","माइक: चालू") if R.vc.on else T("માઈક: બંધ","माइक: बंद"),func(): R.mic(not R.vc.on); m.sfx.click(); lobby(),21,UI.RED if R.vc.on else Color(1,1,1,.12)); top.add_child(mc)
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",16); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v.add_child(h)
	for tm in [0,1,-1]:
		var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; a.add_theme_constant_override("separation",7); h.add_child(a); text(a,(T("ગોવિંદ પાર્ક %d","गोविंद पार्क %d")%(tm+1)) if tm>=0 else T("જોવા વાળા","देखने वाले"),24,[UI.AMB,Color("ff9d7a"),Color(1,1,1,.7)][tm if tm>=0 else 2],1,false)
		for c in R.M:
			var x=R.M[c]; if int(x.tm)!=tm or x.has("gone"): continue
			var ms=int(R.rtt.get(c,0)); var b=UI.btn("%s  %s%s"%[GD.HOME[int(x.p)][1],R.label(x),"  •" if c==R.me_c else ("  ⚠" if x.has("sus") else "")]+("   %dms"%ms if ms>0 and R.host else ""),func(): m.sfx.click(); if R.host: R.cycle(c),22,Color(UI.TEAL,.8) if c==R.me_c else Color(1,1,1,.12))
			if R.host and c!="me": # his row: name, the safety number his phone must also show, and the way out
				var rw=HBoxContainer.new(); rw.add_theme_constant_override("separation",6); a.add_child(rw); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; rw.add_child(b); rw.add_child(UI.btn("✕",func(): m.sfx.click(); R.throw_out(c),20,Color(UI.RED,.55))); text(a,T("સુરક્ષા કોડ  %s","सुरक्षा कोड  %s")%R.ln.digits(c),15,Color("9fe3c4"),1,false)
			else: a.add_child(b)
	text(v,T("રૂમ ની બધી વાત અને અવાજ E2EE થી બંધ છે. સુરક્ષા કોડ બંને ફોન માં સરખો હોય એટલે વચ્ચે કોઈ નથી.","रूम की सारी बात और आवाज़ E2EE से बंद है। सुरक्षा कोड दोनों फ़ोन में एक जैसा हो तो बीच में कोई नहीं है।")+("" if R.host else "   "+T("તમારો કોડ: %s","आपका कोड: %s")%R.ln.digits("H")),16,Color("9fe3c4"),1)
	if R.host:
		text(v,T("નામ પર અડો એટલે ટીમ બદલાય. ખાલી ટીમ સામે કોમ્પ્યુટર રમશે.","नाम छुओ तो टीम बदले। खाली टीम की जगह कंप्यूटर खेलेगा।"),18,Color(1,1,1,.6),1); var f=HFlowContainer.new(); f.alignment=FlowContainer.ALIGNMENT_CENTER; f.add_theme_constant_override("h_separation",10); f.add_theme_constant_override("v_separation",8); v.add_child(f); var tog=func(t,fn,on=false): f.add_child(UI.btn(t,func(): m.sfx.click(); fn.call(); R.push_lobby(); lobby(),20,Color(UI.AMB,.9) if on else Color(1,1,1,.12),UI.NAVY if on else UI.WHITE,12))
		tog.call(T("ગમે તેમ વહેંચો","ऐसे ही बाँटो"),R.shuffle_teams); tog.call("%d %s"%[R.opts.pts,Txt.t("points")],func(): R.opts.pts={7:15,15:25,25:7}.get(int(R.opts.pts),15)); tog.call("%d %s"%[R.opts.best,Txt.t("sets")],func(): R.opts.best={1:3,3:5,5:1}.get(int(R.opts.best),1)); tog.call(T("ખાલી જગ્યા કોમ્પ્યુટર ભરે","खाली जगह कंप्यूटर भरे"),func(): R.opts.fill=1-int(R.opts.fill),int(R.opts.fill)==1); tog.call(T("પ્રેક્ટિસ: ગુણ નહીં","प्रैक्टिस: अंक नहीं"),func(): R.opts.casual=not R.opts.casual,R.opts.casual); tog.call(T("રૂમ ને તાળું","रूम को ताला"),func(): R.opts.lock=not R.opts.get("lock",false),R.opts.get("lock",false)); tog.call("%s: %s"%[T("કોમ્પ્યુટર","कंप्यूटर"),[Txt.t("easy"),Txt.t("normal"),Txt.t("hard"),T("આપોઆપ","अपने आप")][int(R.opts.lev)]],func(): R.opts.lev=(int(R.opts.lev)+1)%4)
	var g=HBoxContainer.new(); g.alignment=BoxContainer.ALIGNMENT_CENTER; g.add_theme_constant_override("separation",14); v.add_child(g); g.add_child(UI.btn(T("મારો ખેલાડી: ","मेरा खिलाड़ी: ")+GD.HOME[int(R.M[R.me_c].p) if R.M.has(R.me_c) else 0][0],func(): m.sfx.click(); pick_me(),23,Color(1,1,1,.12)))
	if R.host: var s=UI.btn(Txt.t("start"),func(): m.sfx.click(); R.launch(),30,UI.RED); s.custom_minimum_size=Vector2(330,64); g.add_child(s)
	else: text(g,T("હોસ્ટ શરૂ કરે એની રાહ જુઓ","होस्ट शुरू करे उसका इंतज़ार करो"),23,UI.AMB,0,false)
func invite(c:String)->String: return T("ગોવિંદ પાર્ક માં વોલીબોલ રમવા આવો! રૂમ કોડ: %s\nઆ લિંક પર અડો એટલે રૂમ ખૂલશે:\n%s?r=%s","गोविंद पार्क में वॉलीबॉल खेलने आओ! रूम कोड: %s\nइस लिंक को छुओ तो रूम खुलेगा:\n%s?r=%s&l=hi")%[c,INVITE,c]
const INVITE="https://jaytailor9395.github.io/vb/"
func pick_me():
	var R=m.room; var v=m.card(T("મારો ખેલાડી","मेरा खिलाड़ी"),lobby); var g=grid(scroll(v),4)
	for i in 14: var fr=R.free_p(i,R.me_c); g.add_child(card(GD.HOME[i][0],"%s  %s"%[GD.HOME[i][1],Txt.t("r_"+GD.HOME[i][4])] if fr else T("કોઈએ લીધો છે","किसी ने लिया है"),"shirt" if fr else "lock",func(): if fr: R.choose(i); lobby(),92,"",Color(UI.AMB,.3) if i==int(Cfg.d.me) else Color(1,1,1,.09)))
