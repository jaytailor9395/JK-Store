extends SceneTree
# which pictures and meshes the front page needs: written to res/pre.txt, read in the background at the start
func _init():
	RenderingServer.render_loop_enabled=false; root.size=Vector2i(1280,720); go.call_deferred()
func go():
	Cfg.load_(); Cfg.d.gfx=0; var m=load("res://src/main.tscn").instantiate(); root.add_child(m)
	while m.state!="home": await process_frame
	for i in 30: await process_frame
	var o=have([]); write("pre",o)
	for k in 3:
		m.start_match({"quick":true,"opp":k,"wx":[1,3,1][k]})
		for i in 200: await process_frame
		if k<2: m.leave(); await process_frame
	m.hud.wall.warm(); write("pre2",have(o)); quit()
func write(n:String,o:Array): var f=FileAccess.open("res://res/%s.txt"%n,FileAccess.WRITE); f.store_string("\n".join(o)); f.close(); print(n," ",o.size()," files")
func have(no:Array)->Array:
	var o=[]
	for d in ["res://res/","res://res/veh/","res://tex/","res://tex/env/","res://tex/crowd/","res://shaders/","res://ui/"]:
		for f in DirAccess.get_files_at(d):
			f=f.trim_suffix(".import").trim_suffix(".remap"); var p=d+f
			if f.ends_with(".json") or f.ends_with(".bin") or f.ends_with(".uid") or f.ends_with(".gdshaderinc") or f.ends_with(".txt") or p in o or p in no: continue
			if ResourceLoader.has_cached(p): o.append(p)
	for i in range(14,21): # every head that can stand on the other side
		for p in ["res://res/h%d.res"%i,"res://tex/h%d.png"%i,"res://tex/h%d_n.png"%i,"res://tex/h%d_o.png"%i]: if ResourceLoader.exists(p) and not p in o and not p in no and no.size()>0: o.append(p)
	return o
