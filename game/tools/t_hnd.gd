extends SceneTree
# which GL texture does the engine say the screen and a second viewport live in
var n:=0; var vp:SubViewport
func _init(): vp=SubViewport.new(); vp.size=Vector2i(320,180); vp.render_target_update_mode=SubViewport.UPDATE_ONCE; root.add_child(vp); var c=ColorRect.new(); c.color=Color.RED; c.size=Vector2(320,180); vp.add_child(c)
func _process(_d):
	n+=1; if n==3: vp.size=Vector2i(640,360)
	if n in [2,5]: await RenderingServer.frame_post_draw; print(n," root proxy ",RenderingServer.texture_get_native_handle(root.get_texture().get_rid())," direct ",RenderingServer.texture_get_native_handle(RenderingServer.viewport_get_texture(root.get_viewport_rid()))," sub proxy ",RenderingServer.texture_get_native_handle(vp.get_texture().get_rid())," direct ",RenderingServer.texture_get_native_handle(RenderingServer.viewport_get_texture(vp.get_viewport_rid())))
	return n>7
