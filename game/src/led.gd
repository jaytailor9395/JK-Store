class_name Led extends Node3D
# The big screen behind the far crowd and two smaller ones beside the court: score, live pictures, and in a time-out the clock with a sponsor on each screen
var crew:Crew; var vp:SubViewport; var face:Face; var live:=false; var feeds:=[]; var fi:=0; var tk:=0.0; var every:=.25; var src; var faces:=[]; var ads
const Art=preload("res://src/adart.gd")
class Face extends Control:
	var o; var no:=0; var msg:=""; var msg_t:=0.0; var t:=0.0; var show_art:=false
	func ad(r:Rect2): # the sponsors take turns here too
		var br=o.src!=null and o.src.sim!=null and o.src.sim.ph==Sim.BREAK; var N=o.ads.now(no*.15,no+o.turn if br else 0,o.ads.brk_r if br else o.ads.led_r[no]) if o.ads and is_instance_valid(o.ads) else []
		if N.size()==4: Art.swap(self,r,N[0],N[1],N[2],N[3])
	func tx(p:Vector2,s:String,z:int,c:Color,al:=1): var f=UiFont.f(800); var w=f.get_string_size(s,0,-1,z).x; draw_string(f,p-Vector2([0.0,w*.5,w][al],0),s,0,-1,z,c)
	func _draw():
		draw_rect(Rect2(0,0,640,360),Color("06141a")); var m=o.src; var on=m!=null and m.sim!=null and m.hud!=null and is_instance_valid(m.hud) and m.state!="vault"
		if msg_t>0.0: draw_rect(Rect2(0,0,640,360),Color("0e7c86")); tx(Vector2(320,220),msg,96 if msg.length()<9 else 62,Color.WHITE); return
		if not on:
			ad(Rect2(0,20,640,320))
			return
		if m.sim.ph==Sim.BREAK: # every screen has the clock and its own sponsor
			var left=maxf(0.0,float(m.sim.brk.get("end",0.0))-m.sim.t); ad(Rect2(0,0,640,320))
			draw_colored_polygon(PackedVector2Array([Vector2(0,262),Vector2(640,262),Vector2(640,360),Vector2(0,360)]),Color("0b2f36")); draw_colored_polygon(PackedVector2Array([Vector2(0,262),Vector2(196,262),Vector2(166,360),Vector2(0,360)]),Color("f5a524")); tx(Vector2(88,336),"%d"%ceili(left),78,Color("0b2f36")); tx(Vector2(408,330),Txt.p("ટાઇમ આઉટ","टाइम आउट") if m.sim.brk.get("kind","")!="set" else Txt.p("સેટ પૂરો","सेट पूरा"),56,Color.WHITE); return
		var h=m.hud; var y=0.0
		if no>0: # the small ones: the court from above the net when live, else the score
			if o.live and o.feeds.size()==4 and fmod(t,14.0)<8.0: draw_texture_rect(o.feeds[0 if no==1 else 3].get_texture(),Rect2(0,0,640,272),false); y=272.0
			elif fmod(t+no*4.0,14.0)>8.0: ad(Rect2(0,0,640,272)); y=272.0
			else: tx(Vector2(170,196),str(m.sim.score[0]),190,Color("f5a524")); tx(Vector2(470,196),str(m.sim.score[1]),190,Color.WHITE); tx(Vector2(320,170),"-",120,Color(1,1,1,.4)); y=272.0
		elif show_art and m.sim.ph in [Sim.DEAD,Sim.SETUP,Sim.AIM]: ad(Rect2(6,6,628,262)); y=272.0 # between two rallies
		elif o.live and o.feeds.size()==4: # one big picture and three small square ones
			draw_texture_rect(o.feeds[0].get_texture(),Rect2(6,6,462,260),false)
			for i in 3: draw_texture_rect(o.feeds[i+1].get_texture(),Rect2(474,6+i*88,160,84),false); draw_circle(Vector2(486,18+i*88),4,Color("ff3b2a"))
			draw_rect(Rect2(14,14,74,28),Color("c8321a")); tx(Vector2(51,36),"LIVE",20,Color.WHITE); y=272.0
		else: tx(Vector2(160,196),str(h.keep[0] if h.keep.size()==2 else m.sim.score[0]),190,Color.WHITE); tx(Vector2(480,196),str(h.keep[1] if h.keep.size()==2 else m.sim.score[1]),190,Color.WHITE); tx(Vector2(320,170),"-",120,Color(1,1,1,.4)); y=272.0
		draw_rect(Rect2(0,y,640,360-y),Color("10303a")); tx(Vector2(20,y+56),h.na,38 if h.na.length()<12 else 28,Color("f5a524"),0); tx(Vector2(620,y+56),h.nb,38 if h.nb.length()<12 else 28,Color("f7f3ea"),2); tx(Vector2(320,y+62),"%d - %d"%[h.keep[0] if h.keep.size()==2 else m.sim.score[0],h.keep[1] if h.keep.size()==2 else m.sim.score[1]],56,Color.WHITE)
	func _process(dt:float): t+=dt; msg_t-=dt; show_art=fmod(t,16.0)>8.0; queue_redraw()
func _ready():
	position=Vector3(5.9,4.75,-15.55); rotation.y=-.18; var W=5.6; var H=3.15; vp=SubViewport.new(); vp.size=Vector2i(640,360); vp.disable_3d=true; vp.render_target_update_mode=SubViewport.UPDATE_ONCE; add_child(vp); face=Face.new(); face.o=self; face.size=Vector2(640,360); vp.add_child(face)
	var i=MeshInstance3D.new(); var q=QuadMesh.new(); q.size=Vector2(W,H); i.mesh=q; var t=StandardMaterial3D.new(); t.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_texture=vp.get_texture(); t.albedo_color=Color(1.05,1.05,1.05); t.disable_fog=true; i.material_override=t; i.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); Prop.stand(self,W,H,3.1); faces=[[vp,face]]
	for k in 2: small(k)
var turn:=0
func small(k:int): # beside the court, turned to the players and to our camera
	var s=-1.0 if k==0 else 1.0; var g=Node3D.new(); g.top_level=true; add_child(g); g.global_position=Vector3(s*9.15,2.62,-9.3); g.rotation.y=-s*.62; var v=SubViewport.new(); v.size=Vector2i(448,252); v.size_2d_override=Vector2i(640,360); v.size_2d_override_stretch=true; v.disable_3d=true; v.render_target_update_mode=SubViewport.UPDATE_ONCE; g.add_child(v); var f=Face.new(); f.o=self; f.no=k+1; f.size=Vector2(640,360); v.add_child(f)
	var i=MeshInstance3D.new(); var q=QuadMesh.new(); q.size=Vector2(2.5,1.406); i.mesh=q; var t=StandardMaterial3D.new(); t.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_texture=v.get_texture(); t.albedo_color=Color(1.05,1.05,1.05); t.disable_fog=true; i.material_override=t; i.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(i); Prop.stand(g,2.5,1.406,1.95); faces.append([v,f])
func say(t:String,d:=1.6): for f in faces: f[1].msg=t; f[1].msg_t=d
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
		0: c.fov=30; c.look_at_from_position(Vector3(-7.55,1.85,2.2),g)
		1: c.fov=34; c.look_at_from_position(Vector3(7.55,1.75,-2.1),g)
		2: c.fov=40; c.look_at_from_position(Vector3(-7.2,1.3,-10.6),g)
		3: c.fov=52; c.look_at_from_position(Vector3(.3,8.6,.6),Vector3(g.x*.7,0,g.z*.8))
var ki:=0
func _process(dt:float):
	tk+=dt
	if ads and is_instance_valid(ads) and is_visible_in_tree(): # while one picture gives way to the next the screens are drawn every time
		for f in faces: var N=ads.now(f[1].no*.15,0,ads.led_r[f[1].no]); if N.size()==4 and N[2]>0.0 and N[2]<1.0: f[0].render_target_update_mode=SubViewport.UPDATE_ONCE
	if tk<every: return
	tk=0.0; var seen=is_visible_in_tree()
	ki+=1; for k in faces.size(): if k==0 or (ki+k)%2==0: faces[k][0].render_target_update_mode=SubViewport.UPDATE_ONCE if seen else SubViewport.UPDATE_DISABLED
	if live and seen and feeds.size()==4: fi=(fi+1)%6; var k=[0,1,0,2,0,3][fi]; aim(feeds[k].get_child(0),k); feeds[k].render_target_update_mode=SubViewport.UPDATE_ONCE
