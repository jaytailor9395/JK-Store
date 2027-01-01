extends "res://tools/t_rel.gd"
# the scenes that are new in 0.8.0; everything else comes from t_rel.gd
var kq:=-1; var seen_:=false
func _init(): super(); LEN.merge({"smash8":150,"ace8":135,"block8":155,"board8":115,"stats8":150,"rain8":170,"food8":115,"rick8":95,"line8":135,"cup8":120,"drs8":150})
const MM=["smash8","ace8","block8","board8","stats8","line8","rain8","cup8","drs8"]
func ready(n:String)->bool: # waiting for the right moment goes four times as fast
	var ok=ready_(n); Engine.time_scale=1.0 if ok or fr-ph0<30 else 4.0; return ok
func ready_(n:String)->bool:
	if not n.ends_with("8"): return super.ready(n)
	if phase==0:
		phase=1; ph0=fr; Fest.look=""; kq=-1; seen_=false
		if n in MM:
			if m.mv and n=="rain8": m.leave()
			if m.mv==null or m.state!="match":
				Cfg.d.wx=3 if n=="rain8" else 1; Cfg.d["rainy"]=2; match_({"wx":3 if n=="rain8" else 1,"time":3,"pts":25})
			else: S=m.sim; D=m.mv.drama
			m.hud.visible=true; m.hud.gx.stop(); Cfg.d.brd=2; Cfg.d.masti=0
			if m.hud.wall: m.hud.wall.visible=true
			S.skill[1]=.62; m.mv.cam.make_current()
		else:
			if m.mv: m.leave()
			m.world.apply_time(17.0); m.world.set_weather(1); m.home(); m.hub.opening=false; m.hub.u=0.0; m.hub.goal=0; m.fly=-1.0; m.show_n.visible=false; m.hub_n.visible=false
		return false
	if fr-ph0<20: return false
	if m.mv: m.mv.want_rep=false
	match n:
		"smash8":
			S.skill[1]=.02
			S.no_block=true
			return S.ph==Sim.RALLY and S.plan.get("type","")=="spike" and S.pl[S.plan.p].team==0 and S.touches==2 or fr-ph0>9000
		"ace8":
			S.skill[1]=0.0
			return S.ph==Sim.TOSS and S.serving==0 or fr-ph0>12000
		"block8":
			var c=m.mv.last_clip; seen_=str(c.get("why",""))=="block"; kq=-1
			if seen_ and int(c.get("focus",-1)) in S.on[0]: kq=int(c.focus)
			seen_=seen_ and kq>=0
			return seen_ and S.ph==Sim.DEAD and S.t-S.ph_t>.5 and m.mv.can_again() or fr-ph0>20000
		"board8","stats8","line8","cup8": return S.ph==Sim.DEAD and S.t-S.ph_t>.3 and S.score[0]+S.score[1]>={"board8":6,"stats8":9,"line8":0,"cup8":0}[n] or fr-ph0>16000
		"drs8": return S.ph==Sim.DEAD and S.t-S.ph_t>.6 and S.last_call.get("type","")=="line" and absf(S.last_call.m)<1.2 or fr-ph0>12000
		"rain8":
			if m.megh: m.megh.lvl=.93; S.wet=.93
			return S.ph==Sim.RALLY and S.rally_len>=2 or fr-ph0>9000
	return true
func say_(a:String,b:=""): cap.set_(a,b,tall)
func scene(n:String):
	if not n.ends_with("8"): super(n); return
	if m.mv: m.mv.want_rep=false
	match n:
		"smash8":
			if on(0): say_("સ્મેશ, એસ, બ્લોક, ડાઇવ","નવી મોટી એનિમેશન")
			if on(62): cap.out_=cap.t+.2
			if on(LEN[n]-2): S.no_block=false
			if S.ph==Sim.RALLY and S.last_team==0 and S.poss==1: # nobody gets this one
				S.plan.clear()
				for q in S.on[1]: S.pl[q].fast=.2
		"ace8":
			if S.ph==Sim.RALLY and S.last_kind=="serve":
				S.plan.clear()
				for q in S.on[1]: S.pl[q].fast=0.2
		"block8":
			if on(0): m.mv.again(); m.mv.rep_mode="net"; m.mv.start_angle(); m.mv.rep_mode="net"
			if on(int(LEN[n]*.50)): m.hud.gx.play("block",{"w":Txt.p("બ્લોક!","ब्लॉक!"),"n":S.pl[kq].nm,"num":str(S.pl[kq].num),"c":m.team_c(0)})
			if on(LEN[n]-2): m.mv.stop_replay()
		"board8":
			if on(0): S.wait_until=S.t+6.0; say_("નવો સ્કોરબોર્ડ અને સ્પીડ ગન","દરેક પોઇન્ટ, 3 ટચ, શોટ નો નકશો")
			if on(LEN[n]-2): S.wait_until=0.0
		"stats8":
			if on(0): S.wait_until=S.t+8.0; m.show_stats(0)
			for q in [[36,2],[72,3],[108,4]]:
				if on(q[0]) and is_instance_valid(m.stats_): m.stats_.tab=q[1]; m.stats_.fill()
			if on(52): cap.out_=cap.t+.2
			if on(4): say_("દરેક ખેલાડી ના આંકડા","સ્મેશ, સર્વિસ અને બ્લોક ના નકશા")
			if on(LEN[n]-2) and is_instance_valid(m.stats_): m.stats_.close(); S.wait_until=0.0
		"line8":
			if on(0): S.wait_until=S.t+6.0; m.hud.intro=true; m.hud.gx.stop(); m.lineup(); m.hud.gx.t=.35; say_("મેચ પહેલા બંને ટીમ ની ઓળખ","લિબેરો અલગ રંગ માં")
			if on(60): cap.out_=cap.t+.2
			if on(LEN[n]-2): S.wait_until=0.0; m.hud.gx.stop(); m.hud.intro=false
		"cup8":
			if on(0): S.wait_until=S.t+6.0; m.hud.intro=true; m.hud.gx.stop(); m.hud.gx.play("match",{"w":Txt.t("won"),"n":"2 - 0","c":m.team_c(0),"d":4.0,"kit":GD.home_kit()}); m.sfx.cr("cheer_big",0)
			if on(LEN[n]-2): m.hud.gx.stop(); S.wait_until=0.0; m.hud.intro=false
		"drs8":
			if on(0): S.review(0,"line"); say_("રિવ્યુ હવે જલ્દી નથી જતો","'ફરી' દબાવો, ફરી જુઓ")
			if on(4): m.mv.rv.t=1.3
			if on(80) and m.mv.rv.size(): m.mv.rv.t=maxf(m.mv.rv.t,5.0)
		"rain8":
			hide()
			if on(0): say_("વરસાદ, ખાબોચિયાં, કાદવ","પાણી ભરાય તો મેચ રોકાય")
			if f<92: m.megh.lvl=.93; cc(Vector3(5.6-f*.008,.62,8.4),Vector3(-.6,1.0,.8),50.0)
			else:
				m.megh.lvl=.99
				if on(92) and S.ph!=Sim.BREAK: m.megh.lvl=1.0
				if on(100): cap.out_=cap.t+.2
				for c in m.ui.get_children(): if c is Control and c!=m.hud and c.visible: c.visible=false
				cc(Vector3(-6.4+(f-92)*.012,2.3,8.8),Vector3(.8,.5,2.0),52.0)
		"food8":
			m.scr.visible=false
			if on(0): cap.set_("દાણા-ચણા, વેફર, પોપકોર્ન","મેચ જોતાં જોતાં નાસ્તો",true)
			var u=smoothstep(10.0,95.0,float(f)); if tall: u=.50+u*.5
			cc(Vector3(7.3,1.55,9.4).lerp(Vector3(8.9,1.5,10.4),u),Vector3(11.0,1.08,12.6).lerp(Vector3(8.7,1.15,13.9),u),46.0)
		"rick8":
			m.scr.visible=false
			if on(0): m.street.start(); cap.set_("રિક્ષા માં ડ્રાઇવર અને સવારી","ગોવિંદ પાર્ક બહાર નો રસ્તો",true)
			var v=m.street.movers[0][0]; var q=v.position; cc(Vector3(q.x+4.6-f*.012,1.35,q.z+2.1),q+Vector3(0,1.0,0),44.0)
