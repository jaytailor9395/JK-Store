extends "res://tools/apptest.gd"
# prints, dust, sweat, water, time-out page. args: hour court
var k:=0; var c:Camera3D; var A; var got:={}; var brk:=0.0
func _init(): super(); A=OS.get_cmdline_user_args(); limit=99999; seed(5); root.disable_3d=true
func see(n:String,p:Vector3,t:Vector3,f:float,hud:=false):
	if got.has(n) or k>0: return
	got[n]=1; c.make_current(); c.fov=f; c.look_at_from_position(p,t); m.hud.visible=hud; root.disable_3d=false; k=5; pn=n
var pn:=""
func run():
	if k>0:
		k-=1
		if k==0: snap("fe_"+pn); root.disable_3d=true
		return
	if m.state=="home" and st==0 and fr>30:
		st=1; auto=true; human_q=.02; Cfg.d.time=int(A[0]); Cfg.d.s_court=int(A[1]); Cfg.d.wx=1; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.s_kit=1; Cfg.d.pts=25; c=Camera3D.new(); m.add_child(c); c.far=400; m.start_match({"opp":1}); m.intro_t=-1.0; m.hud.intro=false; m.mv.intro=0.0
	if st==0 or m.mv==null: return
	var s=m.sim; var n=s.score[0]+s.score[1]
	if m.state=="match" and st==1:
		for i in 12: s.pl[i].sta=minf(s.pl[i].sta,.62-.02*n)
		if s.ph==Sim.DEAD and n>=5 and s.t-s.ph_t>1.9:
			see("ground",Vector3(3.0,3.2,8.4),Vector3(0,0,4.5),50); see("top",Vector3(0,9.5,5.2),Vector3(0,0,5.0),60)
			var b=-1; for i in 6: if m.mv.emo.has(i): b=i
			if b>=0: var a=m.mv.ath[b]; var f=Vector3(sin(a.rotation.y),0,cos(a.rotation.y)); see("mood_"+m.mv.emo[b].c,a.position+f*2.4+Vector3(.4,1.5,0),a.position+Vector3(0,1.05,0),42)
		if s.ph==Sim.RALLY and n>=2 and s.rally_len>=2: var j=s.on[0][5]; see("run",m.mv.ath[j].position+Vector3(2.2,.9,2.0),m.mv.ath[j].position+Vector3(0,.7,0),50)
		if m.mv.drama.on and m.mv.drama.kind=="water":
			var d=m.mv.drama; m.mv.cam.make_current()
			for q in [1.0,2.6,3.6,4.6]: if d.t>q and not got.has("w%.1f"%q): got["w%.1f"%q]=1; m.mv.cam.make_current(); m.hud.visible=true; root.disable_3d=false; k=5; pn="w%.1f"%q; return
		if n>=9 and s.ph==Sim.DEAD and not m.mv.drama.on and s.touts[0]>0 and not got.has("to"): got["to"]=1; m.on_act("timeout",0)
	if s.ph==Sim.BREAK:
		brk+=1.0/60.0
		for q in [1.5,5.0,7.5]:
			if brk>q and not got.has("b%.1f"%q): got["b%.1f"%q]=1; m.mv.cam.make_current(); m.hud.visible=true; root.disable_3d=false; k=5; pn="b%.1f"%q; return
		if brk>8.0: see("bclose",Vector3(1.6,1.7,Sim.HL*.55+3.0),Vector3(0,1.2,Sim.HL*.55),46); see("side",Vector3(0,3.4,9),Vector3(-6,2.2,-9),50)
	if got.has("side") or fr>40000: quit()
