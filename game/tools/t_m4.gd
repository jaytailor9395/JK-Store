extends "res://tools/apptest.gd"
# a whole match by itself through the new screens. args: mode name, seconds of game time, picture prefix
var A:={}; var pre:="m4"; var secs:=60.0; var seen:={}; var did:={}; var tmax:=0; var evs:={}; var t0:=0
func _init():
	super(); limit=60000; fast=true; RenderingServer.render_loop_enabled=false; Engine.max_fps=0
	var a=OS.get_cmdline_user_args(); pre=a[0]; secs=float(a[1]); A=JSON.parse_string(a[2]) if a.size()>2 else {}
func note(k:String,after:=0):
	if not seen.has(k): seen[k]=fr+after
func run():
	if m.state=="load": return
	for k in seen: if seen[k]==fr: save(pre+"_"+k)
	if st==0: Cfg.d.lang=A.get("lang","gu"); Txt.lang=Cfg.d.lang; Cfg.d.tut=1; Cfg.d.cb=A.get("cb",false); Cfg.d.mini=A.get("mini",false); Cfg.d.lev=int(A.get("lev",0)); Cfg.d.best=0; Cfg.d.pts=int(A.get("pts",5)); Cfg.d.time=int(A.get("time",3)); Cfg.d.wx=int(A.get("wx",1)); auto=true; var s=A.get("spec",{}); s["quick"]=true; m.start_match(s); st=1; t0=fr; m.mv.event.connect(func(e): evs[e.e]=evs.get(e.e,0)+1); return
	var s=m.sim
	if m.state=="result":
		note("result",30); if fr>seen.result+20: print("events ",evs," sets ",s.set_scores if s else "", " XP ",Prog.P().xp); quit()
		return
	if s and s.ph==Sim.DEAD and s.reviews[0]>0 and A.has("rev") and m.state=="match" and (s.last_call.get("win",0)!=0 or A.has("near") and s.last_call.get("type","")=="line") and s.last_call.has("undo") and not s.last_call.has("used") and s.t-s.ph_t>.4:
		if A.has("near") and s.last_call.type=="line": var L=s.last_call; var d=Vector3(-4.55,L.pos.y,-5.0)-L.pos; L.pos+=d; var q=PackedVector3Array(); for v in L.path: q.append(v+d); L.path=q; L.m=.055; L["in"]=true; L.called=false; L.alt=[0,"kill",3]; L.win=1
		print("review ",s.last_call.type," m ",s.last_call.get("m",9)); s.review(0,s.last_call.type if s.last_call.type=="line" else "net")
	if s and A.has("to") and s.ph==Sim.DEAD and s.score[0]+s.score[1]>=2 and not did.has("to") and m.state=="match": did.to=1; s.timeout(0)
	if s and s.ph==Sim.BREAK: note("break",240)
	if m.hud and m.hud.rvk!="": note("rv1",150); note("rv2",300); note("rv3",345)
	if m.hud and m.hud.replay: note("replay",50)
	if A.has("sub") and s.ph==Sim.DEAD and not did.has("sub") and s.score[0]+s.score[1]>=1: did.sub=1; m.sub_screen(); note("sub",20)
	if did.has("sub") and m.state=="sub" and fr>seen.sub+20 and not did.has("sub2"): did.sub2=1; s.swap_in(3,2); m.close_ov()
	if s and s.ph==Sim.RALLY: note("rally",70)
	if s and s.ph==Sim.DEAD: note("dead",50)
	if A.has("emote") and s.ph==Sim.SETUP and not did.has("em"): did.em=1; m.hud.wheel=true; note("wheel",3)
	if did.has("em") and not did.has("em2") and fr>seen.wheel+12: did.em2=1; m.hud.wheel=false; m.emote(s.ctl,5); note("emote",45)
	if m.state=="match" and s.ph==Sim.OVER: note("over",200)
	if (fr-t0)/60.0>secs: note("end",0); if fr>seen.end+10: print("time up. events ",evs," score ",s.score," ph ",s.ph," state ",m.state," clock ",m.clock); quit()
