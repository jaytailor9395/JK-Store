extends SceneTree
# every head on both shirts, from behind, from the side and looking round. args: prefix
var fr:=0; var A:=[]; var c:Camera3D; var k:=0
func _init():
	root.size=Vector2i(1600,900); Txt.lang="gu"; var e=WorldEnvironment.new(); e.environment=Environment.new(); e.environment.background_mode=Environment.BG_COLOR; e.environment.background_color=Color(.45,.55,.62); e.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color=Color(.8,.8,.85); e.environment.ambient_light_energy=.6; root.add_child(e); var l=DirectionalLight3D.new(); root.add_child(l); l.look_at_from_position(Vector3(3,5,4),Vector3.ZERO); c=Camera3D.new(); root.add_child(c); c.fov=30
func _process(_d):
	fr+=1
	if fr==2:
		for i in 22: var a=Athlete.new(); root.add_child(a); a.setup("b0" if i<14 or i>20 else "b1",i,GD.kit(GD.TEAMS[(i)%10].c),"7","X",1.0,{}); a.position=Vector3((i%11)*.62-3.1,0,-(i/11)*1.6); a.ap.play(["idle","ready"][i%2]); a.rotation.y=PI; A.append(a)
	if fr<8: return
	var v=k/2; if k%2==0:
		if v>=4: quit(); return
		c.look_at_from_position([Vector3(0,2.6,5.6),Vector3(0,2.3,5.6),Vector3(0,2.3,5.6),Vector3(0,1.9,5.6)][v],Vector3(0,1.45,-.8))
		for a in A: a.rotation.y=[PI,PI-.9,PI,PI*.5][v]; if v==2: a.ik.look=a.position+Vector3(-3,3.2,-2.0); a.ik.look_w=1.0
	k+=1
	if k%2==0:
		if wait<12: wait+=1; k-=1; return
		wait=0; root.get_texture().get_image().save_png("/home/claude/g/s_nk%d.png"%v)
var wait:=0
