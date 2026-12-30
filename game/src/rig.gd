class_name Rig
# Shared skeleton / animation data for every player
static var d:Dictionary
static var lib:AnimationLibrary
static var bi:={}
static var skin:Skin
static func load_all():
	if lib: return
	d=JSON.parse_string(FileAccess.get_file_as_string("res://res/rig.json"))
	lib=load("res://res/anims.res")
	for i in d.bones.size(): bi[d.bones[i]]=i
static func mark(clip:String,m:String,def:=0.0)->float: return float(d.marks[clip].get(m,def))
static func skeleton()->Skeleton3D:
	load_all()
	var s=Skeleton3D.new(); s.name="Skel"
	var r=[]
	for v in d.rest: r.append(Vector3(v[0],v[1],v[2]))
	for i in d.bones.size(): s.add_bone(d.bones[i])
	for i in d.bones.size():
		var p=int(d.par[i])
		if p>=0: s.set_bone_parent(i,p)
		s.set_bone_rest(i,Transform3D(Basis(),r[i]-(r[p] if p>=0 else Vector3.ZERO)))
	s.reset_bone_poses()
	if not skin: skin=s.create_skin_from_rest_transforms()
	return s
