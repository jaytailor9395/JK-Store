extends SceneTree
# Two copies meet through a broker: clan, friends, messages, invitation, world list. args: a|b  (MQ=ws://127.0.0.1:9001/mqtt)
var m; var fr:=0; var w; var st:=0; var t0:=0; var log_:={}
const F="/tmp/soc_a.json"
func _init(): w=OS.get_cmdline_user_args()[0]; t0=Time.get_ticks_msec()
func el()->float: return (Time.get_ticks_msec()-t0)/1000.0
func ok(k:String,v:bool): if v and not log_.has(k): log_[k]=1; print("%s %.1f ok %s"%[w,el(),k])
func _process(_d):
	fr+=1
	if fr==1:
		Cfg.load_(); Cfg.d.tut=1; m=load("res://src/main.tscn").instantiate(); root.add_child(m); return false
	if m.state=="load": return false
	var S=Social.S(); var s=m.soc
	if st==0:
		st=1; Cfg.d.nick="Asli" if w=="a" else "Montu"; Prog.P().xp=900; Prog.P().rp=350; Prog.P().life={"play":20,"win":12}; Prog.wxp(500 if w=="a" else 450); s.make_me(func(): st=2; print(w," uid ",Cfg.d.uid," key ms ",Time.get_ticks_msec()-t0))
	if st==2:
		if w=="a": s.clan_new("ગોવિંદ પાર્ક"); s.set_top(true); var f=FileAccess.open(F,FileAccess.WRITE); f.store_string(JSON.stringify({"c":S.clan.c,"f":S.fc})); f.close(); st=3
		elif FileAccess.file_exists(F): var j=JSON.parse_string(FileAccess.get_file_as_string(F)); print("b join '",s.clan_join(j.c),"' add '",s.add(j.f),"'"); s.set_top(true); st=3
	if st==3:
		ok("clan name "+str(S.clan.get("n","")),S.clan.get("n","")!=""); ok("members 2",s.members().size()==2)
		if w=="a":
			if S.req.size(): ok("request from "+S.req[0].n,true); print("a accept '",s.add(S.req[0].f),"'"); s.clan_say("આવો રમવા!"); s.clan_edit({"nt":"આજે સાંજે ૬ વાગે"}); s.send(S.fr.keys()[0],"room","ABCDE"); s.send(S.fr.keys()[0],"msg","ક્યાં છો?"); st=4
		else:
			if S.fr.size() and S.fr.values()[0].get("ok",false): ok("friend accepted "+S.fr.values()[0].n,true); s.send(S.fr.keys()[0],"msg","૧૦ મિનિટ માં"); s.clan_say("જોરદાર!"); st=4
	if st==4:
		ok("chat %d"%s.chat().size(),s.chat().size()==2); ok("notice",S.clan.get("nt","")!=""); ok("chest coins",s.chests().size()>0)
		for x in S["in"]: ok("inbox %s %s"%[x.k,x.t],true)
	if el()>(22.0 if w=="b" else 24.0): print(w," end xp ",s.clan_xp()," in ",S["in"].size()," out ",S.out.size()," unread ",s.unread()," seen ",S.seen.size()); Cfg.save(); quit()
	return false
