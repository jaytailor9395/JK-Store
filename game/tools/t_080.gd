extends "res://tools/apptest.gd"
# one short match, pictures of everything new as it really happens. env LG, GFX; args: wanted pictures
var done:={}; var pw:=0; var hold_:=0; var q_:=[]; var ph0:=-1; var hh:=5.7; var evs:=[]
func _init(): super(); limit=99999; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 5); fast=true; RenderingServer.render_loop_enabled=false
func want(k:String,n:=1)->bool: return int(done.get(k,0))<n and pw<=0
func pic(k:String): done[k]=int(done.get(k,0))+1; save("n8_%s%d"%[k,done[k]]); pw=9
func run():
	if m.state=="load": return
	pw-=1
	if st==0:
		st=1; Cfg.d.lang=OS.get_environment("LG") if OS.has_environment("LG") else "gu"; Txt.lang=Cfg.d.lang; auto=true; human_q=.05; Cfg.d.time=int(OS.get_environment("TM")) if OS.has_environment("TM") else 3; Cfg.d.wx=int(OS.get_environment("WX")) if OS.has_environment("WX") else 1; Cfg.d.masti=0; Cfg.d.rep=true; Cfg.d.sta=true; Cfg.d.stab=true; Cfg.d.medi=false; Cfg.d.best=1; Cfg.d.pts=7; m.start_match({"opp":1,"quick":not OS.has_environment("INTRO")}); m.mv.event.connect(func(e): evs.append(e.e+":"+str(e.get("why",e.get("kind",""))))); return
	if m.sim==null or m.hud==null: return
	var s=m.sim; var h=m.hud
	if h.intro:
		if m.intro_t>5.2 and want("lineup"): pic("lineup")
		return
	if m.state=="match" and s.ph==Sim.RALLY and s.touches==2 and s.rally_len>=4 and want("three"): pic("three")
	if s.ph==Sim.DEAD and s.t-s.ph_t>1.2 and not h.replay and h.rvk=="" and want("dead",3) and s.score[0]+s.score[1]>=2+done.get("dead",0)*3: pic("dead")
	if s.ph==Sim.SETUP and m.book.rot_t>s.t-1.6 and s.t-m.book.rot_t>.3 and want("rota",2): pic("rota")
	if h.gx.busy() and h.gx.t>.8 and h.gx.a.k in ["sides","set","match","mvp"] and want("gx_"+h.gx.a.k): pic("gx_"+h.gx.a.k)
	if h.replay and m.mv.rep_i>40 and want("replay",2): pic("replay")
	if s.ph==Sim.DEAD and s.can_ask(0) and not h.replay and want("ask",1) and s.t-s.ph_t>1.0: pic("ask"); hold_=14; return
	if hold_>0:
		hold_-=1
		if hold_==1 and not done.has("rv1"): var r=s.review(0,"line" if s.last_call.type=="line" else "net"); print("review ",r.get("res","-"))
		return
	if h.rvk!="" and m.mv.rv.t>6.6 and want("rv"): pic("rv"); m.mv.rv.t=20.0 if done.rv>0 and pw<-60 else m.mv.rv.t
	if h.rvk!="" and m.mv.rv.t>7.2 and done.has("rv"): h.skip.emit()
	if s.ph==Sim.BREAK and s.t-s.ph_t>(2.0 if not done.has("brk") else 6.0) and want("brk",2): pic("brk"); done["bt"]=s.t
	if s.ph==Sim.BREAK and s.brk.kind=="set" and s.t-s.ph_t>6.0:
		var n=int(done.get("st",0))
		if n>=6: if is_instance_valid(m.stats_): m.stats_.close()
		elif pw<=0:
			if not is_instance_valid(m.stats_): m.show_stats(n)
			elif m.stats_.tab==n: pic("stats%d_"%n); done["st"]=n+1; done["cl"]=1; hold_=10; m.stats_.set_deferred("tab",mini(5,n+1)); m.stats_.body.call_deferred("queue_redraw")
	if m.state=="result": 
		if want("result"): pic("result"); hold_=12
		elif pw<-4: print("events ",evs.size()," lib ",evs.count("lib:")," end ",s.set_scores," pts ",m.book.pts.size()," pct ",m.book.pct(0),"/",m.book.pct(1)); quit()
	if fr%6000==0: print("t ",int(s.t)," ",s.score,s.sets," ph ",s.ph," ",m.state)
