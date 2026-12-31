extends SceneTree
# every team size, all-human rooms, reviews, time-outs, changes: does a match always finish and stay sensible?
var roles=["S","OH","MB","OP","OH","MB"]
func team(n:int)->Array:
	var a=[]
	for i in n: a.append({"role":roles[i],"srv":0.4+0.1*i,"name":"P%d"%i})
	return a
func bench(n:int)->Array:
	var a=[]
	for i in n: a.append({"name":"B%d"%i,"role":"OH","spd":.6,"jmp":.6,"pw":.6,"rec":.6,"st":.6,"blk":.6,"srv":.5,"h":1.0,"num":"9%d"%i,"head":1,"body":"b0","sta":1.0,"stats":{"kill":0,"block":0,"ace":0,"dig":0,"set":0,"err":0},"look":{},"cele":"cheer","nm":""})
	return a
func play(na:int,nb:int,o:={}):
	seed(7); var s=Sim.new(); s.human=-1; var ex={}; var L=0; var why={}
	s.start(team(na),team(nb),{"seed":o.get("seed",3),"bench":bench(5),"bench2":bench(3),"target":15,"best_of":o.get("best",1)})
	s.drs=o.get("drs",true); s.dyn=o.get("dyn",false); s.smash2=o.get("smash2",false); s.no_block=o.get("no_block",false); s.wind=o.get("wind",Vector3.ZERO)
	if o.has("seats"):
		s.assist=o.get("assist",true)
		for i in o.seats: s.seats[i]=Inp.new(); s.seats[i].lag=0.05
	var pts=0; var rl=0; var tired=1.0
	while s.ph!=Sim.OVER and s.t<3600:
		s.step()
		for i in s.seats:
			var u=s.seats[i]; var p=s.pl[i]
			if s.ph==Sim.AIM and s.server==i:
				if u.charge_t<0 and s.t-s.ph_t>1.0: s.press(i)
				elif u.charge_t>0 and s.power_now(i)>0.7: s.release(i)
			var d=s.ideal(i)
			if d>0 and u.tap_t<0 and s.t>=d+s.gauss(.05): s.press(i,s.t)
			var g=p.tgt-p.pos; u.mv=Vector2(g.x,-g.y)*s.side(p.team)*(1.0 if g.length()>.25 and s.ph==Sim.RALLY else 0.0); u.mv=u.mv.limit_length(1)
		if o.has("subs") and s.ph==Sim.DEAD:
			var q=s.tired_one(0)
			if q>=0: s.swap_in(q,randi()%5)
		for p in s.pl: if not p.off: tired=minf(tired,p.sta)
		for e in s.ev:
			var k=e.e if e.e!="review" else "review_"+e.res
			if e.e=="foul": k="foul_"+e.kind
			if e.e in ["break"]: k="break_"+e.kind
			if k in ["review_over","review_stands","review_umpire","foul_net","foul_foot","break_timeout","break_set","sub"]: ex[k]=ex.get(k,0)+1
			if e.e=="point": pts+=1; rl+=e.rally; why[e.why]=why.get(e.why,0)+1
		s.ev.clear()
	print("%dv%d %s"%[na,nb,o.get("n","")]," ph ",s.ph," t %.1f min"%(s.t/60)," sets ",s.set_scores," rally %.1f"%(float(rl)/maxi(1,pts))," low stamina %.2f "%tired,ex," ",why)
func _init():
	for n in [1,2,3,4,5,6]: play(n,n)
	play(3,2); play(6,6,{"n":"3 sets subs","best":3,"subs":true})
	play(6,6,{"n":"all human","seats":range(12)}); play(3,3,{"n":"all human","seats":[0,1,2,6,7,8]}); play(2,2,{"n":"human no assist","seats":[0,1,6,7],"assist":false}); play(1,1,{"n":"1v1 human","seats":[0,6]})
	play(6,6,{"n":"wind","wind":Vector3(1.6,0,.5)}); play(6,6,{"n":"noblock smash2","no_block":true,"smash2":true})
	Sim.NET=2.0; Sim.HL=7.0; Sim.HW=4.0; play(2,2,{"n":"mini court"}); Sim.NET=2.43; Sim.HL=9.0; Sim.HW=4.5
	Sim.G=6.0; play(6,6,{"n":"low gravity"}); Sim.G=9.81
	quit()
