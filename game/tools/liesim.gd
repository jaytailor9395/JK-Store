extends SceneTree
# does anybody turn while he lies on the ground? counts degrees turned in every fall
func _init():
	var roles=["S","OH","MB","OP","OH","MB"]; var falls=0; var worst=0.0; var bad=0; var slips=0
	for g in 5:
		var s=Sim.new(); s.human=-1; s.wet=.8 if g==4 else 0.0; var a=[];var b=[]
		for i in 6: a.append({"role":roles[i],"srv":0.5}); b.append({"role":roles[i],"srv":0.5})
		s.start(a,b,{"seed":g+1,"best_of":1}); var y0={}; var turned={}; var gd=0
		while s.ph!=Sim.OVER and gd<60*60*20:
			s.step(); gd+=1
			for e in s.ev: if e.e=="slip": slips+=1
			s.ev.clear()
			for p in s.pl:
				if p.down() and p.busy>s.t:
					if not y0.has(p.i): y0[p.i]=p.yaw; turned[p.i]=0.0; falls+=1
					turned[p.i]+=absf(angle_difference(y0[p.i],p.yaw)); y0[p.i]=p.yaw
				elif y0.has(p.i):
					var d=rad_to_deg(turned[p.i]); worst=maxf(worst,d); if d>8.0: bad+=1
					y0.erase(p.i)
	print("falls ",falls," turned more than 8 degrees ",bad," worst %.1f degrees"%worst," slips in the wet match ",slips); quit()
