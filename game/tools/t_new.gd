extends "res://tools/apptest.gd"
var ls:=-1; var tr:=0; var pw:=-1
func _init():
	super(); fast=true; limit=9000; RenderingServer.render_loop_enabled=false
func next(n:int,w:=12): st=n; wait=fr+w
func run():
	if m.state=="home" and st==0: Cfg.d.tut=0; Cfg.d.lang="gu"; Txt.lang="gu"; next(1,14); return
	if fr<wait: return
	match st:
		1: save("home"); tap(Txt.t("play")); next(2)
		2: save("ask"); tap(Txt.t("tno")); next(3)
		3: save("setup"); m.home(); m.start_tutor(); next(9,10)
		4: tap(Txt.t("settings")); next(5)
		5: save("settings"); tap(Txt.t("controls")); next(6)
		6: save("controls"); tap(Txt.t("back")); next(7)
		7: tap(Txt.t("back")); next(8)
		8: tap(Txt.t("learn")); next(9,10)
		9:
			if m.tutor==null: return
			var T=m.tutor; var s=m.sim
			if T.step!=ls: ls=T.step; print("lesson ",ls," at frame ",fr); pw=fr
			if pw>0 and fr==pw+25: save("tut%d"%ls); pw=-1
			if T.card: save("tutend"); print("tutorial finished at frame ",fr); T.finish(true); next(10,14); return
			if T.step==1: var d=T.goal-s.pl[s.ctl].pos; m.hud.stick=Vector2(d.x,-d.y).limit_length(1); return
			m.hud.stick=Vector2(.7,.6) if T.step in [5,8] else Vector2.ZERO
			if T.step==2:
				if s.ph==Sim.AIM:
					if s.charge_t<0 and s.t-s.ph_t>0.4: s.press()
					elif s.charge_t>0 and s.power_now()>0.74: s.release()
				return
			var w=T.want()
			if not w.is_empty() and (m.mv.stopped or (T.tryn>0 and s.t>=w.t)):
				if m.mv.stopped and tr<30:
					tr+=1
					if tr==16: save("stop%d"%T.step)
					return
				tr=0
				if w.b=="second": s.press2()
				else: s.press()
		10: save("setup2"); quit()
