extends "res://tools/apptest.gd"
# For the sponsor page of the website: every one of the 12 places photographed with known patterns on its boards, so that the page can put any shop's name on them by itself.
const K=["wall","ring","floor","led","hand","flag","ump","gate","start","break","replay","result"]; const SZ=[Vector2i(1024,512),Vector2i(1024,256),Vector2i(640,426)]
var only:=OS.get_environment("ONLY"); var dir:="/tmp/cal/"; var pats:=[]; var busy:=false; var beat:=0; var fine:=OS.get_environment("LOOK")==""
func _init(): super(); limit=99999; seed(5); root.size=Vector2i(1280,720)
func tex(im:Image)->Texture2D: im.generate_mipmaps(); var t=ImageTexture.create_from_image(im); t.set_meta("im",im); return t
func noop(): pass
func make():
	var L=["w","b"]
	if fine: for a in ["u","v"]: for i in 6: L.append("%s%d"%[a,i]); 
	if fine: L.append_array(["ur","vr"])
	for n in L:
		var T=[]
		for s in SZ:
			var im=Image.create(s.x,s.y,false,Image.FORMAT_RGBA8)
			if n=="w": im.fill(Color.WHITE)
			elif n=="b": im.fill(Color.BLACK)
			else:
				var hz=n[0]=="u"; var l=s.x if hz else s.y
				for i in l:
					var q=(i+.5)/l; var g=q if n[1]=="r" else .5+.5*cos(TAU*(q*(8.0 if hz else 4.0)-int(n[1])/6.0)); im.fill_rect(Rect2i(i,0,1,s.y) if hz else Rect2i(0,i,s.x,1),Color(g,g,g))
			T.append(tex(im))
		pats.append([n,T])
func frames(n:int):
	beat=Time.get_ticks_msec(); RenderingServer.render_loop_enabled=false # nothing is drawn while it waits (needs --fixed-fps)
	for i in n: await process_frame
	RenderingServer.render_loop_enabled=true
func run():
	if busy and Time.get_ticks_msec()-beat>90000: print("STUCK"); quit(); return
	if m.state=="load" or m.ads==null or busy: return
	Cfg.d.lang="gu"; Txt.lang="gu"
	if fr<400 and not m.has_meta("lit"): m.set_meta("lit",1); Cfg.d.time=3; m.world.apply_time(16.8)
	if m.ads.art.is_empty(): return
	busy=true; beat=Time.get_ticks_msec(); go()
func go():
	make(); await frames(120); var gs=load("res://tools/tour_cal.gd")
	var AD={"name":"શ્રી ગણેશ મોબાઇલ","line":"રિપેર અને રિચાર્જ, ઉત્રાણ","gu":"રિપેર અને રિચાર્જ, ઉત્રાણ","off":"20% off","c1":"1849a9","c2":"ffc12e","ic":"phone","st":"band","tr":"fade"}
	for k in 12:
		if only!="" and not K[k] in only.split(" "): continue
		Engine.time_scale=1.0; var d=AD.duplicate(); d.at=[K[k]]; m.ads.info={"list":[d]}; m.ads.again(); await m.ads.painted; await frames(3)
		var z=m.ads.keys.get("[0]",-1); if z>=0: m.ads.rows[z]=[PackedInt32Array([0]),PackedInt32Array([0])]
		m.ads.place(); var tour=gs.new(); tour.m=m; tour.ads=m.ads; tour.back=noop; m.screen(); m.scr.add_child(tour); await frames(4); tour.cam.make_current()
		if is_instance_valid(m.show_n): m.show_n.visible=false
		if is_instance_valid(m.hub_n): m.hub_n.visible=false
		tour.hold=true; tour.clean=true; tour.bar.visible=false; tour.i=k; tour.t=2.2
		var C={"wall":[Vector3(-.6,8.6,-6.4),Vector3(-.3,7.2,-20),52.0],"gate":[Vector3(0,2.2,27.4),Vector3(0,3.0,17.6),48.0]} # where the old view showed only one board, or cut them
		C["hand"]=[Vector3(5.75,1.9,1.0),Vector3(8.28,1.32,1.85),42.0]; C["ump"]=[Vector3(-5.1,1.65,3.6),Vector3(-5.95,1.42,.47),38.0]
		m.world.apply_time({"hand":13.2,"ump":13.2}.get(K[k],16.8))
		if C.has(K[k]): var q=tour.S[k]; q[3]=C[K[k]][0]; q[5]=q[3]; q[4]=C[K[k]][1]; q[6]=q[4]; q[7]=C[K[k]][2]
		tour.move(); await frames(40); tour.t=2.2; m.ads.tm=17.2; tour.move(); tour.set_process(false); await frames(2); Engine.time_scale=0.0; await frames(3)
		var own=m.ads.art[0].duplicate(); var P=[["ad",[own[0],own[1],own[2]]]]+pats
		for p in P:
			for j in 3: m.ads.art[0][j]=p[1][j]
			m.ads.place(); m.ads.tm=17.2; tour.queue_redraw()
			for i in 3:
				if m.crew and m.crew.led:
					for v in m.crew.led.find_children("*","SubViewport",true,false)+m.scr.get_tree().root.find_children("*","SubViewport",true,false): v.render_target_update_mode=SubViewport.UPDATE_ONCE; for c in v.get_children(): if c is CanvasItem: c.queue_redraw()
				await process_frame
			beat=Time.get_ticks_msec(); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(dir+"%s_%s.png"%[K[k],p[0]])
		for j in 3: m.ads.art[0][j]=own[j]
		print("PLACE ",Time.get_ticks_msec()," ",K[k]," boards ",m.ads.count.get(K[k],0))
	if only=="" or "house" in only:
		for h in range(1,m.ads.art.size()): for j in 3: m.ads.art[h][j].get_meta("im").save_png(dir+"house%d_%d.png"%[h,j])
	Engine.time_scale=1.0; quit()
