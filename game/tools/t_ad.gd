extends SceneTree
# the ad designer: every style and sign on one sheet, and the seven ways one picture gives way to the next
const A=preload("res://src/adart.gd"); var n:=0; var vp; var T:=[]
func _init(): root.size=Vector2i(1600,1180); root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
func _process(_d):
	n+=1
	if n==1:
		Txt.lang="gu"; var bg=ColorRect.new(); bg.color=Color(.2,.22,.24); bg.size=Vector2(1600,1180); root.add_child(bg); var L=[["શ્રી મોબાઇલ","રિપેર અને રિચાર્જ, ઉત્રાણ","20% છૂટ","98250 00000","phone"],["જય ભવાની ખમણ","ગરમ ગરમ, સવાર થી રાત","","98250 00000","food"],["ગણેશ ક્લાસીસ","ધોરણ 8 થી 12","ફ્રી ડેમો","","book"],["શિવ શક્તિ ઇલેક્ટ્રિક એન્ડ હાર્ડવેર","","","","tool"]]
		for i in 4:
			for j in 4:
				var d={"name":L[j][0],"gu":L[j][1],"line":L[j][1],"off":L[j][2],"ph":L[j][3],"ic":L[j][4],"st":A.STYLES[i][0],"c1":A.PAIRS[(i*4+j)%8][0],"c2":A.PAIRS[(i*4+j)%8][1],"real":true}
				var c=A.new(); c.a=d; c.size=Vector2(390,195); c.position=Vector2(5+j*399,5+i*292); root.add_child(c); var e=A.new(); e.a=d; e.kind=1; e.size=Vector2(276,69); e.position=Vector2(5+j*399,204+i*292); root.add_child(e); var g=A.new(); g.a=d; g.kind=2; g.size=Vector2(110,73); g.position=Vector2(285+j*399,204+i*292); root.add_child(g)
	if n==5: root.get_texture().get_image().save_png("/home/claude/g/s_ad0.png")
	if n==6:
		for c in root.get_children(): c.queue_free()
	if n==8:
		var im=Image.load_from_file("/home/claude/g/s_ad0.png"); for q in [Rect2i(5,5,390,195),Rect2i(404,297,390,195)]: T.append(ImageTexture.create_from_image(im.get_region(q)))
		var W=Control.new(); root.add_child(W); W.draw.connect(func():
			for y in 7:
				for x in 5: A.swap(W,Rect2(10+x*316,10+y*166,306,153),T[0],T[1],[.08,.3,.5,.75,.95][x],y))
	if n==12: root.get_texture().get_image().save_png("/home/claude/g/s_ad1.png")
	if n==13:
		for c in root.get_children(): c.queue_free()
		var bg=ColorRect.new(); bg.color=Color("0e7c86"); bg.size=Vector2(1600,1180); root.add_child(bg); var W=Control.new(); root.add_child(W); W.draw.connect(func():
			for i in A.SIGNS.size()+1: var k="call" if i==A.SIGNS.size() else A.SIGNS[i][0]; W.draw_circle(Vector2(100+(i%6)*200,110+(i/6)*200),90,Color("f5a524")); A.mark(W,k,Vector2(100+(i%6)*200,110+(i/6)*200),56,Color("10202a"),Color("f5a524")))
	if n==17: root.get_texture().get_image().save_png("/home/claude/g/s_ad2.png"); quit()
