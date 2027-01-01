extends "res://tools/apptest.gd"
# the gate of Govind Park without any writing on the picture, for the invitation page of the website
var w:=0; var tour
func _init(): super(); limit=99999; seed(5); root.size=Vector2i(1200,630)
func run():
	if m.state=="load" or m.ads==null: return
	if w>0: w-=1; return
	match st:
		0:
			Cfg.d.lang="gu"; Txt.lang="gu"
			if fr<400 and not m.has_meta("lit"): m.set_meta("lit",1); Cfg.d.time=3; m.world.apply_time(16.8)
			if m.ads.art.is_empty(): return
			tour=load("res://src/adtour.gd").open(m,m.pg.sponsors); tour.hold=true; st=1; w=200
		1:
			tour.visible=false; tour.i=7; tour.t=2.6; tour.move(); tour.set_process(false); m.ads.tm=1.0
			for c in root.find_children("*","CanvasLayer",true,false): c.visible=false
			var c3=root.get_camera_3d(); var g=c3.global_transform; print("CAM ",g.origin," look ",-g.basis.z," fov ",c3.fov)
			st=2; w=10
		2:
			save("gate0"); var c3=root.get_camera_3d(); var f=-c3.global_basis.z; f.y=0; f=f.normalized()
			c3.global_position+=-f*7.0; c3.global_position.y=1.9; c3.look_at(c3.global_position+f*10.0+Vector3.UP*1.25); c3.fov=52; st=3; w=12
		3: save("gate"); st=4; w=3
		4: quit()
