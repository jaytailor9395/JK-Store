extends "res://tools/apptest.gd"
# inside a match: any camera. args: prefix hour "clip|x,y,z,tx,ty,tz,fov" ... (clip: what the umpire is doing); env WX GFX
var A; var i:=0; var k:=0; var c:Camera3D
func _init(): super(); A=OS.get_cmdline_user_args(); limit=99999; seed(5); fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if st==0: st=1; auto=true; human_q=.02; Cfg.d.time=0; Cfg.d.wx=int(OS.get_environment("WX")) if OS.has_environment("WX") else 1; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; m.start_match({"opp":1,"quick":true,"hr":float(A[1])}); return
	if st==1:
		if m.sim.ph!=Sim.RALLY or m.sim.rally_len<3 or m.sim.score[0]+m.sim.score[1]<int(OS.get_environment("PTS")) : return
		st=2; m.mv.paused=true; m.hud.visible=false; if m.hud.wall: m.hud.wall.visible=false
		c=Camera3D.new(); c.far=400; m.add_child(c); m.mv.intro=1.0; RenderingServer.global_shader_parameter_set("cut_k",0.0)
	if pend!="": return
	if k==0:
		if i>=A.size()-2: quit(); return
		var z=A[i+2].split("|"); var q=z[-1].split(","); if z.size()>1 and z[0]!="": m.mv.ump.ap.play(z[0]); m.mv.ump.ap.seek(1.2,true); m.mv.ump.ap.speed_scale=0.0
		c.fov=float(q[6]); c.look_at_from_position(Vector3(float(q[0]),float(q[1]),float(q[2])),Vector3(float(q[3]),float(q[4]),float(q[5]))); c.make_current(); k=1
	elif k<4: k+=1
	else: save(A[0]+str(i)); i+=1; k=0
