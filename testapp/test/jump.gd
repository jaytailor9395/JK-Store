extends Node
# Straight to a moment that is hard to reach by playing. A bot plays until we are there, then the game is his again.
var o; var bot_on:=false; var tapw:=-1.0; var run_:=0
func m(): return o.m
func wait(s:float): var t=o.ms()+int(s*1000); while o.ms()<t: await get_tree().process_frame
func until(c:Callable,s:float)->bool:
	var t=o.ms()+int(s*1000)
	while o.ms()<t:
		if c.call(): return true
		await get_tree().process_frame
	return false
func _process(_d): if bot_on and not o.frozen: bot()
func bot():
	var M=o.m; var s=M.sim
	if s==null or M.hud==null or not is_instance_valid(M.hud) or M.state!="match" or M.hud.intro or M.hud.replay: return
	if s.ph==Sim.AIM and s.is_h(s.server):
		if s.charge_t<0 and s.t-s.ph_t>0.5: s.press()
		elif s.charge_t>0 and s.power_now()>0.72+randf()*.06: s.release()
	var i=s.ideal()
	if i>0 and s.tap_t<0:
		if tapw<0: tapw=randfn(0,.03)
		if s.t>=i+tapw: s.press(); tapw=-1.0
	elif i<0: tapw=-1.0
	if s.ph==Sim.RALLY and not s.plan.is_empty() and s.plan.get("p",-1)==s.ctl and s.plan.type in ["spike","set"]: M.hud.stick=Vector2(sin(s.plan.tc*7.0),cos(s.plan.tc*5.0)*.6)
	else: M.hud.stick=Vector2.ZERO
func ph(L:Array)->bool: var M=o.m; return M.state=="match" and M.sim!=null and M.hud!=null and not M.hud.intro and not M.hud.replay and M.hud.rvk=="" and M.sim.ph in L
func game(sp:={})->bool: # a match that begins at once
	var d={"opp":1,"quick":true,"wx":1}; d.merge(sp,true); m().start_match(d); return await until(func(): return ph([Sim.AIM,Sim.SETUP,Sim.RALLY]),15.0)
func rally(n:=2)->bool: bot_on=true; var r=await until(func(): return ph([Sim.RALLY]) and m().sim.rally_len>=n,60.0); return r
func dead()->bool: bot_on=true; return await until(func(): return ph([Sim.DEAD]) and m().sim.t-m().sim.ph_t>.5,90.0)
func score(a:int,b:int,sa:=0,sb:=0): var s=m().sim; s.sets=[sa,sb]; s.set_no=sa+sb+1; s.score=[a,b]
func win_now(tm:=0): var s=m().sim; s.end_rally(tm,"kill",s.on[tm][3])
# ---------- the moments
func gx(k:String,d:Dictionary): await game(); await dead(); bot_on=false; var q=d.duplicate(true); q["k"]=k; m().hud.gx.q.clear(); m().hud.gx.start(q)
func gxs()->Array:
	var c=Color("35c9a5"); var c2=Color("ff7a5a"); var K=GD.home_kit(); var Z=GD.kit(GD.TEAMS[1].c)
	return [["સ્મેશ","smash",{"w":"સ્મેશ!","n":"JAY","num":"26","c":c,"v":86.0,"pct":62}],["એસ","ace",{"w":"એસ!","n":"Parth","num":"18","c":c,"v":71.0}],["બ્લોક","block",{"w":"બ્લોક!","n":"Dhruv","num":"45","c":c2}],["બચાવ","save",{"w":"બચાવ્યો!","n":"Harshil","c":c}],["નેટને અડ્યો","fault",{"f":"net","w":"નેટ ને અડ્યો","n":"Raju"}],["પગ લાઇન પર","fault",{"f":"foot","w":"પગ લાઇન પર","n":"Raju"}],["ખેલાડી બદલાયો","sub",{"n":"Harshil","num":"05","out":"JAY","onum":"26","c":c,"c2":K[1]}],["બાજુ બદલી","sides",{"kits":[K,Z]}],["સેટ જીત્યો","set",{"w":"સેટ જીત્યા","n":"ગોવિંદ પાર્ક","s":"15 - 11","c":c}],["મેચ જીત્યા","match",{"w":"મેચ જીત્યા","n":"2 - 1","s":"15-11 13-15 15-9","c":c}],["મેચનો સ્ટાર","mvp",{"w":"મેચ નો સ્ટાર","n":"JAY","num":"26","r":"ઓપોઝિટ","rate":8.7,"c1":K[0],"c2":K[1],"c":c,"st":[["સ્મેશ",9,.9,"%d"],["બ્લોક",2,.2,"%d"],["એસ",1,.1,"%d"],["ડિગ",6,.6,"%d"],["સ્મેશ સફળ",64,.64,"%d%%"]]}]]
func drama(k:String):
	await game(); await dead(); bot_on=false; var M=m(); var D=M.mv.drama; M.mv.want_rep=false; var on=M.sim.on[0]; var z=on[4]; var was=Cfg.d.masti; Cfg.d.masti=1
	match k:
		"scold": D.scold(D.mate(z),z,true)
		"push": D.push(D.mate(z),z)
		"stare": D.stare(on[2],M.sim.on[1][2])
		"medical": D.medical(z)
		"tapli": D.tapli(D.mate(z),z)
	await wait(.3); Cfg.d.masti=was
func rain(l:float,hr:=17.3): await game({"wx":3,"hr":hr,"rf":1.0}); await rally(1); bot_on=false; if m().megh: m().megh.lvl=l; m().sim.wet=l; m().megh.paint()
func wx(k:int,hr:=17.3,wind:=false): await game({"wx":k,"hr":hr,"wind":wind}); bot_on=false
func fest(k:String): Fest.look=k; m().home()
func sponsor(on:=true): # a made-up sponsor in all twelve places, only inside this app
	var A=m().ads
	if on: A.take({"list":[{"name":"ટેસ્ટ સ્પોન્સર","gu":"આ ફક્ત ટેસ્ટ છે, ઉત્રાણ","hi":"यह सिर्फ़ टेस्ट है","en":"This is only a test","off":"20% છૂટ","ph":"00000 00000","c1":"8e1016","c2":"ffd23f","st":"band","ic":"star"}]})
	else: A.read()
	var lp=RenderingServer.render_loop_enabled; RenderingServer.render_loop_enabled=true; await A.build(); RenderingServer.render_loop_enabled=lp
func L()->Array:
	var M=m(); var g=M.pg; var a=[["મેચ","ગેટથી અંદર આવવું (પૂરી શરૂઆત)",func(): M.start_match({"opp":1})],["મેચ","સેટ પોઇન્ટ: હવે તમે રમો",func(): await game({"best":3}); await dead(); bot_on=false; score(M.sim.target-1,M.sim.target-4)],["મેચ","મેચ પોઇન્ટ: હવે તમે રમો",func(): await game({"best":3}); await dead(); bot_on=false; score(M.sim.target-1,M.sim.target-3,1,0)],["મેચ","સેટ જીતો, પછી બ્રેક",func(): await game({"best":3}); await rally(2); bot_on=false; score(M.sim.target-1,6); win_now()],["મેચ","મેચ જીતો અને ટ્રોફી",func(): await game({"best":3}); await rally(2); bot_on=false; score(M.sim.target-1,6,1,0); win_now()],["મેચ","મેચ હારો",func(): await game({"best":3}); await rally(2); bot_on=false; score(6,M.sim.target-1,0,1); win_now(1)],["મેચ","છેલ્લો સેટ, 12-12",func(): await game({"best":3}); await dead(); bot_on=false; score(12,12,1,1)],["મેચ","ટાઇમ-આઉટ",func(): await game(); await dead(); bot_on=false; M.sim.timeout(0)],["મેચ","ખેલાડી બદલો",func(): await game(); await dead(); bot_on=false; M.sub_screen()],["મેચ","રિવ્યુ: લાઇનનો નિર્ણય",func(): await game(); await dead(); bot_on=false; M.sim.review(0,"line" if M.sim.last_call.get("type","")=="line" else "net")],["મેચ","રિપ્લે",func(): await game(); await rally(3); await dead(); bot_on=false; if not M.hud.replay: M.mv.start_replay()],["મેચ","ફોન રમે, તમે જુઓ",func(): M.start_match({"mode":"watch","watch":true,"quick":true,"lev":2})]]
	for q in gxs(): a.append(["મોટી એનિમેશન",q[0],gx.bind(q[1],q[2])])
	for q in [["scold","ખિજાય અને ટપલી"],["push","ધક્કો"],["stare","સામસામે જોવું"],["medical","વાગ્યું, ડોક્ટર આવે"],["tapli","ટપલી"]]: a.append(["ખેલાડીના સીન",q[1],drama.bind(q[0])])
	a.append_array([["વરસાદ અને હવામાન","ઝરમર",rain.bind(.14)],["વરસાદ અને હવામાન","વરસાદ, ખાબોચિયાં",rain.bind(.5)],["વરસાદ અને હવામાન","ભારે વરસાદ, કાદવ",rain.bind(.85)],["વરસાદ અને હવામાન","પાણી ભરાય, મેચ રોકાય",rain.bind(.99)],["વરસાદ અને હવામાન","રાતે વરસાદ",rain.bind(.6,20.6)],["વરસાદ અને હવામાન","ધુમ્મસ",wx.bind(4,7.6)],["વરસાદ અને હવામાન","વાદળ",wx.bind(2)],["વરસાદ અને હવામાન","જોરદાર પવન",wx.bind(5,17.3,true)]])
	for q in [["સવાર",7.8],["બપોર",13.0],["સાંજ",17.9],["રાત",20.6]]: a.append(["સમય",q[0],wx.bind(1,q[1])])
	for f in Fest.F: a.append(["તહેવાર",f[3],fest.bind(f[0])])
	a.append(["તહેવાર","તહેવાર બંધ કરો",fest.bind("")])
	a.append_array([["જાહેરાત","12 જગ્યાએ ટેસ્ટ સ્પોન્સર ચાલુ",func(): await sponsor(); M.start_match({"opp":1})],["જાહેરાત","ટેસ્ટ સ્પોન્સર બંધ",func(): await sponsor(false); M.home()]])
	for q in modes(): a.append(["રમતના પ્રકાર",q[1],q[2]])
	return a
func modes()->Array:
	var M=m(); return [["time","3 મિનિટ",func(): M.start_match({"mode":"time","clock":180.0,"rank":false,"quick":true})],["mini","2 સામે 2",func(): M.start_match({"mode":"mini","n":2,"n2":2,"best":1,"quick":true})],["one","1 સામે 1",func(): M.start_match({"mode":"mix","n":1,"n2":1,"quick":true})],["mix36","3 સામે 6, હલકો બોલ",func(): M.start_match({"mode":"mix","n":3,"n2":6,"grav":.45,"jump":1.25,"quick":true})],["beat","પોતાને હરાવો",func(): M.start_match({"mode":"beat","goal":["rally",8],"quick":true})],["cup","સોસાયટી કપ",func(): Prog.new_cup("ko"); M.start_match({"mode":"cup","opp":3,"pts":15,"best":1,"quick":true})],["gp12","ગોવિંદ પાર્ક 1 સામે 2",func(): M.start_match({"mode":"gp12","gp2":[6,7,8,9,10,11],"quick":true})],["casual","મોજ માટે",func(): M.start_match({"mode":"casual","casual":true,"quick":true})],["dserve","પ્રેક્ટિસ: સર્વ",func(): M.start_drill("serve")],["dsmash","પ્રેક્ટિસ: સ્મેશ",func(): M.start_drill("smash")],["drecv","પ્રેક્ટિસ: રિસીવ",func(): M.start_drill("recv")],["dblock","પ્રેક્ટિસ: બ્લોક",func(): M.start_drill("block")]]
func open():
	var w=o.sheet("સીધું ત્યાં જાઓ",o.menu); var g=""; var f:HFlowContainer
	for q in L():
		if q[0]!=g: g=q[0]; w.add_child(UI.lab(g,22,UI.AMB,800)); f=HFlowContainer.new(); f.add_theme_constant_override("h_separation",8); f.add_theme_constant_override("v_separation",8); w.add_child(f)
		f.add_child(o.b(q[1],go.bind(q[1],q[2]),Color("2c3843"),22))
func go(n:String,c:Callable): o.close(); m().sfx.music(false); o.bar.say("લઈ જાઉં છું: "+n); bot_on=false; await get_tree().process_frame; await c.call(); bot_on=false
