extends SceneTree
# Plays a match with a scripted "human" and saves frames
var mv:MatchView; var s:Sim; var fr:=0; var a:PackedStringArray; var shots:=[]; var nx:=0; var every:=6; var maxn:=20; var start:=0.0; var W:Node3D; var wd
func mk():
	a=OS.get_cmdline_user_args(); start=float(a[1]); every=int(a[2]); maxn=int(a[3]); root.size=Vector2i(int(a[4]),int(a[4])*9/16) if a.size()>4 else Vector2i(960,540)
	seed(5); s=Sim.new(); s.human=0; s.start(GD.home_team(GD.best_line()),GD.away_team(.5,3),{"seed":int(a[5]) if a.size()>5 else 4})
	W=Node3D.new(); root.add_child(W)
	if ResourceLoader.exists("res://src/world.gd"): wd=load("res://src/world.gd").new(float(OS.get_environment("H")) if OS.has_environment("H") else 17.2); W.add_child(wd)
	else:
		var env=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_SKY; var sk=Sky.new(); sk.sky_material=ProceduralSkyMaterial.new(); e.sky=sk; e.tonemap_mode=Environment.TONE_MAPPER_FILMIC; e.tonemap_exposure=0.8; e.tonemap_white=3; e.ambient_light_energy=0.55; env.environment=e; W.add_child(env)
		var l=DirectionalLight3D.new(); l.rotation_degrees=Vector3(-42,35,0); l.light_energy=1.15; l.shadow_enabled=true; l.directional_shadow_max_distance=45; W.add_child(l)
		var g=MeshInstance3D.new(); var p=PlaneMesh.new(); p.size=Vector2(80,80); g.mesh=p; var gm=StandardMaterial3D.new(); gm.albedo_color=Color(.72,.55,.38); g.material_override=gm; W.add_child(g)
	var c=Court.new(); W.add_child(c); c.build(); mv=MatchView.new(); W.add_child(mv); mv.setup(s,GD.home_kit(),GD.kit(GD.TEAMS[0].c),c); mv.replays=false
	if a.size()>6: mv.cam_mode=int(a[6])
func auto():
	if s.ph==Sim.AIM and s.is_h(s.server):
		if s.charge_t<0 and s.t-s.ph_t>0.5: s.press()
		elif s.charge_t>0 and s.power_now()>0.74: s.release()
	if s.ph==Sim.RALLY and s.tap_t<0:
		if not s.plan.is_empty() and s.plan.get("p",-1)==s.ctl and s.plan.type!="none" and s.t>=s.plan.tc-0.02: s.press()
		elif s.attack.has("tc") and not s.attack.get("done",false) and s.attack.team==1 and s.t>=s.attack.tc-0.27: s.press()
func _process(_d):
	fr+=1
	if fr==1: mk(); return false
	if fr<4: return false
	auto()
	if s.t>=start:
		nx+=1
		if nx%every==0: root.get_texture().get_image().save_png("%s_%02d.png"%[a[0],shots.size()]); shots.append(s.t)
		if shots.size()>=maxn: print("t ",shots[0]," - ",shots[-1]); quit()
	return false
