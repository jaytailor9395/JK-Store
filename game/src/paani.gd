class_name Paani extends Node3D
# The two who look after the players: water, glucose and a snack in every break, and now and then a bottle for somebody whose legs are gone.
var mv:MatchView; var m; var H:=[]; var held:={}; var given:=[false,false]; var bt:=0.0; var fly:={}; var crates:=[]; var act:=-1
const KIND=["water","glucose","snack"]
static func names(k:String)->String: return {"water":Txt.p("પાણી","पानी"),"glucose":Txt.p("ગ્લુકોઝ","ग्लूकोज़"),"snack":Txt.p("કેળું","केला")}[k]
static func does(k:String)->String: return {"water":Txt.p("પગ તાજા, દુખાવો ઓછો","पैर ताज़ा, दर्द कम"),"glucose":Txt.p("6 પોઇન્ટ વધુ ઝડપ","6 पॉइंट ज़्यादा तेज़ी"),"snack":Txt.p("10 પોઇન્ટ ઓછો થાક","10 पॉइंट कम थकान")}[k]
func home(i:int)->Vector3: return Vector3(Sim.HW+3.0,0,8.6 if i==0 else -8.6)
func setup(v:MatchView,main):
	mv=v; m=main; process_priority=21
	for i in 2:
		var a=Athlete.new(); add_child(a); a.setup("b0",[9,6][i],[Color("f2c12e"),Color("26324a"),Color("26324a"),Color(0,0,0,0)],"","",[.95,.98][i],{"skin":[2,1][i]}); a.position=home(i); a.rotation.y=-PI/2; a.ap.play("idle"); H.append({"a":a,"st":"home","goal":home(i),"clip":"idle","face":-PI/2,"t":0.0})
		crates.append(Prop.crate(self,home(i)+Vector3(.15,0,.55)))
func run(i:int,to:Vector3,face:float,st:String): H[i].goal=to; H[i].face=face; H[i].st=st
func clip(i:int,c:String,bl:=.25): if H[i].clip!=c: H[i].clip=c; H[i].a.ap.play(c,bl)
func note(e:Dictionary):
	if e.e=="break": given=[false,false]; bt=0.0; act=1; for i in 2: var g=mv.sim.huddle(i); var s=mv.sim.side(i); run(i,Vector3(g.x+1.75,0,g.y+.35*s),-PI/2,"serve")
	elif e.e=="resume": finish()
func finish():
	act=-1
	for k in held.keys(): drop(k)
	for i in 2: run(i,home(i),-PI/2,"back")
func drop(p:int):
	if held.has(p): held[p].n.queue_free(); held.erase(p)
	if mv.emo.has(p) and mv.emo[p].c in ["sip","eat"]: mv.emo.erase(p)
func give(p:int,k:String): # put it in his hand
	if held.has(p): held[p].n.queue_free()
	held[p]={"k":k,"n":Prop.item(self,k)}
func serve(tm:int,k:String): # the whole team; a later choice replaces the first as long as it is early
	var s=mv.sim
	if s.ph!=Sim.BREAK: return
	if not s.brk.has("ref%d"%tm): s.brk["ref%d"%tm]=k; if not m.room or m.room.host: s.refresh(tm,k)
	k=s.brk["ref%d"%tm]; given[tm]=true; var left=float(s.brk.get("end",s.t))-s.t; var n=0
	if tm==0: m.sfx.say.player("p_come",H[0].a.position,1,1.0); m.sfx.at("set2",H[0].a.position+Vector3.UP,-6,.7)
	for i in s.on[tm]:
		var d=.15+n*.16; n+=1; get_tree().create_timer(d).timeout.connect(func():
			if not is_instance_valid(mv) or mv.sim!=s or s.ph!=Sim.BREAK: return
			var kk=k if k!="snack" or i%3>0 else "water"; give(i,kk); mv.emo[i]={"c":"eat" if kk=="snack" else "sip","t":maxf(1.0,left-d-3.3)})
func throw_to(p:int): # between the rallies: a bottle over the side line. Called by Drama
	var s=mv.sim; var i=0 if s.pl[p].team==0 else 1; var P=s.pl[p].pos; run(i,Vector3(Sim.HW+1.25,0,clampf(P.y,-7.5,7.5)),0.0,"wait"); act=p
func lob(p:int,back:=false):
	var i=0 if mv.sim.pl[p].team==0 else 1; var a=H[i].a
	if not back: clip(i,"lob",.12); get_tree().create_timer(.5).timeout.connect(func(): if is_instance_valid(mv): start_fly(a.bone_pos("R Finger2"),p,i,false); m.sfx.at("swish",a.position+Vector3.UP,-8,.8))
	else: mv.emo[p]={"c":"lob","t":1.2}; get_tree().create_timer(.5).timeout.connect(func():
		if is_instance_valid(mv) and held.has(p): var q=mv.ath[p].bone_pos("R Finger2"); held[p].n.queue_free(); held.erase(p); start_fly(q,p,i,true))
func start_fly(from:Vector3,p:int,i:int,back:bool): var n=Prop.item(self,"water"); fly={"n":n,"a":from,"t":0.0,"p":p,"i":i,"back":back}
func face_to(i:int,p:Vector3): var d=p-H[i].a.position; H[i].face=atan2(d.x,d.z)
func _process(dt:float):
	if mv and is_instance_valid(mv) and mv.cam and mv.cam.current: # nobody stands with his back in front of the lens
		for h in H: h.a.visible=mv.cam.global_position.distance_to(h.a.global_position+Vector3(0,1.2,0))>2.6
	if mv==null or not is_instance_valid(mv) or mv.sim==null or mv.paused: return
	var s=mv.sim; var show=mv.rep.is_empty() and mv.rv.is_empty()
	if s.ph==Sim.BREAK:
		bt+=dt
		for tm in 2:
			if not given[tm] and bt>(4.2 if tm==maxi(s.human,0) and not m.spec.get("watch",false) else 2.6): serve(tm,"water" if tm==maxi(s.human,0) else KIND[(s.score[0]+s.score[1]+tm)%3])
	for i in 2: # legs of the helpers
		var h=H[i]; var a=h.a; var v:Vector3=h.goal-a.position; v.y=0.0
		if v.length()>.10: clip(i,"run",.2); a.position+=v.normalized()*minf(3.6,v.length()*4.0+.3)*dt; a.rotation.y=lerp_angle(a.rotation.y,atan2(v.x,v.z),1.0-exp(-8.0*dt)); if h.st in ["serve","back"]: crates[i].position=a.position+Vector3(sin(a.rotation.y),0,cos(a.rotation.y))*.42+Vector3(0,.82,0); crates[i].rotation.y=a.rotation.y
		else:
			if h.clip=="run":
				clip(i,"idle"); if h.st in ["serve","back"]: crates[i].position=a.position+Vector3(sin(h.face),0,cos(h.face))*.55 if h.st=="serve" else home(i)+Vector3(.15,0,.55); crates[i].rotation.y=h.face; m.sfx.at("land",a.position,-12)
				if h.st=="back": h.st="home"
			elif h.clip=="lob" and not a.ap.is_playing(): clip(i,"idle")
			if h.st=="wait" and act>=0 and act<12: face_to(i,mv.ath[act].position)
			a.rotation.y=lerp_angle(a.rotation.y,h.face,1.0-exp(-7.0*dt))
	if not fly.is_empty(): # the bottle in the air
		fly.t+=dt/.62; var b:Vector3=mv.ath[fly.p].position+Vector3(0,1.28,0) if not fly.back else H[fly.i].a.position+Vector3(0,1.2,0); var u=clampf(fly.t,0,1); fly.n.position=fly.a.lerp(b,u)+Vector3(0,sin(u*PI)*.85,0); fly.n.rotation=Vector3(u*9.0,u*2.0,0)
		if u>=1.0:
			fly.n.queue_free(); var p=int(fly.p); var bk=fly.back; fly={}
			if not bk: give(p,"water"); mv.emo[p]={"c":"sip","t":3.1}; m.sfx.at("bottle",mv.ath[p].position+Vector3.UP,-5); get_tree().create_timer(.9).timeout.connect(func(): if is_instance_valid(mv): m.sfx.at("gulp",mv.ath[p].position+Vector3.UP,-7))
	for k in held: # held in the right hand, the neck turned to the mouth when it comes near
		var a=mv.ath[k]; var g=(a.bone_pos("R Finger2")+a.bone_pos("R Finger0"))*.5; var hb=a.skel.global_transform.basis.orthonormalized()*a.skel.get_bone_global_pose(Rig.bi["Head"]).basis.orthonormalized(); var mo=a.bone_pos("Head")+hb*Vector3(0,.045,.125); var d=mo-g; var w=smoothstep(.36,.17,d.length()); var up=Vector3.UP.lerp(d.normalized(),w).normalized(); var x=up.cross(Vector3(sin(a.rotation.y),0,cos(a.rotation.y))).normalized(); held[k].n.global_transform=Transform3D(Basis(x,up,x.cross(up)).orthonormalized(),g); held[k].n.visible=show
