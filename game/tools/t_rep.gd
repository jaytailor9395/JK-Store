extends "res://tools/apptest.gd"
# short match in rain or clear: close-up at match point, every replay angle, result with votes. args: weather hour-index
var got:={}; var ai:=0; var wr:=0
func _init():
	super(); fast=true; auto=true; limit=16000; human_q=0.02
func run():
	var A=OS.get_cmdline_user_args(); var tag=A[0] if A.size() else "1"
	if m.state=="home" and st==0:
		for k in {"pts":3,"best":0,"tut":1,"wx":int(tag),"time":int(A[1]) if A.size()>1 else 2,"lev":0,"rcam":0,"rep":true,"opp":0,"gfx":-1,"lang":"gu","joy":true,"b2":true}: Cfg.d[k]={"pts":3,"best":0,"tut":1,"wx":int(tag),"time":int(A[1]) if A.size()>1 else 2,"lev":0,"rcam":0,"rep":true,"opp":0,"gfx":-1,"lang":"gu","joy":true,"b2":true}[k]
		m.world.apply_time(m.hour()); m.start_match(); st=1; wait=fr+14; return
	if st==1 and fr==wait: RenderingServer.render_loop_enabled=false; m.intro_t=99.0; st=2; return
	if st<2 or pend!="": return
	if m.state=="result":
		if st==2: st=3; wait=fr+20; print("result at frame ",fr," score ",m.sim.set_scores)
		elif st==3 and fr>=wait: var rows=m.scr.find_children("*","Button",true,false).filter(func(b): return b.has_method("heart") or b.get("hero")!=null); rows[1].pressed.emit(); st=4; wait=fr+6
		elif st==4 and fr>=wait: save("res"+tag); st=5
		elif st==5: quit()
		return
	if m.hud==null: return
	if m.hud.cine:
		for q in [[.7,"cineA"],[2.2,"cineB"]]:
			if m.mv.cine>=q[0] and not got.has(q[1]): got[q[1]]=1; save(q[1]+tag); return
	if m.hud.replay:
		var v=m.mv; var md=v.rep_mode; var hi=float(v.rep_hi) if md!="line" else float(v.rep_land+3)
		if md=="orbit": hi=float(v.rep_hi-1)
		if not got.has(md):
			if v.rep_i>=hi-3 and (md!="orbit" or v.orb>.45): got[md]=1; save("rp_"+md+tag); wr=fr+8; print("angle ",md," why ",v.rep_why," frame ",fr)
		elif fr>wr and got.size()<12:
			for c in v.CAMS:
				if not got.has(c): v.rep_mode=c; v.start_angle(); break
	if m.sim.ph==Sim.RALLY and not got.has("ral") and m.sim.rally_len>=3: got["ral"]=1; save("ral"+tag)
