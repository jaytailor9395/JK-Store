extends Control
# A camera turned by one finger and brought near, far or sideways by two
var cam:Camera3D; var c:=Vector3(0,1,0); var yaw:=0.0; var pitch:=.2; var d:=4.0; var F:={}; var near_:=.25; var far_:=60.0
func _init(): mouse_filter=MOUSE_FILTER_STOP
func _ready(): ready_cam()
func ready_cam():
	if cam: return
	cam=Camera3D.new(); cam.near=.03; cam.far=400; cam.fov=45; add_child(cam); cam.make_current(); place()
func from(o:Camera3D,dist:float): ready_cam(); var f=-o.global_basis.z; c=o.global_position+f*dist; d=dist; yaw=atan2(-f.x,-f.z); pitch=asin(clampf(-f.y,-1,1)); cam.fov=o.fov; place()
func at(p:Vector3,dist:float,y:float,pi_:float,fov:=45.0): ready_cam(); c=p; d=dist; yaw=y; pitch=pi_; cam.fov=fov; place()
func place():
	pitch=clampf(pitch,-.9,1.5); d=clampf(d,near_,far_); var p=c+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*d; p.y=maxf(.04,p.y)
	if p.distance_to(c)>.01: cam.look_at_from_position(p,c,Vector3.UP if absf(pitch)<1.45 else Vector3(-sin(yaw),0,-cos(yaw)))
func _gui_input(e:InputEvent):
	if e is InputEventScreenTouch:
		if e.pressed: F[e.index]=e.position
		else: F.erase(e.index)
	elif e is InputEventScreenDrag and F.has(e.index):
		if F.size()==1: yaw-=e.relative.x*.0065; pitch+=e.relative.y*.0055
		elif F.size()==2:
			var a=F.values(); var q=a[0].distance_to(a[1]); var mid=(a[0]+a[1])*.5; F[e.index]=e.position; a=F.values(); d*=clampf(q/maxf(20.0,a[0].distance_to(a[1])),.8,1.25); var mv=((a[0]+a[1])*.5-mid)*d*.0012; c+=-cam.global_basis.x*mv.x+cam.global_basis.y*mv.y; c.y=maxf(0.0,c.y)
		F[e.index]=e.position; place()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [4,5]: d*=.9 if e.button_index==4 else 1.1; place()
