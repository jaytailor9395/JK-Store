class_name Led extends Node3D
# The big screen behind the far crowd: score, live pictures from four cameras, the sponsor
var crew:Crew; var vp:SubViewport; var face:Face; var live:=false; var feeds:=[]; var fi:=0; var tk:=0.0; var every:=.25; var src
class Face extends Control:
	var o; var msg:=""; var msg_t:=0.0; var t:=0.0; var art:Texture2D; var show_art:=false
	func tx(p:Vector2,s:String,z:int,c:Color,al:=1): var f=UiFont.f(800); var w=f.get_string_size(s,0,-1,z).x; draw_string(f,p-Vector2([0.0,w*.5,w][al],0),s,0,-1,z,c)
	func _draw():
		draw_rect(Rect2(0,0,640,360),Color("06141a")); var m=o.src; var on=m!=null and m.sim!=null and m.hud!=null and is_instance_valid(m.hud) and m.state!="vault"
		if msg_t>0.0: draw_rect(Rect2(0,0,640,360),Color("0e7c86")); tx(Vector2(320,220),msg,96 if msg.length()<9 else 62,Color.WHITE); return
		if not on:
			if art: draw_texture_rect(art,Rect2(0,20,640,320),false)
			return
		var h=m.hud; var y=0.0
		if o.live and o.feeds.size()==4: # one big picture and three small square ones
			draw_texture_rect(o.feeds[0].get_texture(),Rect2(6,6,462,260),false)
			for i in 3: draw_texture_rect(o.feeds[i+1].get_texture(),Rect2(474,6+i*88,160,84),false); draw_circle(Vector2(486,18+i*88),4,Color("ff3b2a"))
			draw_rect(Rect2(14,14,74,28),Color("c8321a")); tx(Vector2(51,36),"LIVE",20,Color.WHITE); y=272.0
		elif show_art and art: draw_texture_rect(art,Rect2(6,6,628,262),false); y=272.0
		else: tx(Vector2(160,196),str(h.keep[0] if h.keep.size()==2 else m.sim.score[0]),190,Color.WHITE); tx(Vector2(480,196),str(h.keep[1] if h.keep.size()==2 else m.sim.score[1]),190,Color.WHITE); tx(Vector2(320,170),"-",120,Color(1,1,1,.4)); y=272.0
		draw_rect(Rect2(0,y,640,360-y),Color("10303a")); tx(Vector2(20,y+56),h.na,38 if h.na.length()<12 else 28,Color("f5a524"),0); tx(Vector2(620,y+56),h.nb,38 if h.nb.length()<12 else 28,Color("f7f3ea"),2); tx(Vector2(320,y+62),"%d - %d"%[h.keep[0] if h.keep.size()==2 else m.sim.score[0],h.keep[1] if h.keep.size()==2 else m.sim.score[1]],56,Color.WHITE)
	func _process(dt:float): t+=dt; msg_t-=dt; show_art=fmod(t,16.0)>10.0; queue_redraw()
func _ready():
	position=Vector3(5.9,4.75,-15.55); rotation.y=-.18; var W=5.6; var H=3.15; vp=SubViewport.new(); vp.size=Vector2i(640,360); vp.disable_3d=true; vp.render_target_update_mode=SubViewport.UPDATE_ONCE; add_child(vp); face=Face.new(); face.o=self; face.size=Vector2(640,360); vp.add_child(face)
	var i=MeshInstance3D.new(); var q=QuadMesh.new(); q.size=Vector2(W,H); i.mesh=q; var t=StandardMaterial3D.new(); t.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_texture=vp.get_texture(); t.albedo_color=Color(1.05,1.05,1.05); t.disable_fog=true; i.material_override=t; i.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); Prop.stand(self,W,H,3.1)
func say(t:String,d:=1.6): face.msg=t; face.msg_t=d
func go_live(on:bool):
	if on==live: return
	live=on
	for f in feeds: f.queue_free()
	feeds.clear()
	if on:
		for k in 4: var v=SubViewport.new(); v.size=Vector2i(462,260) if k==0 else Vector2i(200,105); v.render_target_update_mode=SubViewport.UPDATE_DISABLED; v.msaa_3d=Viewport.MSAA_DISABLED; add_child(v); var c=Camera3D.new(); c.far=90; v.add_child(c); c.current=true; feeds.append(v)
func aim(c:Camera3D,k:int): # where each television camera stands and what it follows
	var b:Vector3=src.court.ballp.position if src and src.court else Vector3(0,2,0); var g=Vector3(b.x*.6,clampf(b.y*.6,1.0,2.4),b.z*.7)
	match k:
		0: c.fov=30; c.look_at_from_position(Vector3(-7.3,1.75,2.9)+Vector3(.4,.2,-.1),g)
		1: c.fov=34; c.look_at_from_position(Vector3(7.0,1.75,-3.3),g)
		2: c.fov=40; c.look_at_from_position(Vector3(-6.2,1.4,-10.0),g)
		3: c.fov=52; c.look_at_from_position(Vector3(.3,8.6,.6),Vector3(g.x*.7,0,g.z*.8))
func _process(dt:float):
	tk+=dt
	if tk<every: return
	tk=0.0; var seen=is_visible_in_tree()
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE if seen else SubViewport.UPDATE_DISABLED
	if live and seen and feeds.size()==4: fi=(fi+1)%6; var k=[0,1,0,2,0,3][fi]; aim(feeds[k].get_child(0),k); feeds[k].render_target_update_mode=SubViewport.UPDATE_ONCE
