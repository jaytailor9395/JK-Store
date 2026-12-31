extends "res://tools/apptest.gd"
# opens every page once and saves a picture of each
var L=[]; var i=0; var at=0
func fake():
	var S=Social.S(); var n=Social.now(); Cfg.d.uid="aaaaaaaaaaaaaaaa"; Cfg.d.nick="JAY"; S.fc="AB3DEFGHJK"; m.soc.top_at=1e9; S.clan={"c":"QRSTUVWXYZ","own":"aaaaaaaaaaaaaaaa","n":"ગોવિંદ પાર્ક","nt":"આજે સાંજે ૬ વાગે બધા આવજો","e":Cfg.d.emb,"info":{},"iat":1}; Prog.wxp(640); S.cm={}; var i=0
	for q in ["JAY","Montu","Asli","Dhruv","Hiren","Neel","Krish"]: S.cm["aaaaaaaaaaaaaaaa" if i==0 else "b%015d"%i]={"u":"aaaaaaaaaaaaaaaa" if i==0 else "b%015d"%i,"n":q,"lv":3+i,"rp":120*i,"w":Prog.wkey(),"x":900-i*130,"at":n-i*4000,"f":"ZZZZZZZZZ%s"%"ABCDEFGH"[i]}; i+=1
	S.ct={"aaaaaaaaaaaaaaaa":{"n":"JAY","m":[{"i":"1","a":n-900,"k":"msg","t":"આવો રમવા!"}]},"b000000000000001":{"n":"Montu","m":[{"i":"2","a":n-700,"k":"msg","t":"૧૦ મિનિટ માં આવું"},{"i":"3","a":n-60,"k":"room","t":"H7KQ2"}]},"b000000000000002":{"n":"Asli","m":[{"i":"4","a":n-400,"k":"msg","t":"જોરદાર! આજે સાંજે બધા ભેગા થઈ ને રમીએ, સામે સનરાઇઝ વાળા ને લાવજો"}]}}
	S.fr={"MNPQRSTUVW":{"n":"Montu","u":"b1","ok":true,"at":n,"lv":5,"rp":400},"HJKLMNPQRS":{"n":"","u":"","ok":false,"at":0,"lv":1,"rp":0}}; S.req=[{"f":"ZZZZZZZZZZ","n":"Harshil","u":"b2","a":n}]; S["in"]=[{"f":"MNPQRSTUVW","n":"Montu","a":n-100,"k":"room","t":"H7KQ2"},{"f":"MNPQRSTUVW","n":"Montu","a":n-5000,"k":"msg","t":"કાલે મેચ છે?"}]; m.soc.other=[{"pkg":"com.jk.cricket","on":true},{"pkg":"com.jk.ludo","on":true,"card":{"level":7}},{"pkg":"com.jk.cargame","on":false}]
	var T=[]; for k in 12: T.append(["aaaaaaaaaaaaaaaa" if k==3 else "c%d"%k,["Montu","Rahul","સુરત નો વાઘ","JAY","Neel","Pratik","Sunny"][k%7],2600-k*170,30-k*2,900-k*60,["ગોવિંદ પાર્ક","","સનરાઇઝ"][k%3]])
	m.soc.top_d={"at":n-1500,"count":146,"top":T,"best":T,"clans":[["x","સનરાઇઝ",9200,8],[Social.sha("jkvb-w1"+S.clan.c).slice(0,6).hex_encode(),"ગોવિંદ પાર્ક",8100,7],["y","અમરોલી",4000,5]]}
func _init(): super(); limit=6000; fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if L.is_empty():
		Cfg.d.lang=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() else "gu"; Txt.lang=Cfg.d.lang
		Prog.P().xp=9000; Prog.P().coins=1240; Prog.P().rp=420
		var g=m.pg; L=[["home",m.home],["modes",g.modes],["setup",m.setup_screen],["mix",g.mix],["gp12",g.gp12],["cup",func(): g.cup("ko")],["lg",func(): Prog.new_cup("lg"); g.cup("lg")],["beat",g.beat],["drills",g.drills],["pass0",func(): g.jkpass(0)],["pass1",func(): g.jkpass(1)],["pass2",func(): g.jkpass(2)],["pass3",func(): g.jkpass(3)]]
		for k in 8: L.append(["lk%d"%k,func(): g.locker(k)])
		for k in 5: L.append(["st%d"%k,func(): g.stats(k)])
		for k in 5: L.append(["set%d"%k,func(): m.settings_screen(m.home,k)])
		L.append_array([["fb",func(): g.feedback(m.home)],["bday",func(): g.bday(m.home)],["room",g.room_page]])
		var C=g.club; var S=Social.S(); L.append_array([["intro",func(): C.hub(0)],["noclan",func(): fake(); S.clan={}; C.hub(0)],["clan",func(): fake(); C.hub(0)],["cmore",func(): C.clan_more()],["member",func(): C.member(S.cm.values()[1])],["friends",func(): C.hub(1)],["write",func(): C.write(S.fr.keys()[0])],["world",func(): C.hub(2)],["world1",func(): S.top=true; C.sub=1; C.hub(2)],["world2",func(): C.sub=2; C.hub(2)],["games",func(): C.hub(3)],["hist0",func(): C.history(0,m.home)],["hist1",func(): C.hist.patches=[{"v":"0.5.0","code":50,"n":1,"date":"2027-01-03","gu":["ઉદાહરણ: નેટ પાસે નો અવાજ સુધાર્યો","બ્લોક નો સમય થોડો વધાર્યો"]}]; C.history(1)],["legal",func(): C.legal(1,m.home)],["phone",func(): m.settings_screen(m.home,4)],["splash",func(): m.splash()],["called",func(): m.home(); C.called("Montu","ABCDE")],["maint",func(): m.guard.maint={"on":true,"until":"2027-12-05 18:00"}; m.guard.page()],["outside",func(): m.guard.maint={}; m.guard.outside=true; m.guard.page()]])
		var only=OS.get_cmdline_user_args().slice(1); if only.size(): L=L.filter(func(q): return q[0] in only)
		at=fr
	if fr<at: return
	if i>=L.size()*2: quit(); return
	if i%2==0: L[i/2][1].call(); at=fr+40
	else: save("pg_"+L[i/2][0]); at=fr+12
	i+=1
