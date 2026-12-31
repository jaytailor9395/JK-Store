class_name Sim extends RefCounted
# Volleyball rules + ball physics + AI. Pure logic: no scene nodes, so whole matches can be simulated headless.
const DT:=1.0/60.0
static var G:=9.81
const R:=0.105
static var NET:=2.43
static var HW:=4.5
static var HL:=9.0
const DRAG:=0.016
enum {IDLE,SETUP,AIM,TOSS,RALLY,DEAD,OVER,BREAK}
var t:=0.0
var ph:=IDLE; var ph_t:=0.0
var pl:Array[Ply]=[] # 0..5 home, 6..11 away
var on:=[[0,1,2,3,4,5],[6,7,8,9,10,11]] # who is on court, 1 to 6 a side
var rot:=[[0,1,2,3,4,5],[6,7,8,9,10,11]] # player index standing in position 1..6
var score:=[0,0]; var sets:=[0,0]; var set_no:=1; var set_scores:=[]
var target:=15; var best_of:=3; var last_target:=15
var serving:=0; var server:=-1
var bp:=Vector3(0,1,0); var bv:=Vector3.ZERO; var bs:=Vector3.ZERO; var wob:=0.0 # ball pos / velocity / spin axis*rate
var bprev:=Vector3.ZERO; var held:=-1
var path:=PackedVector3Array(); var path_t0:=0.0; var land:=Vector3.ZERO; var land_t:=0.0
var touches:=0; var poss:=0; var last_team:=0; var last_p:=-1; var last_kind:=""
var plan:={} # next contact: p,type,tc,pc,stand
var attack:={} # info about the attack in progress: p,tc,pc
var blockers:=[]
var ev:Array=[]
var skill:=[0.66,0.62] # AI level per team
var rng:=RandomNumberGenerator.new()
# human input
var human:=0 # controlled team, -1 = both AI
var ctl:=-1; var lock_p:=-1
var me:=Inp.new() # this phone
var seats:={} # friends in a room: player index -> Inp
var assist:=true # run to the ball by itself while the stick is idle
var mv:Vector2: # stick, x right / y toward the net, in the team frame
	get: return me.mv
	set(v): me.mv=v
var tap_t:float:
	get: return me.tap_t
	set(v): me.tap_t=v
var tap2:bool:
	get: return me.tap2
	set(v): me.tap2=v
var charge_t:float:
	get: return me.charge_t
	set(v): me.charge_t=v
var serve_jump:bool:
	get: return me.jump
	set(v): me.jump=v
var windows:=1.0 # timing forgiveness
var rally_len:=0; var rally_best:=0; var fault:=""
var serve_aim:=Vector2(0,7.2)
var toss_info:={}
var longest:=0; var netted:=false
var auto_serve_t:=0.0

var ends:=0 # 1 after an odd number of changes: the teams have swapped ends
var switch_ends:=true
func side(tm:int)->float: return 1.0 if (tm==0)==(ends==0) else -1.0
func w(tm:int,lx:float,lz:float)->Vector2: return Vector2(lx,lz)*side(tm)
func loc(tm:int,p:Vector2)->Vector2: return p*side(tm)
func fwd(tm:int)->Vector2: return Vector2(0,-side(tm))
func emit(d:Dictionary): d["t"]=t; ev.append(d)
func gauss(s:float)->float: return rng.randfn(0.0,s)
func posn(p:int)->int: return rot[pl[p].team].find(p)+1
func front(p:int)->bool: return cnt(pl[p].team)<=3 or posn(p) in [2,3,4]
func is_h(p:int)->bool: return human>=0 and p==ctl or seats.has(p)
func I(p:int)->Inp: return me if human>=0 and p==ctl else seats.get(p,me)
func rst(p:int):
	if is_h(p): I(p).clear()
func cnt(tm:int)->int: return on[tm].size()
func sz(tm:int,x:float,z:float)->Vector2: return w(tm,x*HW/4.5,z*HL/9.0)

# ---------- ball flight
var wind:=Vector3.ZERO; var wnd:=Vector3.ZERO # wnd is what the flight code feels right now
func acc(v:Vector3,s:Vector3)->Vector3: return Vector3(0,-G,0)-v*v.length()*DRAG+s.cross(v)*0.05+wnd
func istep(p:Vector3,v:Vector3,s:Vector3)->Array:
	var a=acc(v,s); var vm=v+a*DT*0.5; var a2=acc(vm,s); return [p+vm*DT,v+a2*DT]
func net_hit(p:Vector3,q:Vector3)->bool: # segment crosses the net below the tape
	if p.z==0.0 or signf(p.z)==signf(q.z): return false
	var k=p.z/(p.z-q.z); var x=lerpf(p.x,q.x,k); var y=lerpf(p.y,q.y,k)
	return absf(x)<HW+0.25 and y<NET+R*0.85 and y>1.0-R
func after_net(p:Vector3,q:Vector3,v:Vector3)->Array:
	var k=p.z/(p.z-q.z); var c=p.lerp(q,k); var top=c.y>NET-0.10
	if top: # clips the tape: slows down and may trickle over
		return [Vector3(c.x,NET+R,c.z),Vector3(v.x*0.45,absf(v.y)*0.25+1.4,v.z*0.22)]
	return [Vector3(c.x,c.y,p.z*0.0+signf(p.z)*(R+0.02)),Vector3(v.x*0.25,v.y*0.35-0.4,-v.z*0.10)]
func predict():
	wnd=wind
	path.clear(); path_t0=t; var p=bp; var v=bv; path.append(p)
	for i in 330:
		var r=istep(p,v,bs); var q:Vector3=r[0]
		if net_hit(p,q):
			var n=after_net(p,q,r[1]); q=n[0]; r=n
		p=q; v=r[1]; path.append(p)
		if p.y<=R: break
	land=path[path.size()-1]; land_t=t+(path.size()-1)*DT
func at_path(i:int)->Vector3: return path[clampi(i,0,path.size()-1)]
func solve(a:Vector3,b:Vector3,T:float,s:=Vector3.ZERO)->Vector3: # nobody aims off for the wind: it drifts
	wnd=wind*0.35; var v=(b-a)/T+Vector3(0,G*T*0.5,0); var n=int(round(T/DT))
	for k in 5:
		var p=a; var u=v
		for i in n:
			var r=istep(p,u,s); p=r[0]; u=r[1]
		var e=p-b
		if e.length()<0.01: break
		v-=e/T*1.05
	return v
func arc_T(y0:float,y1:float,ap:float)->float:
	ap=maxf(ap,maxf(y0,y1)+0.15); return sqrt(2*(ap-y0)/G)+sqrt(2*(ap-y1)/G)
func launch(v:Vector3,s:=Vector3.ZERO):
	bv=v; bs=s; held=-1; wob=0.0; netted=false; predict()
func net_y(a:Vector3,v:Vector3,s:Vector3)->float: # ball height when it crosses the net
	wnd=wind; var p=a
	for i in 200:
		var r=istep(p,v,s)
		if signf(r[0].z)!=signf(p.z): return lerpf(p.y,r[0].y,p.z/(p.z-r[0].z))
		p=r[0]; v=r[1]
	return 0.0
func clear_net(c:Vector3,to:Vector3,T:float,m:float,s:=Vector3.ZERO)->Vector3:
	var v=solve(c,to,T,s)
	for k in 14:
		if net_y(c,v,s)>NET+m: break
		T*=1.06; v=solve(c,to,T,s)
	return v
# ---------- match flow
func start(home:Array,away:Array,opts:={}):
	pl.clear(); bench=[opts.get("bench",[]),opts.get("bench2",[])]; lib=[opts.get("lib",{}),opts.get("lib2",{})]; lib_at=[-1,-1]; ends=0
	for tm in 2:
		var L=home if tm==0 else away; on[tm]=[]
		for k in 6:
			var p=Ply.new(); p.i=pl.size(); p.team=tm; pl.append(p)
			if k<L.size():
				on[tm].append(p.i)
				for q in L[k]: p.set(q,L[k][q])
			else: p.off=true; p.pos=Vector2(0,60.0*side(tm)); p.tgt=p.pos; p.role=""
	target=opts.get("target",15); best_of=opts.get("best_of",3); last_target=opts.get("last_target",15)
	rng.seed=opts.get("seed",Time.get_ticks_usec()); serving=rng.randi()%2; score=[0,0]; sets=[0,0]; set_no=1; set_scores=[]
	rot=[on[0].duplicate(),on[1].duplicate()]; fresh_set()
	for p in pl:
		if p.off: continue
		p.pos=base_pos(p.i,"serve" if p.team==serving else "recv"); p.tgt=p.pos; p.yaw=atan2(fwd(p.team).x,fwd(p.team).y)
	to_setup(true)
func set_target()->int: return last_target if set_no==best_of and best_of>1 else target
func to_setup(first:=false):
	ph=SETUP; ph_t=t; missed=[]; track.clear(); last_call={}; plan={}; attack={}; blockers=[]; touches=0; rally_len=0; server=rot[serving][0]; last_p=-1; last_kind=""; me.charge_t=-1.0; me.clear()
	for i in seats: seats[i].charge_t=-1.0; seats[i].clear()
	for p in pl:
		if p.off: continue
		p.act=""; p.busy=0.0; p.t_jump=-1.0; p.y=0; p.vy=0; p.fast=0.42; p.react=0.0; p.lunge_t=0.0
		p.tgt=base_pos(p.i,"serve" if p.team==serving else "recv")
	bv=Vector3.ZERO; bs=Vector3.ZERO; held=server; poss=serving
	serve_aim=Vector2(gauss(0.5),7.4*HL/9.0)
	if human>=0: ctl=server if (serving==human and lock_p<0) else (lock_p if lock_p>=0 else rot[human][mini(5,rot[human].size()-1)])
	libero(); emit({"e":"setup","server":server,"first":first})
# ---------- the libero: in another shirt, he takes the middle blocker's place in the back row and never serves
var lib:=[{},{}]; var lib_at:=[-1,-1]
func libero():
	for tm in 2:
		if lib[tm].is_empty() or cnt(tm)<6: continue
		var i=lib_at[tm]
		if i>=0 and (front(i) or i==server): lib_put(tm,-1)
		if lib_at[tm]<0:
			for k in on[tm]:
				if pl[k].role=="MB" and not front(k) and k!=server and not seats.has(k) and k!=lock_p: lib_put(tm,k); break
func lib_put(tm:int,slot:int): # -1: the middle blocker comes back
	var i=slot if slot>=0 else lib_at[tm]
	if i<0: return
	var p=pl[i]; var b=lib[tm]; var out=p.name; var on_=p.num
	for k in Ply.SWAP+["role"]:
		var o=p.get(k); p.set(k,b.get(k,fresh_(k,o))); b[k]=o
	lib_at[tm]=slot; gate_in(p); emit({"e":"lib","p":i,"team":tm,"in":slot>=0,"name":p.name,"num":p.num,"out":out,"onum":on_})
func fresh_(k:String,o): return {"hand":0.0,"knee":0.0,"zip":0.0,"sta":1.0,"stats":{"kill":0,"block":0,"ace":0,"dig":0,"set":0,"err":0},"look":{},"cele":"cheer","nm":""}.get(k,o)
func gate_in(p:Ply): p.act=""; p.busy=0.0; p.pos=Vector2(HW+1.7,side(p.team)*HL*0.5+(0.5 if p.i%2==0 else -0.4)); p.vel=Vector2.ZERO; p.fast=0.85 # everybody comes on over the side line
func base_pos(i:int,mode:String)->Vector2:
	var p=pl[i]; var tm=p.team; var n=posn(i); var fr=n in [2,3,4]
	if mode=="serve" and i==rot[tm][0]: return w(tm,2.2*HW/4.5,HL+(2.9 if serve_type(i) else 0.45))
	if cnt(tm)<6: return few_pos(tm,n-1,mode)
	if mode=="recv":
		var b={1:Vector2(2.7,6.9),2:Vector2(3.1,4.2),3:Vector2(0.1,2.6),4:Vector2(-3.0,4.4),5:Vector2(-2.8,7.0),6:Vector2(0.0,7.5)}[n]
		if p.role=="S": b=Vector2(b.x*0.75+0.4,1.3) if fr else Vector2(b.x,b.y-1.7 if n!=6 else 5.2)
		elif p.role=="MB" and fr: b=Vector2(b.x*0.8,1.5)
		return w(tm,b.x,b.y)
	if mode=="serve" or mode=="def": # specialist positions once the ball is live
		if fr:
			var x={"OH":-2.9,"MB":0.0,"OP":2.9,"S":2.9,"L":0.0}[p.role]
			return w(tm,x,1.05)
		var b2={"S":Vector2(2.9,6.0),"OP":Vector2(2.9,6.4),"OH":Vector2(0.0,7.5),"MB":Vector2(-3.0,6.2),"L":Vector2(-3.0,6.2)}[p.role]
		return w(tm,b2.x,b2.y)
	if mode=="att": # hitters open up for the approach
		if fr:
			var a={"OH":Vector2(-3.7,3.9),"MB":Vector2(-0.4,2.9),"OP":Vector2(3.8,3.7),"S":Vector2(0.8,0.9),"L":Vector2(-0.4,2.9)}[p.role]
			return w(tm,a.x,a.y)
		var c={"S":Vector2(0.8,0.9),"OP":Vector2(2.3,5.6),"OH":Vector2(-0.2,5.9),"MB":Vector2(-2.4,5.6),"L":Vector2(-2.4,5.6)}[p.role]
		return w(tm,c.x,c.y)
	return p.pos
const FEW:={ # smaller teams: where everybody stands to receive, to defend and to attack
	"recv":{1:[Vector2(0,5.6)],2:[Vector2(2.1,5.7),Vector2(-2.1,5.7)],3:[Vector2(2.4,6.0),Vector2(0.4,1.6),Vector2(-2.4,6.0)],4:[Vector2(0,7.3),Vector2(2.9,4.8),Vector2(0.6,1.5),Vector2(-2.9,4.8)],5:[Vector2(2.0,7.2),Vector2(3.0,4.4),Vector2(0.6,1.4),Vector2(-3.0,4.4),Vector2(-2.0,7.2)]},
	"def":{1:[Vector2(0,5.0)],2:[Vector2(2.0,4.6),Vector2(-2.0,4.6)],3:[Vector2(2.3,6.2),Vector2(0,1.2),Vector2(-2.3,6.2)],4:[Vector2(0,7.0),Vector2(2.8,1.4),Vector2(0,4.4),Vector2(-2.8,1.4)],5:[Vector2(2.3,6.6),Vector2(2.9,1.2),Vector2(0,1.1),Vector2(-2.9,1.2),Vector2(-2.3,6.6)]},
	"att":{1:[Vector2(0,3.0)],2:[Vector2(3.0,3.4),Vector2(-3.0,3.4)],3:[Vector2(3.3,3.6),Vector2(0.7,1.0),Vector2(-3.3,3.6)],4:[Vector2(0.6,5.6),Vector2(3.5,3.6),Vector2(0.7,1.0),Vector2(-3.5,3.6)],5:[Vector2(2.2,5.8),Vector2(3.6,3.6),Vector2(0.7,1.0),Vector2(-3.6,3.6),Vector2(-1.8,5.8)]}}
func few_pos(tm:int,k:int,mode:String)->Vector2:
	var v:Vector2=FEW[{"serve":"def"}.get(mode,mode)][cnt(tm)][k]; return sz(tm,v.x,v.y)
func serve_type(i:int)->bool: # true = jump serve
	if is_h(i): return I(i).jump
	return pl[i].srv>0.62 and pl[i].sta>0.35
func begin_toss(power:float,aim:Vector2,jump:bool,err:float):
	var p=pl[server]; ph=TOSS; ph_t=t; var s=side(p.team)
	p.yaw=atan2(fwd(p.team).x,fwd(p.team).y); p.vel=Vector2.ZERO
	if jump:
		var rel=t+0.52; var hit=rel+1.24
		var c=w(p.team,loc(p.team,p.pos).x-0.15,HL-0.25); toss_info={"rel":rel,"hit":hit,"c":Vector3(c.x,p.reach()+0.03+jump_h(p)*0.97,c.y),"jump":true,"power":power,"aim":aim,"err":err,"st":hit-0.68}
		act(p,"toss",0.0); p.busy=hit+0.5; tire(p,0.030)
	else:
		var rel=t+0.58; var hit=t+1.12; var c=p.pos+fwd(p.team)*0.36+w(p.team,0.14,0)
		toss_info={"rel":rel,"hit":hit,"c":Vector3(c.x,p.reach()+0.03,c.y),"jump":false,"power":power,"aim":aim,"err":err,"st":-1.0}
		act(p,"serve",0.0); p.busy=t+1.7
	emit({"e":"toss","p":server})
	if drs and foul(server,"foot",0.022 if jump else 0.006): return
func act(p:Ply,clip:String,from:=0.0,sp:=1.0):
	p.act=clip; p.act_t0=t-from/sp; p.act_sp=sp
func do_serve():
	var p=pl[server]; var j=toss_info.jump; var q=toss_info.power; bp=toss_info.c
	var aim:Vector2=toss_info.aim; var opp=1-p.team
	var sp=(lerpf(16.5,23.5,q)+p.pw*1.5) if j else lerpf(12.0,16.5,q)
	aim+=Vector2(gauss(toss_info.err),gauss(toss_info.err*1.1)); var over=maxf(0.0,q-0.86)*9.0*(1.0 if is_h(server) else 0.0); var under=maxf(0.0,0.34-q)*7.0*(1.0 if is_h(server) else 0.0)
	var b=w(opp,aim.x,aim.y+over); var tgt3=Vector3(b.x,R,b.y); var d=Vector2(bp.x-b.x,bp.z-b.y).length()
	var s=Vector3(side(p.team)*-7.0,0,0) if j else Vector3.ZERO
	var T=d/sp; var v=solve(bp,tgt3,T,s); var clr=NET+(0.28 if j else 0.38)
	for k in 14:
		if net_y(bp,v,s)>clr: break
		T*=1.05; v=solve(bp,tgt3,T,s)
	if under>0.0: v*=1.0-under*0.12
	ph=RALLY; touches=0; last_team=p.team; last_p=server; last_kind="serve"; poss=opp; rally_len=1
	launch(v,s); wob=0.0 if j else 1.0; emit({"e":"hit","kind":"serve","p":server,"jump":j,"pos":bp,"v":bv.length(),"q":q})
	for o in pl:
		if o.off: continue
		o.fast=1.0
		if o.i!=server: o.tgt=base_pos(o.i,"def") if o.team==p.team else o.tgt
	p.tgt=base_pos(server,"def"); assign(opp)
func react_delay(p:Ply)->float: return lerpf(0.36,0.15,skill[p.team])*rng.randf_range(0.8,1.25)
func travel(p:Ply,tm:float)->float: # metres a player can cover in tm seconds
	var vm=lerpf(4.6,6.0,p.spd); var ta=vm/15.0; return 0.0 if tm<=0 else (7.5*tm*tm if tm<ta else vm*(tm-ta*0.5))*p.eff()
func judge_out(tm:int)->bool:
	var m=0.12; return absf(land.x)>HW+m or absf(land.z)>HL+m
func crossing_side()->int: # which team's side the ball will come down on
	return 0 if land.z*side(0)>0 else 1
func assign(tm:int): # decide who plays the ball next and how
	plan={}
	if ph!=RALLY: return
	var dn=crossing_side()
	if dn!=tm: tm=dn
	if tm==idle_team: return
	if tm==last_team and touches>=3 and last_kind!="block": return
	if tm!=poss: poss=tm; touches=0
	if last_team!=tm: touches=0
	var fromopp=last_team!=tm
	# leave balls that are going out
	if fromopp and last_kind!="block" and judge_out(tm):
		var marg=maxf(absf(land.x)-HW,absf(land.z)-HL); var see=lerpf(0.75,0.22,skill[tm])
		if marg>see*rng.randf_range(0.6,1.3): plan={"leave":true,"team":tm}; emit({"e":"leave","team":tm}); return
	var cand=[]
	for i in on[tm]:
		var p=pl[i]
		if i==last_p and last_kind!="block" and cnt(tm)>1: continue
		if p.busy>t+0.35 and not (last_kind=="block"): continue
		var c=best_contact(p,fromopp)
		if c.is_empty(): continue
		var sc=c.slack
		if cnt(tm)<6:
			if touches==1 and front(i): sc+=0.7
			if touches==0 and absf(p.pos.y)<2.2 and cnt(tm)>2: sc-=0.5
		elif touches==1:
			if p.role=="S": sc+=1.6
			elif p.role=="OP": sc+=0.3
		elif touches==0:
			if p.role=="S": sc-=0.9
			if p.role=="MB" and front(i): sc-=0.35
		c["sc"]=sc; cand.append(c)
	if cand.is_empty(): emit({"e":"nochance","team":tm}); chase(tm); return
	cand.sort_custom(func(a,b): return a.sc>b.sc)
	plan=cand[0]; plan["team"]=tm; plan["t_made"]=t; var pp=pl[plan.p]; pp.tgt=plan.stand; pp.fast=1.0; pp.react=t+(react_delay(pp) if fromopp and not is_h(plan.p) else 0.0)
	if human==tm and lock_p<0: ctl=plan.p
	rst(plan.p); arrange(tm)
func chase(tm:int):
	var b=-1; var bd=99.0; var l=Vector2(land.x,land.z)
	for i0 in on[tm]:
		var p=pl[i0]; var d=p.pos.distance_to(l)
		if d<bd and p.busy<t: bd=d; b=p.i
	if b>=0: pl[b].tgt=l; pl[b].fast=1.0; plan={"p":b,"type":"none","tc":land_t+9,"pc":land,"stand":l,"team":tm}
func best_contact(p:Ply,fromopp:bool)->Dictionary:
	# look along the predicted path for the best moment this player can meet the ball
	var best={}; var bs2=-99.0; var rd=react_delay(p) if fromopp and not is_h(p.i) else 0.0; var s=side(p.team); var n=path.size()
	var opts=[["set",2.22*p.h+0.02,0.10]] if touches==1 else []
	opts.append(["bump",0.98,0.52])
	for o in opts:
		# time the ball drops through this height
		var idx=-1
		for i in range(1,n):
			if path[i].y<=o[1] and path[i-1].y>o[1] and path[i].z*s>-0.05: idx=i; break
		if idx<0:
			if o[0]=="bump" and path[0].y<=o[1]: idx=mini(6,n-1)
			else: continue
		var c=path[idx]; var tc=path_t0+idx*DT; var sp=(path[idx]-path[maxi(0,idx-1)]).length()/DT; var ty=o[0]
		if ty=="bump" and sp>10.5: # hard ball: dig it lower and later
			for i in range(idx,n):
				if path[i].y<=0.72: idx=i; break
			c=path[idx]; tc=path_t0+idx*DT; ty="dig"
		var f=face_dir(p,c); var off=o[2] if ty!="dig" else 0.60; var stand=Vector2(c.x,c.z)-f*off
		if stand.y*s<0.35: stand.y=0.35*s
		var d=p.pos.distance_to(stand); var av=tc-t-rd; var slack=(travel(p,av)+0.16-d)
		if ty=="set": slack-=0.1
		if slack>0.0:
			var val=minf(slack,2.0)+(0.8 if ty=="set" else 0.0)
			if val>bs2: bs2=val; best={"p":p.i,"type":ty,"tc":tc,"pc":c,"stand":stand,"slack":val}
	if best.is_empty(): # last resort: dive
		var idx=-1
		for i in range(1,n):
			if path[i].y<=0.34 and path[i].z*s>0.0: idx=i; break
		if idx>0:
			var c=path[idx]; var tc=path_t0+idx*DT; var d=p.pos.distance_to(Vector2(c.x,c.z)); var sl=travel(p,tc-t-rd-0.10)+1.40-d
			if sl>0.0: best={"p":p.i,"type":"dive","tc":tc,"pc":c,"stand":Vector2(c.x,c.z)-(Vector2(c.x,c.z)-p.pos).normalized()*1.25,"slack":-1.0+minf(sl,0.5)}
			else: # one hand flat on the ground, the ball bounces off its back
				for i in range(idx,n):
					if path[i].y<=0.17: idx=i if path[i].y>R+0.004 else i-1; break
				c=path[idx]; tc=path_t0+idx*DT; d=p.pos.distance_to(Vector2(c.x,c.z)); sl=travel(p,tc-t-rd-0.10)+1.85-d
				if sl>0.0: best={"p":p.i,"type":"dive","dv":"pancake","tc":tc,"pc":c,"stand":Vector2(c.x,c.z)-(Vector2(c.x,c.z)-p.pos).normalized()*1.60,"slack":-1.5+minf(sl,0.45)}
	return best
func face_dir(p:Ply,c:Vector3)->Vector2:
	var f=fwd(p.team)
	if touches==0 and path.size()>2:
		var v=path[1]-path[0]; var b=Vector2(-v.x,-v.z)
		if b.length()>0.02: f=(f+b.normalized()*0.8).normalized()
	elif touches==1: f=(fwd(p.team)*0.4+w(p.team,-1,0)*0.9).normalized() # setter opens toward position 4
	return f
func arrange(tm:int): # everybody else moves with the play
	for i0 in on[tm]:
		var p=pl[i0]
		if not plan.is_empty() and plan.has("p") and p.i==plan.p: continue
		if p.busy>t: continue
		if touches==0:
			p.tgt=base_pos(p.i,"att") if (p.role=="S") else (p.tgt if last_kind!="serve" else p.tgt)
			if p.role=="MB" and front(p.i): p.tgt=w(tm,-0.6,2.4)
			p.fast=1.0
		elif touches==1: p.tgt=base_pos(p.i,"att"); p.fast=1.0
	var o=1-tm
	for i0 in on[o]:
		var p=pl[i0]
		if p.busy<=t and p.i!=server_busy(): p.tgt=base_pos(p.i,"def"); p.fast=0.8
func server_busy()->int: return server if ph==TOSS else -1

# ---------- contacts
func quality(p:Ply,kind:String)->Dictionary:
	# returns q 0..1 and a label for the human player
	if is_h(p.i):
		var tap_t=I(p.i).tap_t; var d=tap_t-plan.tc; var wn=windows
		var lab="ok"; var q=0.34
		if tap_t<0: lab="none"; q=0.30
		elif absf(d)<0.065*wn: lab="perfect"; q=1.0
		elif absf(d)<0.125*wn: lab="great"; q=0.84
		elif absf(d)<0.22*wn: lab="ok"; q=0.62
		elif d<0: lab="early"; q=0.30
		else: lab="late"; q=0.36
		return {"q":q,"lab":lab}
	var sk=skill[p.team]; var a={"spike":p.pw,"set":p.st}.get(kind,p.rec); var q=clampf(sk*0.72+a*0.25+gauss(0.13),0.08,1.0)
	return {"q":q,"lab":""}
func incoming()->float: return bv.length()
func contact():
	var p=pl[plan.p]; var ty:String=plan.type; var tm=p.team; var Q=quality(p,ty); var q:float=Q.q; var h=is_h(p.i); var pr=plan
	touches=touches+1 if last_team==tm or touches>0 else 1
	if last_team!=tm: touches=1
	rally_len+=1; var sp=incoming(); var fromopp=last_team!=tm
	var first=touches==1; plan={}; var c=Vector3(pr.pc.x,bp.y,pr.pc.z).lerp(bp,0.6); bp=c
	if h: emit({"e":"judge","lab":Q.lab,"p":p.i,"kind":ty})
	last_team=tm; last_p=p.i; var pk=last_kind; last_kind=ty; poss=tm
	if ty=="spike" or ty=="tip": do_attack(p,q,ty,pr); return
	if touches>=3: send_over(p,q); return
	if first or ty in ["bump","dig","dive"] and touches==1:
		# first touch: pass to the setter spot
		if fromopp and pk=="spike": p.stats.dig+=1
		var hard=clampf((sp-9.0)/14.0,0.0,1.0); q=clampf(q-hard*((0.52 if pk=="spike" else 0.46) if not h else 0.24)-((0.30 if pr.get("dv","")=="pancake" else 0.12 if pr.get("dv","")=="sprawl" else 0.20) if ty=="dive" else 0.0)+(p.rec-0.5)*0.2,0.02,1.0)
		var er=lerpf(2.6,0.22,pow(q,0.75))*(1.0+wet*0.18); var b=w(tm,0.7+gauss(er*0.7),1.15+absf(gauss(er*0.6))); var ap=lerpf(3.4,4.9,q)+rng.randf()*0.4
		if q<0.19 and rng.randf()<0.85: # shanked
			b=w(tm,rng.randf_range(-7,7),rng.randf_range(2,11)); ap=rng.randf_range(2.6,4.4)
		if pr.get("dv","")=="pancake": ap=minf(ap,rng.randf_range(2.5,3.2)) # pops up low, somebody has to hurry
		b=Vector2(b.x,signf(b.y)*maxf(absf(b.y),0.6)); var to=Vector3(b.x,2.2,b.y); launch(solve(c,to,arc_T(c.y,2.2,ap)))
		emit({"e":"hit","kind":ty,"p":p.i,"pos":c,"v":sp,"q":q,"dv":pr.get("dv","")}); assign(tm); return
	# second touch: set
	p.stats.set+=1; do_set(p,q,ty,c)
func tight(tm:int)->bool: var g=set_target(); return maxi(score[tm],score[1-tm])>=g-3 and absi(score[tm]-score[1-tm])<=2
func hitters(tm:int)->Dictionary:
	var o={}
	if cnt(tm)<6: # small teams: whoever is free goes to his side
		var f=[]
		for i in on[tm]:
			if (i!=last_p or cnt(tm)==1) and pl[i].busy<=t+0.25: f.append(i)
		f.sort_custom(func(a,b): return loc(tm,pl[a].pos).x<loc(tm,pl[b].pos).x)
		if f.is_empty(): return o
		if f.size()==1: return {("L" if loc(tm,pl[f[0]].pos).x<0.4 else "R"):f[0]}
		o["L"]=f[0]; o["R"]=f[-1]
		if f.size()>2: o["B" if absf(pl[f[1]].pos.y)>4.2 else "M"]=f[1]
		return o
	for i0 in on[tm]:
		var p=pl[i0]
		if p.i==last_p or (p.busy>t+0.2): continue
		if front(p.i):
			if p.role=="OH": o["L"]=p.i
			elif p.role=="MB": o["M"]=p.i
			elif p.role=="OP": o["R"]=p.i
			elif p.role=="S" and pl[last_p].role!="S": o["R"]=p.i
		elif p.role=="OH" or p.role=="OP":
			if not o.has("B"): o["B"]=p.i
	return o
func do_set(p:Ply,q:float,ty:String,c:Vector3):
	var tm=p.team; var hs=hitters(tm); var good=ty=="set" and loc(tm,Vector2(c.x,c.z)).y<3.2 and q>0.4; var ch=""
	if is_h(p.i) or (human==tm and lock_p<0):
		var m=I(p.i).mv if is_h(p.i) else me.mv
		if m.length()>0.35:
			var a=rad_to_deg(atan2(m.x,m.y))
			ch="L" if a<-35 and a>-140 else "R" if a>35 and a<140 else "M" if absf(a)<=35 else "B"
	if ch=="" or not hs.has(ch):
		var ws={"L":0.40,"M":0.26 if good else 0.0,"R":0.24,"B":0.12 if good else 0.04}; var tot=0.0; var hot=tight(tm)
		for k in hs: var z=pl[hs[k]]; ws[k]*=clampf((0.55+0.6*z.sta-0.45*z.hand)*(1.0+(0.16 if hot else 0.07)*(z.stats.kill-z.stats.err)),0.25,2.4) # fresh arms and whoever is scoring get the ball, more so when it matters
		for k in hs: tot+=ws[k]
		var r=rng.randf()*tot; ch=""
		for k in hs:
			r-=ws[k]
			if r<=0 and ws[k]>0: ch=k; break
	if ch=="": # nobody left to hit: play it over next
		var b=w(tm,gauss(1.0),3.0); launch(solve(c,Vector3(b.x,1.0,b.y),1.5)); emit({"e":"hit","kind":ty,"p":p.i,"pos":c,"v":4.0,"q":q}); assign(tm); return
	if ch=="M" and not good: ch="L" if hs.has("L") else ch
	if p.i==hs[ch] and cnt(tm)>1: ch=hs.keys()[0]
	var hp=pl[hs[ch]]; q=clampf(q+(p.st-0.5)*0.25-(0.25 if ty!="set" else 0.0),0.03,1.0); var er=lerpf(1.05,0.10,pow(q,0.8))
	var spot={"L":Vector2(-3.75,0.75),"M":Vector2(clampf(loc(tm,Vector2(c.x,c.z)).x-1.1,-2.4,1.6),0.70),"R":Vector2(3.65,0.75),"B":Vector2(0.0,2.75)}[ch]; spot.x*=HW/4.5
	spot+=Vector2(gauss(er),absf(gauss(er*0.6)) if rng.randf()<0.8 else -absf(gauss(er*0.35)))
	spot.y=maxf(spot.y,0.28); var hy=hit_y(hp); var ap={"L":5.1,"M":3.75,"R":4.9,"B":4.6}[ch]+rng.randf_range(-0.1,0.25); var b2=w(tm,spot.x,spot.y)
	var T=arc_T(c.y,hy,ap); launch(solve(c,Vector3(b2.x,hy,b2.y),T)); emit({"e":"hit","kind":ty,"p":p.i,"pos":c,"v":5.0,"q":q,"to":hp.i,"ch":ch})
	plan_attack(hp,Vector3(b2.x,hy,b2.y),t+T,ch)
func hit_y(p:Ply)->float: return p.reach()+0.03+jump_h(p)*0.97
func jump_h(p:Ply)->float: return lerpf(0.52,0.82,p.jmp)*lerpf(0.80,1.0,(p.eff()-0.74)/0.26)*jump_k
func plan_attack(p:Ply,pc:Vector3,tc:float,ch:String):
	var tm=p.team; var f=fwd(tm); var stand=Vector2(pc.x,pc.z)-f*0.34-w(tm,-0.16,0); plan={"p":p.i,"type":"spike","tc":tc,"pc":pc,"stand":stand,"team":tm,"ch":ch,"t_made":t}
	attack={"p":p.i,"tc":tc,"tc0":tc,"pc":pc,"team":tm,"ch":ch}
	var st0=stand-f*2.7+w(tm,-0.9 if ch=="L" else 0.9 if ch=="R" else 0.0,0)
	plan["st0"]=st0; var run_t=0.62; plan["go"]=maxf(t,tc-0.68-run_t); p.tgt=st0; p.fast=1.0
	if human==tm and lock_p<0: ctl=p.i
	rst(p.i)
	# cover the hitter
	var cv=[Vector2(-1.7,2.6),Vector2(1.6,2.8),Vector2(0.0,4.2)]; var k2=0; var l=loc(tm,Vector2(pc.x,pc.z))
	for i0 in on[tm]:
		var o=pl[i0]
		if o.i==p.i or o.busy>t+0.3: continue
		if k2<3 and not (front(o.i) and o.role=="MB"):
			var q=Vector2(clampf(l.x+cv[k2].x,-4.2,4.2),l.y+cv[k2].y); o.tgt=w(tm,q.x,q.y); o.fast=0.8; k2+=1
		elif not front(o.i): o.tgt=w(tm,0.0,7.0); o.fast=0.7
	plan_block(1-tm,ch,pc,tc)
func plan_block(tm:int,ch:String,pc:Vector3,tc:float):
	blockers=[]; var fr=[]
	if tm==idle_team or no_block: return
	for i0 in on[tm]:
		if front(i0): fr.append(i0)
	fr.sort_custom(func(a,b): return absf(pl[a].pos.x-pc.x)<absf(pl[b].pos.x-pc.x))
	var n=2 if ch in ["L","R"] else (1 if rng.randf()<0.45 else 2) if ch=="M" else 1; var sk=skill[tm]
	if ch in ["L","R"] and tc-t>0.95 and rng.randf()<lerpf(-0.05,0.45,sk): n=3
	elif ch=="B" and rng.randf()<0.5: n=2
	elif ch=="M" and n==2 and rng.randf()<sk*0.20: n=3
	match cnt(tm): # small teams cannot all go up
		1: n=1 if rng.randf()<0.45 and ch!="B" else 0
		2,3: n=1
		4: n=mini(n,2)
	for k in mini(3,fr.size()):
		var p=pl[fr[k]]
		if p.busy>t+0.5: continue
		if blockers.size()<n:
			var bn=blockers.size(); var dx=0.0 if bn==0 else signf(p.pos.x-pc.x+0.001)*0.62 if bn==1 else (signf(p.pos.x-pc.x+0.001)*1.20 if ch in ["L","R"] else -signf(blockers[1].dx)*0.62); var x=pc.x+dx+gauss(lerpf(0.60,0.20,skill[tm]))-pc.x*0.05
			p.tgt=Vector2(clampf(x,-4.3,4.3),side(tm)*0.52); p.fast=1.0; p.react=t+react_delay(p)*(1.3 if ch!="M" else 1.7)
			blockers.append({"p":p.i,"tj":tc-0.27+gauss(lerpf(0.15,0.055,skill[tm])),"done":false,"dx":dx})
		elif cnt(tm)>3: p.tgt=w(tm,clampf(loc(tm,p.pos).x,-3.6,3.6),3.0); p.fast=0.9
	if blockers.size()==3: emit({"e":"wall","team":tm})
	# back row reads the hit
	var a=pc.x*side(tm); var back=[]
	for i0 in on[tm]:
		if not front(i0) or (cnt(tm)<=3 and not blockers.any(func(b): return b.p==i0)): back.append(i0)
	back.sort_custom(func(x,y): return loc(tm,pl[x].pos).x<loc(tm,pl[y].pos).x)
	var sh=[Vector2(-a*0.4,5.8)] if back.size()==1 else [Vector2(-2.2-a*0.15,5.9),Vector2(2.2-a*0.15,5.9)] if back.size()==2 else [Vector2(-3.1-a*0.10,5.8+clampf(a,0,3)*0.25),Vector2(-a*0.22,7.7),Vector2(3.1-a*0.10,5.8-clampf(a,-3,0)*0.25)]
	for k in mini(back.size(),sh.size()):
		var p=pl[back[k]]
		if p.busy<=t+0.2: p.tgt=sz(tm,sh[k].x,sh[k].y); p.fast=0.85; p.react=t+0.15
	if human==tm and lock_p<0 and blockers.size()>0: ctl=blockers[0].p
	for b in blockers: rst(b.p)
func do_attack(p:Ply,q:float,ty:String,pr:Dictionary):
	var tm=p.team; var opp=1-tm; var h=is_h(p.i); var c=bp; var low=clampf((pr.pc.y-c.y)/0.6,0,1); q=clampf(q-low*0.3+(p.pw-0.5)*0.15,0.05,1.0)
	var kd="spike"; var aim:Vector2; var fx=HW/4.5; var fz=HL/9.0
	if h and not (auto_aim and p.i==ctl):
		var mv=I(p.i).mv; var tap2=I(p.i).tap2
		if tap2 or ty=="tip": kd="roll" if tap2 and mv.y>0.35 else "tip"
		if kd=="spike": aim=Vector2(mv.x*4.0,6.6+mv.y*(1.9 if mv.y>0 else 3.4))
		elif kd=="roll": aim=Vector2(mv.x*4.0,5.0+clampf((mv.y-0.35)/0.65,0,1)*2.7)
		else: aim=Vector2(clampf(loc(opp,Vector2(c.x,c.z)).x*-1.0,-3,3)*-1.0+mv.x*2.4,2.4+maxf(0,mv.y)*3.0)
		aim=Vector2(-aim.x*fx,aim.y*fz) # opponent frame is mirrored
		if kd!="spike": aim.x=clampf(aim.x,-4.0,4.0)
	else:
		var r=choose_target(p,c); aim=r[0]; kd=r[1]
		if ty=="tip" and kd=="spike": kd="tip"; aim.y=minf(aim.y,3.0)
	var tip=kd!="spike"; var er=lerpf(1.9,0.18,pow(q,0.8))*(0.6 if kd=="tip" else 0.72 if kd=="roll" else 1.0)*(1.0+wet*0.10); aim+=Vector2(gauss(er),gauss(er)); var b=w(opp,aim.x,aim.y); var to=Vector3(b.x,R,b.y); var d=c.distance_to(to)
	if kd=="tip":
		var T=arc_T(c.y,R,maxf(c.y,NET)+lerpf(0.75,0.5,q)); launch(clear_net(c,to,T,lerpf(0.02,0.24,q))); last_kind="tip"; emit({"e":"hit","kind":"tip","p":p.i,"pos":c,"v":bv.length(),"q":q,"h":h})
	elif kd=="roll": # soft topspin over the block, drops deep
		var s=Vector3(-side(tm)*7.5,0,0); var T=arc_T(c.y,R,maxf(c.y,NET)+lerpf(1.25,0.85,q))*0.93; launch(clear_net(c,to,T,lerpf(0.10,0.62,q),s),s); last_kind="tip"; emit({"e":"hit","kind":"roll","p":p.i,"pos":c,"v":bv.length(),"q":q,"h":h})
	else:
		var sp=(lerpf(11.0,18.5,q)+p.pw*3.0)*lerpf(0.88,1.0,(p.eff()-0.74)/0.26)*power_k*(1.0-0.06*p.hand); var s=Vector3(-side(tm)*lerpf(3,9,q),0,0); var T=d/sp; var v=solve(c,to,T,s); var need=NET+lerpf(-0.05,0.17,minf(1,q*1.6))
		for k in 18:
			if net_y(c,v,s)>need: break
			T*=1.055; v=solve(c,to,T,s)
		launch(v,s); emit({"e":"hit","kind":"spike","p":p.i,"pos":c,"v":bv.length(),"q":q,"h":h})
	if tip and p.act=="spike": act(p,"tip",0.68) # the arm slows down at the last moment
	attack["done"]=true; attack["launch"]=t; attack["by"]=p.i; attack["blocked"]=false; attack["pierce"]=clampf((q-0.72)/0.28,0.0,1.0)*(1.0 if h else 0.55); p.busy=t+0.75; poss=opp; tire(p,0.034); if aches and kd=="spike": p.hand=minf(1.0,p.hand+0.05+maxf(0.0,bv.length()-15.0)*0.012)
	if drs and foul(p.i,"net",0.012+(0.03 if absf(c.z)<0.42 else 0.0)): return
	arrange_after_attack(tm); assign(opp)
func arrange_after_attack(tm:int):
	for i0 in on[tm]:
		var p=pl[i0]
		if p.busy<=t: p.tgt=p.pos.lerp(base_pos(p.i,"def"),0.35); p.fast=0.7
func choose_target(p:Ply,c:Vector3)->Array:
	var opp=1-p.team; var best=Vector2(0,7); var bv2=-99.0; var bk="spike"; var sk=skill[p.team]; var wall=0
	for bl in blockers:
		if absf(pl[bl.p].pos.x-c.x)<1.5: wall+=1
	for o0 in [Vector2(-3.6,7.6),Vector2(3.6,7.6),Vector2(0,8.2),Vector2(-3.7,5.0),Vector2(3.7,5.0),Vector2(0.0,5.0),Vector2(-2.2,2.2),Vector2(2.2,2.2),Vector2(0,2.8)]:
		var o=Vector2(o0.x*HW/4.5,o0.y*HL/9.0); var wp=w(opp,o.x,o.y); var md=9.0
		for i0 in on[opp]:
			var q=pl[i0]; md=minf(md,q.pos.distance_to(wp)+(0.6 if front(q.i) and q.busy>t else 0.0)+(1.0-q.eff())*3.0)
		for kd in (["tip"] if o0.y<3.0 else ["spike","roll"]):
			var v=md*(1.0 if kd=="spike" else 0.55)
			if kd=="spike":
				for bl in blockers: # hitting straight into the block is a bad idea
					var bx=pl[bl.p].pos.x; var k3=c.z/(c.z-wp.y); var nx=lerpf(c.x,wp.x,k3)
					if absf(nx-bx)<0.5: v-=1.6
			elif kd=="tip": v-=0.9
			else: v+=-1.35+0.55*maxi(0,wall-1)
			if kd!="spike": v+=0.7*p.hand+0.6*maxf(0.0,0.4-p.sta) # a burning palm or empty legs: place it instead of hitting it
			v+=gauss(lerpf(1.6,0.45,sk))
			if v>bv2: bv2=v; best=o; bk=kd
	return [best,bk]
func send_over(p:Ply,q:float):
	var tm=p.team; var opp=1-tm; var c=bp; var er=lerpf(2.0,0.5,q); var aim=Vector2(rng.randf_range(-3,3),rng.randf_range(5.5,8.0))
	if is_h(p.i) and I(p.i).mv.length()>0.3: aim=Vector2(-I(p.i).mv.x*3.6,6.4+I(p.i).mv.y*1.8)
	aim=Vector2(aim.x*HW/4.5,aim.y*HL/9.0)
	aim+=Vector2(gauss(er*0.7),gauss(er*0.7)); var b=w(opp,aim.x,aim.y); var T=arc_T(c.y,R,lerpf(3.8,4.8,rng.randf())+Vector2(c.x,c.z).length()*0.06)
	launch(clear_net(c,Vector3(b.x,R,b.y),T,0.35)); last_kind="free"; emit({"e":"hit","kind":"over","p":p.i,"pos":c,"v":bv.length(),"q":q}); poss=opp; arrange_after_attack(tm); assign(opp)

# ---------- per step
func step():
	t+=DT; bprev=bp; wnd=wind
	match ph:
		SETUP: st_setup()
		AIM: st_aim()
		TOSS: st_toss()
		RALLY: st_rally()
		DEAD: st_dead()
		BREAK: st_break()
	move_players()
	if held>=0:
		var p=pl[held]; var f=Vector2(sin(p.yaw),cos(p.yaw)); bp=Vector3(p.pos.x+f.x*0.42,1.12*p.h,p.pos.y+f.y*0.42); bprev=bp; bv=Vector3.ZERO
func st_setup():
	var ok=t-ph_t>0.9
	for p in pl:
		if not p.off and p.pos.distance_to(p.tgt)>0.35: ok=false
	if t-ph_t>4.5: ok=true
	if t<hold: ok=false
	if ok: ph=AIM; ph_t=t; auto_serve_t=t+rng.randf_range(1.0,1.9); emit({"e":"whistle","why":"serve"})
func st_aim():
	var p=pl[server]
	if is_h(server):
		var u=I(server); serve_aim.x=clampf(serve_aim.x-u.mv.x*4.2*DT,-HW+0.2,HW-0.2); serve_aim.y=clampf(serve_aim.y+u.mv.y*4.0*DT,3.0,HL-0.2)
		p.tgt=base_pos(server,"serve")
		if u.charge_t<0 and t-ph_t>8.0: u.charge_t=t-0.55; release(server)
	elif t>auto_serve_t:
		var sk=skill[p.team]; var a=Vector2(rng.randf_range(-3.4,3.4)*HW/4.5,rng.randf_range(5.6,8.0)*HL/9.0); var o=1-p.team; var g=set_target(); var safe=score[o]>=g-1 or streak[o]>=3; var bold=not safe and score[p.team]-score[o]>=3; var js=serve_type(server) and not safe
		if rng.randf()<0.35+0.4*sk: # serve at whoever finds it hardest right now
			var worst=-1; var wv=-9.0
			for i in on[o]: var q=pl[i]; var v=(0.0 if not front(i) else -0.5)+(1.0-q.rec)+(1.0-q.sta)*0.8+q.knee*0.8+rng.randf()*0.5; if v>wv: wv=v; worst=i
			if worst>=0: var l=loc(o,pl[worst].pos); a=Vector2(clampf(l.x,-3.6,3.6)*HW/4.5,clampf(l.y,5.0,8.0)); a.x=clampf(a.x,-HW+0.7,HW-0.7)
		begin_toss(clampf(gauss(0.12)+0.35+p.srv*0.4+(0.10 if bold else -0.12 if safe else 0.0),0.1,0.95),a,js,lerpf(1.45,0.80,sk)*(1.25 if js else 1.0)*(0.82 if safe else 1.0))
func power_now(i:=-2)->float: # charge meter goes up and comes back
	var c=(I(server) if i==-2 else I(i)).charge_t
	if c<0: return 0.0
	var x=fmod((t-c)/1.05,2.0); return x if x<=1.0 else 2.0-x
func press(i:=-2,at:=-1.0): # main button down; at = the moment it happened on that phone
	if i==-2: i=ctl
	if not is_h(i): return
	var u=I(i); var now=t if at<0 else clampf(at,t-0.45,t+0.05)
	if ph==AIM and i==server: u.charge_t=now
	elif ph==RALLY and u.tap_t<0:
		var d=ideal(i)
		if d>0.0 and d-now<0.75: u.tap_t=now
func ideal(i:=-2)->float: # the perfect moment to press for whatever this player is about to do
	if i==-2: i=ctl
	if i<0 or not is_h(i) or ph!=RALLY: return -1.0
	if not plan.is_empty() and plan.get("p",-1)==i and plan.get("type","none")!="none": return plan.tc
	if attack.has("tc") and not attack.get("done",false) and attack.team!=pl[i].team:
		for b in blockers:
			if b.p==i and not b.done: return attack.tc-0.27
	return -1.0
func context()->Array: # [main label, second label]
	if human<0: return ["b_wait",""]
	if ph in [AIM,SETUP] and is_h(server): return ["b_serve","b_jump" if serve_jump else "b_float"]
	if ph==RALLY and not plan.is_empty() and plan.get("p",-1)==ctl:
		match plan.type:
			"set": return ["b_set","b_dump"]
			"spike": return ["b_smash","b_roll" if mv.y>0.35 else "b_tip"]
			"bump": return ["b_over" if touches>=2 else "b_recv","b_dive"]
			"dig","dive","none": return ["b_recv" if last_kind=="serve" else "b_dig","b_dive"]
	if ph==RALLY and attack.has("tc") and not attack.get("done",false) and attack.get("team",0)!=human:
		for b in blockers:
			if b.p==ctl: return ["b_block",""]
	return ["b_wait","b_dive" if ph==RALLY and poss==human else ""]
func release(i:=-2,pw:=-1.0):
	if i==-2: i=ctl
	if ph==AIM and i==server and is_h(i) and I(i).charge_t>=0:
		var q=power_now(i) if pw<0 else pw; I(i).charge_t=-1.0; var per=absf(q-0.76); emit({"e":"judge","lab":"perfect" if per<0.07 else "great" if per<0.14 else "ok" if q>0.34 and q<=0.86 else "early" if q<=0.34 else "late","p":server,"kind":"serve"})
		begin_toss(q,serve_aim,I(i).jump,0.22 if per<0.07 else 0.45)
func press2(i:=-2,at:=-1.0): # second button
	if i==-2: i=ctl
	if not is_h(i): return
	var u=I(i); var now=t if at<0 else clampf(at,t-0.45,t+0.05)
	if ph==AIM and i==server and u.charge_t<0: u.jump=not u.jump; emit({"e":"servetype"})
	elif ph==RALLY and not plan.is_empty() and plan.get("p",-1)==i:
		if plan.type=="spike" or (plan.type=="set" and touches==1):
			if u.tap_t<0 and plan.tc-now<0.75: u.tap2=true; u.tap_t=now
		elif plan.type in ["bump","dig","none","dive"]: human_dive(i)
func human_dive(who:=-2):
	if who==-2: who=ctl
	var p=pl[who]
	if p.busy>t: return
	# find a ball position within diving distance
	for i in range(int((t-path_t0)/DT)+8,path.size()):
		var c=path[i]
		if c.y<=0.38 or i==path.size()-1:
			var d=p.pos.distance_to(Vector2(c.x,c.z)); var k="dive"
			if d>1.95: # too far for two arms: stretch one hand under the ball
				k="pancake"
				while i<path.size()-2 and path[i+1].y>R+0.004 and path[i].y>0.17: i+=1
				c=path[i]; d=p.pos.distance_to(Vector2(c.x,c.z))
			var tc=path_t0+i*DT
			if c.z*side(p.team)>0 and d<3.0 and tc-t<0.80: plan={"p":p.i,"type":"dive","dv":k,"tc":tc,"pc":c,"stand":Vector2(c.x,c.z),"team":p.team,"t_made":t}; I(who).tap_t=tc
			start_dive(p,c,maxf(tc-t,0.18),k); return
func start_dive(p:Ply,c:Vector3,T:float,k:="dive"):
	var d=Vector2(c.x,c.z)-p.pos; var L=d.length(); d=d/L if L>0.05 else fwd(p.team); p.yaw=atan2(d.x,d.y); T=maxf(T,0.12)
	if k=="dive" and L<1.25: k="sprawl" # short and low: lunge and slide on the chest
	var rch={"dive":0.95,"sprawl":0.80,"pancake":1.28}[k]; var go=clampf(L-rch,0.0,{"dive":1.7,"sprawl":0.6,"pancake":1.75}[k]); if not plan.is_empty() and plan.get("p",-1)==p.i: plan["dv"]=k
	p.lunge=d*go/T; p.lunge_t=T; act(p,k,0.32-minf(0.32,T),1.0); p.busy=t+T+{"dive":1.15,"sprawl":0.78,"pancake":1.22}[k]; p.vel=Vector2.ZERO; tire(p,0.045); p.knee=minf(1.0,p.knee+(0.15 if aches else 0.0)); emit({"e":"dive","p":p.i,"k":k})
func st_toss():
	var p=pl[server]; var i=toss_info
	if t>=i.rel and held>=0:
		var f=fwd(p.team); bp=Vector3(p.pos.x+f.x*0.40,1.92*p.h,p.pos.y+f.y*0.40); held=-1; launch(solve(bp,i.c,i.hit-t))
	if held<0:
		var r=istep(bp,bv,bs); bp=r[0]; bv=r[1]
	if i.jump:
		if t>i.rel+0.10 and p.act=="toss": p.act=""; p.tgt=Vector2(i.c.x,i.c.z)-fwd(p.team)*0.55+w(p.team,0.16,0); p.busy=0.0; p.fast=1.0
		if t>=i.st and p.act=="": p.tgt=Vector2(i.c.x,i.c.z)-fwd(p.team)*0.40+w(p.team,0.16,0); act(p,"spike",0.0); p.busy=i.hit+0.8
		if p.t_jump<0 and t>=i.st+0.30: p.t_jump=t; p.vy=sqrt(2*G*jump_h(p))
	if t>=i.hit: do_serve()
func holding()->bool: # a friend's tap is still travelling: the ball waits on his arms for that blink of an eye
	if plan.is_empty() or not plan.has("p") or not seats.has(plan.p) or plan.get("type","none")=="none": return false
	var u=seats[plan.p]; return u.lag>0.0 and u.tap_t<0.0 and t>=plan.tc-0.003 and t<plan.tc+u.lag
func st_rally():
	if holding(): path_t0+=DT; land_t+=DT; if attack.has("tc") and attack.get("p",-1)==plan.p: attack["tc"]=attack.tc+DT
	if holding(): run_blockers(); return
	# ball
	var r=istep(bp,bv,bs); var q:Vector3=r[0]
	if net_hit(bp,q):
		var n=after_net(bp,q,r[1]); q=n[0]; r=n; bs=Vector3.ZERO; emit({"e":"net","pos":q,"v":bv.length()})
		if last_kind in ["spike","serve","tip","free"]: netted=true
	bv=r[1]; track.append(q)
	if track.size()>260: track.remove_at(0)
	if attack.get("done",false) and not attack.get("blocked",true): try_block(bp,q)
	if attack.get("blocked",false) and attack.get("fresh",false): attack.fresh=false; return
	bp=q
	if bp.y<=R: floor_hit(); return
	run_plan(); run_blockers()
func run_blockers():
	if not attack.has("pc"): return
	for b in blockers:
		var p=pl[b.p]
		if b.done: continue
		if is_h(b.p):
			var tp=I(b.p).tap_t
			if tp>0 and p.busy<=t:
				b["d"]=tp-(attack.get("tc0",attack.tc)-0.27); jump_block(p,b,clampf(t-tp,0.0,0.3))
				if ph!=RALLY: return
			elif tp<0 and t>attack.tc+0.05: b.done=true
		elif t>=b.tj and p.busy<=t:
			if absf(p.pos.x-attack.pc.x)<1.5 and absf(p.pos.y)<1.1:
				jump_block(p,b)
				if ph!=RALLY: return
			else: b.done=true
func jump_block(p:Ply,b:Dictionary,ago:=0.0): # ago: the tap was made this long ago on the friend's phone
	b.done=true; act(p,"block",0.20+ago); p.busy=t+0.95-ago; p.t_jump=t+0.10-ago; if ago>0.10: var x=ago-0.10; var v0=sqrt(2*G*jump_h(p)*0.8); p.vy=v0-G*x; p.y=maxf(0.002,v0*x-0.5*G*x*x)
	p.yaw=atan2(fwd(p.team).x,fwd(p.team).y); p.vel*=0.3; tire(p,0.022); emit({"e":"jump","p":p.i})
	if drs and foul(p.i,"net",0.016): return
func try_block(a:Vector3,q:Vector3):
	var tm=1-pl[attack.by].team; var zb=side(tm)*0.10
	if (a.z-zb)*(q.z-zb)>0: return
	var k=(a.z-zb)/(a.z-q.z); var c=a.lerp(q,k); attack.blocked=true; attack["fresh"]=false
	for b in blockers:
		var p=pl[b.p]
		if p.act!="block" or not p.air(): continue
		var top=p.reach()+p.y+0.07; var dx=c.x-p.pos.x
		if c.y>top+R*0.6 or c.y<p.reach()+p.y-0.55 or absf(dx)>0.42*(1.0-0.35*attack.get("pierce",0.0)): continue
		var cen=clampf(1.0-absf(dx)/0.44,0,1); var ov=clampf((top-c.y)/0.35,0,1); var qb=cen*0.55+ov*0.35+p.blk*0.2+gauss(0.14)-0.42*attack.get("pierce",0.0)
		var h=is_h(b.p)
		if h:
			var d=absf(b.get("d",1.0)); qb+=0.22 if d<0.07 else 0.08 if d<0.14 else -0.12
			emit({"e":"judge","lab":"perfect" if d<0.07 else "great" if d<0.14 else "ok","p":b.p,"kind":"block"})
		var v=bv; var s=side(tm); bp=c; attack.fresh=true; last_team=tm; last_p=b.p; last_kind="block"; touches=0; rally_len+=1
		if qb>0.62: # stuffed straight down
			bv=Vector3(v.x*0.35+dx*5.0,-rng.randf_range(4.5,8.5),-s*absf(v.z)*rng.randf_range(0.28,0.5)); attack["stuff"]=true; bp.z=-s*0.16
			launch(bv); sting(b.p,v.length()); emit({"e":"hit","kind":"block","p":b.p,"pos":c,"v":v.length(),"q":qb,"stuff":true}); assign(1-tm)
		elif qb>0.30: # slowed down, playable
			bv=Vector3(v.x*0.4+dx*6.0,rng.randf_range(2.6,4.6),s*absf(v.z)*rng.randf_range(0.14,0.34)); bp.z=s*0.22; launch(bv); sting(b.p,v.length()); emit({"e":"hit","kind":"block","p":b.p,"pos":c,"v":v.length(),"q":qb,"stuff":false}); assign(tm)
		else: # off the hands and out
			bv=Vector3(signf(dx+gauss(0.05))*rng.randf_range(4,8),rng.randf_range(2.0,5.0),s*absf(v.z)*rng.randf_range(0.3,0.6)); bp.z=s*0.22; launch(bv); sting(b.p,v.length()); emit({"e":"hit","kind":"block","p":b.p,"pos":c,"v":v.length(),"q":qb,"stuff":false,"tool":true}); assign(tm)
		return
func run_plan():
	if plan.is_empty() or not plan.has("p") or plan.type=="none": return
	var p=pl[plan.p]; var h=is_h(plan.p); var ty=plan.type
	if ty=="spike": run_spike(p,h); return
	var lead={"bump":0.42,"dig":0.24,"set":0.42,"dive":0.32}[ty]
	if not plan.has("started") and t>=plan.tc-lead and (h==false or ty!="dive" or true):
		plan["started"]=true
		if not p.down():
			if ty=="dive": start_dive(p,plan.pc,plan.tc-t,plan.get("dv","dive"))
			else:
				act(p,ty,lead-(plan.tc-t)); p.busy=maxf(p.busy,plan.tc+0.16); plan["f"]=face_dir(p,plan.pc)
	if t<plan.tc-0.003: return
	var late=0.0
	if h and I(p.i).tap_t<0: late=0.10+I(p.i).lag
	var pan=ty=="dive" and plan.get("dv","")=="pancake"
	if t<plan.tc+late-0.003 and bp.y>(0.19 if pan else 0.35) and bp.y+bv.y*DT>R+0.01: return
	# can the player actually reach it?
	var off={"bump":0.52,"dig":0.60,"set":0.10,"dive":1.28 if pan else 0.95}[ty]; var f:Vector2=plan.get("f",Vector2(sin(p.yaw),cos(p.yaw))) if ty!="dive" else Vector2(sin(p.yaw),cos(p.yaw)); var hand=p.pos+f*off; var d=hand.distance_to(Vector2(bp.x,bp.z)); var rc={"bump":0.85,"dig":0.92,"set":0.70,"dive":1.05}[ty]+(0.12 if h else 0.0)
	if ty=="dive" and d<rc and not tut: # a full stretch does not always get there: fast balls beat it
		var pm=0.20+maxf(0.0,bv.length()-7.0)*0.047+(0.12 if pan else -0.06 if plan.get("dv","")=="sprawl" else 0.0)+(0.34 if last_kind=="block" and attack.get("stuff",false) else 0.0)-(p.rec-0.5)*0.35-(skill[p.team]-0.6)*0.35
		if h: pm*=0.62 if I(p.i).tap_t>0 and absf(I(p.i).tap_t-plan.tc)<0.22*windows else 1.0
		if rng.randf()<clampf(pm,0.05,0.93): emit({"e":"miss","p":p.i,"dv":plan.get("dv","")}); plan={}; return
	if d<rc:
		if h and I(p.i).tap2 and ty=="set": dump(p); return
		contact()
	else: emit({"e":"miss","p":p.i}); plan={}
func dump(p:Ply): # setter attacks on two
	var c=bp; touches+=1; last_team=p.team; last_p=p.i; last_kind="tip"; var opp=1-p.team; var Q=quality(p,"set"); plan={}; emit({"e":"judge","lab":Q.lab,"p":p.i,"kind":"tip"})
	var aim=Vector2(-I(p.i).mv.x*3.0+gauss(0.3),2.6+gauss(0.3)); var b=w(opp,aim.x,aim.y); launch(clear_net(c,Vector3(b.x,R,b.y),arc_T(c.y,R,3.2),0.15)); emit({"e":"hit","kind":"tip","p":p.i,"pos":c,"v":bv.length(),"q":Q.q}); poss=opp; arrange_after_attack(p.team); assign(opp)
func run_spike(p:Ply,h:bool):
	if t>=plan.go and not plan.has("run"): plan["run"]=true; p.tgt=plan.stand; p.fast=1.0
	if not plan.has("started") and t>=plan.tc-0.68:
		plan["started"]=true; var d=p.pos.distance_to(plan.stand)
		if d>1.7: # late: can only push it over
			attack={}; plan["type"]="bump"; var c2=null
			for i in range(int((t-path_t0)/DT),path.size()):
				if path[i].y<1.0: c2=i; break
			if c2==null: plan={}; return
			plan.tc=path_t0+c2*DT; plan.pc=path[c2]; plan.stand=Vector2(path[c2].x,path[c2].z)-fwd(p.team)*0.5; p.tgt=plan.stand; plan.erase("started"); return
		act(p,"spike",0.0); p.busy=plan.tc+0.62; p.tgt=plan.stand; p.yaw=atan2(fwd(p.team).x,fwd(p.team).y)
	if plan.has("started") and p.t_jump<0 and t>=plan.tc-0.38: p.t_jump=t; p.vy=sqrt(2*G*jump_h(p))
	if t<plan.tc-0.003: return
	if h and I(p.i).tap_t<0 and t<plan.tc+0.13+I(p.i).lag: return
	var d2=p.pos.distance_to(plan.stand)
	if d2<0.95:
		if h and (I(p.i).tap2 or I(p.i).tap_t<0): plan.type="tip"
		contact()
	else: emit({"e":"miss","p":p.i}); plan={}
func outcome(inn:bool)->Array: # who wins and why, if the ball is called in or out
	var sd=0 if bp.z*side(0)>0 else 1; var why=""; var win=1-sd; var kp=last_p
	if inn: why="net" if netted and last_team==sd else "own" if last_team==sd else "ace" if last_kind=="serve" else "block" if last_kind=="block" else "kill"
	else:
		win=1-last_team; why="out"
		if last_kind=="block" and attack.has("by"): kp=attack.by; why="tool"
	if why in ["out","net"] and last_kind=="serve": why="serve_"+why
	return [win,why,kp]
func floor_hit():
	bp.y=R; var inn=absf(bp.x)<=HW+R and absf(bp.z)<=HL+R; var m=minf(HW+R-absf(bp.x),HL+R-absf(bp.z)); var called=inn
	if drs and absf(m)<0.13 and rng.randf()<0.42*(1.0-absf(m)/0.13)+0.06: called=not inn # the umpire is human too
	var o=outcome(called); last_call={"type":"line","in":inn,"called":called,"m":m,"pos":bp,"by":last_team,"alt":outcome(not called),"path":track.duplicate(),"kind":last_kind,"at":t}
	emit({"e":"floor","pos":bp,"in":called,"v":bv.length(),"m":m}); bv=Vector3(bv.x*0.55,absf(bv.y)*0.55,bv.z*0.55); bs=Vector3.ZERO; end_rally(o[0],o[1],o[2])
func foul(p:int,kind:String,ch:float)->bool: # net touch or foot fault; the umpire does not see them all
	if is_h(p): ch*=0.25
	if tut or rng.randf()>=ch*lerpf(1.6,0.7,skill[pl[p].team]): return false
	if rng.randf()<0.66:
		last_call={"type":kind,"called":true,"p":p,"by":pl[p].team,"at":t,"pos":bp,"path":track.duplicate()}
		if ph==TOSS: held=-1
		emit({"e":"foul","kind":kind,"p":p}); end_rally(1-pl[p].team,kind,p); return true
	missed.append({"type":kind,"p":p,"team":pl[p].team}); return false
func snap_state()->Dictionary:
	var st=[]
	for p in pl: st.append(p.stats.duplicate())
	return {"score":score.duplicate(),"sets":sets.duplicate(),"set_no":set_no,"set_scores":set_scores.duplicate(true),"rot":[rot[0].duplicate(),rot[1].duplicate()],"serving":serving,"longest":longest,"stats":st,"streak":streak.duplicate(),"rally":rally_len}
func end_rally(win:int,why:String,kp:int,redo:=false):
	if tut: ph=DEAD; ph_t=t; plan={}; attack={}; blockers=[]; emit({"e":"fed","win":win,"why":why}); return
	if not redo: last_call["undo"]=snap_state(); last_call["win"]=win
	var P=pl[kp].stats
	match why:
		"ace": P.ace+=1
		"block": P.block+=1
		"kill","tool": P.kill+=1
		"out","net","serve_out","serve_net","foot": P.err+=1
	var pts=2 if smash2 and why=="kill" and last_kind=="spike" else 1
	ph=DEAD; ph_t=t; plan={}; attack={}; blockers=[]; longest=maxi(longest,rally_len); var so=win!=serving; var setend=false; var mend=false; streak[win]+=1; streak[1-win]=0; ai_look=true
	if not noscore:
		score[win]+=pts; var tg=set_target(); setend=score[win]>=tg and score[win]-score[1-win]>=2
		if setend: sets[win]+=1; set_scores.append(score.duplicate()); mend=sets[win]>best_of/2
	if dyn and human>=0 and not redo: skill[1-human]=clampf(skill[1-human]+(0.020+0.012*maxi(0,streak[human]-2) if win==human else -0.026-0.014*maxi(0,streak[1-human]-2)),0.28,0.92) # plays up or down to your level
	emit({"e":"point","win":win,"why":why,"p":kp,"score":score.duplicate(),"set_end":setend,"match_end":mend,"rally":rally_len,"redo":redo,"pts":pts})
	if so:
		var q=rot[win]; q.push_back(q.pop_front()); emit({"e":"rotate","team":win})
	serving=win
	for p in pl: p.zip=maxf(0.0,p.zip-1.0); p.slowt=maxf(0.0,p.slowt-1.0)
	for p in pl: p.eye=-1; p.hurt=false; p.fast=0.4; p.tgt=p.pos; p.t_jump=-1.0 if not p.air() else p.t_jump
	set_over=setend
	if mend: ph=OVER
	elif setend: set_no+=1; score=[0,0]
func finish_now(): # time attack: the clock ran out
	if ph!=OVER: ph=OVER; ph_t=t; plan={}; emit({"e":"time","win":0 if score[0]>=score[1] else 1})
func fresh_set(): touts=[2,2]; reviews=[2,2]; subs=[6,6]; streak=[0,0]
func st_dead():
	bounce()
	if tut or t<wait_until: return
	if ai_look and t-ph_t>1.1: # the computer captain thinks: review? time-out?
		ai_look=false
		for tm in 2:
			if tm==human or people(tm): continue
			if last_call.get("win",tm)!=tm and reviews[tm]>0:
				if last_call.get("type","")=="line" and last_call.in!=last_call.called and last_call.alt[0]==tm and rng.randf()<0.75: review(tm,"line"); return
				if missed.any(func(f): return f.team!=tm) and rng.randf()<0.5: review(tm,missed[0].type); return
			if touts[tm]>0 and not set_over and (streak[1-tm]>=4 or streak[1-tm]>=3 and score[1-tm]>=set_target()-3) and rng.randf()<0.7: timeout(tm); return
	if t-ph_t>dead_time+(DRS_T if can_ask(human) else 0.0):
		if set_over and not noscore: set_over=false; fresh_set(); start_break("set",0,brk_len[1])
		else: to_setup()
const DRS_T:=2.2
func can_ask(tm:int)->bool: # is there something this team could have checked?
	if tm<0 or not drs or reviews[tm]<=0 or not last_call.has("undo") or last_call.has("used") or last_call.get("win",tm)==tm: return false
	return last_call.get("type","")!="line" or absf(last_call.get("m",9.0))<0.6 or missed.any(func(f): return f.team!=tm)
func ask_left(tm:int)->float: return clampf(dead_time+DRS_T-0.1-(t-ph_t),0.0,9.0) if ph==DEAD and can_ask(tm) else 0.0
func people(tm:int)->bool:
	for i in seats:
		if pl[i].team==tm: return true
	return false
# ---------- reviews
func review(tm:int,kind:String)->Dictionary:
	if ph!=DEAD and ph!=OVER or reviews[tm]<=0 or last_call.is_empty() or last_call.has("used") or not last_call.has("undo"): return {}
	var L=last_call; var res="stands"; var o=[]
	if kind=="line" and L.type=="line":
		if absf(L.m)<0.012: res="umpire"
		elif L.in!=L.called and L.alt[0]==tm and L.win!=tm: res="over"; o=L.alt
	elif kind!="line":
		for f in missed:
			if f.type==kind and f.team!=tm and L.win!=tm: res="over"; o=[tm,kind,f.p]
	if res=="stands": reviews[tm]-=1
	L["used"]=true; wait_until=t+8.5; ph_t=t+5.6; ai_look=false
	var e={"e":"review","team":tm,"kind":kind,"res":res,"m":L.get("m",0.0),"in":L.get("in",false),"pos":L.get("pos",bp),"path":L.path,"p":o[2] if o.size() else L.get("p",-1),"left":reviews[tm],"line":L.type=="line"}; emit(e)
	if res=="over":
		var u=L.undo; score=u.score.duplicate(); sets=u.sets.duplicate(); set_no=u.set_no; set_scores=u.set_scores.duplicate(true); rot=[u.rot[0].duplicate(),u.rot[1].duplicate()]; serving=u.serving; longest=u.longest; streak=u.streak.duplicate(); rally_len=u.rally
		for i in 12: pl[i].stats=u.stats[i].duplicate()
		var ta=ph_t; end_rally(o[0],o[1],o[2],true); ph_t=ta
	return e
# ---------- time-outs, changes, tiredness
func timeout(tm:int)->bool:
	if not ph in [DEAD,SETUP] or touts[tm]<=0 or noscore or set_over: return false
	touts[tm]-=1; streak=[0,0]; start_break("timeout",tm,brk_len[0]); return true
func start_break(kind:String,tm:int,ln:float):
	ph=BREAK; ph_t=t; brk={"kind":kind,"team":tm,"end":t+ln}; var was=ends; if kind=="set" and switch_ends and cnt(0)>1: ends=(set_no-1)%2
	brk["turn"]=was!=ends; plan={}; attack={}; blockers=[]; held=-1; bp=Vector3(HW+1.2,R,0.8); bv=Vector3.ZERO
	for tm2 in 2:
		var n=cnt(tm2)
		for k in n:
			var p=pl[on[tm2][k]]; var a=TAU*(k+0.5)/(n+1)+PI*0.5; p.act=""; p.busy=0.0; p.fast=0.55; p.tgt=w(tm2,sin(a)*0.95,HL*0.55+cos(a)*0.95); p.via.clear()
			if was!=ends: # round the posts to the other half, each team past its own post
				var x=(HW+2.9)*side(tm2); p.fast=0.72; p.via=[Vector2(x,-side(tm2)*(2.6+k*0.35)),Vector2(x,side(tm2)*(2.2+k*0.2))]
			elif kind=="rain": p.tgt=Vector2(HW+1.9+(k%2)*0.7,side(tm2)*(1.6+k*0.85)); p.fast=0.8 # off the ground, under the umbrellas
	emit({"e":"break","kind":kind,"team":tm,"len":ln,"turn":was!=ends})
func huddle(tm:int)->Vector2: return w(tm,0,HL*0.55)
func st_break():
	if t>=brk.end: end_break()
func end_break():
	if ph!=BREAK: return
	for tm in 2:
		var g=(0.42 if brk.kind=="set" else 0.30*coach[tm] if brk.team==tm else 0.16)
		for i in on[tm]: pl[i].sta=minf(1.0,pl[i].sta+g)
	if brk.kind=="set":
		for i in 2:
			for b in bench[i]: b["sta"]=1.0
	for p in pl: p.via.clear()
	emit({"e":"resume"}); to_setup()
func tired_one(tm:int)->int: # coach's advice: who should come off
	var b=-1; var bs2=0.42
	for i in on[tm]:
		if pl[i].sta<bs2: bs2=pl[i].sta; b=i
	return b
func swap_in(slot:int,bi:int)->bool:
	var p=pl[slot]; var tm=p.team
	if not ph in [DEAD,SETUP,BREAK] or subs[tm]<=0 or bi<0 or bi>=bench[tm].size() or seats.has(slot) or lib_at[tm]==slot: return false
	var b=bench[tm][bi]
	for k in Ply.SWAP:
		var o=p.get(k); p.set(k,b.get(k,fresh_(k,o))); b[k]=o
	subs[tm]-=1; gate_in(p); emit({"e":"sub","p":slot,"team":tm,"name":p.name,"num":p.num,"out":b.name,"onum":b.num}); return true
var aches:=true # a hard smash stings the palm, a dive scrapes the knees; water and rest help
func sting(i:int,v:float): if aches: pl[i].hand=minf(1.0,pl[i].hand+0.02+maxf(0.0,v-14.0)*0.006)
func refresh(tm:int,k:String): # what the team takes in a break: water, glucose or a snack
	for i in on[tm]:
		var p=pl[i]
		match k:
			"water": p.sta=minf(1.0,p.sta+0.14); p.hand*=0.45; p.knee*=0.55
			"glucose": p.sta=minf(1.0,p.sta+0.07); p.zip=6.0
			"snack": p.sta=minf(1.0,p.sta+0.05); p.slowt=10.0
func tire(p:Ply,a:float):
	if stamina and not tut: p.sta=maxf(0.0,p.sta-a*lerpf(1.15,0.85,p.spd)*(0.72 if p.slowt>0.0 else 1.0))
var stamina:=true; var drs:=false; var dyn:=false; var noscore:=false; var smash2:=false; var no_block:=false; var power_k:=1.0; var jump_k:=1.0
var touts:=[2,2]; var reviews:=[2,2]; var subs:=[6,6]; var streak:=[0,0]; var bench:=[[],[]]; var brk:={}; var brk_len:=[18.0,12.0]; var coach:=[1.25,1.0]
var last_call:={}; var missed:=[]; var track:=PackedVector3Array(); var set_over:=false; var ai_look:=false; var wait_until:=0.0
var dead_time:=3.4
var hold:=0.0 # match-point moment: serve waits until this time
var wet:=0.0 # 0 dry .. 1 rain: ball a little slippery
var auto_aim:=false # joystick switched off: the game picks the target
var tut:=false; var idle_team:=-1; var free_move:=false # training: nobody scores, the trainer feeds the balls
func bounce():
	var r=istep(bp,bv,Vector3.ZERO)
	if net_hit(bp,r[0]): r=after_net(bp,r[0],r[1])
	bp=r[0]; bv=r[1]
	if bp.y<R: bp.y=R; bv=Vector3(bv.x*0.78,-bv.y*0.62 if absf(bv.y)>0.5 else 0.0,bv.z*0.78)
func move_players():
	for p in pl:
		if p.off: continue
		var vm=lerpf(4.6,6.0,p.spd)*p.fast*p.eff()*(1.0-0.09*wet*wet); var free=p.busy<=t; var want=Vector2.ZERO; var plays=not plan.is_empty() and plan.get("p",-1)==p.i
		if p.act!="" and not free and not p.air() and p.act in ["bump","dig","set"]: want=(p.tgt-p.pos)*5.0; want=want.limit_length(vm*0.75) # small steps while playing the ball
		elif p.act=="spike" and p.t_jump<0: want=((p.tgt-p.pos)/maxf(plan.get("tc",t+0.5)-0.38-t,0.08)).limit_length(5.5)
		elif free and not p.air() and t>=p.react:
			if p.via.size(): # walking round something
				if p.pos.distance_to(p.via[0])<0.6: p.via.pop_front()
			var d=(p.via[0] if p.via.size() else p.tgt)-p.pos; var L=d.length(); var ins=Vector2.ZERO
			var mv=I(p.i).mv if is_h(p.i) else Vector2.ZERO
			if is_h(p.i) and (ph==RALLY and not tut or free_move) and mv.length()>0.18 and not (plays and plan.type in ["spike","set"]): # stick control
				ins=Vector2(mv.x,-mv.y)*side(p.team); want=ins*vm
				if plays and L<0.8: want=want*0.35+d*5.0
				for b in blockers:
					if b.p==p.i: want.y=(side(p.team)*0.52-p.pos.y)*4.0
			elif L>0.03 and (assist or ph!=RALLY or not is_h(p.i) or plays and (L<0.8 or plan.type in ["spike","set"])): want=d/L*minf(vm,L*6.5+0.25)
		if p.air():
			want=p.vel
			if plan.get("p",-1)==p.i and holding(): continue
		p.vel=p.vel.move_toward(want,15.0*DT if want.length()>0.1 else 22.0*DT)
		if p.act=="spike" and p.t_jump<0: p.vel=want
		if wet>0.5 and ph==RALLY and free and not tut and cnt(p.team)>1 and not plays and p.vel.length()>4.2 and rng.randf()<0.00022*wet*(0.5 if is_h(p.i) else 1.0): # the foot goes away on the mud
			p.lunge=p.vel*0.55; p.lunge_t=0.35; act(p,"sprawl",0.0); p.busy=t+1.15; p.vel=Vector2.ZERO; emit({"e":"slip","p":p.i})
		if stamina and ph==RALLY and not tut: p.sta=maxf(0.0,p.sta-p.vel.length()*DT*0.0011*(0.72 if p.slowt>0.0 else 1.0))
		elif stamina: p.sta=minf(1.0,p.sta+0.006*DT); p.hand=maxf(0.0,p.hand-0.006*DT); p.knee=maxf(0.0,p.knee-0.004*DT)
		if p.lunge_t>0: p.lunge_t-=DT; p.pos+=p.lunge*DT
		elif p.down() and not free: p.pos+=p.lunge*maxf(0.0,0.25+p.lunge_t)*DT; p.lunge_t-=DT; p.vel=Vector2.ZERO
		else: p.pos+=p.vel*DT
		var s=side(p.team)
		if ph!=SETUP and ph!=BREAK and p.pos.y*s<0.34: p.pos.y=0.34*s; p.vel.y=0.0
		p.pos=p.pos.clamp(Vector2(-9.5,-14),Vector2(9.5,14))
		if free and p.act!="": p.act=""
		# facing
		var ty:float; var bd=Vector2(bp.x,bp.z)-p.pos
		if p.down() and not free: ty=p.yaw # lying or sliding: the body stays the way it fell
		elif ph==BREAK and p.via.is_empty() and p.pos.distance_to(p.tgt)<0.5: var hc=huddle(p.team)-p.pos; ty=atan2(hc.x,hc.y)
		elif ph==DEAD and p.hurt: ty=p.yaw
		elif ph==DEAD and p.eye>=0 and p.vel.length()<1.2: var ed=pl[p.eye].pos-p.pos; ty=atan2(ed.x,ed.y)
		elif ph in [SETUP,IDLE,DEAD,OVER,BREAK]: ty=atan2(p.vel.x,p.vel.y) if p.vel.length()>0.6 else atan2(fwd(p.team).x,fwd(p.team).y)
		elif plays and plan.has("f") and not free: ty=atan2(plan.f.x,plan.f.y)
		elif p.act in ["spike","tip","block","serve","toss"]: ty=p.yaw
		elif p.vel.length()>3.0 and not is_back(p): ty=atan2(p.vel.x,p.vel.y)
		elif p.team==serving and p.i!=server and (ph in [AIM,TOSS] or (ph==RALLY and bp.z*s>0.0 and last_team==p.team and rally_len<=1)): ty=atan2(fwd(p.team).x,fwd(p.team).y) # own serve: eyes on the net, not on the server
		else: ty=atan2(bd.x,bd.y) if bd.length()>1.2 else atan2(fwd(p.team).x,fwd(p.team).y)
		p.yaw=lerp_angle(p.yaw,ty,1.0-exp(-11.0*DT))
		if p.t_jump>0 and t>=p.t_jump and not p.air() and p.vy<=0: p.vy=sqrt(2*G*jump_h(p)*(0.8 if p.act=="block" else 1.0))
		if p.vy>0 or p.y>0:
			p.y+=p.vy*DT-0.5*G*DT*DT; p.vy-=G*DT
			if p.y<=0: p.y=0; p.vy=0; p.t_jump=-1.0
		p.stance="netready" if front(p.i) and p.team!=poss and absf(p.pos.y)<1.9 and ph==RALLY else "ready"
func is_back(p:Ply)->bool: # small sideways / backward steps keep facing the ball
	return p.pos.distance_to(p.tgt)<1.3
