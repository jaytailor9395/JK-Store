extends SceneTree
# The closing card of trailer and reels: the ball drops in, the name, the place. "Get it in JK Store | JK Verified" is laid over it by JK-Store tools/verified/verified.py. args: w|t
var c:Card; var n:=0
class Card extends Control:
	var t:=0.0; var tx:Texture2D; var f8:Font; var f7:Font; var bg:ColorRect; var tall:=false
	func _ready():
		set_anchors_and_offsets_preset(PRESET_FULL_RECT); tx=load("res://ui/ball.png"); f8=load("res://src/uifont.gd").f(800); f7=load("res://src/uifont.gd").f(700); var S=load("res://src/spl.gd"); bg=ColorRect.new(); bg.set_anchors_preset(PRESET_FULL_RECT); bg.show_behind_parent=true; var s=Shader.new(); s.code=S.SH; var m=ShaderMaterial.new(); m.shader=s; bg.material=m; add_child(bg)
	func ln(y:float,s:String,z:int,col:Color,f:Font,k:float):
		if k<=0.0: return
		var e=1.0-pow(1.0-clampf(k,0,1),3.0); var w=f.get_string_size(s,0,-1,z).x; var p=Vector2(size.x*.5-w*.5,y+(1.0-e)*34.0); draw_string_outline(f,p+Vector2(0,4),s,0,-1,z,10,Color(0,0,0,.22*e)); draw_string(f,p,s,0,-1,z,Color(col,col.a*e))
	func _draw():
		(bg.material as ShaderMaterial).set_shader_parameter("sz",size); var H=size.y; var r=H*(.158 if not tall else .125); var gy=H*(.500 if not tall else .405); var x=t*1.0; var y=0.0
		if x<.46: y=-(1.0-pow(x/.46,2.0))*H*.62 # falls, bounces twice, rests
		elif x<.86: var u=(x-.46)/.40; y=-H*.15*4.0*u*(1.0-u)
		elif x<1.12: var u=(x-.86)/.26; y=-H*.045*4.0*u*(1.0-u)
		var sq=0.0
		for q in [.46,.86]: sq=maxf(sq,1.0-absf(x-q)/.055)
		sq=clampf(sq,0,1)*.13; var sh=clampf(1.0+y/(H*.5),0,1); draw_set_transform(Vector2(size.x*.5,gy+r*1.06),0.0,Vector2(1.0,.16)); draw_circle(Vector2.ZERO,r*(.6+.35*sh),Color(0,.06,.08,.34*sh)); draw_set_transform(Vector2(size.x*.5,gy+y+r*sq),0.0,Vector2(1.0+sq,1.0-sq)); draw_texture_rect(tx,Rect2(-r*1.0417,-r*1.0417,r*2.0834,r*2.0834),false); draw_set_transform(Vector2.ZERO)
		if x>.46: var k=clampf((x-.46)/.7,0,1); draw_arc(Vector2(size.x*.5,gy),r+16.0+k*70.0,0,TAU,72,Color(.96,.65,.14,.8*(1.0-k)),6.0*(1.0-k)+1.0,true)
		if tall: ln(H*.150,"JK Volleyball",104,Color.WHITE,f8,(x-.40)/.45); ln(H*.198,"ગોવિંદ પાર્ક, ઉત્રાણ, સુરત",46,Color("f5a524"),f8,(x-.62)/.45); ln(H*.236,"ગુજરાતી  •  हिन्दी  •  English",30,Color(1,1,1,.88),f7,(x-.80)/.45)
		else: ln(H*.148,"JK Volleyball",96,Color.WHITE,f8,(x-.40)/.45); ln(H*.222,"ગોવિંદ પાર્ક, ઉત્રાણ, સુરત",42,Color("f5a524"),f8,(x-.62)/.45); ln(H*.275,"ગુજરાતી  •  हिन्दी  •  English",26,Color(1,1,1,.88),f7,(x-.80)/.45)
func _init(): var a=OS.get_cmdline_user_args(); c=Card.new(); c.tall=a.size()>0 and a[0]=="t"; root.add_child(c)
func snd(f:String,db:float): var p=AudioStreamPlayer.new(); p.stream=load("res://snd/%s.ogg"%f); p.volume_db=db; root.add_child(p); p.play()
func _process(_d):
	n+=1; c.t=(n-2)/30.0; c.queue_redraw()
	if n==15: snd("floor1",-2.0)
	if n==27: snd("bump2",-8.0)
	if n==4: snd("s_win",-9.0)
	return n>=172
