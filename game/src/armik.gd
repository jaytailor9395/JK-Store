class_name ArmIK extends SkeletonModifier3D
# Brings the hands / forearms onto the ball and turns the head to follow it
var lt:=Vector3.ZERO; var rt:=Vector3.ZERO # wrist targets, world space
var lw:=0.0; var rw:=0.0
var look:=Vector3.ZERO; var look_w:=0.0
var _hq:=Quaternion.IDENTITY
func _process_modification_with_delta(dt:float)->void:
	var s=get_skeleton()
	if not s: return
	var inv=s.global_transform.affine_inverse()
	if lw>0.001: _arm(s,"L",inv*lt,lw)
	if rw>0.001: _arm(s,"R",inv*rt,rw)
	var want=Quaternion.IDENTITY; var h=Rig.bi["Head"]; var n=Rig.bi["Neck"]
	if look_w>0.001:
		var g=s.get_bone_global_pose(h); var dir=(inv*look-g.origin)
		if dir.length()>0.3:
			var f=g.basis.z; dir=dir.normalized()
			var q=Quaternion(f,dir) if f.dot(dir)>-0.95 else Quaternion.IDENTITY
			var a=q.get_angle(); var mx=1.15
			if a>PI: a=TAU-a
			if a>0.001: q=Quaternion.IDENTITY.slerp(q,min(1.0,mx/a)*look_w)
			want=q
	_hq=_hq.slerp(want,1.0-exp(-14.0*dt))
	if _hq.get_angle()>0.002:
		for e in [[n,0.4],[h,1.0]]:
			var g=s.get_bone_global_pose(e[0]); var q=Quaternion.IDENTITY.slerp(_hq,0.4 if e[0]==n else 0.6)
			_setg(s,e[0],Basis(q)*g.basis)
func _setg(s:Skeleton3D,b:int,gb:Basis):
	var p=s.get_bone_parent(b); var pb=s.get_bone_global_pose(p).basis
	s.set_bone_pose_rotation(b,(pb.inverse()*gb).get_rotation_quaternion())
func _arm(s:Skeleton3D,side:String,tg:Vector3,w:float):
	var u=Rig.bi[side+" UpperArm"]; var f=Rig.bi[side+" Forearm"]; var h=Rig.bi[side+" Hand"]
	var gu=s.get_bone_global_pose(u); var gf=s.get_bone_global_pose(f); var gh=s.get_bone_global_pose(h)
	var a=gu.origin; var b=gf.origin; var c=gh.origin; tg=c.lerp(tg,w)
	var l1=a.distance_to(b); var l2=b.distance_to(c); var d=tg-a; var L=clampf(d.length(),absf(l1-l2)+0.03,(l1+l2)*0.996)
	var n=d.normalized(); var x=(l1*l1+L*L-l2*l2)/(2*L); var y=sqrt(maxf(l1*l1-x*x,0.0))
	var pole=(b-a); pole=(pole-n*pole.dot(n))
	if pole.length()<0.01: pole=Vector3(0,-1,0)-n*(-n.y)
	pole=pole.normalized(); var nb=a+n*x+pole*y; var nc=a+n*L
	var q1=Quaternion((b-a).normalized(),(nb-a).normalized()); var b1=Basis(q1)*gu.basis; _setg(s,u,b1)
	var fd=(Basis(q1)*(c-b)).normalized(); var q2=Quaternion(fd,(nc-nb).normalized()); _setg(s,f,Basis(q2)*Basis(q1)*gf.basis)
