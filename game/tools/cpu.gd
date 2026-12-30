extends SceneTree
# CPU cost of one frame: rules + drawing code, no rendering
var mv:MatchView; var s:Sim; var fr:=0; var ts:=0; var td:=0; var n:=0; var mx:=0; var hist:=[]
func _process(_d):
	fr+=1
	if fr==1:
		seed(5); s=Sim.new(); s.human=-1; s.start(GD.home_team(GD.best_line()),GD.away_team(.5,3),{"seed":4}); var c=Court.new(); root.add_child(c); c.build(); mv=MatchView.new(); root.add_child(mv); mv.setup(s,GD.home_kit(),GD.kit(GD.TEAMS[0].c),c); mv.replays=false; mv.set_process(false); return false
	if fr<10: return false
	var a=Time.get_ticks_usec(); mv._process(1.0/60.0); var b=Time.get_ticks_usec(); n+=1; ts+=b-a; hist.append(b-a)
	if n>=3000:
		hist.sort(); print("frame code mean ",ts/n," us  p95 ",hist[int(n*.95)]," max ",hist[-1],"  t=",s.t); quit()
	return false
