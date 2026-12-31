class_name Thela
# Things to eat for the public: a cart with roasted gram and peanuts, wafers and little packets on strings, a popcorn machine, cold drinks in ice
static func heap(a:Prop,p:Vector3,r:float,h:float,c:Color,sd:int): # a heap of small things
	var g=RandomNumberGenerator.new(); g.seed=sd
	for k in 4: var u=k/4.0; a.c(c.lightened(.06*(k%2)).darkened(.10*(1.0-u))).tube(p+Vector3(0,h*u,0),p+Vector3(0,h*(u+.25),0),r*(1.0-u*.92),r*(1.0-(u+.25)*.92),9,k==3)
	for k in 14: var q=g.randf()*TAU; var d=g.randf()*r*.8; a.c(c.lightened(g.randf()*.25)).box(Vector3(.022,.018,.022),p+Vector3(cos(q)*d,h*(1.0-d/r)+.006,sin(q)*d))
static func packs(a:Prop,x:float,y:float,z:float,n:int,C:Array): # packets hanging one under another
	for k in n: a.c(C[k%C.size()]).box(Vector3(.10,.125,.03),Vector3(x,y-k*.14,z)); a.c(Color("fff1b8")).box(Vector3(.05,.05,.034),Vector3(x,y-k*.14,z))
static func board(par:Node3D,t:String,p:Vector3,px:float,c:=Color("fff3d6")): var l=Label3D.new(); l.text=t; l.font=UiFont.f(800); l.font_size=96; l.pixel_size=px; l.modulate=c; l.outline_size=0; l.position=p; l.shaded=false; par.add_child(l)
static func roof(a:Prop,w:float,d:float,y:float,c1:Color,c2:Color): # striped cloth on four poles, with a scalloped edge
	for k in 8: var x=-w*.5+w*(k+.5)/8.0; a.c(c1 if k%2==0 else c2).box(Vector3(w/8.0,.025,d),Vector3(x,y,0)); a.box(Vector3(w/8.0,.13,.012),Vector3(x,y-.07,d*.5)).box(Vector3(w/8.0,.13,.012),Vector3(x,y-.07,-d*.5))
	a.c(Color("6b6f74"))
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]: a.tube(Vector3(x*(w*.5-.06),.8,z*(d*.5-.06)),Vector3(x*(w*.5-.06),y,z*(d*.5-.06)),.014)
static func cart(par:Node3D,p:Vector3,ry:float): # roasted gram, peanuts, sev, packets
	var g=Node3D.new(); g.position=p; g.rotation.y=ry; par.add_child(g); var a=Prop.new(); a.c(Color("7a4c26")).box(Vector3(1.9,.06,1.0),Vector3(0,.84,0)).c(Color("1f7a8c")).box(Vector3(1.9,.20,.03),Vector3(0,.72,.49)).box(Vector3(1.9,.20,.03),Vector3(0,.72,-.49)).box(Vector3(.03,.20,1.0),Vector3(.94,.72,0)).box(Vector3(.03,.20,1.0),Vector3(-.94,.72,0)).c(Color("f5a524")).box(Vector3(1.92,.035,.035),Vector3(0,.63,.495))
	for x in [-.62,.62]:
		for z in [-.46,.46]: # bicycle wheels
			a.c(Color("16181a"))
			for k in 14: var q=TAU*k/14.0; var q2=TAU*(k+1)/14.0; a.tube(Vector3(x+cos(q)*.29,.30+sin(q)*.29,z),Vector3(x+cos(q2)*.29,.30+sin(q2)*.29,z),.017,.017,5,false)
			a.c(Color("a9adb2"))
			for k in 4: var q=PI*k/4.0; a.tube(Vector3(x-cos(q)*.27,.30-sin(q)*.27,z),Vector3(x+cos(q)*.27,.30+sin(q)*.27,z),.005,.005,4,false)
	a.c(Color("4a5058")).box(Vector3(1.3,.05,.05),Vector3(0,.58,.40)).box(Vector3(1.3,.05,.05),Vector3(0,.58,-.40)).tube(Vector3(-.62,.30,-.46),Vector3(-.62,.30,.46),.016).tube(Vector3(.62,.30,-.46),Vector3(.62,.30,.46),.016).c(Color("7a4c26")).box(Vector3(.5,.04,.05),Vector3(1.15,.84,.36)).box(Vector3(.5,.04,.05),Vector3(1.15,.84,-.36))
	var K=[[-.68,.22,.17,.17,"5a3517"],[-.30,.22,.17,.15,"b9813f"],[.08,.22,.17,.16,"d9a62a"],[-.68,-.20,.16,.12,"3b2413"],[-.32,-.20,.16,.13,"c8462a"]]
	for i in K.size(): var k=K[i]; a.c(Color("c9b48a")).tube(Vector3(k[0],.87,k[1]),Vector3(k[0],.95,k[1]),k[2]*.86,k[2]*1.05,14); heap(a,Vector3(k[0],.945,k[1]),k[2],k[3],Color(k[4]),i+3)
	for k in 5: a.c(Color("e8dfc6")).tube(Vector3(.46+.012*k,.87+k*.045,-.10),Vector3(.46+.012*k,.99+k*.045,-.10),.012,.055,10,false) # paper cones, one in another
	a.c(Color("e8c81a"))
	for k in 5: a.box(Vector3(.055,.05,.05),Vector3(.40+(k%3)*.065,.90+(k/3)*.045,.28))
	a.c(Color("c43b2a")).box(Vector3(.26,.12,.22),Vector3(.72,.93,.24)).c(Color("9aa0a6")).tube(Vector3(.75,.87,-.22),Vector3(.75,1.02,-.22),.10,.10,14)
	roof(a,2.1,1.25,2.12,Color("c8321a"),Color("f3ead6"))
	for k in 7: packs(a,-.86+k*.285,1.93,.56,3,[Color("d9281c"),Color("f0b41e"),Color("1c6fb5"),Color("2c8f4a"),Color("e8701a")].slice(k%3)+[Color("e8701a")])
	a.c(Color("0b3f46")).box(Vector3(1.5,.30,.03),Vector3(0,.42,.52)); a.node(g,Vector3.ZERO,0.0,false); board(g,Txt.p("દાણા ચણા","दाना चना"),Vector3(0,.42,.54),.0021); bulb(g,Vector3(0,1.98,.2))
static func corn(par:Node3D,p:Vector3,ry:float): # popcorn machine on a red cart, wafers beside it
	var g=Node3D.new(); g.position=p; g.rotation.y=ry; par.add_child(g); var a=Prop.new(); var rd=Color("c21f14"); var go=Color("f0b41e"); a.c(rd).box(Vector3(1.0,.72,.62),Vector3(0,.50,0)).c(go).box(Vector3(1.02,.04,.64),Vector3(0,.86,0)).box(Vector3(1.02,.04,.64),Vector3(0,.16,0))
	for x in [-.36,.36]: a.c(Color("16181a")).tube(Vector3(x,.13,.33),Vector3(x,.13,.37),.13,.13,14).tube(Vector3(x,.13,-.37),Vector3(x,.13,-.33),.13,.13,14)
	a.c(rd)
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]: a.box(Vector3(.05,.74,.05),Vector3(x*.40,1.25,z*.26))
	a.box(Vector3(.92,.16,.62),Vector3(0,1.68,0)).c(go).box(Vector3(.96,.03,.66),Vector3(0,1.60,0)).box(Vector3(.96,.03,.66),Vector3(0,1.77,0)).c(rd).tube(Vector3(0,1.77,0),Vector3(0,1.92,0),.34,.06,10)
	var rg=RandomNumberGenerator.new(); rg.seed=9
	a.c(Color("f3dc9a")).box(Vector3(.76,.30,.48),Vector3(0,1.03,0))
	for k in 150: var x=rg.randf_range(-.38,.38); var z=rg.randf_range(-.24,.24); var h=1.17+.17*(1.0-absf(x)/.42)*(1.0-absf(z)/.30); a.c(Color("fbeec2").darkened(rg.randf()*.16)).box(Vector3(.035,.03,.035),Vector3(x,h+rg.randf()*.02,z)); if k%3==0: a.box(Vector3(.034,.034,.02),Vector3(x,rg.randf_range(.90,1.17),.245))
	a.c(Color("8b9096")).tube(Vector3(0,1.46,0),Vector3(0,1.58,0),.15,.15,14).box(Vector3(.02,.10,.02),Vector3(0,1.60,0))
	for k in 6: a.c(Color("c21f14") if k%2 else Color("f7f3ea")).tube(Vector3(.62,.88+k*.028,.16),Vector3(.62,.98+k*.028,.16),.036,.05,10,false)
	a.c(Color("4a5058")).box(Vector3(.34,.04,.5),Vector3(.68,.86,0)); a.node(g); board(g,Txt.p("પોપકોર્ન","पॉपकॉर्न"),Vector3(0,1.68,.32),.0014,Color("ffe9a8")); board(g,Txt.p("વેફર  •  પડીકા","वेफ़र  •  पुड़िया"),Vector3(0,.52,.32),.0013); bulb(g,Vector3(0,1.52,.12))
	var gl=MeshInstance3D.new(); var bm=BoxMesh.new(); bm.size=Vector3(.80,.72,.52); gl.mesh=bm; var m=StandardMaterial3D.new(); m.albedo_color=Color(.85,.93,.96,.16); m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness=.08; m.metallic_specular=.8; gl.material_override=m; gl.position=Vector3(0,1.24,0); gl.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(gl)
static func drinks(par:Node3D,p:Vector3,ry:float): # bottles in ice, crates beside them
	var g=Node3D.new(); g.position=p; g.rotation.y=ry; par.add_child(g); var a=Prop.new(); a.c(Color("1c4fa0")).box(Vector3(.95,.46,.56),Vector3(0,.33,0)).c(Color("e9e6dd")).box(Vector3(1.0,.05,.61),Vector3(0,.58,0)).c(Color("cfe6ee")).box(Vector3(.86,.03,.48),Vector3(0,.605,0)); var C=[Color("e8701a"),Color("3b1a10"),Color("3f9a3a"),Color("e8c81a")]
	for i in 15: var x=-.36+(i%5)*.18; var z=-.15+(i/5)*.15; var c:Color=C[(i*3+i/5)%4]; a.c(c).tube(Vector3(x,.58,z),Vector3(x+.01,.72,z),.032,.032,8).c(c.lightened(.2)).tube(Vector3(x+.01,.72,z),Vector3(x+.01,.79,z),.030,.012,8).c(Color("f7f3ea")).tube(Vector3(x+.01,.79,z),Vector3(x+.01,.81,z),.014,.014,6)
	for k in 2: a.c(Color("b3271a")).box(Vector3(.46,.26,.34),Vector3(.80,.14+k*.28,-.02)); a.c(Color("7a1a12")).box(Vector3(.40,.02,.28),Vector3(.80,.28+k*.28,-.02))
	a.node(g); board(g,Txt.p("ઠંડુ પાણી, ઠંડા પીણા","ठंडा पानी, ठंडे पेय"),Vector3(0,.34,.29),.0011)
static var bulbm:StandardMaterial3D
static func bulb(g:Node3D,p:Vector3):
	if bulbm==null: bulbm=StandardMaterial3D.new(); bulbm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; bulbm.albedo_color=Color(1,.92,.72)
	var m=MeshInstance3D.new(); var s=SphereMesh.new(); s.radius=.045; s.height=.09; s.radial_segments=8; s.rings=4; m.mesh=s; m.material_override=bulbm; m.position=p; m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(m)
static func market(w:World)->Array: # the corner with food, and those who sell and buy. Returns [place, facing, who] for people around it
	var g=Node3D.new(); w.add_child(g); cart(g,Vector3(-10.9,0,-11.9),.62); corn(g,Vector3(-12.75,0,-10.1),1.05); drinks(g,Vector3(-9.4,0,-12.6),.35)
	cart(g,Vector3(10.4,0,12.6),-2.25); corn(g,Vector3(8.35,0,13.9),PI-.25); drinks(g,Vector3(11.75,0,11.2),-1.75); return [
		[-11.45,-12.75,.62,"sell"],[-13.6,-10.55,1.05,"sell"],[-10.0,-10.75,-2.6,"cone"],[-10.75,-10.45,-2.75,"packet"],[-11.75,-9.0,-2.3,"popcorn"],[-9.0,-11.5,-2.6,"bottle"],
		[11.15,13.2,-2.25,"sell"],[8.55,14.75,PI-.25,"sell"],[9.35,11.7,.85,"cone"],[9.9,11.1,.75,"packet"],[8.1,12.6,.1,"popcorn"],[7.3,12.9,.45,"bottle"]]
