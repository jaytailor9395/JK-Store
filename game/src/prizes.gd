class_name Prizes
# The prize table: a cup, two small ones, gift boxes
static func build(par:Node3D,p:Vector3,ry:float):
	var g=Node3D.new(); par.add_child(g); g.position=p; g.rotation.y=ry; var a=Prop.new(); a.c(Color("0b3f46")).box(Vector3(2.0,.74,.72),Vector3(0,.37,0)).c(Color("f5a524")).box(Vector3(2.02,.05,.74),Vector3(0,.72,0)).box(Vector3(2.02,.03,.74),Vector3(0,.05,0)).c(Color("f7f3ea")).box(Vector3(2.08,.03,.80),Vector3(0,.76,0))
	for q in [[.62,.0,.30,"c8321a","fff4dc"],[.86,.18,.20,"1f5fbf","f5a524"],[-.80,.05,.26,"5a2a82","ffd34d"],[-.55,.22,.17,"1f8a4c","fff4dc"]]:
		var s=float(q[2]); var o=Vector3(q[0],.775+s*.5,q[1]); a.c(Color(q[3])).box(Vector3(s,s,s),o).c(Color(q[4])).box(Vector3(s*1.02,s*1.02,s*.18),o).box(Vector3(s*.18,s*1.02,s*1.02),o).box(Vector3(s*.42,s*.12,s*.14),o+Vector3(0,s*.56,0))
	a.node(g,Vector3.ZERO,0.0,true); var gold=StandardMaterial3D.new(); gold.albedo_color=Color("f2b531"); gold.metallic=.85; gold.roughness=.24; var sil=gold.duplicate(); sil.albedo_color=Color("d5dbe0"); var br=gold.duplicate(); br.albedo_color=Color("c98048")
	for k in [[0.0,.0,1.0,gold],[-.24,.18,.52,sil],[.27,.20,.46,br]]: cup(g,Vector3(k[0],.775,k[1]),k[2],k[3])
	var l=Label3D.new(); l.text="JK"; l.font=UiFont.f(800); l.font_size=150; l.pixel_size=.0021; l.modulate=Color("f5a524"); l.position=Vector3(0,.40,.365); g.add_child(l)
static func cup(par:Node3D,p:Vector3,s:float,m:Material):
	var P=[[.0,.0],[.13,.0],[.13,.05],[.10,.07],[.035,.10],[.028,.20],[.05,.25],[.12,.33],[.165,.46],[.18,.60],[.172,.60],[.15,.46],[.10,.35],[.0,.30]]; var st=SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0); var n=28
	for i in P.size()-1:
		for j in n:
			var a=TAU*j/n; var b=TAU*(j+1)/n; var q=func(k,x): return Vector3(cos(x)*P[k][0],P[k][1],sin(x)*P[k][0])*s
			for v in [q.call(i,a),q.call(i+1,a),q.call(i+1,b),q.call(i,a),q.call(i+1,b),q.call(i,b)]: st.add_vertex(v)
	for sd in [-1.0,1.0]: # handles
		for i in 10:
			var a0=-PI*.45+PI*.95*i/10.0; var a1=-PI*.45+PI*.95*(i+1)/10.0; var c=Vector3(.155*sd,.45,0); var u=c+Vector3(cos(a0)*.085*sd,sin(a0)*.10,0); var w=c+Vector3(cos(a1)*.085*sd,sin(a1)*.10,0)
			for z in [[-.012,.012]]:
				for v in [u+Vector3(0,0,z[0]),w+Vector3(0,0,z[0]),w+Vector3(0,0,z[1]),u+Vector3(0,0,z[0]),w+Vector3(0,0,z[1]),u+Vector3(0,0,z[1])]: st.add_vertex(v*s)
	st.generate_normals(); var i=MeshInstance3D.new(); i.mesh=st.commit(); var mm=m.duplicate(); mm.cull_mode=BaseMaterial3D.CULL_DISABLED; i.material_override=mm; i.position=p; par.add_child(i)
