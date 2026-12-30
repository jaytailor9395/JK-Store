extends SceneTree
# human-side fairness: plays matches with a timing error like a real person. args: matches sigma level
func _init():
	var A=OS.get_cmdline_user_args(); var N=int(A[0]); var sg=float(A[1]); var lv=int(A[2]); var w=0; var pts=[0,0]; var why={}; var lab={}; var T=0.0; var kinds={}; var ral=0.0; var np=0; var att=[]; var ch=""; var A2={}; var Q2={}; var B2={}; var BQ={}
	for g in N:
		seed(g*7+1); var s=Sim.new(); s.human=0; s.windows=[1.6,1.2,.95][lv]; s.skill=[[.60,.36],[.64,.60],[.68,.80]][lv]; s.start(GD.home_team(GD.best_line()),GD.away_team([.25,.55,.85][lv],g+5),{"seed":g+11,"best_of":1}); var tw=99.0; var last=-1.0
		if A.size()>3: s.lock_p=int(A[3]); s.ctl=s.lock_p
		for k in 60*60*40:
			if s.ph==Sim.OVER: break
			if s.ph==Sim.AIM and s.is_h(s.server):
				if s.charge_t<0 and s.t-s.ph_t>0.5: s.serve_aim=Vector2(randf_range(-3,3),randf_range(6,8)); s.press(); tw=0.76+randfn(0,sg*1.0)
				elif s.charge_t>0 and s.power_now()>=tw or s.t-s.charge_t>1.0 and s.charge_t>0: s.release(); tw=99.0
			var i=s.ideal()
			if i>0 and s.tap_t<0 and sg<5:
				if i!=last: last=i; tw=randfn(0.0,sg)
				if s.t>=i+tw: s.press()
			s.mv=Vector2(sin(s.land_t*7),cos(s.land_t*5)*.7) if s.ph==Sim.RALLY and not s.plan.is_empty() and s.plan.get("p",-1)==s.ctl and s.plan.get("type","") in ["spike","set"] else Vector2.ZERO
			s.step()
			for e in s.ev:
				if e.e=="hit" and e.kind in ["spike","tip"]: att=[s.pl[e.p].team,e.kind,ch]; var q="%d %s"%[att[0],att[1]]; A2[q]=A2.get(q,0)+1; Q2[q]=Q2.get(q,0.0)+e.q
				if e.e=="hit" and e.has("ch"): ch=e.ch
				if e.e in ["miss","nochance","hit"]: var q2="%d %s"%[(s.pl[e.p].team if e.has("p") else e.team),e.e+(" "+e.kind+("+" if e.get("stuff",false) else "") if e.has("kind") else "")]; B2[q2]=B2.get(q2,0)+1; BQ[q2]=BQ.get(q2,0.0)+e.get("q",0.0)
				if e.e=="point" and e.why=="kill" and att.size(): var q3="%d kill %s"%[att[0],att[2]]; A2[q3]=A2.get(q3,0)+1
				if e.e=="point": pts[e.win]+=1; var q=("+" if e.win==0 else "-")+e.why; why[q]=why.get(q,0)+1; ral+=e.rally; np+=1
				if e.e=="judge": lab[e.lab]=lab.get(e.lab,0)+1; kinds[e.kind]=kinds.get(e.kind,0)+1
			s.ev.clear()
		w+=1 if s.sets[0]>0 else 0; T+=s.t
	print("level ",lv," sigma ",sg,": won ",w,"/",N," points ",pts," mean set ",snappedf(T/N/60,.1)," min, rally ",snappedf(ral/np,.1)); print("  ",why); print("  ",lab," ",kinds); for k in BQ: BQ[k]=snappedf(BQ[k]/B2[k],.01)
	print("  ",A2); print("  ",B2); print("  ",BQ); quit()
