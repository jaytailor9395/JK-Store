extends SceneTree
# the splash ball: the game's own ball, lit softly, on nothing
var f:=0; var vp
func _init():
	root.size=Vector2i(64,64); Cfg.load_(); vp=SubViewport.new(); vp.size=Vector2i(640,640); vp.own_world_3d=true; vp.transparent_bg=true; vp.msaa_3d=Viewport.MSAA_8X; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var c=Court.new(); vp.add_child(c); c.build(); for x in c.get_children(): x.visible=x==c.ballp
	c.ballp.position=Vector3.ZERO; c.ball.rotation=Vector3(.5,.7,.2); var b=Style.BALL[0]
	for i in 3: c.bm.set_shader_parameter("c%d"%(i+1),Color(b[2+i]))
	for q in c.ballp.get_children(): if q!=c.ball: q.visible=false
	var cam=Camera3D.new(); cam.projection=Camera3D.PROJECTION_ORTHOGONAL; cam.size=.225; vp.add_child(cam); cam.position=Vector3(0,0,2); cam.current=true
	var l=DirectionalLight3D.new(); vp.add_child(l); l.rotation=Vector3(-.75,-.55,0); l.light_energy=1.0; var l2=DirectionalLight3D.new(); vp.add_child(l2); l2.rotation=Vector3(.3,2.4,0); l2.light_energy=.5; l2.light_color=Color(.6,.9,1)
	var e=WorldEnvironment.new(); e.environment=Environment.new(); e.environment.background_mode=Environment.BG_COLOR; e.environment.background_color=Color(0,0,0,0); e.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color=Color(.75,.85,.9); e.environment.ambient_light_energy=.5; vp.add_child(e)
func _process(_d):
	f+=1
	if f==8: var i=vp.get_texture().get_image(); i.resize(512,512,Image.INTERPOLATE_LANCZOS); i.save_png("res://ui/ball.png"); print(i.get_pixel(256,256),i.get_pixel(2,2)); quit()
	return false
