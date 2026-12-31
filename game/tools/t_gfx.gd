extends "res://tools/apptest.gd"
# every big moment, drawn once at two times. args: names, or nothing for all
var L:=[]; var i:=0; var w:=0; var tms:=[.24,1.0]
func _init(): super(); limit=99999; seed(3); fast=true; RenderingServer.render_loop_enabled=false
func run():
	if m.state=="load": return
	if st==0: st=1; Cfg.d.lang=OS.get_environment("LG") if OS.has_environment("LG") else "gu"; Txt.lang=Cfg.d.lang; auto=true; human_q=.02; Cfg.d.time=3; Cfg.d.wx=1; Cfg.d.rep=false; Cfg.d.masti=0; Cfg.d.medi=false; Cfg.d.best=1; m.start_match({"opp":1,"quick":true}); return
	if st==1 and m.sim.ph==Sim.DEAD and m.sim.score[0]+m.sim.score[1]>=4:
		st=2; var h=m.hud; var c=m.team_c(0); var c2=m.team_c(1); var TT=[]
		for tm in 2: var kk=GD.home_kit() if tm==0 else h.okit; TT.append({"n":h.na if tm==0 else h.nb,"k":kk,"lk":MatchView.lib_kit(kk),"p":m.sim.rot[tm].map(func(q): return m.sim.pl[q]),"lib":"%s  %s"%[m.sim.lib[tm].num,m.sim.lib[tm].name]})
		L=[["smash",{"w":Txt.p("સ્મેશ!","स्मैश!"),"n":"JAY","num":"26","c":c,"v":86.0,"pct":62}],["ace",{"w":Txt.p("એસ!","एस!"),"n":"Parth","num":"18","c":c,"v":71.0}],["block",{"w":Txt.p("બ્લોક!","ब्लॉक!"),"n":"Dhruv","num":"45","c":c2}],["save",{"w":Txt.p("બચાવ્યો!","बचाया!"),"n":"Harshil","c":c}],["fault",{"f":"net","w":Txt.p("નેટ ને અડ્યો","नेट छुआ"),"n":"Raju"}],["fault",{"f":"foot","w":Txt.p("પગ લાઇન પર","पैर लाइन पर"),"n":"Raju"}],["sub",{"n":"Harshil","num":"05","out":"JAY","onum":"26","c":c,"c2":GD.home_kit()[1]}],["sides",{"kits":[GD.home_kit(),h.okit]}],["set",{"w":Txt.t("setwon"),"n":h.na,"s":"15 - 11","c":c}],["match",{"w":Txt.t("won"),"n":"2 - 1","s":"15-11 13-15 15-9","c":c}],["mvp",{"w":Txt.t("mvp"),"n":"JAY","num":"26","r":Txt.t("r_OP"),"rate":8.7,"c1":GD.home_kit()[0],"c2":GD.home_kit()[1],"c":c,"st":[[Txt.t("s_kill"),9,.9,"%d"],[Txt.t("s_block"),2,.2,"%d"],[Txt.t("s_ace"),1,.1,"%d"],[Txt.t("s_dig"),6,.6,"%d"],[Txt.p("સ્મેશ સફળ","स्मैश सफल"),64,.64,"%d%%"]]}],["lineup",{"teams":TT}]]
		if OS.get_cmdline_user_args().size(): L=L.filter(func(q): return q[0] in OS.get_cmdline_user_args())
		m.mv.paused=true; return
	if st==2:
		if w>0: w-=1; return
		if i>=L.size()*2: quit(); return
		var q=L[i/2]; var g=m.hud.gx; g.set_process(false); g.q.clear(); g.start(dup(q)); g.t=tms[i%2]*(1.0 if q[0]!="mvp" and q[0]!="lineup" and q[0]!="sides" or i%2==0 else 1.3); g.queue_redraw(); save("gx_%s%d_%d"%[q[0],i/2,i%2]); w=8; i+=1
func dup(q)->Dictionary: var d=q[1].duplicate(); d["k"]=q[0]; return d
