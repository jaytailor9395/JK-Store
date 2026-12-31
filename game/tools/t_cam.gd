extends "res://tools/apptest.gd"
# pictures from anywhere on the front page's ground. args: prefix hour x,y,z,tx,ty,tz,fov ...
var A; var i:=0; var k:=0; var c:Camera3D
func _init(): super(); A=OS.get_cmdline_user_args(); limit=99999; root.disable_3d=true
func run():
	if m.state!="home" or fr<20: return
	if m.spl and is_instance_valid(m.spl): m.spl.visible=false
	if st==0: st=1; m.world.apply_time(float(A[1])); c=Camera3D.new(); c.far=400; m.add_child(c); m.scr.visible=false; if m.show_n: m.show_n.visible=false; if m.hub_n: m.hub_n.visible=false
	if m.ads.art.is_empty() or fr<90: return
	if k==0:
		if i>=A.size()-2: quit(); return
		root.disable_3d=false; var q=A[i+2].split(","); c.fov=float(q[6]); c.look_at_from_position(Vector3(float(q[0]),float(q[1]),float(q[2])),Vector3(float(q[3]),float(q[4]),float(q[5])),Vector3.UP if absf(float(q[0])-float(q[3]))+absf(float(q[2])-float(q[5]))>.1 else Vector3(0,0,-1))
	c.make_current(); k+=1
	if k==5: snap(A[0]+str(i)); i+=1; k=0; root.disable_3d=true
