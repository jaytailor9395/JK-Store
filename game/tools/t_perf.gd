extends "res://tools/apptest.gd"
# what one picture costs: draws, triangles, script time, in play and in a replay with the camera boxes. env GFX=0..2
var tm:={}; var ph:=""; var nn:={}; var cap:={}; var t1:=0; var sampled:=0
func _init(): super(); limit=99999; seed(3); fast=true; RenderingServer.render_loop_enabled=false
func mon(k:String):
	var d=RenderingServer; print("%s draws %d prims %dk objs %d nodes %d vram %dMB"%[k,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)/1000,Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),Performance.get_monitor(Performance.OBJECT_NODE_COUNT),Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576])
var want:=""; var wk:=0; var box:=[]
func run():
	if wk>0:
		wk-=1
		if wk==0:
			mon(want); RenderingServer.render_loop_enabled=false
			if want=="PLAY": # what each part of the scene costs
				pass
		return
	if m.state=="load": return
	if st==0:
		st=1; print("QUALITY ",m.quality()," home"); RenderingServer.render_loop_enabled=true; want="HOME"; wk=4; return
	if st==1:
		t1=Time.get_ticks_usec(); auto=true; human_q=.02; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.rep=true; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.pts=7; m.start_match({"opp":1,"quick":true}); print("start_match ms ",(Time.get_ticks_usec()-t1)/1000.0); st=2; return
	if m.sim==null: return
	if st==2 and m.sim.ph==Sim.RALLY and m.sim.rally_len>=2: st=3; RenderingServer.render_loop_enabled=true; want="PLAY"; wk=4; return
	if st>=3:
		var k="replay" if m.hud and m.hud.replay else "rally" if m.sim.ph==Sim.RALLY else "other"; var p=Performance.get_monitor(Performance.TIME_PROCESS)*1000.0; tm[k]=tm.get(k,0.0)+p; nn[k]=nn.get(k,0)+1
		if m.hud and m.hud.replay and sampled==0 and fr%7==0 and m.hud.wall and m.hud.wall.vps.size()>0: sampled=1; RenderingServer.render_loop_enabled=true; want="REPLAY+boxes"; wk=4; return
		if nn.get("rally",0)>1500 and (sampled==1 or nn.rally>4000):
			for q in tm: print(q," script ms avg %.2f over %d"%[tm[q]/nn[q],nn[q]])
			quit()
