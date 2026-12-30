extends SceneTree
func _init():
	var roles=["S","OH","MB","OP","OH","MB"]; var out={}
	for g in 5:
		var s=Sim.new(); s.human=-1; var a=[];var b=[]
		for i in 6: a.append({"role":roles[i],"srv":0.4+0.1*i}); b.append({"role":roles[i],"srv":0.4+0.1*i})
		s.start(a,b,{"seed":g+1}); var dv=null; var n=0
		while s.ph!=Sim.OVER and s.t<1500:
			s.step()
			for e in s.ev:
				if e.e=="dive": dv={"k":e.k,"p":e.p,"t":s.t,"pl":s.plan.duplicate(),"y":s.bp.y,"v":s.bv.length(),"L":s.pl[e.p].pos.distance_to(Vector2(s.plan.pc.x,s.plan.pc.z)) if s.plan.has("pc") else -1.0,"lk":s.last_kind}
				elif dv!=null and e.e in ["hit","miss","floor","net","nochance"]:
					var r=dv.k+":"+e.e+(":me" if e.get("p",-1)==dv.p else ""); out[r]=out.get(r,0)+1
					if e.e=="floor" and n<4: n+=1; print(dv.k," L=%.2f tc-t=%.2f v=%.1f"%[dv.L,dv.pl.tc-dv.t,dv.v]," lk ",dv.lk," t-now ",s.t-dv.pl.tc," pos d ",Vector2(s.pl[dv.p].pos.x-e.pos.x,s.pl[dv.p].pos.y-e.pos.z).length()," pcy ",dv.pl.pc.y," plan ",s.plan.keys())
					dv=null
			s.ev.clear()
	print(out); quit()
