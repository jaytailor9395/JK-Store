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
static func chips(items:Array,sel:int,cb:Callable,sz:=21)->HFlowContainer:
	var h=HFlowContainer.new(); h.add_theme_constant_override("h_separation",8); h.add_theme_constant_override("v_separation",8); var bs=[]
	for i in items.size():
		var b=btn(items[i],Callable(),sz,AMB if i==sel else Color(1,1,1,.10),NAVY if i==sel else WHITE,12); bs.append(b); h.add_child(b)
	for i in bs.size():
		bs[i].pressed.connect(func():
			for j in bs.size():
				var on=j==i
				for k in ["normal","hover","pressed"]: bs[j].add_theme_stylebox_override(k,sb(AMB if on else Color(1,1,1,.10),12,18))
				for k in ["font_color","font_hover_color","font_pressed_color"]: bs[j].add_theme_color_override(k,NAVY if on else WHITE)
			cb.call(i))
	return h
static func panel(c:=Color(.04,.09,.13,.86),r:=24,pad:=26)->PanelContainer:
	var p=PanelContainer.new(); p.add_theme_stylebox_override("panel",sb(c,r,pad,1,Color(1,1,1,.10))); return p
