extends SceneTree
func _init():
	var N=int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size()>0 else 5; var why={}; var ral=[]; var hits={}; var t0=Time.get_ticks_msec(); var win=[0,0]; var dur=0.0; var ch={}; var nm=0; var sc=[]; var qs={}; var vs={}; var ex={}
	var roles=["S","OH","MB","OP","OH","MB"]
	for g in N:
		var s=Sim.new(); s.human=-1; var a=[];var b=[]
		for i in 6: a.append({"role":roles[i],"srv":0.4+0.1*i}); b.append({"role":roles[i],"srv":0.4+0.1*i})
		var lb={"name":"L","num":"9","role":"L","rec":.8,"spd":.8,"jmp":.5,"pw":.4,"st":.6,"blk":.3,"srv":.4}; s.drs=true; s.start(a,b,{"seed":g+1,"lib":lb.duplicate(),"lib2":lb.duplicate()}); var gd=0
		while s.ph!=Sim.OVER and gd<60*60*60:
			s.step(); gd+=1
			for e in s.ev:
				if e.e=="point":
					var k=e.why+":"+s.last_kind; why[k]=why.get(k,0)+1; ral.append(e.rally)
					if e.set_end: sc.append(e.score)
				elif e.e=="hit":
					var k=e.kind+("+" if e.get("stuff",false) else "t" if e.get("tool",false) else "")
					if e.get("dv","")!="": ex["ok_"+e.dv]=ex.get("ok_"+e.dv,0)+1
					hits[k]=hits.get(k,0)+1; qs[k]=qs.get(k,0.0)+e.q; vs[k]=vs.get(k,0.0)+e.v
					if e.has("ch"): ch[e.ch]=ch.get(e.ch,0)+1
				elif e.e=="dive": ex["dive_"+e.k]=ex.get("dive_"+e.k,0)+1
				elif e.e=="lib": ex["lib"]=ex.get("lib",0)+1
				elif e.e=="break": ex["brk_"+e.kind+str(e.turn)]=ex.get("brk_"+e.kind+str(e.turn),0)+1
				elif e.e=="wall": ex["triple"]=ex.get("triple",0)+1
				elif e.e in ["miss","nochance","leave"]: hits[e.e]=hits.get(e.e,0)+1
			s.ev.clear()
		win[0 if s.sets[0]>s.sets[1] else 1]+=1; dur+=s.t
		if s.ph!=Sim.OVER: print("stuck ph=",s.ph," ",s.score)
	ral.sort(); var sm=0.0; for r in ral: sm+=r
	print("matches ",N," wins ",win," mean time ",dur/N/60.0," min; points ",ral.size()," rally mean ",sm/ral.size()," median ",ral[ral.size()/2]," p90 ",ral[int(ral.size()*0.9)]," max ",ral[-1])
	print("why ",why); print("hits ",hits," sets ",ch); for k in hits: if qs.has(k): print("   ",k," n=",hits[k]," q=%.2f v=%.1f"%[qs[k]/hits[k],vs[k]/hits[k]])
	print("extra ",ex); print("scores ",sc.slice(0,12)); print("ms ",Time.get_ticks_msec()-t0); quit()
