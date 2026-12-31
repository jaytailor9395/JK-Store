class_name Say extends Node
# Who says what: the umpire, the man (or woman) with the microphone, coaches, players and the crowd, in six ways of speaking
const ST=["gu","su","ka","ad","hi","en"]; const NAMES=[["સાદી ગુજરાતી","सादी गुजराती"],["સુરતી","सूरती"],["કાઠિયાવાડી","काठियावाड़ी"],["આદિવાસી","आदिवासी"],["હિન્દી","हिन्दी"],["અંગ્રેજી","अंग्रेज़ी"]]
const CM=["hi","rally","kill","kill","block","ace","dig","us","them","eq","tout","sub","rev","rvok","rvno","rvno","end","net","foot","last"]; const VAR={"hi":2,"rally":2,"kill":4,"block":2,"ace":2,"dig":2,"us":2,"them":2,"end":2,"last":1}
static var L:={}; static var cache:={}; static var order:=[]
var sfx:Sfx; var ump:AudioStreamPlayer; var q:=[]; var gap:=0.0; var cap:=""; var cap_who:=""; var cap_t:=0.0; var after:=Callable(); var last:={}
static func st()->String: var i=int(Cfg.d.get("vst",-1)); return ST[i] if i>=0 and i<6 else {"hi":"hi","en":"en"}.get(Txt.lang,"gu")
static func lg()->String: return {"hi":"hi","en":"en"}.get(st(),"gu")
static func tx(k:String,s:="")->String:
	if L.is_empty(): L=JSON.parse_string(FileAccess.get_file_as_string("res://res/say.json"))
	return str(L[st() if s=="" else s].get(k,""))
static func get_(p:String)->AudioStream: # loaded when first needed; the oldest ones are let go
	if cache.has(p): return cache[p]
	var f="res://snd/say/%s.ogg"%p; if not ResourceLoader.exists(f): return null
	var a=load(f); cache[p]=a; order.append(p)
	if order.size()>90: cache.erase(order.pop_front())
	return a
static func warm(keys:Array): # have these ready before they are needed
	for k in keys: get_(st()+"/"+k)
func _ready(): ump=AudioStreamPlayer.new(); ump.volume_db=-1.0; add_child(ump)
func _process(dt:float):
	cap_t-=dt
	if ump.playing: gap=.07
	elif q.size():
		gap-=dt
		if gap<=0.0:
			var a=get_(q.pop_front())
			if a: ump.stream=a; ump.play()
	elif after.is_valid(): var f=after; after=Callable(); f.call()
func busy()->bool: return ump.playing or q.size()>0
func hush(): q.clear(); ump.stop(); after=Callable(); cap_t=0.0
func show(who:String,t:String,d:=2.4): cap=t; cap_who=who; cap_t=d
# ---------- umpire
func umpire(keys:Array,text:="",then:=Callable()): # the pieces are spoken one after another, like a real score call
	if not sfx.on or not Cfg.d.get("umpv",true):
		if then.is_valid(): get_tree().create_timer(.5).timeout.connect(then)
		return
	q.append_array(keys); after=then; gap=0.0
	if text!="": show(Txt.p("અમ્પાયર","अंपायर"),text)
func call_(k:String,then:=Callable()): umpire([st()+"/u_"+k],tx("u_"+k),then)
static func team(k:String)->String: return "n/%s/t_%s"%[lg(),k]
func score(a:int,b:int,extra:=""): # serving side first
	var g=lg(); if maxi(a,b)>40: return
	var K=["n/%s/a%d"%[g,a]]; var t=""
	if a==b: K.append(st()+"/u_eq"); t="%d %s"%[a,tx("u_eq")]
	else: K.append("n/%s/b%d"%[g,b]); t="%d - %d"%[a,b]
	if extra!="": K.append(st()+"/u_"+extra); t+="   "+tx("u_"+extra)
	umpire(K,t)
# ---------- the microphone
func comm(k:String,force:=false,name:="")->bool:
	if not sfx.on or not Cfg.d.comm: return false
	var n=Time.get_ticks_msec()*.001
	if not force and (sfx.talk.playing or sfx.voice.playing or busy() or n-sfx.said<4.2): return false
	var v=k; var c=int(VAR.get(k,0))
	if c>0:
		var i=randi()%c
		if c>1 and last.get(k,-1)==i: i=(i+1)%c
		last[k]=i; v=k+str(i)
	var fem=int(Cfg.d.get("cwho",0))==1; var a=get_(st()+"/"+("f_" if fem else "c_")+v); if a==null: return false
	sfx.said=n; var pt=[.95,1.0,1.05][clampi(int(Cfg.d.commv),0,2)]; var x=get_("n/%s/%s_%s"%[lg(),"y" if fem else "x",name]) if name!="" else null; var t=tx("c_"+v)
	if x: # first the name, then what he did
		sfx.play_(sfx.talk,x,-2.0,pt); var p=sfx.talk; get_tree().create_timer(x.get_length()/pt*.80).timeout.connect(func(): if is_instance_valid(p) and sfx.on: sfx.play_(p,a,-2.0,pt)); t=name+"! "+t
	else: sfx.play_(sfx.talk,a,-2.0,pt)
	show(Txt.p("કોમેન્ટરી","कमेंट्री"),t,2.9); return true
func coach(c:int,i:int,db:=-1.0):
	if not sfx.on or (sfx.talk.playing or busy()) and not i in [0,1,6,7,8]: return
	var k="k%d_%d"%[c,i]; var a=get_(st()+"/"+k); if a: sfx.play_(sfx.talk,a,db,1.0); sfx.said=Time.get_ticks_msec()*.001; show(Txt.t("coach"),tx(k))
func player(k:String,p:Vector3,who:=0,db:=2.0)->float: # one of the players, from where he stands
	var a=get_(st()+"/"+(["p_","q_","r_","s_"][who%4]+k.substr(2) if k.begins_with("p_") else k)); if a==null: return 0.0
	sfx.play3(a,p+Vector3.UP*1.6,db,[1.0,1.0,1.0,1.0,1.03,.98][who%6]); return a.get_length()
func shout(n:String,db:=-7.0): var a=get_("n/%s/z_%s"%[lg(),n]); if a and sfx.on: sfx.play_(sfx.crowd[sfx.ci],a,db,randf_range(.97,1.05)); sfx.ci=(sfx.ci+1)%sfx.crowd.size()
func crowd(i:int,db:=-7.0): var a=get_(st()+"/w_%d"%i); if a and sfx.on: sfx.play_(sfx.crowd[sfx.ci],a,db,1.0); sfx.ci=(sfx.ci+1)%sfx.crowd.size()
