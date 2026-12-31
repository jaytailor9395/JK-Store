extends Control
# The opening picture. It is made by boot.gd, stays on the screen while the game loads, and then opens like an eye from the ball: the painted
# ball becomes the real one that is already lying in front of the camera at the same place and the same size. Names no other class of the game.
var tx:Texture2D; var k:=0.0; var goal:=0.0; var open_:=-1.0; var spin:=0.0; var info:=""; var sub:=""; var f8:Font; var f7:Font; var bg:ColorRect; var mt:ShaderMaterial; var face:Control; var store:Texture2D; var foot:=""; var ln:=["ગોવિંદ પાર્ક","વોલીબોલ"]; var over:=Callable()
const CY=.40; const RR=.170
const SH="shader_type canvas_item; uniform float r=0.0; uniform vec2 sz=vec2(1280.0,720.0); uniform float a=1.0; void fragment(){ vec2 p=(UV-vec2(0.5,0.40))*sz; float d=length(p); vec3 c=mix(vec3(0.07,0.50,0.54),vec3(0.03,0.17,0.20),smoothstep(0.0,sz.x*0.55,d)); float y=UV.y*sz.y-sz.y*0.645; if(y>0.0){ vec2 g=abs(fract(vec2(p.x/37.0+0.5,y/37.0))-0.5); c+=0.055*step(0.47,max(g.x,g.y)); } if(y>-16.0&&y<0.0) c=mix(c,vec3(0.95,0.93,0.88),0.30); COLOR=vec4(c,a*smoothstep(r-1.5,r+1.5,d)); }"
func _init(): set_anchors_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE
func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); tx=load("res://ui/ball.png"); store=load("res://ui/jkstore.png")
	for w in [800,700]:
		var a:FontFile=load("res://ui/g%d.woff2"%w).duplicate(); a.fallbacks=[load("res://ui/d%d.woff2"%w),load("res://ui/l%d.woff2"%w)]
		if w==800: f8=a
		else: f7=a
	bg=ColorRect.new(); bg.set_anchors_preset(PRESET_FULL_RECT); bg.mouse_filter=MOUSE_FILTER_IGNORE; var s=Shader.new(); s.code=SH; mt=ShaderMaterial.new(); mt.shader=s; bg.material=mt; add_child(bg); face=Control.new(); face.set_anchors_preset(PRESET_FULL_RECT); face.mouse_filter=MOUSE_FILTER_IGNORE; add_child(face); face.draw.connect(paint)
func ball_r()->float: return size.y*RR
func done(cb:=Callable()): over=cb; goal=1.0; k=maxf(k,.9); open_=0.0
func _process(dt:float):
	dt=minf(dt,.05); mt.set_shader_parameter("sz",size); k=move_toward(k,goal,dt*(1.6 if open_>=0.0 else .5)); spin+=dt*.8
	if open_>=0.0:
		open_+=dt; var e=clampf((open_-.18)/.95,0.0,1.0); e=e*e*(3.0-2.0*e); mt.set_shader_parameter("r",0.0 if open_<.10 else lerpf(ball_r()*.985,size.length()*.75,e*e))
		if over.is_valid(): var f=over; over=Callable(); f.call()
		if open_>1.25: queue_free()
	face.queue_redraw()
func tc(p:Vector2,s:String,z:int,c:Color,f:Font,o:=0):
	var w=f.get_string_size(s,0,-1,z).x
	if o>0: face.draw_string_outline(f,p-Vector2(w*.5,-3),s,0,-1,z,o,Color(0,0,0,.28*c.a))
	face.draw_string(f,p-Vector2(w*.5,0),s,0,-1,z,c)
func paint():
	var c=Vector2(size.x*.5,size.y*CY); var r=ball_r(); var o=1.0 if open_<0.0 else clampf(1.0-(open_-.05)/.30,0.0,1.0); var t=1.0 if open_<0.0 else clampf(1.0-open_/.28,0.0,1.0); var up=0.0 if open_<0.0 else open_*60.0
	if t>0.0: # the ring closes round the ball while the game loads, like the timing ring in a match
		var q=r+16.0+(1.0-k)*30.0; face.draw_arc(c,q,0,TAU,72,Color(1,1,1,.14*t),5,true); face.draw_arc(c,q,-PI/2,-PI/2+TAU*k,72,Color(.96,.65,.14,t),6,true)
	face.draw_set_transform(c,spin*.0,Vector2.ONE); face.draw_texture_rect(tx,Rect2(-r*1.0417,-r*1.0417,r*2.0834,r*2.0834),false,Color(1,1,1,o)); face.draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	if t<=0.0: return
	tc(Vector2(c.x,size.y*.735+up),ln[0],int(size.y*.088),Color(1,1,1,t),f8,8); tc(Vector2(c.x,size.y*.808+up),ln[1],int(size.y*.052),Color(.96,.65,.14,t),f8,6); if info!="": tc(Vector2(c.x,size.y*.868+up),info,20,Color(1,1,1,.85*t),f7)
	var w=f7.get_string_size("JK Store",0,-1,22).x+36; face.draw_texture_rect(store,Rect2(c.x-w*.5,size.y-58+up,26,26),false,Color(1,1,1,t)); face.draw_string(f7,Vector2(c.x-w*.5+34,size.y-37+up),"JK Store",0,-1,22,Color(1,1,1,.95*t)); if foot!="": tc(Vector2(c.x,size.y-12+up),foot,14,Color(1,1,1,.65*t),f7)
