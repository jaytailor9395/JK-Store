class_name NumTex
# Shirt number + name, drawn once into a small texture
static func make(host:Node,num:String,nm:String)->Texture2D:
	var vp=SubViewport.new(); vp.size=Vector2i(256,320); vp.transparent_bg=true; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; vp.disable_3d=true
	var l=Label.new(); l.text=nm; l.add_theme_font_override("font",UiFont.f(800)); var s=60
	while UiFont.f(800).get_string_size(nm,0,-1,s).x>240 and s>16: s-=2
	l.add_theme_font_size_override("font_size",s); l.size=Vector2(256,90); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; vp.add_child(l)
	var t=load("res://ui/digits.png"); var k=num.length(); var w=minf(118.0,236.0/k)
	for i in k:
		var r=TextureRect.new(); var a=AtlasTexture.new(); a.atlas=t; a.region=Rect2(int(num[i])*150+4,0,142,240); r.texture=a; r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode=TextureRect.STRETCH_SCALE; r.position=Vector2(128-w*k/2+w*i,98); r.size=Vector2(w,214); vp.add_child(r)
	host.add_child(vp)
	var tm=Timer.new(); tm.wait_time=0.5; tm.one_shot=true; tm.autostart=true; vp.add_child(tm); tm.timeout.connect(func(): vp.render_target_update_mode=SubViewport.UPDATE_DISABLED)
	return vp.get_texture()
