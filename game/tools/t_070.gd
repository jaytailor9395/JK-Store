extends "res://tools/apptest.gd"
# time-out page, bottle scene, side screens. args: hour(0 now 1 morning 2 noon 3 evening 4 night)
var k:=0; var pn:=""; var got:={}; var t1:=0.0; var hr:=3
func _init(): super(); limit=99999; seed(7); root.disable_3d=true; var a=OS.get_cmdline_user_args(); hr=int(a[0]) if a.size() else 3
func shot(n:String):
	if got.has(n) or k>0: return
	got[n]=1; pn=n; k=4; root.disable_3d=false
func run():
	if k>0:
		k-=1
		if k==0: snap("n7_%d_%s"%[hr,pn]); root.disable_3d=true
		return
	if m.state=="home" and st==0 and fr>30: st=1; auto=true; human_q=.02; Cfg.d.time=hr; Cfg.d.wx=1; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.s_kit=1; Cfg.d.paani=true; Cfg.d.feel=true; Cfg.d.pts=15; m.start_match({"opp":1,"quick":true}); return
	if m.state!="match" and m.state!="sub": return
	t1+=1.0/60.0; var s=m.sim
	if st==1 and s.ph==Sim.DEAD and t1>6.0: st=2; m.mv.stop_replay(); for p in s.pl: p.sta=.35+.05*(p.i%6); p.hand=.6 if p.i%3==0 else .1; p.knee=.55 if p.i%4==1 else 0.0
	if st==2 and s.ph==Sim.DEAD: st=3; print("water"); m.mv.drama.water(s.on[0][2]); t1=0.0
	if st==3:
		for x in [[.9,"w1"],[2.2,"w2"],[3.5,"w3"],[5.2,"w4"]]:
			if t1>x[0]: shot(x[1])
		if t1>7.0 and s.ph==Sim.DEAD and not m.mv.drama.on: st=4; s.timeout(0); t1=0.0
	if st==4:
		for x in [[1.0,"b1"],[1.2,"b2"]]:
			if t1>x[0]: shot(x[1])
		if t1>1.5: st=5; s.brk.end=s.t; t1=0.0
	if st==5 and s.ph==Sim.RALLY and s.rally_len>=2: shot("play"); 
	if got.has("play") and k==0: quit()
