class_name Setp
# The settings: places on the left, one clear line for each choice on the right, everything works at once
class Nav extends Button:
	var a:=""; var ic:=""; var on:=false
	func _ready():
		focus_mode=Control.FOCUS_NONE; custom_minimum_size=Vector2(236,76)
		for q in ["normal","hover","pressed","disabled"]: add_theme_stylebox_override(q,StyleBoxEmpty.new())
	func _draw():
		var W=size.x; var H=size.y; var s=14.0; draw_colored_polygon(PackedVector2Array([Vector2(s,0),Vector2(W,0),Vector2(W-s,H),Vector2(0,H)]),UI.TEAL if on else Color(1,1,1,.06)); if on: draw_colored_polygon(PackedVector2Array([Vector2(s,0),Vector2(s+9,0),Vector2(9,H),Vector2(0,H)]),UI.AMB)
		Icon.draw(self,ic,Vector2(52,H*.5),20.0,Color("ffd68a") if on else Color(.96,.65,.14,.8),Color.WHITE); var f=UiFont.f(800); var z=25
		while f.get_string_size(a,0,-1,z).x>W-104: z-=1
		draw_string(f,Vector2(88,H*.5+z*.36),a,0,-1,z,Color(1,1,1,1.0 if on else .75))
static func T(g:String,h:String)->String: return Txt.p(g,h)
static func pick(m,v:Control,t:String,k:String,L:Array,cb:=Callable(),shift:=0,sz:=20): # a choice kept as a number
	var b=VBoxContainer.new(); b.add_theme_constant_override("separation",7); v.add_child(b); b.add_child(UI.lab(t,21,Color(1,1,1,.72))); b.add_child(UI.chips(L,int(Cfg.d.get(k,0))+shift,func(i): Cfg.d[k]=i-shift; m.sfx.click(); if cb.is_valid(): cb.call(i-shift),sz))
static func two(v:Control)->Array:
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",44); v.add_child(h); var o=[]
	for i in 2: var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; a.add_theme_constant_override("separation",8); h.add_child(a); o.append(a)
	return o
static func build(m,back:Callable,tab:int):
	var v0=m.card(Txt.t("settings"),func(): Cfg.save(); back.call()); var pg=m.pg; var h=HBoxContainer.new(); h.add_theme_constant_override("separation",28); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; v0.add_child(h); var r=VBoxContainer.new(); r.add_theme_constant_override("separation",9); h.add_child(r); var re=func(): m.settings_screen(back,tab)
	var gap=Control.new(); gap.custom_minimum_size=Vector2(0,8); r.add_child(gap)
	for i in 5: var b=Nav.new(); b.a=[T("દેખાવ","दिखावट"),T("અવાજ, બોલી","आवाज़, बोली"),T("રમત","खेल"),T("કંટ્રોલ","कंट्रोल"),T("ફોન, મદદ","फ़ोन, मदद")][i]; b.ic=["photo","horn","ball","pad","phone"][i]; b.on=i==tab; r.add_child(b); b.pressed.connect(func(): m.sfx.click(); m.settings_screen(back,i))
	var v=pg.scroll(h); v.add_theme_constant_override("separation",14); 
	match tab:
		0:
			v.add_child(UI.sect(Txt.t("lang"))); v.add_child(UI.chips(["ગુજરાતી","हिन्दी","English"],["gu","hi","en"].find(Cfg.d.lang),func(i): Cfg.d.lang=["gu","hi","en"][i]; Txt.lang=Cfg.d.lang; m.sfx.click(); m.ads.build(); re.call(),25))
			v.add_child(UI.sect(Txt.t("gfx"))); gfx(m,v)
			v.add_child(UI.sect(T("વિડિયો","वीडियो"))); pg.onoff(v,T("આખી મેચ નો વિડિયો: શરૂઆત થી અંત સુધી, JK Store ના નામ સાથે","पूरे मैच का वीडियो: शुरू से अंत तक, JK Store के नाम के साथ"),"recon"); pick(m,v,T("ક્વોલિટી","क्वालिटी"),"recq",Filmer.names(),func(_i): re.call()); var qq=clampi(int(Cfg.d.get("recq",1)),0,3); pg.text(v,T("15 મિનિટ ની મેચ = આશરે %d MB. 4K માં ફોન ગરમ થાય અને ગેમ ધીમી પડી શકે. રીપ્લે ના વિડિયો પણ આ જ ક્વોલિટી માં બને છે.","15 मिनट का मैच = लगभग %d MB। 4K में फ़ोन गरम हो सकता है और गेम धीमा पड़ सकता है। रीप्ले के वीडियो भी इसी क्वालिटी में बनते हैं।")%Filmer.mb(qq,15.0),17,Color(1,1,1,.55))
			v.add_child(UI.sect(T("કેમેરા બટન","कैमरा बटन"))); pg.onoff(v,T("મેચ માં કેમેરા બટન: ફોટોગ્રાફર, ટીવી, હાથ માં કેમેરા, ઉપર થી, આંગળી થી","मैच में कैमरा बटन: फ़ोटोग्राफ़र, टीवी, हाथ का कैमरा, ऊपर से, उँगली से"),"camb")
			v.add_child(UI.sect(Txt.t("cam"))); pick(m,v,T("મેચ માં","मैच में"),"cam",[Txt.t("near"),Txt.t("mid"),Txt.t("far"),Txt.t("side")],func(i): m.set_mv("cam_mode",i)); pick(m,v,T("રીપ્લે કેવી રીતે જોવો","रिप्ले कैसे देखना है"),"repv",[T("ગેમ નક્કી કરે","गेम तय करे"),T("4 કેમેરા સાથે","4 कैमरे साथ"),T("એક જ કેમેરા","एक ही कैमरा")]); pick(m,v,Txt.t("rcam"),"rcam",[Txt.t("auto"),Txt.t("c_corner"),Txt.t("c_spider"),Txt.t("c_orbit"),Txt.t("c_line"),Txt.t("c_hero"),Txt.t("c_net"),Txt.t("c_back")],func(i): m.set_mv("rep_sel",i),0,18); var c=two(v)
			pg.onoff(c[0],Txt.t("rep"),"rep",func(on): m.set_mv("replays",on and m.clock<0.0 and not m.room)); pg.onoff(c[1],Txt.t("slow"),"slow",func(on): m.set_mv("slowmo",1.0 if on and not m.room else 0.0)); pg.onoff(c[0],T("ઘણા કેમેરા ના ચોરસ","कई कैमरों के चौकोर"),"wall"); pg.onoff(c[1],T("મોટી સ્ક્રીન પર લાઇવ","बड़ी स्क्रीन पर लाइव"),"ledlive",func(_o): m.led_live()); pg.onoff(c[0],T("ઉપર થી નકશો","ऊपर से नक्शा"),"mini"); pg.onoff(c[1],T("રંગ ન ઓળખાય તો","रंग न पहचानो तो"),"cb",func(_o): m.showcase_if())
			pg.text(v,T("લાઇવ સ્ક્રીન જોરદાર ફોન માં જ ચાલુ થાય છે. ગેમ ધીમી પડે તો એ જાતે બંધ થાય.","लाइव स्क्रीन ताक़तवर फ़ोन में ही चलती है। गेम धीमा पड़े तो वह खुद बंद होती है।"),17,Color(1,1,1,.55))
		1:
			v.add_child(UI.sect(T("કઈ બોલી માં બોલે","किस बोली में बोलें"))); var S=[Txt.t("auto")]; S.append_array(Style.names(Say.NAMES)); v.add_child(UI.chips(S,int(Cfg.d.get("vst",-1))+1,func(i): Cfg.d["vst"]=i-1; m.sfx.click(); m.sfx.say.hush(); m.sfx.said=-9.0; m.sfx.say.umpire(["n/%s/a15"%Say.lg(),"n/%s/b12"%Say.lg()],"15 - 12",func(): m.sfx.comm_k(["kill","ace","dig"][randi()%3])),21))
			pg.text(v,T("અડો એટલે સંભળાશે. સુરતી, કાઠિયાવાડી અને આદિવાસી બોલી પ્રેમ અને માન થી બનાવી છે. કોઈ શબ્દ સુધારવો હોય તો 'સૂચન' માં લખો.","छुओ तो सुनाई देगा। सूरती, काठियावाड़ी और आदिवासी बोली प्यार और आदर से बनाई है। कोई शब्द सुधारना हो तो 'सुझाव' में लिखो।"),17,Color(1,1,1,.60)); v.add_child(UI.sect(T("કોણ બોલે","कौन बोले"))); var c=two(v)
			pg.onoff(c[0],T("અમ્પાયર પોઇન્ટ બોલે","अंपायर पॉइंट बोले"),"umpv"); pg.onoff(c[1],T("કોમેન્ટરી","कमेंट्री"),"comm"); pg.onoff(c[0],T("બોલે એ લખાઈ ને દેખાય","जो बोलें वह लिखा दिखे"),"subt"); pick(m,v,T("કોમેન્ટરી કોણ કરે","कमेंट्री कौन करे"),"cwho",[T("ભાઈ","भाई"),T("બેન","बहन")],func(_i): m.sfx.said=-9.0; m.sfx.comm_k("kill")); pick(m,v,T("કોમેન્ટરી નો અવાજ","कमेंट्री की आवाज़"),"commv",[T("ભારે","भारी"),T("સાદો","सादी"),T("જોશીલો","जोशीली")],func(_i): m.sfx.said=-9.0; m.sfx.comm_k("ace")); pick(m,v,Txt.t("coach"),"coach",[T("શાંત સર","शांत सर"),T("કડક સર","कड़क सर"),T("મસ્તીખોર","मस्तीख़ोर")],func(i): m.sfx.talk.stop(); m.sfx.say.hush(); m.sfx.coach(i,2,0.0); m.set_coach(i))
			v.add_child(UI.sect(T("મેદાન","मैदान"))); var e=two(v); pg.onoff(e[0],Txt.t("sound"),"snd",func(on): m.sfx.on=on; m.sfx.ambience(m.world.night>.5,m.mv!=null); m.sfx.music(Cfg.d.mus and on and m.mv==null)); pg.onoff(e[1],Txt.t("music"),"mus",func(on): m.sfx.music(on and m.mv==null)); pg.onoff(e[0],Txt.t("vib"),"vib"); pick(m,v,T("મેદાન નો અવાજ","मैदान की आवाज़"),"spk",[T("સાદો","सादा"),T("ઢોલ નગારા","ढोल नगाड़े"),T("શાંત","शांत")],func(i): if i==1: m.sfx.cr("dhol_hit",-4))
			v.add_child(UI.sect(T("મારા પોતાના મેસેજ","मेरे अपने मैसेज"))); own(m,v)
		2:
			v.add_child(UI.sect(T("મસ્તી","मस्ती"))); pick(m,v,T("ખેલાડી વચ્ચે ગુસ્સો, ટપલી, ધક્કો","खिलाड़ियों में ग़ुस्सा, टपली, धक्का"),"masti",[Txt.t("off"),T("ક્યારેક","कभी-कभी"),T("વારંવાર","बार-बार")]); pg.text(v,T("બધું મસ્તી માં. છેલ્લે હંમેશા ભાઈબંધી. ગુણ બદલાતા નથી.","सब मस्ती में। आख़िर में हमेशा दोस्ती। अंक नहीं बदलते।"),17,Color(1,1,1,.55)); v.add_child(UI.sect(T("મેચ ના નિયમ","मैच के नियम"))); var c=two(v)
			pg.onoff(c[0],T("મેડિકલ ટાઇમ આઉટ","मेडिकल टाइम आउट"),"medi"); pg.onoff(c[0],T("ધૂળ, પરસેવો, દુખાવો","धूल, पसीना, दर्द"),"feel"); pg.onoff(c[1],T("વચ્ચે પાણી, ગ્લુકોઝ, કેળું","बीच में पानी, ग्लूकोज़, केला"),"paani"); pg.onoff(c[1],T("રીવ્યૂ (DRS)","रिव्यू (DRS)"),"drs"); pg.onoff(c[0],T("થાક લાગે","थकान लगे"),"sta"); pg.onoff(c[1],T("થાક ની પટ્ટી","थकान की पट्टी"),"stab"); pg.onoff(c[0],T("પવન થી બોલ ખસે","हवा से बॉल हटे"),"windk"); pg.onoff(c[1],T("સુરત નું સાચું હવામાન","सूरत का असली मौसम"),"realwx",func(on): if on: m.get_weather())
			pg.onoff(c[0],T("લિબેરો (અલગ જર્સી)","लिबेरो (अलग जर्सी)"),"lib"); pg.onoff(c[1],T("સેટ પછી સાઇડ બદલો","सेट के बाद साइड बदलो"),"swe"); v.add_child(UI.sect(T("સ્કોર અને આંકડા","स्कोर और आँकड़े"))); pick(m,v,T("પોઇન્ટ ની પટ્ટી, ઝડપ, રોટેશન","पॉइंट की पट्टी, रफ़्तार, रोटेशन"),"brd",[T("માત્ર સ્કોર","सिर्फ़ स्कोर"),T("પોઇન્ટ ની વચ્ચે","पॉइंट के बीच"),T("કાયમ","हमेशा")])
			v.add_child(UI.sect(T("મદદ","मदद"))); var e=two(v); pg.onoff(e[0],T("કોચ ની સલાહ","कोच की सलाह"),"tips"); pg.onoff(e[1],Txt.t("hints"),"hints")
			if m.sim and m.mv: pg.text(v,T("થાક, રીવ્યૂ અને પવન આગળ ની મેચ થી બદલાશે.","थकान, रिव्यू और हवा अगले मैच से बदलेंगे।"),18,Color(1,1,1,.6))
		3:
			v.add_child(UI.sect(T("હાથ ની જગ્યા","हाथ की जगह"))); v.add_child(UI.lab(Txt.t("swap"),21,Color(1,1,1,.72))); v.add_child(UI.chips([Txt.t("left"),Txt.t("right")],1 if Cfg.d.swap else 0,func(i): Cfg.d.swap=i==1; m.sfx.click())); pick(m,v,Txt.t("bsz"),"bsz",[Txt.t("small"),Txt.t("midv"),Txt.t("big")]); pick(m,v,Txt.t("sens"),"sens",[Txt.t("slowv"),Txt.t("midv"),Txt.t("fastv")]); v.add_child(UI.sect(T("બટન","बटन"))); var c=two(v)
			pg.onoff(c[0],T("જોયસ્ટિક (બંધ હોય તો નિશાન ગેમ લે)","जॉयस्टिक (बंद हो तो निशाना गेम ले)"),"joy",func(on): if m.sim: m.sim.auto_aim=not on); pg.onoff(c[1],T("નાનું બટન (બંધ હોય તો ડાઇવ આપોઆપ)","छोटा बटन (बंद हो तो डाइव अपने आप)"),"b2"); pg.onoff(c[0],Txt.t("ring"),"ring")
			var j=Input.get_connected_joypads(); pg.text(v,(T("કંટ્રોલર જોડાયેલું છે: ","कंट्रोलर जुड़ा है: ")+Input.get_joy_name(j[0])) if j.size() else T("બ્લૂટૂથ કંટ્રોલર ફોન સાથે જોડો એટલે સીધું ચાલશે. A મારો, B બીજું બટન.","ब्लूटूथ कंट्रोलर फ़ोन से जोड़ो तो सीधे चलेगा। A मारो, B दूसरा बटन।"),19,Color(1,1,1,.7))
		4: pg.phone_page(v,back)
static func gfx(m,v:Control): # light is always there; what the phone's chip cannot do is shown, but cannot be chosen
	var top=m.top_q(); var L=[T("લો (સ્મૂધ)","लो (स्मूद)"),T("મધ્યમ","मध्यम"),T("હાઇ","हाई")]; for i in 3: if i>top: L[i]=str(L[i])+"  ✕"
	var c=UI.chips(L,m.quality(),func(i): if i<=top: Cfg.d.gfx=i; Cfg.d.down=0; m.sfx.click(); m.regfx()); v.add_child(c)
	for i in 3: if i>top: c.get_child(i).disabled=true; c.get_child(i).modulate=Color(1,1,1,.42)
	m.pg.text(v,(T("હંમેશા સ્મૂધ ચાલે એટલે ગેમ લો માં શરૂ થાય છે.","हमेशा स्मूद चले इसलिए गेम लो में शुरू होता है।")+("  "+T("✕ = તમારા ફોન માં સપોર્ટ નથી.","✕ = आपके फ़ोन में सपोर्ट नहीं।") if top<2 else "")),17,Color(1,1,1,.6)); var hz=Phone.hz()
	pick(m,v,T("કેટલું સ્મૂધ (તમારી સ્ક્રીન: %d Hz)","कितना स्मूद (आपकी स्क्रीन: %d Hz)")%hz,"fps",[T("સૌથી સ્મૂધ, 120 FPS સુધી","सबसे स्मूद, 120 FPS तक"),T("60 FPS, બેટરી બચે","60 FPS, बैटरी बचे")],func(_i): m.slow_hz=false; m.rate())
static func own(m,v:Control): # three lines of your own, with your own voice
	m.pg.text(v,T("મેચ માં 'બોલો' દબાવો એટલે આ પણ દેખાશે. માઈક દબાવી ને તમારા કે મિત્ર ના અવાજ માં બોલો, ફરી દબાવો એટલે સચવાય. અવાજ આ ફોન માં જ રહે છે.","मैच में 'बोलो' दबाओ तो ये भी दिखेंगे। माइक दबाकर अपनी या दोस्त की आवाज़ में बोलो, फिर दबाओ तो सेव होगा। आवाज़ इसी फ़ोन में रहती है।"),17,Color(1,1,1,.6)); var L=Cfg.d.get("msgs",[])
	for i in 3:
		var h=HBoxContainer.new(); h.add_theme_constant_override("separation",12); v.add_child(h); var e=m.pg.edit(str(L[i]) if i<L.size() else "",34,func(t):
			var q=Cfg.d.get("msgs",[])
			while q.size()<=i: q.append("")
			q[i]=t.strip_edges(); Cfg.d["msgs"]=q); e.placeholder_text=T("તમારો ડાયલોગ લખો","अपना डायलॉग लिखो"); e.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(e); var st=[false]; var b=UI.btn(T("બોલો","बोलो"),Callable(),21,UI.RED); b.custom_minimum_size=Vector2(130,46); h.add_child(b); var p=UI.btn("▶",func(): m.media.play_own(i),21,UI.TEAL); p.custom_minimum_size=Vector2(60,46); p.disabled=not FileAccess.file_exists(m.media.own_path(i)); h.add_child(p)
		var stop=func():
			if not st[0]: return
			st[0]=false; var ok=m.media.rec_off(i); b.text=T("બોલો","बोलो"); p.disabled=not FileAccess.file_exists(m.media.own_path(i)); m.pg.note(T("સચવાઈ ગયું","सेव हो गया") if ok else T("અવાજ બહુ ધીમો હતો, ફરી બોલો","आवाज़ बहुत धीमी थी, फिर बोलो")); if ok: m.media.play_own(i)
		b.pressed.connect(func():
			if st[0]: stop.call(); return
			if not m.media.rec_on(): m.pg.note(T("માઈક ની પરવાનગી આપો, પછી ફરી અડો","माइक की इजाज़त दो, फिर छुओ")); return
			st[0]=true; b.text=T("બંધ કરો","बंद करो"); b.get_tree().create_timer(5.0).timeout.connect(func(): if is_instance_valid(b): stop.call()))
