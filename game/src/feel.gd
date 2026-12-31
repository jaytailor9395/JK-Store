class_name Feel extends Node3D
# What the match does to the ground and to the bodies: footprints that stay, dust, slides, ball marks, footsteps, sweat, soil on the clothes,
# a stinging hand after a hard smash, sore knees, heavy legs. It reads the match and never changes the score.
const X0:=-7.0; const Z0:=-12.0; const PW:=14.0; const PH:=24.0
var mv:MatchView; var world:World; var sfx:Sfx; var hud; var vp:SubViewport; var pad:Pad; var ppm:=73.0; var ft:=[]; var puffs:=[]; var pi:=0; var drops:=[]; var di:=0; var sweat:=[]; var dirt:=[]; var air:=[]; var step_t:=0.0; var tex:={}; var mood_t:=-1.0; var said_t:=0.0; var spiker:=-1; var spike_v:=0.0; var diver:=-1; var breath:AudioStreamPlayer; var bq:=0.0; var fq:=0
static func on()->bool: return bool(Cfg.d.get("feel",true))
class Pad extends Node2D:
	var L:=[]
	func _draw():
		for i in L: draw_set_transform(i[1],i[2],Vector2(i[4],1.0)); var s:Vector2=i[3]; draw_texture_rect(i[0],Rect2(-s*.5,s),false,Color(1,1,1,i[5]))
func setup(v:MatchView,w:World,s:Sfx,h):
	mv=v; world=w; sfx=s; hud=h; process_priority=20; var q=clampi(w.quality,0,2); ppm=[36.6,54.9,73.2][q]
	for k in ["print","slide","crater"]: tex[k]=load("res://tex/%s.png"%k)
	vp=SubViewport.new(); vp.size=Vector2i(int(PW*ppm),int(PH*ppm)); vp.transparent_bg=true; vp.disable_3d=true; vp.render_target_clear_mode=SubViewport.CLEAR_MODE_ONCE; vp.render_target_update_mode=SubViewport.UPDATE_ONCE; add_child(vp); pad=Pad.new(); vp.add_child(pad)
	for i in 12: ft.append([false,false]); sweat.append(0.0); dirt.append(0.0); air.append(0.0)
	var g=world.mats.sand; g.set_shader_parameter("prm",vp.get_texture()); g.set_shader_parameter("prk",1.0 if on() else 0.0); var d=-world.sun.global_basis.z; g.set_shader_parameter("sd",Vector2(d.x,d.z).normalized())
	for i in [3,6,9][q]: puffs.append(puff([8,14,20][q]))
	for i in 2: drops.append(drop())
	if mv.sim.human>=0: breath=AudioStreamPlayer.new(); breath.volume_db=-60; add_child(breath)
func _exit_tree(): if world and is_instance_valid(world): world.mats.sand.set_shader_parameter("prk",0.0)
func puff(n:int)->CPUParticles3D: # a small cloud of plot soil
	var p=CPUParticles3D.new(); p.amount=n; p.one_shot=true; p.emitting=false; p.lifetime=1.25; p.explosiveness=.93; p.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius=.10; p.direction=Vector3(0,.55,0); p.spread=88; p.gravity=Vector3(0,-.55,0); p.initial_velocity_min=.35; p.initial_velocity_max=1.35; p.damping_min=1.1; p.damping_max=2.2; p.angle_max=360; p.scale_amount_min=.6; p.scale_amount_max=1.5
	var c=Curve.new(); c.add_point(Vector2(0,.35)); c.add_point(Vector2(.35,.85)); c.add_point(Vector2(1,1.25)); p.scale_amount_curve=c; var gr=Gradient.new(); gr.set_color(0,Color(1,1,1,.0)); gr.add_point(.08,Color(1,1,1,.55)); gr.add_point(.45,Color(1,1,1,.26)); gr.set_color(gr.get_point_count()-1,Color(1,1,1,0)); p.color_ramp=gr
	var qm=QuadMesh.new(); qm.size=Vector2(.34,.34); var m=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture=Fest.soft(); m.vertex_color_use_as_albedo=true; m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale=true; m.disable_receive_shadows=true; m.proximity_fade_enabled=false; qm.material=m; p.mesh=qm; p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.local_coords=false; add_child(p); return p
func drop()->CPUParticles3D: # sweat flying off at the hit
	var p=CPUParticles3D.new(); p.amount=12; p.one_shot=true; p.emitting=false; p.lifetime=.55; p.explosiveness=1.0; p.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius=.10; p.direction=Vector3.UP; p.spread=70; p.gravity=Vector3(0,-7,0); p.initial_velocity_min=.8; p.initial_velocity_max=2.3; var s=SphereMesh.new(); s.radius=.007; s.height=.02; s.radial_segments=5; s.rings=2; var m=StandardMaterial3D.new(); m.albedo_color=Color(.92,.96,1,.85); m.roughness=.05; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; s.material=m; p.mesh=s; p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p); return p
func soil()->Color: # the dust takes the light of the hour
	var c=Color(.80,.66,.50); var l=lerpf(1.0,.36,world.night); if world.wx in [2,3,4]: l*=.8
	return Color(c.r*l,c.g*l*.98,c.b*l*(.94 if world.night<.4 else 1.1))
func dust(p:Vector3,k:float,dir:=Vector3.ZERO):
	if puffs.is_empty() or world.wx==3 and k<.8: return
	var x:CPUParticles3D=puffs[pi]; pi=(pi+1)%puffs.size(); x.position=Vector3(p.x,.05,p.z); x.color=Color(soil(),clampf(.45+k*.55,.3,1.0)*(.45 if world.wx==3 else 1.0)); x.scale=Vector3.ONE*lerpf(.55,1.55,clampf(k,0,1)); x.direction=(dir+Vector3(0,.55,0)).normalized() if dir!=Vector3.ZERO else Vector3(0,.55,0); x.spread=88.0 if dir==Vector3.ZERO else 40.0; x.initial_velocity_max=lerpf(.7,2.1,clampf(k,0,1)); x.restart()
func mark(k:String,p:Vector3,yaw:float,sz:Vector2,al:float,mir:=1.0):
	if p.x<X0 or p.z<Z0 or p.x>X0+PW or p.z>Z0+PH: return
	pad.L.append([tex[k],Vector2(p.x-X0,p.z-Z0)*ppm,atan2(sin(yaw),-cos(yaw)),sz*ppm,mir,al])
func sweep(): # the court is brushed between the sets
	vp.render_target_clear_mode=SubViewport.CLEAR_MODE_ONCE; vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func note(e:Dictionary):
	if not on(): return
	match e.e:
		"floor": var k=clampf(e.v/18.0,.15,1.0); mark("crater",e.pos,randf()*TAU,Vector2(.30,.30)*lerpf(.7,1.15,k),lerpf(.5,1.0,k)); dust(e.pos,k*1.1)
		"hit":
			var i=int(e.p); if i<0 or i>11: return
			if e.kind=="spike": spiker=i; spike_v=e.get("v",0.0)
			if e.kind in ["spike","block","serve"] and sweat[i]>.42: var d=drops[di]; di=(di+1)%drops.size(); d.position=mv.ath[i].bone_pos("Head"); d.restart()
		"dive":
			diver=e.p; var i=int(e.p); var p=mv.sim.pl[i]; var d=p.lunge.normalized() if p.lunge.length()>.1 else Vector2(sin(p.yaw),cos(p.yaw)); var yw=atan2(d.x,d.y); get_tree().create_timer(.42).timeout.connect(func():
				if not is_instance_valid(mv) or mv.sim==null: return
				var a=mv.ath[i].position; for k in 3: mark("slide",a+Vector3(d.x,0,d.y)*(k*.42-.1)+Vector3(randf_range(-.05,.05),0,randf_range(-.05,.05)),yw,Vector2(.40-.06*k,1.05),.85-.15*k)
				dust(a+Vector3(d.x,0,d.y)*.5,1.0,Vector3(d.x,0,d.y)*.8); dust(a,.7); dirt[i]=minf(1.0,dirt[i]+.34))
		"point": mood_t=1.35
		"setup": mood_t=-1.0; spiker=-1; diver=-1
		"break": if e.get("kind","")=="set": sweep()
func mood(): # between the rallies the body speaks
	var s=mv.sim; if s.ph!=Sim.DEAD or mv.drama and mv.drama.on or s.noscore and s.tut: return
	for i in 12:
		var p=s.pl[i]; if p.off or p.hurt or mv.emo.has(i): continue
		var c=""
		if i==spiker and (p.hand>.42 or spike_v>21.0) and randf()<.55: c="handpain"
		elif i==diver and p.knee>.25: c="kneerub"
		elif p.sta<.34: c="tired"
		elif sweat[i]>.45 and randf()<.30: c="wipe"
		if c=="": continue
		mv.emo[i]={"c":c,"t":4.0 if c=="tired" else 2.35}
		var n=Time.get_ticks_msec()*.001
		if n-said_t>16.0 and p.team==0 and randf()<.5: var k={"handpain":"p_hand","kneerub":"p_knee","tired":"p_tired"}.get(c,""); if k!="" and not sfx.say.busy() and not sfx.talk.playing: said_t=n; var L=sfx.say.player(k,mv.ath[i].position,i,-1.0); if L>0.0 and hud: hud.bubble(i,Say.tx(k),L+.8)
func _process(dt:float):
	if mv==null or not is_instance_valid(mv) or mv.sim==null or mv.paused: return
	var s=mv.sim; var live=mv.rep.is_empty() and mv.rv.is_empty(); step_t-=dt; fq+=1
	if mood_t>0.0: mood_t-=dt; if mood_t<=0.0 and on(): mood()
	for i in 12:
		var p=s.pl[i]; if p.off: continue
		var a=mv.ath[i]
		if (fq+i)%8==0: # slowly: a body sweats while it works and dries while it rests
			var want=clampf((1.0-p.sta)*1.15+(.12 if world.hour>10.0 and world.hour<17.0 else 0.0),0.0,1.0) if on() else 0.0; sweat[i]=move_toward(sweat[i],want,dt*8.0*(.05 if want>sweat[i] else .010)); a.feel(sweat[i],dirt[i] if on() else 0.0)
		if not live or not on(): continue
		if p.y>.05: air[i]=maxf(air[i],p.y)
		elif air[i]>.18: # landing from a jump
			var k=clampf(air[i]/.75,.3,1.0); air[i]=0.0; dust(a.position,k*.9); for sd in [-1.0,1.0]: var r=Vector3(cos(p.yaw),0,-sin(p.yaw)); mark("print",a.position+r*sd*.16+Vector3(sin(p.yaw),0,cos(p.yaw))*.06,p.yaw+sd*-.10,Vector2(.135,.31),1.0,sd); ft[i][0 if sd<0 else 1]=true
			if sfx.on and step_t<.05: sfx.at("land",a.position,-9.0+k*5.0)
			continue
		if p.down() or s.ph==Sim.OVER and mv.celebrate.is_empty(): continue
		var sp=p.vel.length(); if sp<.5 and (fq+i)%4: continue
		for f in 2:
			var b=a.bone_pos(["R Foot","L Foot"][f]); var y=b.y-a.position.y
			if ft[i][f]:
				if y>.185: ft[i][f]=false
			elif y<.155 and p.y<.01:
				ft[i][f]=true; if sp<.45: continue
				var yw=p.yaw if sp<1.0 else lerp_angle(p.yaw,atan2(p.vel.x,p.vel.y),.0 if sp<2.6 else .5); var fw=Vector3(sin(yw),0,cos(yw)); var g=b+fw*.075; mark("print",g,yw+(.10 if f==0 else -.10),Vector2(.135,.31),clampf(.55+sp*.10,.55,1.0),1.0 if f==1 else -1.0)
				if sp>3.0 and (world.quality>0 or i==s.ctl): dust(g-fw*.10,clampf((sp-2.4)*.17,.12,.55),-fw*.5)
				if mv.wetness>.3 and sp>1.2 and randf()<mv.wetness*(.75 if world.quality>0 else .35): mv.fx.splash(g,clampf(sp*.15,.2,.9))
				if step_t<=0.0 and sfx.on and (i==s.ctl or p.team==0 and randf()<.4 or randf()<.15): step_t=.085; sfx.at("step%d"%(randi()%6),g,-15.0+minf(sp,5.5)*1.5+(3.0 if i==s.ctl else 0.0),1.0 if world.wx!=3 else .85)
	if pad.L.size(): # draw only the new marks: the old ones stay in the picture
		if not busy: busy=true; pad.queue_redraw(); vp.render_target_update_mode=SubViewport.UPDATE_ONCE; clean.call_deferred()
	if breath and sfx.s.has("breath"): # your own player breathes hard when his legs are gone
		var t=s.pl[s.ctl].sta if s.ctl>=0 else 1.0; bq=move_toward(bq,clampf((.48-t)/.33,0.0,1.0) if on() and sfx.on and s.ph in [Sim.DEAD,Sim.SETUP,Sim.AIM,Sim.BREAK] else 0.0,dt*.7)
		if bq>.02 and not breath.playing: breath.stream=sfx.s.breath; breath.play()
		elif bq<=.02 and breath.playing: breath.stop()
		breath.volume_db=lerpf(-34.0,-11.0,bq); breath.pitch_scale=lerpf(.92,1.10,bq)
var busy:=false
func clean():
	var n=pad.L.size(); await RenderingServer.frame_post_draw
	if is_instance_valid(pad): pad.L=pad.L.slice(n); busy=false
