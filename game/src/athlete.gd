class_name Athlete extends Node3D
# One player's body: mesh, kit, animation, IK. No game rules in here.
var skel:Skeleton3D; var ap:AnimationPlayer; var ik:ArmIK
var body_mat:ShaderMaterial; var head_mat:ShaderMaterial; var head_i:=0; var height:=1.0
static var _num_font:Font
static var _cache:={}
static func tex(p:String)->Texture2D:
	if not _cache.has(p): _cache[p]=load(p) if ResourceLoader.exists(p) else null
	return _cache[p]
const HAIR=[Color(0,0,0),Color(.16,.08,.04),Color(.42,.20,.06),Color(.62,.42,.14),Color(.55,.55,.55),Color(.45,.03,.03),Color(.03,.12,.42),Color(.02,.34,.16)]
const SKIN=[1.28,1.12,1.0,.82,.66]
const BAND=[Color(0,0,0,0),Color("f7f3ea"),Color("c8321a"),Color("f5a524"),Color("0e7c86"),Color("16283c"),Color("ff4f9a")]
func setup(body:String,head:int,kit:Array,number:String,pname:String,h:=1.0,look:={}):
	head=int(look.get("head",head))
	head_i=head; height=h
	skel=Rig.skeleton(); add_child(skel); scale=Vector3(h*lerpf(1.0,0.97,clampf((h-1.0)*8,0,1)),h,h*lerpf(1.0,0.97,clampf((h-1.0)*8,0,1)))
	body_mat=ShaderMaterial.new(); body_mat.shader=load("res://shaders/player.gdshader")
	for k in [["base","_base"],["mask","_mask"],["nrm","_nrm"]]: body_mat.set_shader_parameter(k[0],tex("res://tex/%s%s.png"%[body,k[1]]))
	set_kit(kit)
	var tn=Rig.d.tones[head].tone; var typ=Color8(166,117,84).srgb_to_linear(); var t=Color8(int(tn[0]),int(tn[1]),int(tn[2])).srgb_to_linear()
	var sk:float=SKIN[int(look.get("skin",2))]; body_mat.set_shader_parameter("skin",Vector3(t.r/typ.r,t.g/typ.g,t.b/typ.b)*sk); var hc:Color=HAIR[int(look.get("hair",0))]; var hk=1.0 if int(look.get("hair",0))>0 else 0.0; var hv=Vector3(hc.r,hc.g,hc.b)
	_mesh("res://res/%s.res"%body,[body_mat])
	var hm=ShaderMaterial.new(); hm.shader=load("res://shaders/head.gdshader"); hm.set_shader_parameter("base",tex("res://tex/h%d.png"%head)); hm.set_shader_parameter("nrm",tex("res://tex/h%d_n.png"%head))
	head_mat=hm; hm.set_shader_parameter("tint",Vector3.ONE*sk); hm.set_shader_parameter("hairc",hv); hm.set_shader_parameter("hairk",hk); var mats=[hm]
	if ResourceLoader.exists("res://tex/h%d_o.png"%head):
		var om=ShaderMaterial.new(); om.shader=load("res://shaders/hair.gdshader"); om.set_shader_parameter("base",tex("res://tex/h%d_o.png"%head)); om.set_shader_parameter("hairc",hv); om.set_shader_parameter("hairk",hk); mats.append(om)
	_mesh("res://res/h%d.res"%head,mats)
	var nm2=ShaderMaterial.new(); nm2.shader=hm.shader; nm2.set_shader_parameter("base",tex("res://tex/h9.png")); nm2.set_shader_parameter("nrm",tex("res://tex/h9_n.png"))
	var t9=Rig.d.tones[9].tone; var u=Color8(int(t9[0]),int(t9[1]),int(t9[2])).srgb_to_linear(); nm2.set_shader_parameter("tint",Vector3(t.r/u.r,t.g/u.g,t.b/u.b)*sk); _mesh("res://res/neck.res",[nm2])
	ap=AnimationPlayer.new(); add_child(ap); ap.root_node=ap.get_path_to(self); ap.add_animation_library("",Rig.lib); ap.playback_default_blend_time=0.15
	ik=ArmIK.new(); skel.add_child(ik)
	if int(look.get("band",0))>0: headband(BAND[int(look.band)])
	if number!="": body_mat.set_shader_parameter("num",NumTex.make(self,number,pname))
func feel(sw:float,di:float): # sweat and soil
	if body_mat: body_mat.set_shader_parameter("sweat",sw); body_mat.set_shader_parameter("dirt",di)
	if head_mat: head_mat.set_shader_parameter("wet",.35+sw*.85)
func headband(c:Color):
	var a=BoneAttachment3D.new(); a.bone_name="Head"; skel.add_child(a); var m=MeshInstance3D.new(); var t=TorusMesh.new(); t.inner_radius=.098; t.outer_radius=.110; t.rings=28; t.ring_segments=8; m.mesh=t; var s=StandardMaterial3D.new(); s.albedo_color=c; s.roughness=.9; m.material_override=s; a.add_child(m)
	var g=skel.get_bone_global_rest(Rig.bi["Head"]); m.transform=g.affine_inverse()*Transform3D(Basis(Vector3.RIGHT,deg_to_rad(-9)).scaled(Vector3(.84,2.3,1.06)),Vector3(0,1.722,.022))
func setup_coach(i:int): # full street clothes, same skeleton as the players
	height=1.0; skel=Rig.skeleton(); add_child(skel); var ms=[]
	for k in ["b","h"]:
		var m=ShaderMaterial.new(); m.shader=load("res://shaders/head.gdshader"); m.set_shader_parameter("base",tex("res://tex/k%d_%s.png"%[i,k])); m.set_shader_parameter("nrm",tex("res://tex/k%d_%sn.png"%[i,k])); m.set_shader_parameter("wet",0.0); ms.append(m)
	if ResourceLoader.exists("res://tex/k%d_o.png"%i): var o=ShaderMaterial.new(); o.shader=load("res://shaders/hair.gdshader"); o.set_shader_parameter("base",tex("res://tex/k%d_o.png"%i)); ms.append(o)
	_mesh("res://res/k%d.res"%i,ms); ap=AnimationPlayer.new(); add_child(ap); ap.root_node=ap.get_path_to(self); ap.add_animation_library("",Rig.lib); ap.playback_default_blend_time=0.25; ik=ArmIK.new(); skel.add_child(ik)
func set_kit(k:Array):
	for i in 4: var c=(k[i] as Color).srgb_to_linear(); body_mat.set_shader_parameter(["c1","c2","c3","cn"][i],Vector3(c.r,c.g,c.b))
func _mesh(p:String,mats:Array):
	var m=MeshInstance3D.new(); m.mesh=load(p); m.skin=Rig.skin; skel.add_child(m); m.skeleton=NodePath("..")
	for i in mats.size():
		if i<m.mesh.get_surface_count(): m.set_surface_override_material(i,mats[i])
	m.extra_cull_margin=1.0
func bone_pos(b:String)->Vector3: return skel.global_transform*skel.get_bone_global_pose(Rig.bi[b]).origin
