extends "res://tools/apptest.gd"
# hides one part after another and prints what it cost. env GFX=0..2
var L:=[]; var i:=-1; var wk:=0; var base:=[0,0]
func _init(): super(); limit=99999; seed(3); fast=true; RenderingServer.render_loop_enabled=false
func mon()->Array: return [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))]
func run():
	if m.state=="load": return
	if st==0: st=1; auto=true; human_q=.02; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; m.start_match({"opp":1,"quick":true}); return
	if st==1 and m.sim.ph==Sim.RALLY and m.sim.rally_len>=2:
		st=2; m.mv.paused=true; RenderingServer.render_loop_enabled=true; wk=5
		for c in m.get_children(): if c is Node3D and not c is Camera3D: L.append([c.name+":"+(c.get_script().resource_path.get_file() if c.get_script() else c.get_class()),[c]])
		var w=m.world; for c in w.get_children(): if c is Node3D: L.append(["  world/"+str(c.name)+" "+c.get_class()+(" "+(c.mesh.resource_path.get_file() if c.mesh else "") if c is MeshInstance3D else ""),[c]])
		for c in m.mv.get_children(): if c is Node3D and not c is Camera3D and c.visible: L.append(["  mv/"+str(c.name),[c]])
		var F=[]; for c in m.mv.ath: F.append(c)
		L.append(["ALL PLAYERS",F]); L.append(["SUN SHADOW",[w.sun]]); return
	if st!=2: return
	wk-=1
	if wk>0: return
	var r=mon()
	if i<0: base=r; print("QUALITY %d base draws %d prims %dk"%[m.quality(),r[0],r[1]/1000])
	else:
		var q=L[i]; var d=base[0]-r[0]; var p=base[1]-r[1]
		if d>1 or p>1500: print("%-50s draws %4d  prims %4dk"%[q[0],d,p/1000])
		for c in q[1]: if is_instance_valid(c): if c is Light3D: c.shadow_enabled=true
		for c in q[1]: if is_instance_valid(c) and not c is Light3D: c.visible=true
	i+=1
	if i>=L.size(): quit(); return
	for c in L[i][1]:
		if not is_instance_valid(c): continue
		if c is Light3D: c.shadow_enabled=false
		else: c.visible=false
	wk=4
