extends "res://tools/apptest.gd"
func run():
	if m.state=="home" and st==0: st=1; wait=fr+6; m.scr.visible=false; var c=Camera3D.new(); m.add_child(c); c.projection=Camera3D.PROJECTION_ORTHOGONAL; c.size=30.0; c.far=200; c.look_at_from_position(Vector3(0,40,0.01),Vector3.ZERO,Vector3(0,0,-1)); c.make_current(); m.show_n.visible=false
	if st==1 and fr==wait: save("top"); quit()
