class_name Athlete extends Node3D
# One player's body: mesh, kit, animation, IK. No game rules in here.
var skel:Skeleton3D; var ap:AnimationPlayer; var ik:ArmIK
var body_mat:ShaderMaterial; var head_i:=0; var height:=1.0
static var _num_font:Font
static var _cache:={}
static func tex(p:String)->Texture2D:
	if not _cache.has(p): _cache[p]=load(p) if ResourceLoader.exists(p) else null
	return _cache[p]
func setup(body:String,head:int,kit:Array,number:String,pname:String,h:=1.0):
	head_i=head; height=h
	skel=Rig.skeleton(); add_child(skel); scale=Vector3(h*lerpf(1.0,0.97,clampf((h-1.0)*8,0,1)),h,h*lerpf(1.0,0.97,clampf((h-1.0)*8,0,1)))
	body_mat=ShaderMaterial.new(); body_mat.shader=load("res://shaders/player.gdshader")
	for k in [["base","_base"],["mask","_mask"],["nrm","_nrm"]]: body_mat.set_shader_parameter(k[0],tex("res://tex/%s%s.png"%[body,k[1]]))
	set_kit(kit)
	var tn=Rig.d.tones[head].tone; var typ=Color8(166,117,84).srgb_to_linear(); var t=Color8(int(tn[0]),int(tn[1]),int(tn[2])).srgb_to_linear()
	body_mat.set_shader_parameter("skin",Vector3(t.r/typ.r,t.g/typ.g,t.b/typ.b))
	_mesh("res://res/%s.res"%body,[body_mat])
	var hm=ShaderMaterial.new(); hm.shader=load("res://shaders/head.gdshader"); hm.set_shader_parameter("base",tex("res://tex/h%d.png"%head)); hm.set_shader_parameter("nrm",tex("res://tex/h%d_n.png"%head))
	var mats=[hm]
	if ResourceLoader.exists("res://tex/h%d_o.png"%head):
		var om=ShaderMaterial.new(); om.shader=load("res://shaders/hair.gdshader"); om.set_shader_parameter("base",tex("res://tex/h%d_o.png"%head)); mats.append(om)
	_mesh("res://res/h%d.res"%head,mats)
	var nm2=ShaderMaterial.new(); nm2.shader=hm.shader; nm2.set_shader_parameter("base",tex("res://tex/h9.png")); nm2.set_shader_parameter("nrm",tex("res://tex/h9_n.png"))
	var t9=Rig.d.tones[9].tone; var u=Color8(int(t9[0]),int(t9[1]),int(t9[2])).srgb_to_linear(); nm2.set_shader_parameter("tint",Vector3(t.r/u.r,t.g/u.g,t.b/u.b)); _mesh("res://res/neck.res",[nm2])
	ap=AnimationPlayer.new(); add_child(ap); ap.root_node=ap.get_path_to(self); ap.add_animation_library("",Rig.lib); ap.playback_default_blend_time=0.15
	ik=ArmIK.new(); skel.add_child(ik)
	if number!="": body_mat.set_shader_parameter("num",NumTex.make(self,number,pname))
func set_kit(k:Array):
	for i in 4: var c=(k[i] as Color).srgb_to_linear(); body_mat.set_shader_parameter(["c1","c2","c3","cn"][i],Vector3(c.r,c.g,c.b))
func _mesh(p:String,mats:Array):
	var m=MeshInstance3D.new(); m.mesh=load(p); m.skin=Rig.skin; skel.add_child(m); m.skeleton=NodePath("..")
	for i in mats.size():
		if i<m.mesh.get_surface_count(): m.set_surface_override_material(i,mats[i])
	m.extra_cull_margin=1.0
func bone_pos(b:String)->Vector3: return skel.global_transform*skel.get_bone_global_pose(Rig.bi[b]).origin
