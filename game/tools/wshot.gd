extends SceneTree
# stills of the ground: out, hour, "x,y,z;tx,ty,tz;fov" ...
var w:World; var cam:Camera3D; var a:PackedStringArray; var fr:=0; var i:=0; var players:=[]
func mk():
	a=OS.get_cmdline_user_args(); if OS.has_environment("EM"): Cfg.d.emb={"sh":2,"sy":1,"c1":"5a2a82","c2":"f2c21b","tx":"GP"}
	root.size=Vector2i(1280,720); w=World.new(float(a[1]),int(OS.get_environment("Q")) if OS.has_environment("Q") else 2); root.add_child(w); var c=Court.new(); root.add_child(c); c.build(); c.ballp.position=Vector3(0,3,2); cam=Camera3D.new(); root.add_child(cam); cam.far=400; seed(2)
	var s=Sim.new(); s.human=0; s.start(GD.home_team(GD.best_line()),GD.away_team(.5,3),{"seed":4}); var mv=MatchView.new(); root.add_child(mv); mv.setup(s,GD.home_kit(),GD.kit(GD.TEAMS[0].c),c); mv.paused=true; mv.blob_a=.62 if w.quality<2 and w.night>.4 else .34; mv.draw(mv.cur,mv.cur,0,0.01); cam.make_current(); w.excite(.8,.4); w.set_teams(GD.home_kit(),GD.kit(GD.TEAMS[int(OS.get_environment("TM"))].c),true); w.set_weather(int(OS.get_environment("WX")) if OS.has_environment("WX") else 1); w.crowd_set(float(OS.get_environment("CK")) if OS.has_environment("CK") else 1.0)
func _process(_d):
	fr+=1
	if fr==1: mk(); return false
	if fr<8: return false
	if fr%4==2:
		if i>0: root.get_texture().get_image().save_png("%s%d.png"%[a[0],i-1]); print(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," tris")
		if i+2>=a.size(): quit(); return false
		var q=a[i+2].split(";"); var p=q[0].split_floats(","); var t=q[1].split_floats(","); cam.fov=float(q[2]); cam.look_at_from_position(Vector3(p[0],p[1],p[2]),Vector3(t[0],t[1],t[2])); i+=1
	return false
