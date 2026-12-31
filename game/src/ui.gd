class_name UI
const NAVY=Color("0d1b26"); static var TEAL:=Color("0E7C86"); static var AMB:=Color("F5A524"); const RED=Color("C8321A"); const WHITE=Color("f7f3ea")
static func sb(c:Color,r:=16,pad:=14,bw:=0,bc:=Color.WHITE)->StyleBoxFlat:
	var s=StyleBoxFlat.new(); s.bg_color=c; s.set_corner_radius_all(r); s.content_margin_left=pad; s.content_margin_right=pad; s.content_margin_top=pad*.5; s.content_margin_bottom=pad*.5; s.set_border_width_all(bw); s.border_color=bc; s.anti_aliasing=true; return s
static func lab(t:String,sz:=24,c:=WHITE,w:=700)->Label:
	var l=Label.new(); l.text=t; l.add_theme_font_override("font",UiFont.f(w)); l.add_theme_font_size_override("font_size",sz); l.add_theme_color_override("font_color",c); return l
static func btn(t:String,cb:Callable,sz:=26,c:=TEAL,tc:=WHITE,r:=16)->Button:
	var b=Button.new(); b.text=t; b.add_theme_font_override("font",UiFont.f(800)); b.add_theme_font_size_override("font_size",sz); b.focus_mode=Control.FOCUS_NONE
	for k in ["normal","hover"]: b.add_theme_stylebox_override(k,sb(c,r,22))
	b.add_theme_stylebox_override("pressed",sb(c.darkened(.25),r,22)); b.add_theme_stylebox_override("disabled",sb(c.darkened(.5),r,22))
	for k in ["font_color","font_hover_color","font_pressed_color"]: b.add_theme_color_override(k,tc)
	if cb.is_valid(): b.pressed.connect(cb)
	return b
static func slant(c:Color,pad:=20,k:=.20)->StyleBoxFlat: var s=sb(c,5,pad); s.skew=Vector2(k,0); return s
static func chips(items:Array,sel:int,cb:Callable,sz:=21)->HFlowContainer: # slanted plates; the chosen one is amber
	var h=HFlowContainer.new(); h.add_theme_constant_override("h_separation",9); h.add_theme_constant_override("v_separation",8); var bs=[]
	var paint=func(b:Button,on:bool):
		for k in ["normal","hover","pressed"]: b.add_theme_stylebox_override(k,slant(AMB if on else Color(1,1,1,.105)))
		for k in ["font_color","font_hover_color","font_pressed_color"]: b.add_theme_color_override(k,NAVY if on else WHITE)
	for i in items.size(): var b=btn(str(items[i]),Callable(),sz); paint.call(b,i==sel); bs.append(b); h.add_child(b)
	for i in bs.size():
		bs[i].pressed.connect(func():
			for j in bs.size(): paint.call(bs[j],j==i)
			cb.call(i))
	return h
class Stripe extends Control: # the slanted stripe from the shirt
	func _draw(): draw_colored_polygon(PackedVector2Array([Vector2(12,2),Vector2(20,2),Vector2(9,size.y-2),Vector2(1,size.y-2)]),UI.AMB)
class Tog extends Button: # on and off: a volleyball that rolls over the net
	var on:=false; var k:=0.0
	func _ready():
		focus_mode=Control.FOCUS_NONE; custom_minimum_size=Vector2(92,46); size_flags_vertical=Control.SIZE_SHRINK_CENTER; k=1.0 if on else 0.0
		for q in ["normal","hover","pressed","disabled"]: add_theme_stylebox_override(q,StyleBoxEmpty.new())
	func _process(dt:float):
		var g=1.0 if on else 0.0
		if k!=g: k=move_toward(k,g,dt*5.0); queue_redraw()
	func _draw():
		var W=92.0; var y=size.y*.5; draw_style_box(UI.sb(Color(.20,.23,.26).lerp(UI.TEAL,k),23,0,2,Color(1,1,1,.20)),Rect2(0,y-20,W,40)); draw_line(Vector2(W*.5,y-12),Vector2(W*.5,y+12),Color(1,1,1,.35),2); var x=lerpf(21,W-21,k); var h=sin(k*PI)*9.0; draw_set_transform(Vector2(x,y-h),k*TAU*.6,Vector2.ONE); draw_texture_rect(Hub.bt(),Rect2(-18,-18,36,36),false,Color(.72,.72,.72).lerp(Color.WHITE,k)); draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
class Sheet extends PanelContainer: # dark court with its white lines
	func _draw():
		var r=Rect2(Vector2(12,12),size-Vector2(24,24)); var c=Color(.96,.94,.88,.16); draw_rect(r,c,false,2.0)
		for q in [r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]: var s=Vector2(1 if q.x<size.x*.5 else -1,1 if q.y<size.y*.5 else -1); draw_line(q,q+Vector2(46*s.x,0),Color(.96,.94,.88,.75),4.0); draw_line(q,q+Vector2(0,46*s.y),Color(.96,.94,.88,.75),4.0)
		var y=r.position.y+74.0
		if size.x>700: draw_line(Vector2(r.position.x,y),Vector2(r.end.x,y),c,2.0)
static func sheet(c:=Color(.030,.105,.130,.95))->PanelContainer:
	var p=Sheet.new(); var s=sb(c,12,30); s.content_margin_top=24; s.content_margin_bottom=22; p.add_theme_stylebox_override("panel",s); return p
static func sect(t:String)->Control: # a heading inside a page
	var h=HBoxContainer.new(); h.add_theme_constant_override("separation",10); var s=Stripe.new(); s.custom_minimum_size=Vector2(18,28); h.add_child(s); h.add_child(lab(t,22,AMB,800)); var l=ColorRect.new(); l.color=Color(1,1,1,.10); l.custom_minimum_size=Vector2(0,2); l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; l.size_flags_vertical=Control.SIZE_SHRINK_CENTER; h.add_child(l); return h
static func panel(c:=Color(.04,.09,.13,.86),r:=24,pad:=26)->PanelContainer:
	var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",sb(c,r,pad,1,Color(1,1,1,.10))); return p
