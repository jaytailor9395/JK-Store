class_name Street extends Node3D
# The road outside the society gate: asphalt, footpath, the two-wheeler stand, parked cars, rickshaws, the watchman's room, a tea cart, and people driving by
var movers:=[]; var t:=0.0; var q:=2; var vm:=[]; var pl:Dictionary; var tele:={}; static var cache:={}; const P={"red":"a8160f","white":"e8e9e6","silver":"a9adb2","grey":"4b5057","black":"15171a","blue":"1c3f7c","maroon":"561419","sand":"a58a5f","green":"1f4b38"}; var road:ShaderMaterial; var lamp:StandardMaterial3D; var head:StandardMaterial3D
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
func paint(c:String,dust:=.5)->ShaderMaterial:
	var k=c+str(dust); if tele.has(k): return tele[k]
	var m=ShaderMaterial.new(); m.shader=load("res://shaders/veh.gdshader"); m.set_shader_parameter("paint",Color(P.get(c,c))); m.set_shader_parameter("dusty",dust); tele[k]=m; vm.append(m); return m
static var blobm:StandardMaterial3D
func put(n:String,p:Vector3,ry:=0.0,c:="white",dust:=.5,par:Node3D=null,plate:="")->Node3D: # one thing on the street; x is forward
	var g=Node3D.new(); (par if par else self).add_child(g); g.position=p; g.rotation.y=ry; var m=MeshInstance3D.new(); m.mesh=load("res://res/veh/%s.res"%n); m.material_override=paint(c,dust); m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q>0 and n!="cable" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.lod_bias=[.35,.6,1.0][q]; g.add_child(m)
	var L={"hatch":3.9,"sedan":4.6,"muv":4.7,"van":3.7,"rick":2.9,"activa":2.0,"bike":2.1}.get(n,0.0)
	if L>0.0: # soft shade under it
		var b=MeshInstance3D.new(); var pm=PlaneMesh.new(); pm.size=Vector2(L*1.12,(1.95 if L>3.0 else 1.6 if L>2.5 else .75)*1.15); b.mesh=pm; if blobm==null: blobm=StandardMaterial3D.new(); blobm.albedo_texture=load("res://tex/blob.png"); blobm.albedo_color=Color(1,1,1,.85); blobm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; blobm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		b.material_override=blobm; b.position.y=.022; b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(b)
	if plate!="" and q>0:
		for a in pl.get(n,[]): var l=Label3D.new(); l.text=plate; l.font=UiFont.f(800); l.font_size=40; l.pixel_size=.00175 if L>2.5 else .0011; l.modulate=Color("14171a"); l.outline_size=0; l.shaded=true; l.position=Vector3(a[0]+a[2]*.004,a[1],0); l.rotation.y=PI/2*a[2]; l.visibility_range_end=14.0; g.add_child(l)
	return g
func sign_(tx:String,p:Vector3,ry:float,px:float,c:=Color("fff3d6"),par:Node3D=null)->Label3D: var l=Label3D.new(); l.text=tx; l.font=UiFont.f(800); l.font_size=96; l.pixel_size=px; l.modulate=c; l.outline_size=0; l.position=p; l.rotation.y=ry; l.shaded=false; (par if par else self).add_child(l); return l
func rider(g:Node3D,n:String,kit:Array): # a person in the saddle
	var a=Athlete.new(); g.add_child(a); a.setup_coach([0,2][movers.size()%2]); a.position=Vector3(-.36 if n=="activa" else -.32,-.10,0); a.rotation.y=PI/2; a.ap.play("ride1" if n=="activa" else "ride2"); a.ap.seek(randf()*3.0); var at=BoneAttachment3D.new(); at.bone_name="Head"; a.skel.add_child(at); var h=MeshInstance3D.new(); var s=SphereMesh.new(); s.radius=.140; s.height=.285; s.radial_segments=22; s.rings=12; h.mesh=s; h.material_override=mat([Color("b01a14"),Color("16181c")][movers.size()%2],.12,.1); at.add_child(h); var gr=a.skel.get_bone_global_rest(Rig.bi["Head"]); h.transform=gr.affine_inverse()*Transform3D(Basis(),Vector3(0,1.735,-.004)); var v=MeshInstance3D.new(); var vs=SphereMesh.new(); vs.radius=.128; vs.height=.20; vs.radial_segments=20; vs.rings=8; v.mesh=vs; v.material_override=mat(Color(.03,.04,.05),.05,.2); at.add_child(v); v.transform=gr.affine_inverse()*Transform3D(Basis(),Vector3(0,1.715,.026))
func driver(g:Node3D,k:int,run:=true): # at the bar of a rickshaw
	var a=Athlete.new(); g.add_child(a); a.setup_coach(k); a.scale=Vector3.ONE*.92; a.position=Vector3(.08,-.05,0); a.rotation.y=PI/2; a.ap.play("ride1"); a.ap.seek(randf()*3.0,true); if not run: a.ap.pause()
func fare(g:Node3D,L:Array): # people on the back seat
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://res/crowd.json")); var z=[[0.0],[-.27,.27],[-.36,0.0,.36]][L.size()-1]
	for j in L.size():
		var i=int(L[j]); var c=J.c[i]; var m=MeshInstance3D.new(); m.mesh=load("res://res/c%dl.res"%i); var mt=ShaderMaterial.new(); mt.shader=load("res://shaders/crowd.gdshader"); mt.set_shader_parameter("vp",ImageTexture.create_from_image(Image.create_from_data(int(c.n),int(J.fr)*3,false,Image.FORMAT_RGBAH,FileAccess.get_file_as_bytes("res://res/c%d_p.bin"%i)))); mt.set_shader_parameter("vn",load("res://tex/crowd/c%d_n.png"%i)); mt.set_shader_parameter("tex",load("res://tex/crowd/c%d.png"%i)); mt.set_shader_parameter("fr",float(J.fr)); mt.set_shader_parameter("fps",float(J.fps)); mt.set_shader_parameter("ex",Vector4(0,0,0,-1)); mt.set_shader_parameter("dim",.8); m.material_override=mt; m.position=Vector3(-.52,.50,z[j]); m.rotation.y=PI/2; m.scale=Vector3.ONE*.87; m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(m); fares.append(mt)
var fares:=[]
func build():
	pl=JSON.parse_string(FileAccess.get_file_as_string("res://res/veh.json")); head=mat(Color(1,.97,.86),.2); head.emission_enabled=true; head.emission=Color(1,.93,.72); head.emission_energy_multiplier=0.0; lamp=head.duplicate(); var asp=ShaderMaterial.new(); road=asp; asp.shader=load("res://shaders/road.gdshader"); var r=MeshInstance3D.new(); var pm=PlaneMesh.new(); pm.size=Vector2(90,5.6); r.mesh=pm; r.material_override=asp; r.position=Vector3(0,.005,21.9); add_child(r); var yk=mat(Color("d9b13a"),.8); var bk=mat(Color(.12,.12,.13),.8)
	for s in [-1,1]:
		for k in 30: # kerb stones, black and yellow
			var x=-43.5+k*3.0; if s<0 and absf(x)<4.4: continue
			box(self,Vector3(1.48,.15,.18),Vector3(x-.75,.07,21.9+s*2.9),yk); box(self,Vector3(1.48,.15,.18),Vector3(x+.75,.07,21.9+s*2.9),bk)
	slab(self,[Vector2(-.24,0),Vector2(-.12,.075),Vector2(.12,.075),Vector2(.24,0)],5.2,Vector3(-5.4,.0,21.9),yk,.01)
	# the stand for two-wheelers, to the right of the gate
	put("shed",Vector3(9.3,.0,18.05),0.0,"white",.35); sign_(Txt.p("પાર્કિંગ","पार्किंग"),Vector3(9.3,2.72,19.19),0.0,.0036); var S=[["activa","red"],["bike","black"],["activa","white"],["activa","blue"],["bike","maroon"],["activa","grey"],["bike","blue"],["activa","sand"],["bike","red"]]; var n=[4,7,9][q]
	for i in n: put(S[i][0],Vector3(5.62+i*.82+sin(i*7.1)*.05,.07,18.02+sin(i*3.3)*.08),PI/2+sin(i*5.7)*.07,S[i][1],.55,null,"GJ05 %04d"%(1200+i*731) if q>1 else "")
	# parked along the road
	put("sedan",Vector3(-10.4,0,20.0),.01,"white",.6,null,"GJ05 2604"); put("hatch",Vector3(-15.4,0,19.98),-.015,"red",.7,null,"GJ05 1807"); var pr=put("rick",Vector3(16.4,0,24.02),PI+.03,"green",.5,null,"GJ05 5151"); driver(pr,1,false); fare(pr,[22,21] if q>0 else [22])
	if q>0: put("van",Vector3(20.6,0,23.95),PI,"silver",.75,null,"GJ05 4545"); put("muv",Vector3(-20.8,0,19.95),0.0,"grey",.5,null,"GJ05 1101"); put("rick",Vector3(12.9,0,24.06),PI-.05,"green",.6,null,"GJ05 0303")
	if q>1: put("hatch",Vector3(-7.4,0,23.98),PI+.01,"blue",.55,null,"GJ05 1526"); put("activa",Vector3(-4.6,0,18.5),2.2,"white",.5,null,"GJ05 0726"); put("bike",Vector3(17.6,0,19.8),.05,"black",.6)
	# watchman's room, notice board, plants, poles with wires
	put("cabin",Vector3(-6.0,0,18.12),0.0,"white",.4); sign_(Txt.p("ચોકીદાર","चौकीदार"),Vector3(-6.0,2.22,18.81),0.0,.0017,Color("7a2417")); put("board_",Vector3(-8.35,0,17.62),.06,"white",.3); put("planter",Vector3(4.75,0,18.7),0.0,"white",.4); put("planter",Vector3(-4.3,0,17.75) if q>1 else Vector3(-4.75,0,18.7),0.0,"white",.4)
	put("pole",Vector3(-12.6,0,18.72),0.0,"white",.2); put("pole",Vector3(14.6,0,18.72),0.0,"white",.2); if q>0: put("cable",Vector3(1.0,0,18.72)).scale=Vector3(27.2/26.0,1,1)
	# tea cart under an umbrella
	var g=Node3D.new(); add_child(g); g.position=Vector3(17.6,0,18.4); var wd=mat(Color("8a5a30"),.85); var bl=mat(Color("2a6f9e"),.6); box(g,Vector3(1.7,.07,.9),Vector3(0,.86,0),wd); box(g,Vector3(1.6,.42,.8),Vector3(0,.62,0),bl)
	for s in [-1,1]: cyl(g,.30,.05,Vector3(-.45,.30,s*.46),mat(Color(.05,.05,.055),.9),Vector3(PI/2,0,0)); box(g,Vector3(.05,.86,.05),Vector3(.72,.43,s*.36),wd)
	cyl(g,.16,.22,Vector3(-.35,1.0,0),mat(Color(.75,.77,.8),.3,.9)); cyl(g,.10,.16,Vector3(.10,.97,.12),mat(Color(.75,.77,.8),.3,.9)); cyl(g,.02,1.3,Vector3(.55,1.5,0),mat(Color(.5,.5,.52),.4,.7)); cyl(g,1.25,.36,Vector3(.35,2.25,0),mat(Color("c8321a"),.8),Vector3.ZERO,.04)
	for k in 5: cyl(g,.03,.09,Vector3(.35+.09*k,.94,-.22+.09*(k%2)),mat(Color(.85,.72,.55),.2))
	var sg=mat(Color("0e5a3a"),.6); cyl(self,.04,2.6,Vector3(-16.4,1.3,18.7),mat(Color(.62,.60,.56),.9)); box(self,Vector3(1.7,.55,.05),Vector3(-16.4,2.45,18.75),sg)
	for sd in [1,-1]: sign_("ઉત્રાણ",Vector3(-16.4,2.45,18.75+sd*.03),0.0 if sd>0 else PI,.0036)
	# passing by: a rickshaw, two riders, a family car
	movers=[[put("rick",Vector3(-40,0,21.70),0.0,"green",.4,null,"GJ05 7272"),5.6,1]]; driver(movers[0][0],2); fare(movers[0][0],[22,21] if q>0 else [22])
	if q>0: movers.append([put("activa",Vector3(40,0,22.75),PI,"red",.4),8.2,-1]); rider(movers[1][0],"activa",[Color("e8e4da"),Color("26324a"),Color("26324a"),Color(0,0,0,0)]); movers.append([put("bike",Vector3(-60,0,21.45),0.0,"black",.4),7.4,1]); rider(movers[2][0],"bike",[Color("1f5f8a"),Color("20242c"),Color("20242c"),Color(0,0,0,0)])
	if q>1: movers.append([put("muv",Vector3(90,0,22.35),PI,"white",.35,null,"GJ05 9090"),6.6,-1])
	merge(g,true); merge(self,false)
func gate_(g:Node3D)->Array: # the society gate at the origin of g: arch, name, and the two doors to open
	put("gate",Vector3.ZERO,0.0,"white",.25,g); var o=[]
	for sd in [1.0,-1.0]: sign_("ગોવિંદ પાર્ક",Vector3(0,4.22,sd*.17),0.0 if sd>0 else PI,.0070,Color("ffe9b8"),g); sign_(Txt.p("ઉત્રાણ, સુરત","उत्राण, सूरत"),Vector3(0,3.80,sd*.17),0.0 if sd>0 else PI,.0021,Color("fff6e2"),g)
	for i in 2: var h=Node3D.new(); h.position=Vector3([-3.14,3.14][i],0,0); g.add_child(h); put("leaf",Vector3.ZERO,[0.0,PI][i],"white",.35,h); o.append(h)
	return o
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
func look(n:float,w:float):
	road.set_shader_parameter("wet",w); head.emission_energy_multiplier=2.2*n; lamp.emission_energy_multiplier=3.0*n
	for m in vm: m.set_shader_parameter("night",n); m.set_shader_parameter("wet",w)
	if lit.is_empty() and n>.05: # the lamp by the gate, the one down the road, the tube light over the bikes
		for q in [[Vector3(-7.4,5.6,20.4),13.0,3.0,Color(1,.80,.52)],[Vector3(13.5,5.6,23.2),14.0,3.2,Color(1,.80,.52)],[Vector3(8.8,2.55,18.6),6.5,1.5,Color(.86,.94,1)]]: var l=OmniLight3D.new(); l.position=q[0]; l.omni_range=q[1]; l.light_color=q[3]; l.set_meta("e",q[2]); l.shadow_enabled=false; l.omni_attenuation=1.2; add_child(l); lit.append(l)
	for l in lit: l.visible=n>.05; l.light_energy=float(l.get_meta("e"))*n
func start(): # the rickshaw goes by just before we turn into the gate
	for i in movers.size(): movers[i][0].position.x=[-9.5,62.0,-62.0,95.0][i]
var lit:=[]; var snd:Sfx; var eng:=[]
func hear(s:Sfx): # every vehicle on the road carries its own engine, and now and then its horn
	snd=s
	for i in movers.size(): var p=AudioStreamPlayer3D.new(); p.stream=s.s[["v_rick","v_bike","v_bike","v_car"][i]]; p.unit_size=5.0; p.max_distance=60.0; p.volume_db=-6.0; p.attenuation_filter_cutoff_hz=4200.0; p.pitch_scale=[1.0,1.12,.86,1.0][i]; movers[i][0].add_child(p); p.position.y=.6; eng.append(p)
func _process(dt:float):
	for i in eng.size():
		var v=movers[i][0]; var near=v.visible and absf(v.position.x)<34.0 and snd.on
		if near!=eng[i].playing: eng[i].playing=near
		if near and randf()<dt*.05: snd.at("horn%d"%[1,0,0,2][i],v.global_position+Vector3.UP,-9)
	t+=dt; for f in fares: f.set_shader_parameter("tm",t)
	for a in movers:
		a[0].position.x+=dt*a[1]*a[2]
		if a[0].position.x*a[2]>46.0: a[0].position.x=-(46.0+randf()*60.0)*a[2]
		a[0].visible=absf(a[0].position.x)<46.0
