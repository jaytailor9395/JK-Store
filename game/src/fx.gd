class_name Fx extends Node3D
# Light in the air: the flash where a hand meets the ball, the ring where the ball lands, the mark on a fault, drops where the ground is wet
var P:=[]; var pi:=0; var wet:=0.0; static var texs:={}; var spl:=[]; var si:=0
static func tx(k:String)->Texture2D: # drawn once
	if texs.has(k): return texs[k]
	var n=128; var im=Image.create(n,n,true,Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var v=Vector2(x-n*.5+.5,y-n*.5+.5)/(n*.5); var r=v.length(); var a=0.0; var an=v.angle()
			match k:
				"flash": a=pow(clampf(1.0-r,0,1),2.6)+pow(clampf(1.0-r,0,1),1.2)*pow(absf(cos(an*4.0+.4)),18.0)*.9
				"ring": a=smoothstep(.10,.0,absf(r-.84))+smoothstep(.84,.2,r)*.16
			im.set_pixel(x,y,Color(1,1,1,clampf(a,0,1) if r<1.0 else 0.0))
	im.generate_mipmaps(); texs[k]=ImageTexture.create_from_image(im); return texs[k]
func _ready():
	for i in 8:
		var m=MeshInstance3D.new(); var q=QuadMesh.new(); q.size=Vector2.ONE; m.mesh=q; var s=StandardMaterial3D.new(); s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; s.disable_fog=true; s.cull_mode=BaseMaterial3D.CULL_DISABLED; m.material_override=s; m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible=false; add_child(m); P.append({"n":m,"m":s,"t":9.0,"d":1.0,"a":0.0,"b":1.0,"c":Color.WHITE})
func put(k:String,p:Vector3,c:Color,a:float,b:float,d:float,flat:=false):
	var q=P[pi]; pi=(pi+1)%P.size(); q.t=0.0; q.d=d; q.a=a; q.b=b; q.c=c; q.m.albedo_texture=tx(k); q.m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD if k=="flash" else BaseMaterial3D.BLEND_MODE_MIX; q.m.billboard_mode=BaseMaterial3D.BILLBOARD_DISABLED if flat else BaseMaterial3D.BILLBOARD_ENABLED; q.m.billboard_keep_scale=true; q.n.position=p; q.n.rotation=Vector3(-PI/2,0,0) if flat else Vector3.ZERO; q.n.visible=true; q.n.scale=Vector3.ONE*maxf(a,.01); q.m.albedo_color=c
func hit(p:Vector3,k:String,v:float): # hand on ball
	var s=clampf((v-9.0)/11.0,.15,1.0); put("flash",p,Color(1,.90,.62,.9*s) if k!="block" else Color(.72,.90,1,.95),.25,.7+1.1*s,.20); if v>15.0: put("ring",p,Color(1,1,1,.55*s),.2,1.5*s+.6,.26)
func land(p:Vector3,v:float,c:Color): put("ring",Vector3(p.x,.035,p.z),Color(c,.85),.25,1.0+v*.07,.45,true); if v>13.0: put("ring",Vector3(p.x,.038,p.z),Color(1,1,1,.5),.1,.6+v*.05,.30,true)
func fault(p:Vector3): for i in 2: put("ring",p,Color(1,.25,.15,.95),.2,.8+.5*i,1.1+i*.35)
func splash(p:Vector3,k:float): # a foot or the ball in a puddle
	if spl.is_empty():
		for i in 6: var x=CPUParticles3D.new(); x.emitting=false; x.one_shot=true; x.amount=16; x.lifetime=.42; x.explosiveness=1.0; x.direction=Vector3.UP; x.spread=62; x.gravity=Vector3(0,-9.8,0); x.initial_velocity_min=.8; x.initial_velocity_max=2.4; var q=QuadMesh.new(); q.size=Vector2(.018,.05); x.mesh=q; var m=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color=Color(.78,.76,.72,.75); m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y; q.material=m; x.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x); spl.append(x)
	var x=spl[si]; si=(si+1)%spl.size(); x.position=Vector3(p.x,.03,p.z); x.scale=Vector3.ONE*lerpf(.7,1.7,k); x.restart(); put("ring",Vector3(p.x,.03,p.z),Color(.85,.88,.92,.35),.1,.5+k*.8,.5,true)
func _process(dt:float):
	for q in P:
		if not q.n.visible: continue
		q.t+=dt; var u=q.t/q.d
		if u>=1.0: q.n.visible=false; continue
		q.n.scale=Vector3.ONE*lerpf(q.a,q.b,1.0-pow(1.0-u,2.5)); q.m.albedo_color=Color(q.c,q.c.a*(1.0-u*u))
