extends "res://tools/apptest.gd"
# photo, score card, kept replay, GIF, best moments: does each really make its file?
var k:=0; var at:=0; var got:=0
func _init(): super(); limit=30000; fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if st==0: Cfg.d.lang="gu"; Txt.lang="gu"; Cfg.d.tut=1; Cfg.d.pts=3; Cfg.d.best=0; Cfg.d.lev=0; Cfg.d.time=3; auto=true; m.start_match({"quick":true}); st=1; return
	if st==1 and m.state=="match" and m.hud.replay and m.hud.can_keep and got<2 and not m.hud.kept: m.hud.kept=true; m.hud.keep_it.emit(); got+=1
	if st==1 and m.sim and m.sim.ph==Sim.RALLY and m.sim.rally_len>=3 and k==0: k=1; RenderingServer.render_loop_enabled=true; m.pause_menu(); m.media.photo(); m.mv.fc.d=4.0; at=fr+4; st=2; return
	if st==2 and fr==at: m.media.focus_i=m.sim.ctl; m.mv.fc.c=m.mv.ath[m.sim.ctl].position+Vector3(0,1.2,0); m.media.fil=4; m.media.grade()
	if st==2 and fr==at+6: snap("md_photo"); m.media.snap()
	if st==2 and fr==at+40: snap("md_photo2"); print("photo file ",FileAccess.file_exists("user://share/photo.png")); m.media.photo_ui(); m.media.end_photo(); m.resume(); RenderingServer.render_loop_enabled=false; st=1; return
	if st==1 and m.state=="result": st=3; at=fr; print("clips ",m.clips.size()," kept ",m.media.ids().size()); RenderingServer.render_loop_enabled=true; return
	if st==3 and fr==at+20: snap("md_res"); m.media.scorecard(true,0,7.4)
	if st==3 and fr==at+40: snap("md_card"); m.result_page(true,0,7.4); m.media.reel(true,0,7.4)
	if st==3 and fr==at+110: snap("md_reel"); m.mv.done_clip=Callable(); m.mv.stop_replay(); m.leave(); m.pg.stats(4)
	if st==3 and fr==at+130: snap("md_vault"); var L=m.media.ids(); print("vault ",L); if L.size(): m.media.play_kept(L[0]); 
	if st==3 and fr==at+200: snap("md_kept"); m.mv.stop_replay()
	if st==3 and fr==at+230: print("state ",m.state); var L=m.media.ids(); m.media.play_kept(L[0],"gif"); st=4; at=fr
	if st==4 and FileAccess.file_exists("user://share/play.gif") and fr>at+60 and m.state!="x": print("gif ",FileAccess.get_file_as_bytes("user://share/play.gif").size()," at ",fr-at); st=5; at=fr
	if st==5 and fr==at+10: snap("md_gif"); m.leave(); DirAccess.remove_absolute("user://share/reel.mp4"); m.media.play_kept(m.media.ids()[0],"wide"); st=6; at=fr
	if st==6 and m.media.film_pic!=null and Phone.raw==null and fr>at+30: print("film ",FileAccess.get_file_as_bytes("user://share/reel.mp4").size()/(960*540*3)," frames"); DirAccess.rename_absolute("user://share/reel.mp4","user://share/wide.rgb"); snap("md_film"); m.leave(); m.media.film_pic=null; m.media.play_kept(m.media.ids()[0],"tall"); st=7; at=fr
	if st==7 and m.media.film_pic!=null and Phone.raw==null and fr>at+30: print("tall ",FileAccess.get_file_as_bytes("user://share/reel.mp4").size()/(960*540*3)," frames"); DirAccess.rename_absolute("user://share/reel.mp4","user://share/tall.rgb"); quit()
