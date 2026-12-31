class_name Book extends RefCounted
# The scorer's book: every point, every serve, every attack and block of the match. Listens to the rules, changes nothing.
var sim:Sim
var pts:=[] # {w,why,p,n,r,s:[a,b],set}: who won it, how, by whom, how many touches, the score after it
var atk:=[] # {t,p,k,v,a,b,res}: attacks, from a to b in the attacker's own view; res kill, out, net, block, dug
var srv:=[] # serves in the same way; res ace, out, net, in
var blk:=[] # {t,p,x,y,res}: where on the net a block touched the ball; res stuff, touch, tool
var pt:={} # name -> {srv,att,kill,ace,blk,dig,err,vs,vv,jump,team}
var gun:={"serve":{"v":0.0,"m":0.0,"n":"","t":-99.0,"tm":0,"L":[]},"spike":{"v":0.0,"m":0.0,"n":"","t":-99.0,"tm":0,"L":[]},"jump":{"v":0.0,"m":0.0,"n":"","t":-99.0,"tm":0}} # speeds in km/h, jump in cm; they stay until the next one
var mom:=0.0 # -1 theirs .. 1 ours
var run:=[0,0] # points in a row
var pend:=-1; var rot_t:=-99.0; var rot_tm:=0; var last:={}; var cur:={}; var turn:=0; var rev:=0; var jp:=-1; var jy:=0.0; var set_i:=0; var seq:=0
func setup(s:Sim): sim=s
func row(i:int)->Dictionary:
	var p=sim.pl[i]; var k="%d|%s"%[p.team,p.name]
	if not pt.has(k): pt[k]={"team":p.team,"name":p.name,"num":p.num,"role":p.role,"srv":0,"att":0,"kill":0,"ace":0,"blk":0,"dig":0,"err":0,"vs":0.0,"vv":0.0,"jump":0.0,"set":0}
	return pt[k]
func own(tm:int,p:Vector3)->Vector2: return Vector2(p.x,p.z)*sim.side(tm)
func km(v:float)->int: return int(round(v*3.6))
func shoot(k:String,i:int,v:float):
	var g=gun[k]; g.v=v; g.t=sim.t; g.n=sim.pl[i].name; g.tm=sim.pl[i].team; g.m=maxf(g.m,v); seq+=1
	if g.has("L"):
		g.L.append(v)
		if g.L.size()>6: g.L.pop_front()
func smash(r:Dictionary,p:int,v:float): r.vv=maxf(r.vv,v); shoot("spike",p,v)
func done(res:String,p:Vector3): # the shot that is in the air has ended
	if cur.is_empty(): return
	cur["b"]=own(cur.t,p); cur["res"]=res; last=cur; cur={}; seq+=1
func tick(): # the height of a jump is read while the player is in the air
	if jp>=0:
		var y=sim.pl[jp].y
		if y>=jy: jy=y
		else: shoot("jump",jp,jy*100.0); var r=row(jp); r.jump=maxf(r.jump,jy*100.0); jp=-1
func note(e:Dictionary):
	match e.e:
		"setup":
			cur={}; jp=-1; turn+=1
			if pend>=0: rot_t=sim.t; rot_tm=pend; pend=-1; seq+=1
		"hit":
			var p:int=e.p; var tm:int=sim.pl[p].team; var r=row(p); var v=e.get("v",0.0)*3.6
			if not cur.is_empty() and e.kind!="block" and tm!=cur.t: done("dug" if cur.k!="serve" else "in",e.pos)
			match e.kind:
				"serve": r.srv+=1; r.vs=maxf(r.vs,v); cur={"t":tm,"p":p,"n":r.name,"k":"serve","v":v,"a":own(tm,e.pos),"j":e.get("jump",false)}; srv.append(cur); shoot("serve",p,v)
				"spike","tip","roll": r.att+=1; cur={"t":tm,"p":p,"n":r.name,"k":e.kind,"v":v,"a":own(tm,e.pos)}; atk.append(cur); if e.kind=="spike": smash(r,p,v)
				"block": blk.append({"t":tm,"p":p,"n":r.name,"x":own(tm,e.pos).x,"y":e.pos.y,"res":"stuff" if e.get("stuff",false) else "tool" if e.get("tool",false) else "touch"}); done("block",e.pos)
				"set": r.set+=1
				"dig","dive": if v>39.0: r.dig+=1
			if e.kind=="spike" or e.kind=="serve" and e.get("jump",false) or e.kind=="block": jp=p; jy=sim.pl[p].y
		"floor": done(("ace" if cur.get("k","")=="serve" else "kill") if e["in"] else "out",e.pos)
		"net": if not cur.is_empty() and cur.k!="block": cur["net"]=true
		"rotate": pend=e.team
		"point": point(e)
		"review": rev+=1
func point(e:Dictionary):
	if sim.noscore: return
	if e.get("redo",false) and pts.size(): var o=pts.pop_back(); undo(o) # the review took the last point back
	if not cur.is_empty(): done("net" if e.why in ["net","own","serve_net"] else "out" if e.why in ["out","serve_out"] else "in",sim.bp)
	if last.size() and last.get("open",true):
		last["open"]=false
		if e.why in ["net","serve_net","own"] and last.t!=e.win: last["res"]="net"
	if e.p>=0:
		var r=row(e.p)
		match e.why:
			"ace": r.ace+=1
			"kill","tool":
				r.kill+=1
				if e.why=="tool" and last.size(): last["res"]="kill"
			"block": r.blk+=1
			"out","net","serve_out","serve_net","foot": r.err+=1
	pts.append({"w":e.win,"why":e.why,"p":e.p,"n":sim.pl[e.p].name if e.p>=0 else "","r":int(e.rally),"s":e.score.duplicate(),"set":set_i,"m0":mom,"run0":run.duplicate()})
	run[e.win]+=1; run[1-e.win]=0; mom=clampf(mom*.80+(.26 if e.win==0 else -.26)*(1.0+.12*mini(4,run[e.win]-1)),-1.0,1.0); seq+=1
	if e.set_end: set_i+=1
func undo(o:Dictionary):
	mom=o.m0; run=o.run0; set_i=o.set
	if o.p>=0:
		for k in pt:
			if pt[k].name!=o.n or pt[k].team!=sim.pl[o.p].team: continue
			var f={"ace":"ace","kill":"kill","tool":"kill","block":"blk","out":"err","net":"err","serve_out":"err","serve_net":"err","foot":"err"}.get(o.why,""); if f!="": pt[k][f]=maxi(0,pt[k][f]-1)
func this_set()->Array: return pts.filter(func(q): return q.set==set_i) if pts.size() and pts[-1].set==set_i else pts.filter(func(q): return pts.size()>0 and q.set==pts[-1].set)
func pct(tm:int,who:="")->int: # attacks that scored, out of a hundred; -1 when nobody has attacked yet
	var a=0; var k=0
	for r in pt.values():
		if r.team==tm and (who=="" or r.name==who): a+=r.att; k+=r.kill
	return -1 if a==0 else int(round(100.0*mini(k,a)/a))
func sum(tm:int,f:String)->int:
	var o=0
	for r in pt.values():
		if r.team==tm: o+=int(r[f])
	return o
func top(tm:int,f:String)->float:
	var o=0.0
	for r in pt.values():
		if r.team==tm: o=maxf(o,float(r[f]))
	return o
func duel()->Array: # the two teams side by side: [what, ours, theirs, more is better]
	var o=[["pt",sum_pts(0),sum_pts(1),true],["pct",maxi(0,pct(0)),maxi(0,pct(1)),true]]
	for f in ["kill","blk","ace","dig"]: o.append([f,sum(0,f),sum(1,f),true])
	o.append(["err",sum(0,"err"),sum(1,"err"),false]); o.append(["vv",int(top(0,"vv")),int(top(1,"vv")),true]); o.append(["vs",int(top(0,"vs")),int(top(1,"vs")),true]); return o
func sum_pts(tm:int)->int: return pts.filter(func(q): return q.w==tm).size()
static func zone(l:Vector2)->int: # the six places of the other half, counted the way their own team counts them
	var x=l.x*4.5/Sim.HW; var z=-l.y*9.0/Sim.HL
	if z<3.0: return 4 if x>1.5 else 3 if x>-1.5 else 2
	return 5 if x>1.5 else 6 if x>-1.5 else 1
func ro()->Dictionary: return {"pts":pts,"atk":atk,"srv":srv,"blk":blk,"pt":pt,"gun":gun,"mom":mom,"run":run,"si":set_i}
func take(d:Dictionary): pts=d.pts; atk=d.atk; srv=d.srv; blk=d.blk; pt=d.pt; gun=d.gun; mom=d.mom; run=d.run; set_i=d.si; cur={}; seq+=1 # somebody who comes late gets the whole book
