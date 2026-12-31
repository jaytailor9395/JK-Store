class_name Street extends Node3D
# The road outside the society gate: asphalt, footpath, parked scooters, an auto-rickshaw, a tea cart, and now and then somebody driving by
var movers:=[]; var t:=0.0; var road:ShaderMaterial; var lamp:StandardMaterial3D; var head:StandardMaterial3D
static func mat(c:Color,r:=.7,m:=0.0)->StandardMaterial3D: var s=StandardMaterial3D.new(); s.albedo_color=c; s.roughness=r; s.metallic=m; return s
func box(par:Node3D,sz:Vector3,p:Vector3,m:Material)->MeshInstance3D: var i=MeshInstance3D.new(); var b=BoxMesh.new(); b.size=sz; i.mesh=b; i.material_override=m; i.position=p; par.add_child(i); return i
func cyl(par:Node3D,r:float,h:float,p:Vector3,m:Material,rot:=Vector3.ZERO,r2:=-1.0)->MeshInstance3D: var i=MeshInstance3D.new(); var b=CylinderMesh.new(); b.top_radius=r if r2<0 else r2; b.bottom_radius=r; b.height=h; b.radial_segments=18; b.rings=1; i.mesh=b; i.material_override=m; i.position=p; i.rotation=rot; par.add_child(i); return i
func slab(par:Node3D,pts:Array,w:float,p:Vector3,m:Material,bev:=.05)->MeshInstance3D: # side outline (x along, y up) given thickness, edges softened
	var s=SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var P=PackedVector2Array(pts); if Geometry2D.is_polygon_clockwise(P): P.reverse()
	var c=Vector2.ZERO
	for q in P: c+=q/P.size()
	var I=PackedVector2Array()
	for q in P: I.append(q+(c-q).normalized()*bev)
	var tr=Geometry2D.triangulate_polygon(I); var h=w*.5
	for sd in [1,-1]:
		for k in range(0,tr.size(),3):
			var o=[tr[k],tr[k+1],tr[k+2]]; if sd<0: o.reverse()
			for q in o: s.set_normal(Vector3(0,0,sd)); s.add_vertex(Vector3(I[q].x,I[q].y,sd*h))
	var ring=[[I,h],[P,h-bev],[P,-h+bev],[I,-h]]
	for k in P.size():
		var j=(k+1)%P.size(); var e=(P[j]-P[k]).normalized(); var n=Vector3(e.y,-e.x,0)
		for r in 3:
			var A=ring[r]; var B=ring[r+1]; var nz=[.7,0.0,-.7][r]; var N=(n+Vector3(0,0,nz)).normalized(); var v=[Vector3(A[0][k].x,A[0][k].y,A[1]),Vector3(A[0][j].x,A[0][j].y,A[1]),Vector3(B[0][j].x,B[0][j].y,B[1]),Vector3(B[0][k].x,B[0][k].y,B[1])]
			for q in [0,2,1,0,3,2]: s.set_normal(N); s.add_vertex(v[q])
	var i=MeshInstance3D.new(); i.mesh=s.commit(); var m2=m.duplicate(); m2.cull_mode=BaseMaterial3D.CULL_DISABLED; i.material_override=m2; i.position=p; par.add_child(i); return i
func wheel(par:Node3D,r:float,w:float,p:Vector3): cyl(par,r,w,p,mat(Color(.05,.05,.055),.9),Vector3(PI/2,0,0)); cyl(par,r*.58,w+.012,p,mat(Color(.62,.64,.66),.35,.8),Vector3(PI/2,0,0)); cyl(par,r*.18,w+.03,p,mat(Color(.2,.2,.22),.5),Vector3(PI/2,0,0))
func rickshaw(p:Vector3,ry:float)->Node3D: # x is forward
	var g=Node3D.new(); add_child(g); g.position=p; g.rotation.y=ry; var gr=mat(Color("1f7a3f"),.35,.1); var ye=mat(Color("f2b91e"),.55); var bl=mat(Color("15181b"),.5); var gl=mat(Color(.10,.14,.17,1),.08,.3)
	slab(g,[Vector2(-1.25,.32),Vector2(.95,.32),Vector2(1.18,.46),Vector2(1.10,.98),Vector2(.80,1.04),Vector2(.42,.62),Vector2(-.30,.62),Vector2(-.36,.98),Vector2(-1.30,.98)],1.26,Vector3.ZERO,gr,.06); slab(g,[Vector2(-1.32,.98),Vector2(-1.26,1.66),Vector2(-1.02,1.80),Vector2(.42,1.80),Vector2(.60,1.70),Vector2(.52,1.62),Vector2(-.86,1.62),Vector2(-.98,.98)],1.30,Vector3.ZERO,ye,.05)
	slab(g,[Vector2(1.06,.98),Vector2(.62,1.68),Vector2(.56,1.66),Vector2(.98,.98)],1.14,Vector3.ZERO,gl,.02); box(g,Vector3(.40,.14,1.08),Vector3(-.72,.72,0),bl); box(g,Vector3(.12,.46,1.08),Vector3(-.96,.96,0),bl); box(g,Vector3(.34,.12,.5),Vector3(.18,.68,0),bl)
	for s in [-1,1]: wheel(g,.23,.12,Vector3(-.86,.23,s*.56)); cyl(g,.018,.7,Vector3(-.32,1.30,s*.60),bl); cyl(g,.07,.05,Vector3(1.17,.66,s*.34),head,Vector3(0,0,-PI/2)); box(g,Vector3(.03,.09,.13),Vector3(-1.31,.72,s*.48),mat(Color(.75,.08,.05),.3))
	wheel(g,.22,.11,Vector3(1.02,.22,0)); slab(g,[Vector2(.72,.34),Vector2(.82,.50),Vector2(1.22,.50),Vector2(1.30,.32),Vector2(1.18,.42),Vector2(.86,.42)],.20,Vector3.ZERO,bl,.02); box(g,Vector3(.02,.13,.44),Vector3(-1.335,.50,0),mat(Color(.95,.85,.2),.5)); return g
func scooter(p:Vector3,ry:float,c:Color,rider:=false)->Node3D:
	var g=Node3D.new(); add_child(g); g.position=p; g.rotation.y=ry; var b=mat(c,.28,.15); var k=mat(Color(.07,.07,.075),.7); var st=mat(Color(.65,.67,.7),.3,.8)
	wheel(g,.225,.09,Vector3(-.62,.225,0)); wheel(g,.225,.09,Vector3(.62,.225,0)); slab(g,[Vector2(-.92,.62),Vector2(-.30,.34),Vector2(.26,.30),Vector2(.42,.36),Vector2(.40,.42),Vector2(-.16,.44),Vector2(-.24,.72),Vector2(-.86,.76)],.30,Vector3.ZERO,b,.06); slab(g,[Vector2(-.88,.76),Vector2(-.22,.73),Vector2(-.10,.78),Vector2(-.20,.84),Vector2(-.80,.87)],.27,Vector3.ZERO,k,.04)
	slab(g,[Vector2(.34,.36),Vector2(.46,.34),Vector2(.56,.90),Vector2(.50,1.02),Vector2(.42,.98)],.34,Vector3.ZERO,b,.05); slab(g,[Vector2(.38,.34),Vector2(.46,.50),Vector2(.72,.50),Vector2(.86,.36),Vector2(.76,.44),Vector2(.50,.42)],.13,Vector3.ZERO,b,.02); cyl(g,.022,.62,Vector3(.47,1.00,0),k,Vector3(PI/2,0,0)); cyl(g,.07,.06,Vector3(.57,.90,0),head,Vector3(0,0,-PI/2)); cyl(g,.03,.55,Vector3(.58,.50,.0),st,Vector3(0,0,.32)); box(g,Vector3(.03,.08,.14),Vector3(-.93,.66,0),mat(Color(.75,.08,.05),.3))
	for s in [-1,1]: cyl(g,.006,.18,Vector3(.46,1.09,s*.22),k); cyl(g,.05,.012,Vector3(.45,1.19,s*.24),st,Vector3(0,0,PI/2))
	if rider: # helmet, shirt, bent arms: only ever seen passing
		var sh=mat(Color("e8e4da") if c.r>.5 else Color("c8321a"),.9); var pa=mat(Color("26324a"),.9); var sk=mat(Color(.42,.27,.19),.8); slab(g,[Vector2(-.52,.84),Vector2(-.22,.84),Vector2(-.14,1.34),Vector2(-.26,1.44),Vector2(-.46,1.40)],.36,Vector3.ZERO,sh,.07); cyl(g,.135,.10,Vector3(-.27,1.62,0),mat(Color(.1,.1,.12),.25)); var hm=MeshInstance3D.new(); var sp=SphereMesh.new(); sp.radius=.145; sp.height=.29; hm.mesh=sp; hm.material_override=mat(Color(.1,.1,.12),.2); hm.position=Vector3(-.27,1.60,0); g.add_child(hm)
		for s in [-1,1]: var a=Vector3(-.22,1.32,s*.19); var h=Vector3(.42,1.02,s*.25); var ar=cyl(g,.045,a.distance_to(h),(a+h)/2,sh); ar.quaternion=Quaternion(Vector3.UP,(h-a).normalized()); var kn=Vector3(.12,.80,s*.17); var hp=Vector3(-.32,.88,s*.12); var th=cyl(g,.075,hp.distance_to(kn),(hp+kn)/2,pa); th.quaternion=Quaternion(Vector3.UP,(kn-hp).normalized()); var ft=Vector3(.10,.40,s*.14); var lg=cyl(g,.055,kn.distance_to(ft),(kn+ft)/2,pa); lg.quaternion=Quaternion(Vector3.UP,(ft-kn).normalized())
	return g
func build():
	head=mat(Color(1,.97,.86),.2); head.emission_enabled=true; head.emission=Color(1,.93,.72); head.emission_energy_multiplier=0.0; lamp=head.duplicate(); var asp=ShaderMaterial.new(); road=asp; asp.shader=load("res://shaders/road.gdshader"); var r=MeshInstance3D.new(); var pm=PlaneMesh.new(); pm.size=Vector2(90,5.6); r.mesh=pm; r.material_override=asp; r.position=Vector3(0,.005,21.9); add_child(r); var con=mat(Color(.62,.60,.56),.9); var yk=mat(Color("d9b13a"),.8); var bk=mat(Color(.12,.12,.13),.8)
	for s in [-1,1]:
		for k in 30: # kerb stones, black and yellow
			var x=-43.5+k*3.0; if s<0 and absf(x)<4.4: continue
			box(self,Vector3(1.48,.15,.18),Vector3(x-.75,.07,21.9+s*2.9),yk); box(self,Vector3(1.48,.15,.18),Vector3(x+.75,.07,21.9+s*2.9),bk)
	slab(self,[Vector2(-.24,0),Vector2(-.12,.075),Vector2(.12,.075),Vector2(.24,0)],5.2,Vector3(-6.4,.0,21.9),yk,.01); scooter(Vector3(-5.1,0,18.35),.35,Color("b8281a")); scooter(Vector3(-6.1,0,18.30),.30,Color("e9eaec")); scooter(Vector3(-7.15,0,18.35),.42,Color("23548f")); scooter(Vector3(5.0,0,18.4),2.7,Color("1d1f22")); rickshaw(Vector3(9.4,0,23.6),PI)
	# tea cart under an umbrella
	var g=Node3D.new(); add_child(g); g.position=Vector3(8.0,0,18.6); var wd=mat(Color("8a5a30"),.85); var bl=mat(Color("2a6f9e"),.6); box(g,Vector3(1.7,.07,.9),Vector3(0,.86,0),wd); box(g,Vector3(1.6,.42,.8),Vector3(0,.62,0),bl)
	for s in [-1,1]: wheel(g,.30,.05,Vector3(-.45,.30,s*.46)); box(g,Vector3(.05,.86,.05),Vector3(.72,.43,s*.36),wd)
	cyl(g,.16,.22,Vector3(-.35,1.0,0),mat(Color(.75,.77,.8),.3,.9)); cyl(g,.10,.16,Vector3(.10,.97,.12),mat(Color(.75,.77,.8),.3,.9)); cyl(g,.02,1.3,Vector3(.55,1.5,0),mat(Color(.5,.5,.52),.4,.7)); cyl(g,1.25,.36,Vector3(.35,2.25,0),mat(Color("c8321a"),.8),Vector3.ZERO,.04)
	for k in 5: cyl(g,.03,.09,Vector3(.35+.09*k,.94,-.22+.09*(k%2)),mat(Color(.85,.72,.55),.2))
	for x in [-13.0,13.0]: var pc=con; cyl(self,.10,6.2,Vector3(x,3.1,18.5),pc,Vector3.ZERO,.075); box(self,Vector3(.10,.08,1.7),Vector3(x,6.0,19.2),pc); box(self,Vector3(.24,.10,.52),Vector3(x,5.94,20.0),lamp)
	var sg=mat(Color("0e5a3a"),.6); cyl(self,.04,2.6,Vector3(-9.6,1.3,18.7),con); box(self,Vector3(1.7,.55,.05),Vector3(-9.6,2.45,18.75),sg)
	for sd in [1,-1]: var l=Label3D.new(); l.text="ઉત્રાણ"; l.font=UiFont.f(800); l.font_size=70; l.pixel_size=.005; l.modulate=Color("fff3d6"); l.outline_size=0; l.position=Vector3(-9.6,2.45,18.75+sd*.03); l.rotation.y=0.0 if sd>0 else PI; l.shaded=false; add_child(l)
	movers=[[rickshaw(Vector3(-40,0,20.75),0.0),5.6,1,-40.0],[scooter(Vector3(40,0,23.0),PI,Color("c8321a"),true),8.2,-1,52.0],[scooter(Vector3(-60,0,20.9),0.0,Color("4a4f55"),true),7.4,1,-66.0]]
	for g2 in get_children():
		if g2 is Node3D and not g2 is GeometryInstance3D: merge(g2,true)
	merge(self,false)
func merge(par:Node3D,sh:bool): # one draw per colour instead of one per part
	var S={}
	for c in par.get_children():
		if not c is MeshInstance3D or c.material_override is ShaderMaterial: continue
		var m:StandardMaterial3D=c.material_override; var k=head if m==head else lamp if m==lamp else null; var id="h" if k==head else "l" if k==lamp else "%s|%.2f|%.2f|%d"%[m.albedo_color.to_html(),m.roughness,m.metallic,m.cull_mode]
		if not S.has(id): var st=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); S[id]=[st,m]
		S[id][0].append_from(c.mesh,0,c.transform); c.queue_free()
	var am=ArrayMesh.new()
	for id in S: S[id][0].commit(am); am.surface_set_material(am.get_surface_count()-1,S[id][1])
	if am.get_surface_count()==0: return
	var i=MeshInstance3D.new(); i.mesh=am; i.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; par.add_child(i)
func look(n:float,w:float): road.set_shader_parameter("wet",w); head.emission_energy_multiplier=2.2*n; lamp.emission_energy_multiplier=3.0*n
func start(): # the rickshaw goes by just before we turn into the gate
	for i in 3: movers[i][0].position.x=[-9.5,62.0,-62.0][i]
func _process(dt:float):
	for q in movers:
		q[0].position.x+=dt*q[1]*q[2]
		if q[0].position.x*q[2]>44.0: q[0].position.x=-(44.0+randf()*60.0)*q[2]
		q[0].visible=absf(q[0].position.x)<44.0
