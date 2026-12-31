class_name Prog
# Everything earned by playing: XP, level, coins, rank, season, daily tasks, records, trophies, history. All free, all on the phone.
const START={"xp":0,"coins":200,"rp":0,"streak":0,"seen":0.0,"cal":{"last":"","n":0},"day":{"d":"","q":{},"got":[],"ch":false},"week":{"w":"","q":{},"got":[]},"season":{"id":0,"xp":0,"got":[]},"rec":{},"tro":[],"life":{},"pl":{},"cup":{},"items":[],"friends":{},"refs":[],"bdone":"","wx":{"w":"","x":0},"jkg":[]}
const TIERS=[["bronze",0,"b0713a"],["silver",300,"aebac4"],["gold",700,"e6b325"],["platinum",1300,"57c7c2"],["diamond",2200,"7aa8ff"]]
static var skew:=0.0 # difference between the internet's clock and the phone's
static var net_ok:=false
static func P()->Dictionary:
	var p=Cfg.d.P
	for k in START:
		if not p.has(k): p[k]=START[k].duplicate(true) if START[k] is Dictionary or START[k] is Array else START[k]
	return p
static func now()->float: # India time in seconds; setting the phone's date back does not bring old rewards back
	var t=Time.get_unix_time_from_system()+skew+19800.0; var p=P(); p.seen=maxf(float(p.seen),t) if t<float(p.seen)+86400.0*400 else p.seen; return maxf(t,float(p.seen)-3600.0)
static func date()->Dictionary: return Time.get_datetime_dict_from_unix_time(int(now()))
static func dkey()->String: var d=date(); return "%04d-%02d-%02d"%[d.year,d.month,d.day]
static func wkey()->String: return str(int((now()/86400.0+3.0)/7.0))
static func wxp(add:=0)->int: # XP of this week
	var w=P().wx
	if str(w.w)!=wkey(): w.w=wkey(); w.x=0
	w.x=int(w.x)+add; return int(w.x)
static func weekend()->bool: return date().weekday in [0,6]
static func level(x:=-1)->int:
	var v=float(P().xp if x<0 else x); return int((1.0+sqrt(1.0+v/15.0))/2.0)
static func need(l:int)->int: return 60*l*(l-1) # XP at which level l starts
static func tier()->int:
	var o=0
	for i in TIERS.size():
		if int(P().rp)>=TIERS[i][1]: o=i
	return o
# ---------- season: one year, then its rewards are gone for good
const S_TIERS:=50; const S_STEP:=300
static func season()->Dictionary: # id 0 = before the first season
	var y=int(date().year); var id=y-2026; var d0=Time.get_unix_time_from_datetime_string("%04d-01-01T00:00:00"%y); var left=365-int((now()-d0)/86400.0)
	var s=P().season
	if int(s.id)!=id: s.id=id; s.xp=0; s.got=[]
	return {"id":id,"left":maxi(0,left),"tier":mini(S_TIERS,int(s.xp)/S_STEP),"xp":int(s.xp)}
static func s_reward(i:int)->Dictionary: # tier 1..50
	var y=season().id
	if i==10: return {"k":"item","v":"trail_s%d"%y}
	if i==25: return {"k":"item","v":"ball_s%d"%y}
	if i==40: return {"k":"item","v":"kit_s%d"%y}
	if i==50: return {"k":"coins","v":1000}
	return {"k":"coins","v":20+5*(i%5)+i}
static func s_claim()->Array: # hand over every tier that has been reached
	var o=[]; var s=season(); var g=P().season.got
	if s.id<1: return o
	for i in range(1,s.tier+1):
		if i in g or float(i) in g: continue
		g.append(i); var r=s_reward(i)
		if r.k=="coins": P().coins+=r.v
		else: P().items.append(r.v)
		o.append(r)
	return o
# ---------- daily and weekly tasks
const Q_DAY=[["play",1,30],["kill",6,40],["block",2,40],["ace",1,50],["dig",5,40],["win",1,50],["rally",10,40],["set",8,30],["perfect",8,40]]
const Q_WEEK=[["win",8,200],["kill",60,220],["block",20,220],["play",15,180],["ace",8,220],["dig",45,200]]
static func tasks(wk:bool)->Array: # the same three for everybody on that day
	var p=P(); var key=wkey() if wk else dkey(); var box=p.week if wk else p.day; var f="w" if wk else "d"
	if box[f]!=key: box[f]=key; box.q={}; box.got=[]; if not wk: box.ch=false
	var r=RandomNumberGenerator.new(); r.seed=hash(key+("w" if wk else "d")); var src=(Q_WEEK if wk else Q_DAY).duplicate(); var o=[]
	for i in 3: var q=src.pop_at(r.randi()%src.size()); o.append({"k":q[0],"n":q[1],"xp":q[2],"have":mini(int(box.q.get(q[0],0)),q[1]),"got":q[0] in box.got})
	return o
static func count(k:String,n:int):
	for wk in [false,true]:
		tasks(wk); var b=P().week if wk else P().day
		if k=="rally": b.q[k]=maxi(int(b.q.get(k,0)),n)
		else: b.q[k]=int(b.q.get(k,0))+n
static func settle()->Array: # finished tasks pay out by themselves
	var o=[]
	for wk in [false,true]:
		var b=P().week if wk else P().day
		for q in tasks(wk):
			if q.have>=q.n and not q.got: b.got.append(q.k); P().xp+=q.xp; P().season.xp+=q.xp; o.append(["task",q.k,q.xp])
	return o
# ---------- today's special match: rules and a goal picked by the date
const CH=[{"m":{"grav":0.62},"g":["win",1]},{"m":{"smash2":true},"g":["kill",5]},{"m":{"wind":true},"g":["win",1]},{"m":{"n":2},"g":["win",1]},{"m":{"noblock":true},"g":["kill",7]},{"m":{"net":2.24},"g":["block",3]},{"m":{"n":3},"g":["dig",3]},{"m":{"power":1.25},"g":["dig",4]},{"m":{"wx":3},"g":["win",1]},{"m":{"grav":1.25},"g":["kill",5]},{"m":{"net":2.55},"g":["win",1]}]
static func challenge()->Dictionary: return CH[int(now()/86400.0)%CH.size()]
# ---------- login calendar
const CAL=[20,30,40,60,80,100,200]
static func login()->int: # coins for coming today, 0 if already taken
	var c=P().cal; var k=dkey()
	if c.last==k: return 0
	var y=Time.get_datetime_dict_from_unix_time(int(now())-86400); var yk="%04d-%02d-%02d"%[y.year,y.month,y.day]
	c.n=int(c.n)+1 if c.last==yk else 1; c.last=k; var v=CAL[(int(c.n)-1)%7]; P().coins+=v; return v
# ---------- records
static func record(k:String,v:float,low:=false)->bool:
	var r=P().rec; var old=float(r.get(k,0.0 if not low else 1e9))
	if (v<old if low else v>old) and v>0.0: r[k]=snappedf(v,.1); return old>0.0 and old<1e8
	return false
const TRO=[["first","win",1],["ten","win",10],["fifty","win",50],["smash100","kill",100],["smash500","kill",500],["wall50","block",50],["ace25","ace",25],["dig200","dig",200],["play100","play",100]]
const TRO2=["hard","rally20","streak5","cup","league","clean","daily7","friend","drill"]
static func trophy(k:String)->bool:
	if k in P().tro: return false
	P().tro.append(k); P().coins+=100; return true
# ---------- after a match: s = the finished rules object, o = what kind of match it was
static func report(s:Sim,o:Dictionary)->Array:
	var out=[]; var p=P(); var tm=maxi(0,s.human); var w:bool=o.won; var lv0=level(); var T={"kill":0,"block":0,"ace":0,"dig":0,"set":0}
	for i in s.on[tm]:
		var q=s.pl[i]; var L=p.pl.get(q.name,{"m":0,"w":0,"kill":0,"block":0,"ace":0,"dig":0,"set":0,"r":0.0}); L.m+=1; L.w+=1 if w else 0; L.r=float(L.r)+GD.rate(q.stats,w)
		for k in T: T[k]+=int(q.stats[k]); L[k]=int(L[k])+int(q.stats[k])
		p.pl[q.name]=L
	var xp0=int(p.xp); var life=p.life
	for k in T: life[k]=int(life.get(k,0))+T[k]; count(k,T[k])
	for k in [["play",1],["win",1 if w else 0],["rally",s.longest],["perfect",int(o.get("perfect",0))]]: count(k[0],k[1])
	life["play"]=int(life.get("play",0))+1; life["win"]=int(life.get("win",0))+(1 if w else 0)
	var x=30+T.kill*4+T.block*6+T.ace*6+T.dig*3+(60 if w else 15)+[0,20,50,0][clampi(int(o.get("lev",0)),0,3)]; x=int(x*clampf(float(o.get("points",15))/15.0,.35,2.2))
	p.streak=int(p.streak)+1 if w else 0
	if w and p.streak>1: var b=mini(60,p.streak*10); x+=b; out.append(["streak",str(p.streak),b])
	if weekend(): x*=2; out.append(["weekend","",0])
	p.xp+=x; season(); p.season.xp+=x; out.push_front(["xp","",x])
	var c=(35 if w else 12); p.coins+=c
	if o.get("rank",true):
		var g=[15,25,40,25][clampi(int(o.get("lev",0)),0,3)] if w else -12; var fl=TIERS[tier()][1]; p.rp=maxi(fl,int(p.rp)+g); out.append(["rank","",g])
	if o.get("stake",0)>0: var k=int(o.stake); p.coins=maxi(0,p.coins+(k if w else -k)); out.append(["stake","",k if w else -k])
	out.append(["coins","",c])
	for r in [["rally",float(s.longest)],["spike",float(o.get("vmax",0))*3.6],["serve",float(o.get("smax",0))*3.6],["kills",float(T.kill)],["blocks",float(T.block)],["streak",float(p.streak)]]:
		if record(r[0],r[1]): out.append(["record",r[0],0])
	for t in TRO:
		if int(life.get(t[1],0))>=t[2] and trophy(t[0]): out.append(["trophy",t[0],100])
	for t in [["hard",w and int(o.get("lev",0))==2],["rally20",s.longest>=20],["streak5",p.streak>=5],["clean",w and s.set_scores.any(func(q): return q[1-tm]==0)],["daily7",int(p.cal.n)>=7]]:
		if t[1] and trophy(t[0]): out.append(["trophy",t[0],100])
	out.append_array(settle()); out.append_array(s_claim().map(func(r): return ["season",r.k,r.v]))
	if level()>lv0: out.append(["level",str(level()),0]); p.coins+=50
	wxp(int(p.xp)-xp0)
	var d=date(); Cfg.d.hist.push_front({"d":"%d/%d"%[d.day,d.month],"t":"%02d:%02d"%[d.hour,d.minute],"a":o.get("na",""),"b":o.get("nb",""),"s":s.set_scores.duplicate(true),"w":w,"m":o.get("mode","vs"),"x":x,"hero":o.get("hero","")})
	if Cfg.d.hist.size()>40: Cfg.d.hist.resize(40)
	Cfg.save(); return out
static func open(T:Array,i:int)->bool: # is this design unlocked?
	var L=T[i]; var lv=L[-1]
	if lv is String: return lv in P().items
	return level()>=int(lv)
# ---------- cup and league
const CUP_T=["sunrise","kiritnagar","devikrupa","amroli","motavarachha","katargam","adajan","rander","dabholi","kosad"]
static func new_cup(kind:String):
	var t=CUP_T.duplicate(); t.shuffle(); var L=["gp"]+t.slice(0,7 if kind=="ko" else 5); var c={"kind":kind,"round":0,"done":false,"log":[]}
	if kind=="ko": L.shuffle(); c["slots"]=[L]
	else:
		c["teams"]=L; c["tab"]={}
		for k in L: c.tab[k]=[0,0,0,0] # played, won, points for, points against
	P().cup=c; Cfg.save()
static func cup_next()->String: # who we play now, "" when finished
	var c=P().cup
	if c.is_empty() or c.done: return ""
	if c.kind=="ko": var s=c.slots[-1]; var i=s.find("gp"); return s[i^1] if i>=0 and s.size()>1 else ""
	return c.teams[int(c.round)+1] if int(c.round)+1<c.teams.size() else ""
static func cup_result(won:bool,pf:int,pa:int)->String: # returns "", "out", "champion", "next"
	var c=P().cup; var r=RandomNumberGenerator.new(); r.randomize()
	if c.kind=="ko":
		var s=c.slots[-1]; var n=[]; var log=[]
		for i in range(0,s.size(),2):
			var me="gp" in [s[i],s[i+1]]; var a=15; var b=r.randi_range(6,13); var aw=r.randf()<.5
			if me: aw=(s[i]=="gp")==won; a=maxi(pf,pa); b=mini(pf,pa)
			n.append(s[i] if aw else s[i+1]); log.append([a,b] if aw else [b,a])
		c.log.append(log); c.slots.append(n); c.round=int(c.round)+1
		if not won:
			while c.slots[-1].size()>1: # the others play on without us
				var s2=c.slots[-1]; var n2=[]; var l2=[]
				for i in range(0,s2.size(),2): var aw=r.randf()<.5; n2.append(s2[i] if aw else s2[i+1]); l2.append([15,r.randi_range(6,13)] if aw else [r.randi_range(6,13),15])
				c.log.append(l2); c.slots.append(n2)
			c.done=true; Cfg.save(); return "out"
		if n.size()==1: c.done=true; trophy("cup"); P().coins+=300; P().xp+=300; Cfg.save(); return "champion"
		Cfg.save(); return "next"
	var o=c.teams[int(c.round)+1]; var add=func(k,w,f,a): var q=c.tab[k]; q[0]+=1; q[1]+=1 if w else 0; q[2]+=f; q[3]+=a
	add.call("gp",won,pf,pa); add.call(o,not won,pa,pf); var rest=c.teams.filter(func(k): return k!="gp" and k!=o); rest.shuffle()
	for i in range(0,rest.size()-1,2): var aw=r.randf()<.5; var b=r.randi_range(6,13); add.call(rest[i],aw,15 if aw else b,b if aw else 15); add.call(rest[i+1],not aw,b if aw else 15,15 if aw else b)
	c.round=int(c.round)+1
	if int(c.round)+1>=c.teams.size():
		c.done=true; var top=cup_table()[0]
		if top=="gp": trophy("league"); P().coins+=250; P().xp+=250; Cfg.save(); return "champion"
		Cfg.save(); return "out"
	Cfg.save(); return "next"
static func cup_table()->Array:
	var c=P().cup; var L=c.teams.duplicate(); L.sort_custom(func(a,b): var x=c.tab[a]; var y=c.tab[b]; return x[1]>y[1] or x[1]==y[1] and x[2]-x[3]>y[2]-y[3]); return L
