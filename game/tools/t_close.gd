extends "res://tools/apptest.gd"
# close-ups at every ball contact: args name count hour seed kinds(comma) offsetFrames
var A; var c2:Camera3D; var k:=0; var got:=0; var pend:=[]; var cnt:=0; var draw:=0; var cur
func _init():
	super(); A=OS.get_cmdline_user_args(); cnt=int(A[1]); limit=60*60*20; seed(int(A[3]))
func on(e):
	if e.e=="hit" and (A[4]=="all" or e.kind in A[4].split(",")) and pend.is_empty() and draw==0: pend.append({"p":e.p,"pos":e.pos,"kind":e.kind,"at":fr+int(A[5]),"t":m.sim.t,"q":e.get("q",0)})
func run():
	if m.state=="home" and st==0:
		st=1; Cfg.d.time=int(A[2]); Cfg.d.lev=1; Cfg.d.rep=false; Cfg.d.slow=false; Cfg.d.opp=int(A[6]) if A.size()>6 else -1; m.world.apply_time(m.hour()); m.start_match(); m.hud.intro=false; m.intro_t=-1.0; m.mv.intro=0.0; m.sim.ph_t=-9; auto=true; m.mv.event.connect(on); m.hud.visible=false; c2=Camera3D.new(); c2.fov=36; c2.far=400; root.add_child(c2)
	if st==1:
		k+=1
		if k==14: RenderingServer.render_loop_enabled=false; st=2
	if st==2 and draw>0:
		draw-=1
		if draw==0:
			save("%s%02d"%[A[0],got]); print(got," ",cur.kind," t%.2f q%.2f "%[cur.t,cur.q],m.sim.pl[cur.p].name); got+=1; RenderingServer.render_loop_enabled=false; m.mv.paused=false
			if got>=cnt: quit()
	if st==2 and pend.size() and fr>=pend[0].at:
		cur=pend.pop_front(); var a=m.mv.ath[cur.p]; var c=a.position+Vector3(0,1.25,0); var s=1.0 if cur.pos.x<0 else -1.0; c2.look_at_from_position(c+Vector3(s*4.6,.5,(1.6 if cur.kind!="set" else 2.4)*signf(a.position.z+.01)),c+Vector3(0,.2,0)); c2.make_current(); m.mv.paused=true; RenderingServer.render_loop_enabled=true; draw=4
