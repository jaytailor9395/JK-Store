class_name Club extends Node
# Pages for people: clan, friends, the world list, the other JK games, and what changed in the game (updates and patches apart).
var m; var pg:Pages; var tab:=0; var sub:=0; var live:="" ; var hist:={}; var hist_net:=false
static func T(g:String,h:String)->String: return Txt.p(g,h)
const LINK="https://jaytailor9395.github.io/vb/"
func _ready(): m.soc.changed.connect(func(): if live!="" and m.state=="page" and not typing(): redraw())
func typing()->bool: var f=get_viewport().gui_get_focus_owner(); return f is LineEdit and f.text!=""
func redraw():
	match live:
		"hub": hub(tab)
		"ask": ask_in()
func page(t:String,back:Callable,k:="")->VBoxContainer: m.state="page"; var v=m.card(t,func(): live=""; back.call()); live=k; return v
func col(h:Control,w:=1.0)->VBoxContainer: var a=VBoxContainer.new(); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; a.size_flags_stretch_ratio=w; a.add_theme_constant_override("separation",9); h.add_child(a); return a
func hrow(v:Control,sep:=10)->HBoxContainer: var h=HBoxContainer.new(); h.add_theme_constant_override("separation",sep); v.add_child(h); return h
func small(v:Control,t:String,cb:Callable,c:=Color(1,1,1,.12),z:=20)->Button: var b=UI.btn(t,func(): m.sfx.click(); cb.call(),z,c,UI.WHITE if c!=UI.AMB else UI.NAVY,12); v.add_child(b); return b
func strip(v:Control,c:=Color(1,1,1,.07))->HBoxContainer: var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",UI.sb(c,12,14)); v.add_child(p); return hrow(p,12)
static func ago(t:int)->String:
	var d=maxi(0,Social.now()-t)
	return T("હમણાં","अभी") if d<120 else T("%d મિનિટ પહેલાં","%d मिनट पहले")%(d/60) if d<3600 else T("%d કલાક પહેલાં","%d घंटे पहले")%(d/3600) if d<86400 else T("%d દિવસ પહેલાં","%d दिन पहले")%(d/86400)
# ---------- the hub
func hub(i:=-1):
	if i>=0: tab=i
	var v=page(T("ક્લાન અને મિત્રો","क्लान और दोस्त"),m.home,"hub"); var S=Social.S(); pg.tabs(v,[T("ક્લાન","क्लान"),T("મિત્રો","दोस्त")+(" (%d)"%int(S.unread) if int(S.unread)>0 else ""),T("દુનિયા","दुनिया"),T("JK ગેમ્સ","JK गेम्स")],tab,func(k): hub(k))
	if tab<2 and not m.soc.ready_me(): intro(v); return
	[clan,friends,world,games][tab].call(v)
func intro(v:VBoxContainer):
	pg.sp(v); pg.text(v,T("ક્લાન અને મિત્રો ચાલુ કરો","क्लान और दोस्त चालू करो"),32,UI.AMB,1); pg.text(v,T("ખાતું નહીં, ફોન નંબર નહીં. ફક્ત જેને તમે કોડ આપો એ જ તમને મેસેજ મોકલી શકે. મેસેજ તાળા માં બંધ થઈ ને મફત ના જાહેર સર્વર પર થી જાય છે. નામ ખેલાડી નું કે ઉપનામ રાખો, સરનામું કે નંબર ન લખો.","कोई खाता नहीं, फ़ोन नंबर नहीं। जिसे आप कोड दोगे वही मैसेज भेज सकता है। मैसेज ताले में बंद होकर मुफ़्त के पब्लिक सर्वर से जाते हैं। नाम खिलाड़ी का या उपनाम रखो, पता या नंबर मत लिखो।"),22,Color(1,1,1,.85),1); var f=hrow(v); f.alignment=BoxContainer.ALIGNMENT_CENTER
	small(f,T("પ્રાઇવસી વાંચો","प्राइवेसी पढ़ो"),func(): legal(1,func(): hub(tab)),Color(1,1,1,.10),18); pg.text(f,T("તમારું નામ","आपका नाम"),22,UI.WHITE,0,false); var e=pg.edit(str(Cfg.d.nick),12,func(t): Cfg.d.nick=t.strip_edges()); e.placeholder_text=GD.HOME[int(Cfg.d.me)][0]; f.add_child(e); var b=[null]; b[0]=UI.btn(T("ચાલુ કરો","चालू करो"),func(): m.sfx.click(); b[0].disabled=true; b[0].text=T("થોડી વાર...","थोड़ी देर..."); m.soc.make_me(func(): Phone.ask_notify(); m.soc.sync(); if live=="hub": hub()),28,UI.RED); b[0].custom_minimum_size=Vector2(240,60); f.add_child(b[0]); pg.sp(v)
# ---------- clan
func clan(v:VBoxContainer):
	var S=Social.S(); var c=S.clan
	if not c.has("c"):
		var h=hrow(v,30); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; var a=col(h); var b=col(h); pg.sp(a); pg.text(a,T("નવો ક્લાન બનાવો","नया क्लान बनाओ"),28,UI.AMB); pg.text(a,T("તમારી ટુકડી, તમારો લોગો. ૩૦ જણ સુધી. બધા ના XP ભેગા થાય, અઠવાડિયે ઇનામ ની પેટી.","आपकी टोली, आपका लोगो। 30 लोग तक। सबका XP जुड़ता है, हर हफ़्ते इनाम की पेटी।"),20,Color(1,1,1,.75)); var e=pg.edit("",14,func(_t): pass); e.placeholder_text=T("ક્લાન નું નામ","क्लान का नाम"); a.add_child(e)
		small(a,T("બનાવો","बनाओ"),func():
			if e.text.strip_edges().length()<2: pg.note(T("નામ લખો","नाम लिखो")); return
			e.release_focus(); m.soc.clan_new(e.text); hub(0),UI.RED,26).custom_minimum_size=Vector2(0,58); pg.sp(a)
		pg.sp(b); pg.text(b,T("કોડ થી જોડાઓ","कोड से जुड़ो"),28,UI.AMB); pg.text(b,T("ક્લાન ના કોઈ જણ પાસે થી ૧૦ અક્ષર નો કોડ લો.","क्लान के किसी से 10 अक्षर का कोड लो।"),20,Color(1,1,1,.75)); var r=hrow(b); var q=pg.edit("",14,func(_t): pass); q.placeholder_text="ABCDE-FGHJK"; q.size_flags_horizontal=Control.SIZE_EXPAND_FILL; r.add_child(q); small(r,T("પેસ્ટ","पेस्ट"),func(): q.text=DisplayServer.clipboard_get().substr(0,200) if Social.fix(DisplayServer.clipboard_get())=="" else Social.show_code(Social.fix(DisplayServer.clipboard_get())))
		small(b,T("જોડાઓ","जुड़ो"),func(): join(q.text),UI.TEAL,26).custom_minimum_size=Vector2(0,58); pg.sp(b); return
	if Cfg.d.uid in c.get("out",[]): pg.sp(v); pg.text(v,T("આ ક્લાન ના મુખી એ તમને કાઢ્યા છે.","इस क्लान के मुखिया ने आपको निकाला है।"),26,UI.WHITE,1); small(v,T("બીજો ક્લાન શોધો","दूसरा क्लान ढूँढो"),func(): m.soc.clan_leave(); hub(0)).size_flags_horizontal=Control.SIZE_SHRINK_CENTER; pg.sp(v); return
	for x in m.soc.chests(): pg.note(T("ક્લાન ની પેટી: +%d સિક્કા","क्लान की पेटी: +%d सिक्के")%x); m.sfx.cr("dhol_hit",-6)
	S.cread=Social.now(); var top=hrow(v,14); if not c.get("e",{}).is_empty(): top.add_child(Style.emb_node(c.e,50))
	var nm=c.get("n",""); pg.text(top,nm if nm!="" else T("શોધે છે...","ढूँढ रहा है..."),34,UI.AMB,0,false); pg.text(top,Social.show_code(c.c),24,Color(1,1,1,.8),0,false); small(top,T("WhatsApp પર બોલાવો","WhatsApp पर बुलाओ"),func(): Phone.whatsapp(T("મારા ક્લાન '%s' માં આવો, JK Volleyball!\nકોડ: %s\n%s?c=%s","मेरे क्लान '%s' में आओ, JK Volleyball!\nकोड: %s\n%s?c=%s&l=hi")%[nm,Social.show_code(c.c),LINK,c.c]),Color("1f8a4c")); small(top,T("કોપી","कॉपी"),func(): DisplayServer.clipboard_set(Social.show_code(c.c)); pg.note(T("કોડ કોપી થયો","कोड कॉपी हुआ"))); small(top,T("વધુ","और"),clan_more)
	if nm=="" and Social.now()-int(c.get("at",0))>20: pg.text(v,T("આ કોડ નો ક્લાન હજી મળ્યો નથી. કોડ તપાસો, અને ક્લાન નો કોઈ જણ ગેમ ખોલે એટલે દેખાશે.","इस कोड का क्लान अभी नहीं मिला। कोड देखो, क्लान का कोई गेम खोले तो दिखेगा।"),20,UI.WHITE,1)
	var tot=m.soc.clan_xp(); var ch=Social.CHEST; var w=hrow(v,14); pg.text(w,T("આ અઠવાડિયે %d XP","इस हफ़्ते %d XP")%tot,22,UI.WHITE,0,false); w.add_child(pg.bar(clampf(float(tot)/ch[2][0],0,1),0,UI.AMB,14)); for q in ch: pg.text(w,("%d ✓" if tot>=q[0] else "%d")%q[0],19,UI.AMB if tot>=q[0] else Color(1,1,1,.6),0,false)
	if str(c.get("nt",""))!="": pg.text(v,str(c.nt),20,Color(1,.86,.6),1)
	var h2=hrow(v,22); h2.size_flags_vertical=Control.SIZE_EXPAND_FILL; var L=pg.scroll(col(h2,.9)); L.add_theme_constant_override("separation",6); var i=0
	for x in m.soc.members():
		i+=1; var me=x.u==Cfg.d.uid; var s=strip(L,Color(UI.TEAL,.55) if me else Color(1,1,1,.07)); pg.text(s,"%d. %s"%[i,x.n],21,UI.WHITE,0,false).size_flags_horizontal=Control.SIZE_EXPAND_FILL; if x.u==c.own: pg.text(s,T("મુખી","मुखिया"),16,UI.AMB,0,false)
		pg.text(s,"%d XP"%Social.wk(x),20,UI.AMB,0,false); if not me: pg.text(s,ago(int(x.at)),16,Color(1,1,1,.6),0,false); small(s,"⋯",member.bind(x),Color(1,1,1,.12),18)
	var R=col(h2,1.1); var f=hrow(R,8); var t=pg.edit("",80,func(_t): pass); t.placeholder_text=T("મેસેજ લખો","मैसेज लिखो"); t.size_flags_horizontal=Control.SIZE_EXPAND_FILL; f.add_child(t); var go=func(): var z=t.text; t.text=""; t.release_focus(); m.soc.clan_say(z)
	small(f,T("મોકલો","भेजो"),go,UI.TEAL,22); t.text_submitted.connect(func(_z): go.call()); var qk=HFlowContainer.new(); qk.add_theme_constant_override("h_separation",6); R.add_child(qk); for z in quick(): small(qk,z,func(): m.soc.clan_say(z),Color(1,1,1,.10),17)
	small(qk,T("રૂમ ખોલી બોલાવો","रूम खोलकर बुलाओ"),func(): live=""; m.make_room(); m.soc.clan_say(m.room.code,"room"),UI.RED,17); var B=pg.scroll(R); B.add_theme_constant_override("separation",5); var C=m.soc.chat(); C.reverse()
	if C.is_empty(): pg.text(B,T("હજી કોઈ મેસેજ નથી","अभी कोई मैसेज नहीं"),20,Color(1,1,1,.6),1)
	for x in C: line(B,x,x.u==Cfg.d.uid)
func quick()->Array: return [T("આવો રમવા!","आओ खेलने!"),T("૧૦ મિનિટ માં આવું","10 मिनट में आता हूँ"),T("આજે સાંજે?","आज शाम?"),T("જોરદાર!","ज़बरदस्त!")]
func line(B:Control,x:Dictionary,me:=false):
	var s=strip(B,Color(UI.TEAL,.35) if me else Color(1,1,1,.07)); var a=pg.text(s,"%s:  %s"%[x.n,x.t if x.k!="room" else T("રૂમ %s","रूम %s")%x.t],20,UI.WHITE); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if x.k=="room" and not me and Social.now()-int(x.a)<2700: small(s,T("જોડાઓ","जुड़ो"),func(): live=""; m.linked(x.t),UI.RED,18)
	pg.text(s,ago(int(x.a)),15,Color(1,1,1,.55),0,false)
func join(t:String):
	var r=m.soc.clan_join(t)
	if r!="": pg.note(r)
	else: hub(0)
func clan_more():
	var S=Social.S(); var c=S.clan; var v=page(c.get("n","ક્લાન"),func(): hub(0)); pg.sp(v); var g=pg.grid(v,2)
	if c.get("own","")==Cfg.d.uid and Cfg.d.key!="":
		var a=VBoxContainer.new(); g.add_child(a); a.size_flags_horizontal=Control.SIZE_EXPAND_FILL; pg.text(a,T("નોટિસ (બધા ને દેખાશે)","नोटिस (सबको दिखेगा)"),21); var e=pg.edit(str(c.get("nt","")),90,func(_t): pass); a.add_child(e); small(a,T("નોટિસ સાચવો","नोटिस सेव करो"),func(): m.soc.clan_edit({"nt":Social.cut(e.text,90)}); pg.note(T("સચવાઈ ગયું","सेव हुआ")),UI.TEAL)
		g.add_child(pg.card(T("લોગો બદલો","लोगो बदलो"),T("તમારો અત્યાર નો લોગો ક્લાન ને આપો","अपना अभी का लोगो क्लान को दो"),"shirt",func(): m.soc.clan_edit({"e":Cfg.d.emb}); hub(0),110))
	var t=[Cfg.d.uid]; g.add_child(pg.card(T("દુનિયા ની યાદી માં ક્લાન","दुनिया की सूची में क्लान"),T("ચાલુ","चालू") if S.topclan else T("બંધ","बंद"),"table",func(): S.topclan=not S.topclan; m.soc.touch("top"); Cfg.save(); clan_more(),110)); g.add_child(pg.card(T("ક્લાન છોડો","क्लान छोड़ो"),T("તમારા મેસેજ પણ કાઢી નાખશે","आपके मैसेज भी हटा देगा"),"lock",func(): sure(T("ક્લાન છોડવો છે?","क्लान छोड़ना है?"),func(): m.soc.clan_leave(); hub(0),clan_more),110)); pg.sp(v)
func sure(q:String,yes:Callable,no:Callable): var v=page(q,no); pg.sp(v); var h=hrow(v,20); h.alignment=BoxContainer.ALIGNMENT_CENTER; small(h,T("હા","हाँ"),yes,UI.RED,30).custom_minimum_size=Vector2(220,70); small(h,T("ના","नहीं"),no,Color(1,1,1,.12),30).custom_minimum_size=Vector2(220,70); pg.sp(v)
func member(x:Dictionary):
	var S=Social.S(); var c=S.clan; var v=page(x.n,func(): hub(0)); pg.sp(v); pg.text(v,"%s %d    %s %d    %d XP"%[T("લેવલ","लेवल"),x.lv,pg.tier_name(tier(int(x.rp))),x.rp,Social.wk(x)],26,UI.WHITE,1); var g=pg.grid(v,2)
	if str(x.get("f",""))!="" and not S.fr.has(x.f): g.add_child(pg.card(T("મિત્ર બનાવો","दोस्त बनाओ"),"","hands",func(): var r=m.soc.add(x.f,x.n); pg.note(r if r!="" else T("વિનંતી મોકલી","अनुरोध भेजा")); hub(0),100))
	var mu=x.u in S.mute; g.add_child(pg.card(T("અવાજ બંધ કરો","चुप कराओ") if not mu else T("ફરી સાંભળો","फिर सुनो"),T("એના મેસેજ નહીં દેખાય","उसके मैसेज नहीं दिखेंगे"),"eye",func():
		if mu: S.mute.erase(x.u)
		else: S.mute.append(x.u)
		Cfg.save(); m.soc.sync(); hub(0),100))
	if c.get("own","")==Cfg.d.uid and Cfg.d.key!="": g.add_child(pg.card(T("ક્લાન માંથી કાઢો","क्लान से निकालो"),"","lock",func(): var o=c.get("out",[]).duplicate(); o.append(x.u); m.soc.clan_edit({"out":o}); hub(0),100))
	pg.sp(v)
static func tier(rp:int)->int:
	var o=0
	for i in Prog.TIERS.size(): if rp>=Prog.TIERS[i][1]: o=i
	return o
# ---------- friends
func friends(v:VBoxContainer):
	var S=Social.S(); S.unread=0; var h=hrow(v,26); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; var a=col(h); var b=col(h)
	pg.text(a,T("તમારો મિત્ર કોડ","आपका दोस्त कोड"),20,Color(1,1,1,.7)); var r=hrow(a); pg.text(r,Social.show_code(S.fc),32,UI.AMB,0,false); small(r,"WhatsApp",func(): Phone.whatsapp(T("JK Volleyball માં મને મિત્ર બનાવો!\nકોડ: %s\n%s?f=%s","JK Volleyball में मुझे दोस्त बनाओ!\nकोड: %s\n%s?f=%s&l=hi")%[Social.show_code(S.fc),LINK,S.fc]),Color("1f8a4c")); small(r,T("કોપી","कॉपी"),func(): DisplayServer.clipboard_set(Social.show_code(S.fc)); pg.note(T("કોડ કોપી થયો","कोड कॉपी हुआ"))); small(r,T("નવો કોડ","नया कोड"),func(): sure(T("કોડ બદલવો છે? જૂનો કોડ બંધ થઈ જશે.","कोड बदलना है? पुराना कोड बंद हो जाएगा।"),func(): m.soc.new_fc(); hub(1),func(): hub(1)))
	var f=hrow(a); var e=pg.edit("",14,func(_t): pass); e.placeholder_text=T("મિત્ર નો કોડ","दोस्त का कोड"); e.size_flags_horizontal=Control.SIZE_EXPAND_FILL; f.add_child(e); small(f,T("પેસ્ટ","पेस्ट"),func(): var k=Social.fix(DisplayServer.clipboard_get()); e.text=Social.show_code(k) if k!="" else ""); small(f,T("ઉમેરો","जोड़ो"),func(): var q=m.soc.add(e.text); e.text=""; e.release_focus(); pg.note(q if q!="" else T("વિનંતી મોકલી","अनुरोध भेजा")); hub(1),UI.TEAL)
	var L=pg.scroll(a); L.add_theme_constant_override("separation",6)
	for q in S.req.duplicate(): var s=strip(L,Color(UI.AMB,.28)); pg.text(s,T("%s મિત્ર બનવા માગે છે","%s दोस्त बनना चाहता है")%q.n,20).size_flags_horizontal=Control.SIZE_EXPAND_FILL; small(s,T("હા","हाँ"),func(): m.soc.add(q.f); hub(1),UI.TEAL,18); small(s,T("ના","नहीं"),func(): m.soc.drop(q.f); hub(1),Color(1,1,1,.12),18); small(s,T("બ્લોક","ब्लॉक"),func(): m.soc.drop(q.f,true); hub(1),UI.RED,18)
	for k in S.fr:
		var x=S.fr[k]; var s=strip(L); pg.text(s,(x.n if x.n!="" else Social.show_code(k))+("" if x.get("ok",false) else T("  (રાહ જુએ છે)","  (इंतज़ार)")),21,UI.WHITE,0,false).size_flags_horizontal=Control.SIZE_EXPAND_FILL; small(s,T("રૂમ માં બોલાવો","रूम में बुलाओ"),func(): live=""; m.make_room(); m.soc.send(k,"room",m.room.code); pg.note(T("બોલાવ્યા","बुलाया")),UI.RED,18); small(s,T("મેસેજ","मैसेज"),write.bind(k),UI.TEAL,18)
	for k in Prog.P().friends: # people we have already played a room with
		var x=Prog.P().friends[k]; var c=str(x.get("fc","")); if c=="" or c==S.fc or S.fr.has(c) or S.req.any(func(q): return q.f==c): continue
		var s=strip(L,Color(1,1,1,.04)); pg.text(s,T("%s  (સાથે રમ્યા)","%s  (साथ खेले)")%x.n,20,Color(1,1,1,.8),0,false).size_flags_horizontal=Control.SIZE_EXPAND_FILL; small(s,T("મિત્ર બનાવો","दोस्त बनाओ"),func(): m.soc.add(c,x.n); pg.note(T("વિનંતી મોકલી","अनुरोध भेजा")); hub(1),UI.TEAL,18)
	if S.fr.is_empty(): pg.text(L,T("હજી કોઈ મિત્ર નથી. કોડ આપો કે લો.","अभी कोई दोस्त नहीं। कोड दो या लो।"),20,Color(1,1,1,.6),1)
	pg.text(b,T("આવેલા મેસેજ","आए हुए मैसेज"),22,UI.AMB); var B=pg.scroll(b); B.add_theme_constant_override("separation",5)
	if S["in"].is_empty(): pg.text(B,T("હજી કોઈ મેસેજ નથી. ગેમ બંધ હોય તો પણ સૂચના આવે છે, લગભગ ૧૫ મિનિટ માં (ફોન બેટરી બચાવતો હોય તો વધુ).","अभी कोई मैसेज नहीं। गेम बंद हो तब भी सूचना आती है, लगभग 15 मिनट में (फ़ोन बैटरी बचा रहा हो तो ज़्यादा)।"),19,Color(1,1,1,.6),1)
	for x in S["in"]: line(B,x)
	Cfg.save()
func write(k:String):
	var S=Social.S(); var x=S.fr[k]; var v=page(x.n if x.n!="" else Social.show_code(k),func(): hub(1)); var f=hrow(v); var e=pg.edit("",80,func(_t): pass); e.placeholder_text=T("મેસેજ લખો","मैसेज लिखो"); e.size_flags_horizontal=Control.SIZE_EXPAND_FILL; f.add_child(e); var go=func(t): if t.strip_edges()!="": m.soc.send(k,"msg",t); pg.note(T("મોકલ્યો","भेजा")); hub(1)
	small(f,T("મોકલો","भेजो"),func(): go.call(e.text),UI.TEAL,24); e.text_submitted.connect(go); var q=HFlowContainer.new(); q.add_theme_constant_override("h_separation",8); v.add_child(q); for z in quick(): small(q,z,func(): go.call(z))
	pg.sp(v); var h=hrow(v,16); h.alignment=BoxContainer.ALIGNMENT_CENTER; small(h,T("મિત્ર માંથી કાઢો","दोस्ती हटाओ"),func(): m.soc.drop(k); hub(1)); small(h,T("બ્લોક કરો","ब्लॉक करो"),func(): m.soc.drop(k,true); hub(1),UI.RED)
func ask_in():
	# from the room: who should come?
	var R=m.room; if R==null: return
	var v=page(T("મિત્ર ને બોલાવો","दोस्त को बुलाओ"),pg.lobby,"ask"); if not m.soc.ready_me(): intro(v); return
	var S=Social.S(); var g=pg.grid(pg.scroll(v),2)
	if S.clan.has("n"): g.add_child(pg.card(S.clan.n,T("આખા ક્લાન ને બોલાવો","पूरे क्लान को बुलाओ"),"cup",func(): m.soc.clan_say(R.code,"room"); pg.note(T("બોલાવ્યા","बुलाया")),92,"",Color(UI.AMB,.22)))
	for k in S.fr: var x=S.fr[k]; g.add_child(pg.card(x.n if x.n!="" else Social.show_code(k),T("રૂમ %s માં બોલાવો","रूम %s में बुलाओ")%R.code,"hands",func(): m.soc.send(k,"room",R.code); pg.note(T("બોલાવ્યા","बुलाया")),92))
	if S.fr.is_empty() and not S.clan.has("n"): pg.text(g,T("પહેલાં 'ક્લાન અને મિત્રો' માં મિત્ર ઉમેરો.","पहले 'क्लान और दोस्त' में दोस्त जोड़ो।"),22)
func called(n:String,code:String):
	# somebody opened a room and wants us
	if not m.state in ["home","page","setup","team","ask"]: return
	var p=UI.panel(Color(.05,.13,.17,.97),20,18); m.ui.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); p.grow_horizontal=Control.GROW_DIRECTION_BOTH; p.offset_top=18; var h=hrow(p,16); pg.text(h,T("%s રૂમ માં બોલાવે છે","%s रूम में बुला रहा है")%n,25,UI.WHITE,0,false); small(h,T("જોડાઓ","जुड़ो"),func(): p.queue_free(); live=""; m.linked(code),UI.RED,24); small(h,T("પછી","बाद में"),p.queue_free); m.sfx.cr("dhol_hit",-8); get_tree().create_timer(25.0).timeout.connect(func(): if is_instance_valid(p): p.queue_free())
# ---------- the world
func world(v:VBoxContainer):
	var S=Social.S(); m.soc.load_top(); var D=m.soc.top_d
	if not S.top:
		var s=strip(v,Color(UI.AMB,.20)); var a=col(s); pg.text(a,T("તમારું નામ આખી દુનિયા ની યાદી માં મૂકવું છે?","अपना नाम पूरी दुनिया की सूची में डालना है?"),22); pg.text(a,T("બધા ને ઉપનામ, રેન્ક, લેવલ અને XP દેખાશે. સાચું આખું નામ, નંબર કે સરનામું ન લખો. ગમે ત્યારે કાઢી શકો.","सबको उपनाम, रैंक, लेवल और XP दिखेगा। असली पूरा नाम, नंबर या पता मत लिखो। कभी भी हटा सकते हो।"),17,Color(1,1,1,.75)); var e=pg.edit(str(Cfg.d.nick),12,func(t): Cfg.d.nick=t.strip_edges()); e.placeholder_text=T("ઉપનામ","उपनाम"); s.add_child(e)
		small(s,T("મારું નામ મૂકો","मेरा नाम डालो"),func():
			if str(Cfg.d.nick).length()<2: pg.note(T("ઉપનામ લખો","उपनाम लिखो")); return
			e.release_focus(); e.text=""; pg.note(T("થોડી વાર...","थोड़ी देर...")); m.soc.make_me(func(): m.soc.set_top(true); if live=="hub": hub(2)),UI.RED,21)
	pg.tabs(v,[T("રેન્ક","रैंक"),T("આ અઠવાડિયું","यह हफ़्ता"),T("ક્લાન","क्लान")],sub,func(i): sub=i; hub(2),19)
	if D.is_empty(): pg.text(v,T("યાદી આવે છે...","सूची आ रही है...") if m.soc.top_busy else T("યાદી ન મળી. ઇન્ટરનેટ તપાસો.","सूची नहीं मिली। इंटरनेट देखो।"),22,Color(1,1,1,.7),1); pg.sp(v); return
	var L=pg.scroll(v); L.add_theme_constant_override("separation",5); var A=D.get(["top","best","clans"][sub],[]); var i=0; var mine=Cfg.d.uid; var cid=Social.sha("jkvb-w1"+S.clan.c).slice(0,6).hex_encode() if S.clan.has("c") else "-"; var seen=false
	for x in A:
		i+=1; if not x is Array or x.size()<4: continue
		var me=x[0]==mine or x[0]==cid; seen=seen or me; var s=strip(L,Color(UI.TEAL,.6) if me else Color(1,1,1,.07)); pg.text(s,str(i),22,UI.AMB if i<4 else Color(1,1,1,.7),0,false).custom_minimum_size=Vector2(46,0); pg.text(s,str(x[1]).substr(0,16),22,UI.WHITE,0,false).size_flags_horizontal=Control.SIZE_EXPAND_FILL
		if sub==2: pg.text(s,T("%d જણ","%d लोग")%int(x[3]),18,Color(1,1,1,.65),0,false); pg.text(s,"%d XP"%int(x[2]),22,UI.AMB,0,false)
		else: pg.text(s,str(x[5]).substr(0,16),17,Color(1,1,1,.6),0,false); pg.text(s,"%s %d"%[T("લેવલ","लेवल"),int(x[3])],18,Color(1,1,1,.65),0,false); pg.text(s,"%s %d"%[pg.tier_name(tier(int(x[2]))),int(x[2])] if sub==0 else "%d XP"%int(x[4]),22,UI.AMB,0,false)
	if A.is_empty(): pg.text(L,T("હજી કોઈ નથી. પહેલું નામ તમારું!","अभी कोई नहीं। पहला नाम आपका!"),24,Color(1,1,1,.7),1)
	var f=hrow(v,16); f.alignment=BoxContainer.ALIGNMENT_CENTER; pg.text(f,T("કુલ %d ખેલાડી. યાદી %s બની. દિવસ માં ઘણી વાર નવી બને છે.","कुल %d खिलाड़ी। सूची %s बनी। दिन में कई बार नई बनती है।")%[int(D.get("count",0)),ago(int(D.get("at",0)))],17,Color(1,1,1,.6),0,false)
	if S.top: if not seen and sub<2: pg.text(f,T("તમારું નામ આવતી યાદી માં આવશે","आपका नाम अगली सूची में आएगा"),17,UI.AMB,0,false)
	if S.top: small(f,T("મારું નામ કાઢો","मेरा नाम हटाओ"),func(): m.soc.set_top(false); pg.note(T("થોડા કલાક માં યાદી માંથી નીકળી જશે","कुछ घंटों में सूची से निकल जाएगा")); hub(2),Color(1,1,1,.12),17)
# ---------- the other JK games
func games(v:VBoxContainer):
	pg.text(v,T("બીજી JK ગેમ પણ રમો છો? અહીં એનું ઇનામ મળે.","दूसरी JK गेम भी खेलते हो? यहाँ उसका इनाम मिलता है।"),22,Color(1,1,1,.8),1); m.soc.other=Phone.others() if Phone.ok() else m.soc.other; var h=hrow(v,16); h.size_flags_vertical=Control.SIZE_EXPAND_FILL; var sum=Prog.level(); var g=Prog.P().jkg
	for p in Social.JKG:
		var J=Social.JKG[p]; var o={}; for x in m.soc.other: if x is Dictionary and x.get("pkg","")==p: o=x
		var on=o.get("on",false); var P=PanelContainer.new(); P.size_flags_horizontal=Control.SIZE_EXPAND_FILL; P.add_theme_stylebox_override("panel",UI.sb(Color(UI.TEAL,.35) if on else Color(1,1,1,.06),18,18)); h.add_child(P); var a=VBoxContainer.new(); a.add_theme_constant_override("separation",10); P.add_child(a); pg.text(a,J[0],27,UI.WHITE,1); pg.text(a,T("ફોન માં છે","फ़ोन में है") if on else T("ફોન માં નથી","फ़ोन में नहीं है"),19,UI.AMB if on else Color(1,1,1,.6),1); var k=J[1].split("_")[0]; var A={"ball":Style.BALL,"kit":Style.KIT,"trail":Style.TRAIL}[k]; var sw=Pages.Swatch.new(); sw.kind=k; sw.d=A.filter(func(q): return str(q[-1])==J[1])[0]; sw.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; a.add_child(sw)
		pg.text(a,T("%s + 200 સિક્કા","%s + 200 सिक्के")%T(J[2],J[3]),19,UI.WHITE,1); var c=o.get("card",{}); if c is Dictionary and int(c.get("level",0))>0: sum+=int(c.level); pg.text(a,"%s %d"%[T("ત્યાં નું લેવલ","वहाँ का लेवल"),int(c.level)],20,UI.AMB,1)
		pg.sp(a); if p in g: pg.text(a,T("ઇનામ મળી ગયું","इनाम मिल गया"),20,UI.AMB,1)
		elif on: small(a,T("ઇનામ લો","इनाम लो"),func(): if m.soc.gift(p): m.sfx.cr("dhol_hit",-4); pg.note(T("ડિઝાઇન માં ખૂલી ગયું","डिज़ाइन में खुल गया")); hub(3),UI.RED,24)
		else: small(a,T("JK Store માં જુઓ","JK Store में देखो"),func(): if OS.shell_open("jkstore://app?id="+p)!=OK: OS.shell_open("https://jaytailor9395.github.io/app/"+p+"/"),Color(1,1,1,.12),20)
	pg.text(v,T("બધી JK ગેમ નું ભેગું લેવલ: %d","सारी JK गेम का कुल लेवल: %d")%sum,24,UI.AMB,1)
# ---------- what changed: new versions and patches are two different lists
var hback:=Callable()
func history(i:=0,back:=Callable()):
	if back.is_valid(): hback=back
	var v=page(T("અપડેટ અને પેચ","अपडेट और पैच"),hback if hback.is_valid() else m.home); if hist.is_empty(): var f=FileAccess.open("res://res/history.json",FileAccess.READ); var j=JSON.parse_string(f.get_as_text()) if f else null; hist=j if j is Dictionary else {"updates":[],"patches":[]}
	pg.tabs(v,[T("અપડેટ (નવા વર્ઝન)","अपडेट (नए वर्ज़न)"),T("પેચ (નાના સુધારા)","पैच (छोटे सुधार)")],i,func(k): history(k)); pg.text(v,T("નવું વર્ઝન JK Store માંથી આવે અને નંબર બદલાય.","नया वर्ज़न JK Store से आता है और नंबर बदलता है।") if i==0 else T("પેચ ગેમ ખૂલતા જ જાતે આવે, નંબર એ જ રહે.","पैच गेम खुलते ही खुद आता है, नंबर वही रहता है।"),19,Color(1,1,1,.65),1); var L=pg.scroll(v); var A=hist.get("updates" if i==0 else "patches",[]); var now_c=Gate.code(); var now_p=Gate.patch()
	if A.is_empty(): pg.text(L,T("હજી કોઈ પેચ નથી આવ્યો.","अभी कोई पैच नहीं आया।"),24,Color(1,1,1,.7),1)
	for x in A:
		if not x is Dictionary: continue
		var here=int(x.get("code",0))==now_c and (i==0 or int(x.get("n",0))==now_p); var P=PanelContainer.new(); P.add_theme_stylebox_override("panel",UI.sb(Color(UI.TEAL,.42) if here else Color(1,1,1,.07),14,18)); L.add_child(P); var a=VBoxContainer.new(); P.add_child(a); var h=hrow(a,16); pg.text(h,str(x.get("v","")) if i==0 else "%s  %s"%[x.get("v",""),T("પેચ %d","पैच %d")%int(x.get("n",0))],26,UI.AMB,0,false).size_flags_horizontal=Control.SIZE_EXPAND_FILL; if here: pg.text(h,T("ફોન માં આ જ છે","फ़ोन में यही है"),18,UI.WHITE,0,false)
		pg.text(h,str(x.get("date","")),18,Color(1,1,1,.6),0,false); var N=x.get(Txt.lang,x.get("gu",[])); if N is Array: for q in N: pg.text(a,"•  "+str(q),20,Color(1,1,1,.9))
	if not hist_net: hist_net=true; var g:Gate=m.guard; g.fetch((OS.get_environment("GATE") if OS.has_environment("GATE") else Gate.RAW)+Gate.PKG+"/history.json",func(j): if j.get("updates") is Array and j.get("patches") is Array: hist=j; if m.state=="page" and is_instance_valid(v): history(i))
func whats_new():
	# once after a patch or a new version came
	var c=Gate.code(); var n=Gate.patch(); var w=int(Cfg.d.get("pat",0)); var k=c*1000+n
	if w!=0 and k>w: pg.note((T("પેચ %d લાગી ગયો: ","पैच %d लग गया: ")%n if w/1000==c else T("નવું વર્ઝન: ","नया वर्ज़न: "))+Gate.ver())
	if w!=k: Cfg.d["pat"]=k; Cfg.save()

# ---------- rules and privacy, in plain words
const RULES=[["આ ગેમ મફત છે. સિક્કા ફક્ત ગેમ ના છે, સાચા પૈસા નું કંઈ નથી.","यह गेम मुफ़्त है। सिक्के सिर्फ़ गेम के हैं, असली पैसे का कुछ नहीं।"],["રૂમ, ક્લાન અને મેસેજ માં સારું વર્તન રાખો. ગાળ, ધમકી કે કોઈ ની અંગત વાત ન લખો.","रूम, क्लान और मैसेज में अच्छा बर्ताव रखो। गाली, धमकी या किसी की निजी बात मत लिखो।"],["ખરાબ નામ દુનિયા ની યાદી માંથી કાઢી નાખવા માં આવે છે.","बुरे नाम दुनिया की सूची से हटा दिए जाते हैं।"],["કોઈ હેરાન કરે તો 'બ્લોક' કે 'અવાજ બંધ કરો' દબાવો.","कोई परेशान करे तो 'ब्लॉक' या 'चुप कराओ' दबाओ।"],["ઓનલાઇન માટે મફત ના જાહેર સર્વર વપરાય છે. એ ક્યારેક બંધ હોઈ શકે. ફોન સામે ની રમત ઇન્ટરનેટ વગર પણ ચાલે છે.","ऑनलाइन के लिए मुफ़्त के पब्लिक सर्वर इस्तेमाल होते हैं। वे कभी बंद हो सकते हैं। कंप्यूटर के साथ खेल बिना इंटरनेट भी चलता है।"],["ગેમ બદલી ને કે પોતાના નામે બીજે મૂકવી નહીં.","गेम बदलकर या अपने नाम से कहीं और मत डालो।"]]
const PRIV=[["તમારી રમત, નામ, જન્મદિવસ, ફોટો, રીપ્લે અને રેકોર્ડ કરેલો અવાજ આ ફોન માં જ રહે છે. ખાતું, ફોન નંબર કે ઇમેઇલ માગતા નથી.","आपका खेल, नाम, जन्मदिन, फ़ोटो, रीप्ले और रिकॉर्ड की हुई आवाज़ इसी फ़ोन में रहते हैं। खाता, फ़ोन नंबर या ईमेल नहीं माँगते।"],["રૂમ, ક્લાન અને મિત્ર ના મેસેજ જાહેર સર્વર પર થી તાળા માં બંધ થઈ ને જાય છે. ખોલવા માટે તમારો કોડ જોઈએ, એટલે કોડ ફક્ત ઓળખીતા ને આપો.","रूम, क्लान और दोस्त के मैसेज पब्लिक सर्वर से ताले में बंद होकर जाते हैं। खोलने के लिए आपका कोड चाहिए, इसलिए कोड सिर्फ़ जान-पहचान वालों को दो।"],["દુનિયા ની યાદી માં નામ તમે કહો તો જ જાય છે: ઉપનામ, રેન્ક, લેવલ, XP, મેચ ની ગણતરી અને ક્લાન નું નામ. એ બધા ને દેખાય છે. કાઢો એટલે થોડા કલાક માં નીકળી જાય છે.","दुनिया की सूची में नाम आप कहो तभी जाता है: उपनाम, रैंक, लेवल, XP, मैच की गिनती और क्लान का नाम। यह सबको दिखता है। हटाओ तो कुछ घंटों में निकल जाता है।"],["માઈક ફક્ત રૂમ માં તમે ચાલુ કરો ત્યારે ચાલે છે. અવાજ ક્યાંય સાચવતા નથી.","माइक सिर्फ़ रूम में आप चालू करो तभी चलता है। आवाज़ कहीं सेव नहीं होती।"],["ગેમ ખૂલે ત્યારે સુરત નું હવામાન, નવો પેચ અને નવું વર્ઝન તપાસવા ઇન્ટરનેટ વાપરે છે. એ સર્વર ને બીજી વેબસાઇટ ની જેમ તમારું IP દેખાય છે.","गेम खुलते समय सूरत का मौसम, नया पैच और नया वर्ज़न देखने को इंटरनेट लेता है। उन सर्वर को बाकी वेबसाइट की तरह आपका IP दिखता है।"],["મેદાન માં સ્પોન્સર ના બોર્ડ, ઝંડા અને બેનર દેખાય છે. એ GitHub પર ની એક યાદી માંથી આવે છે. રમત વચ્ચે જાહેરાત ચાલતી નથી, અને તમારી કોઈ માહિતી સ્પોન્સર ને જતી નથી. સ્પોન્સર ના બોર્ડ પર અડો તો જ એની વેબસાઇટ ખૂલે.","मैदान में स्पॉन्सर के बोर्ड, झंडे और बैनर दिखते हैं। वे GitHub की एक सूची से आते हैं। खेल के बीच विज्ञापन नहीं चलता, और आपकी कोई जानकारी स्पॉन्सर को नहीं जाती। स्पॉन्सर का बोर्ड छुओ तभी उसकी वेबसाइट खुलती है।"],["JK Store અને બીજી JK ગેમ આ જ ફોન માં તમારું લેવલ અને છેલ્લી મેચ વાંચી શકે છે.","JK Store और दूसरी JK गेम इसी फ़ोन में आपका लेवल और पिछले मैच पढ़ सकते हैं।"]]
func legal(i:=0,back:=Callable()):
	if back.is_valid(): hback=back
	var v=page(T("નિયમો અને પ્રાઇવસી","नियम और प्राइवेसी"),hback if hback.is_valid() else m.home); pg.tabs(v,[T("નિયમો","नियम"),T("પ્રાઇવસી","प्राइवेसी")],i,func(k): legal(k)); var L=pg.scroll(v)
	for q in (RULES if i==0 else PRIV): pg.text(L,"•  "+T(q[0],q[1]),22,Color(1,1,1,.92))
