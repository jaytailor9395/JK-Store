class_name Prop
# Small solid things put together from boxes and tubes, one mesh and one material each
var st:=SurfaceTool.new(); var col:=Color.WHITE; var xf:=Transform3D(); var n:=0
func _init(): st.begin(Mesh.PRIMITIVE_TRIANGLES)
func at(p:Vector3,b:=Basis())->Prop: xf=Transform3D(b,p); return self
func c(q:Color)->Prop: col=q; return self
func quad(a:Vector3,b:Vector3,d:Vector3,e:Vector3): # corners in order, seen from the front clockwise
	var N=(d-a).cross(b-a).normalized(); var R=[a,b,d,a,d,e]
	for v in R: st.set_color(col); st.set_normal(xf.basis*N); st.add_vertex(xf*v)
func box(s:Vector3,o:=Vector3.ZERO)->Prop:
	var h=s*.5
	for ax in 3:
		for sg in [-1.0,1.0]:
			var u=Vector3.ZERO; var v=Vector3.ZERO; var w=Vector3.ZERO; w[ax]=h[ax]*sg; u[(ax+1)%3]=h[(ax+1)%3]*sg; v[(ax+2)%3]=h[(ax+2)%3]; quad(o+w-u-v,o+w-u+v,o+w+u+v,o+w+u-v)
	return self
func tube(a:Vector3,b:Vector3,r:float,r2:=-1.0,k:=10,cap:=true)->Prop:
	if r2<0: r2=r
	var d=(b-a).normalized(); var x=d.cross(Vector3.UP if absf(d.y)<.9 else Vector3.RIGHT).normalized(); var y=d.cross(x)
	for i in k:
		var p=TAU*i/k; var q=TAU*(i+1)/k; var e=x*cos(p)+y*sin(p); var f=x*cos(q)+y*sin(q); quad(a+e*r,b+e*r2,b+f*r2,a+f*r)
		if cap:
			for m in [[b,d,r2,f,e],[a,-d,r,e,f]]:
				for v in [m[0],m[0]+m[3]*m[2],m[0]+m[4]*m[2]]: st.set_color(col); st.set_normal(xf.basis*m[1]); st.add_vertex(xf*v)
	return self
static var _m:StandardMaterial3D
static func mat()->StandardMaterial3D:
	if _m==null: _m=StandardMaterial3D.new(); _m.vertex_color_use_as_albedo=true; _m.vertex_color_is_srgb=true; _m.roughness=.55; _m.metallic=.15; _m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return _m
func node(par:Node3D,p:=Vector3.ZERO,ry:=0.0,shadow:=false)->MeshInstance3D:
	var m=MeshInstance3D.new(); m.mesh=st.commit(); m.material_override=mat(); m.position=p; m.rotation.y=ry; m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; par.add_child(m); return m
const BK=Color("15181c"); const GY=Color("4a5058"); const WH=Color("e9e6dd")
static func dslr(par:Node3D,p:Vector3,ry:float,white:=false):
	var a=Prop.new(); a.c(BK).box(Vector3(.15,.10,.07)).box(Vector3(.06,.04,.06),Vector3(0,.065,0)).c(WH if white else Color("22262c")); var L=.27 if white else .13; var r=.050 if white else .038; a.tube(Vector3(0,0,.03),Vector3(0,0,.03+L),r*.85,r).c(Color("0a0d14")).tube(Vector3(0,0,.03+L),Vector3(0,0,.036+L),r*.8); a.c(GY).box(Vector3(.05,.035,.05),Vector3(0,.10,.0)); a.node(par,p,ry)
static func tvcam(par:Node3D,ry:=0.0): # on its tripod, lens forward (+z)
	var a=Prop.new(); a.c(BK).box(Vector3(.15,.20,.42),Vector3(0,1.47,.60)).c(GY).box(Vector3(.06,.05,.30),Vector3(0,1.61,.58)).c(Color("22262c")).tube(Vector3(0,1.47,.80),Vector3(0,1.47,1.04),.055,.07).box(Vector3(.17,.13,.05),Vector3(0,1.47,1.05)).c(BK).box(Vector3(.10,.08,.14),Vector3(.13,1.52,.42)).c(Color("e2331f")).box(Vector3(.03,.03,.02),Vector3(.0,1.66,.74))
	a.c(GY).box(Vector3(.14,.08,.16),Vector3(0,1.32,.60)).tube(Vector3(-.05,1.32,.55),Vector3(-.17,1.20,.24),.013).tube(Vector3(0,1.30,.60),Vector3(0,.72,.60),.035)
	for k in 3: var q=TAU*k/3.0+PI/2; a.tube(Vector3(0,1.24,.60),Vector3(cos(q)*.46,.02,.60+sin(q)*.46),.020,.014,8)
	a.node(par,Vector3.ZERO,ry,true)
static func linecam(par:Node3D,p:Vector3,ry:float):
	var a=Prop.new(); a.c(Color("f5a524")).box(Vector3(.12,.11,.20),Vector3(0,.52,0)).c(BK).tube(Vector3(0,.52,.10),Vector3(0,.52,.17),.035).c(Color("e2331f")).box(Vector3(.03,.02,.02),Vector3(.03,.585,.08)).c(GY)
	for k in 3: var q=TAU*k/3.0; a.tube(Vector3(0,.47,0),Vector3(cos(q)*.22,.01,sin(q)*.22),.012,.009,6)
	a.node(par,p,ry)
static func kit(par:Node3D,p:Vector3)->MeshInstance3D: # first-aid case, white plus on green
	var a=Prop.new(); a.c(Color("1d8a4e")).box(Vector3(.42,.28,.18),Vector3(0,.15,0)).c(WH).box(Vector3(.14,.045,.19),Vector3(0,.15,0)).box(Vector3(.045,.14,.19),Vector3(0,.15,0)).c(BK).box(Vector3(.14,.03,.03),Vector3(0,.31,0)); return a.node(par,p)
static func stand(par:Node3D,w:float,h:float,y:float): # steel frame and legs of a big board, centred at the origin
	var a=Prop.new(); a.c(Color("20262d"))
	for s in [-1.0,1.0]: a.box(Vector3(.10,h+.2,.12),Vector3(s*(w*.5+.05),0,-.02)); a.box(Vector3(.12,y,.12),Vector3(s*w*.36,-h*.5-y*.5,-.10)); a.box(Vector3(w+.2,.10,.12),Vector3(0,s*(h*.5+.05),-.02))
	a.box(Vector3(w,h,.04),Vector3(0,0,-.07)); a.node(par)
# ---------- water, glucose, snacks: origin where the hand holds it, neck or bite towards +y
static func item(par:Node3D,k:String)->MeshInstance3D:
	var a=Prop.new()
	match k:
		"water": a.c(Color("bfe6f5")).tube(Vector3(0,-.12,0),Vector3(0,.07,0),.033,.033,12).c(Color("2a7fd0")).tube(Vector3(0,-.045,0),Vector3(0,.03,0),.0338,.0338,12,false).c(Color("bfe6f5")).tube(Vector3(0,.07,0),Vector3(0,.105,0),.033,.014,12).c(Color("1f5fbf")).tube(Vector3(0,.105,0),Vector3(0,.128,0),.015,.015,10)
		"glucose": a.c(Color("ffb02e")).tube(Vector3(0,-.055,0),Vector3(0,.042,0),.027,.034,14).c(Color("fff1cf")).tube(Vector3(0,.042,0),Vector3(0,.066,0),.034,.036,14,false).c(Color("ff8a1e")).tube(Vector3(0,.040,0),Vector3(0,.043,0),.033,.033,14)
		"snack":
			for i in 5:
				var t=i/5.0; var u=(i+1)/5.0; var p0=Vector3(.030*sin(t*PI),-.075+t*.16,0); var p1=Vector3(.030*sin(u*PI),-.075+u*.16,0)
				a.c(Color("f4d21f") if i<3 else Color("fff3c4")).tube(p0,p1,lerpf(.012,.019,sin(clampf(t+.1,0,1)*PI)),lerpf(.012,.019,sin(clampf(u+.1,0,1)*PI)),8)
			a.c(Color("3b2a12")).tube(Vector3(0,-.092,0),Vector3(0,-.074,0),.005,.008,6)
	return a.node(par)
static func crate(par:Node3D,p:Vector3)->Node3D: # a crate of bottles, glasses and bananas
	var g=Node3D.new(); g.position=p; par.add_child(g); var a=Prop.new(); a.c(Color("c8321a"))
	for s in [-1.0,1.0]: a.box(Vector3(.50,.05,.02),Vector3(0,.05,s*.16)).box(Vector3(.50,.05,.02),Vector3(0,.17,s*.16)).box(Vector3(.02,.05,.32),Vector3(s*.25,.05,0)).box(Vector3(.02,.05,.32),Vector3(s*.25,.17,0))
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]: a.box(Vector3(.03,.20,.03),Vector3(x*.245,.10,z*.155))
	a.box(Vector3(.50,.02,.32),Vector3(0,.015,0)); a.node(g)
	for i in 5: var b=item(g,"water"); b.position=Vector3(-.19+i*.085,.15,-.07)
	for i in 3: var b=item(g,"glucose"); b.position=Vector3(-.18+i*.10,.085,.07)
	for i in 2: var b=item(g,"snack"); b.position=Vector3(.13+i*.05,.10,.07); b.rotation=Vector3(.4,i*.5,1.2)
	return g
