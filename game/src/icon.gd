class_name Icon
# Small hand-drawn pictures for the menu cards
static func draw(c:CanvasItem,k:String,p:Vector2,r:float,a:=Color("f5a524"),w:=Color("f7f3ea")):
	var t=r*.13
	var L=func(q:Array,col:Color,cl:=false):
		var v=PackedVector2Array()
		for x in q: v.append(p+x*r)
		if cl: v.append(v[0])
		c.draw_polyline(v,col,t,true)
	var F=func(q:Array,col:Color):
		var v=PackedVector2Array()
		for x in q: v.append(p+x*r)
		c.draw_colored_polygon(v,col)
	match k:
		"ball": c.draw_circle(p,r*.95,w); c.draw_arc(p,r*.95,0,TAU,36,a,t,true); c.draw_arc(p+Vector2(r*.9,r*.35),r*.9,PI*.62,PI*1.30,18,a,t,true); c.draw_arc(p+Vector2(-r*.75,r*.7),r*.9,-PI*.72,-PI*.03,18,a,t,true); c.draw_arc(p+Vector2(-r*.17,-r),r*.9,PI*.04,PI*.72,18,a,t,true)
		"star": c.draw_colored_polygon(Style.star(p,r*1.05,5,.45),a)
		"two":
			for s in [-1,1]: c.draw_circle(p+Vector2(s*.45,-.5)*r,r*.30,a if s<0 else w); c.draw_colored_polygon(PackedVector2Array([p+Vector2(s*.45-.42,.85)*r,p+Vector2(s*.45-.34,-.05)*r,p+Vector2(s*.45+.34,-.05)*r,p+Vector2(s*.45+.42,.85)*r]),a if s<0 else w)
		"clock": c.draw_arc(p,r*.92,0,TAU,40,w,t*1.3,true); L.call([Vector2(0,-.6),Vector2(0,0),Vector2(.42,.25)],a)
		"up": F.call([Vector2(0,-1),Vector2(.85,-.05),Vector2(.35,-.05),Vector2(.35,.95),Vector2(-.35,.95),Vector2(-.35,-.05),Vector2(-.85,-.05)],a)
		"mix":
			for i in 3: var y=-.62+i*.62; L.call([Vector2(-.95,y),Vector2(.95,y)],w); c.draw_circle(p+Vector2([-.35,.45,-.05][i],y)*r,r*.24,a)
		"cup","trophy": F.call([Vector2(-.62,-.9),Vector2(.62,-.9),Vector2(.5,.05),Vector2(.2,.35),Vector2(-.2,.35),Vector2(-.5,.05)],a); L.call([Vector2(-.6,-.7),Vector2(-1,-.6),Vector2(-.85,-.1),Vector2(-.45,0)],a); L.call([Vector2(.6,-.7),Vector2(1,-.6),Vector2(.85,-.1),Vector2(.45,0)],a); F.call([Vector2(-.12,.3),Vector2(.12,.3),Vector2(.14,.7),Vector2(-.14,.7)],a); F.call([Vector2(-.5,.68),Vector2(.5,.68),Vector2(.56,.95),Vector2(-.56,.95)],w)
		"table":
			for i in 4: L.call([Vector2(-.95,-.75+i*.5),Vector2(.95,-.75+i*.5)],a if i==0 else w)
			L.call([Vector2(-.35,-.75),Vector2(-.35,.75)],w)
		"target": c.draw_arc(p,r*.95,0,TAU,40,w,t,true); c.draw_arc(p,r*.58,0,TAU,32,w,t,true); c.draw_circle(p,r*.24,a)
		"swap": L.call([Vector2(-.8,-.35),Vector2(.8,-.35),Vector2(.4,-.75)],a); L.call([Vector2(.8,.35),Vector2(-.8,.35),Vector2(-.4,.75)],w)
		"eye":
			c.draw_arc(p+Vector2(0,r*.62),r*1.12,-PI*.82,-PI*.18,24,w,t,true); c.draw_arc(p-Vector2(0,r*.62),r*1.12,PI*.18,PI*.82,24,w,t,true); c.draw_circle(p,r*.32,a)
		"room":
			c.draw_circle(p+Vector2(0,.7)*r,r*.17,a)
			for i in 3: c.draw_arc(p+Vector2(0,.7)*r,r*(.55+i*.42),-PI*.78,-PI*.22,20,a if i==0 else w,t,true)
		"wall":
			for i in 3:
				for j in 3: var x=-.95+j*.65-(.32 if i%2==1 else 0.0); var q0=clampf(x,-.95,.95); var q1=clampf(x+.58,-.95,.95); if q1>q0: c.draw_rect(Rect2(p+Vector2(q0,-.8+i*.55)*r,Vector2(q1-q0,.46)*r),a if (i+j)%2==0 else w)
		"bolt": F.call([Vector2(.2,-1.05),Vector2(-.62,.15),Vector2(-.05,.15),Vector2(-.28,1.05),Vector2(.62,-.22),Vector2(.08,-.22)],a)
		"hands": L.call([Vector2(-.9,.7),Vector2(0,-.1),Vector2(.9,.7)],w); c.draw_circle(p+Vector2(0,-.6)*r,r*.34,a)
		"book": L.call([Vector2(0,-.6),Vector2(-.95,-.75),Vector2(-.95,.65),Vector2(0,.8),Vector2(.95,.65),Vector2(.95,-.75),Vector2(0,-.6),Vector2(0,.8)],w); L.call([Vector2(.3,-.25),Vector2(.7,-.32)],a); L.call([Vector2(.3,.1),Vector2(.7,.03)],a)
		"shirt": F.call([Vector2(-.45,-.85),Vector2(-.2,-.7),Vector2(.2,-.7),Vector2(.45,-.85),Vector2(1,-.4),Vector2(.72,.05),Vector2(.5,-.1),Vector2(.5,.9),Vector2(-.5,.9),Vector2(-.5,-.1),Vector2(-.72,.05),Vector2(-1,-.4)],a)
		"gift": F.call([Vector2(-.8,-.25),Vector2(.8,-.25),Vector2(.8,.9),Vector2(-.8,.9)],w); F.call([Vector2(-.95,-.55),Vector2(.95,-.55),Vector2(.95,-.2),Vector2(-.95,-.2)],a); F.call([Vector2(-.13,-.55),Vector2(.13,-.55),Vector2(.13,.9),Vector2(-.13,.9)],a); c.draw_arc(p+Vector2(-.3,-.75)*r,r*.24,0,TAU,16,a,t,true); c.draw_arc(p+Vector2(.3,-.75)*r,r*.24,0,TAU,16,a,t,true)
		"gear":
			for i in 8: var d=Vector2.from_angle(TAU*i/8); c.draw_line(p+d*r*.6,p+d*r*1.0,w,t*2.2,true)
			c.draw_circle(p,r*.72,w); c.draw_circle(p,r*.30,Color("0d1b26"))
		"photo": F.call([Vector2(-1,-.5),Vector2(-.45,-.5),Vector2(-.25,-.8),Vector2(.25,-.8),Vector2(.45,-.5),Vector2(1,-.5),Vector2(1,.75),Vector2(-1,.75)],w); c.draw_circle(p+Vector2(0,.12)*r,r*.42,a)
		"play": F.call([Vector2(-.55,-.85),Vector2(.9,0),Vector2(-.55,.85)],a)
		"horn": F.call([Vector2(-.95,-.3),Vector2(-.5,-.3),Vector2(.1,-.8),Vector2(.1,.8),Vector2(-.5,.3),Vector2(-.95,.3)],a); c.draw_arc(p+Vector2(.12,0)*r,r*.42,-PI*.32,PI*.32,14,w,t,true); c.draw_arc(p+Vector2(.12,0)*r,r*.78,-PI*.32,PI*.32,18,w,t,true)
		"mask": c.draw_circle(p,r*.92,a); c.draw_circle(p+Vector2(-.33,-.2)*r,r*.13,Color("0d1b26")); c.draw_circle(p+Vector2(.33,-.2)*r,r*.13,Color("0d1b26")); c.draw_arc(p+Vector2(0,.05)*r,r*.5,PI*.12,PI*.88,16,Color("0d1b26"),t*1.1,true)
		"phone": F.call([Vector2(-.55,-1),Vector2(.55,-1),Vector2(.55,1),Vector2(-.55,1)],w); F.call([Vector2(-.42,-.76),Vector2(.42,-.76),Vector2(.42,.62),Vector2(-.42,.62)],Color("0d1b26")); c.draw_circle(p+Vector2(0,.81)*r,r*.10,a)
		"pad": F.call([Vector2(-.95,-.45),Vector2(.95,-.45),Vector2(1.05,.6),Vector2(.55,.6),Vector2(.3,.2),Vector2(-.3,.2),Vector2(-.55,.6),Vector2(-1.05,.6)],w); L.call([Vector2(-.75,-.1),Vector2(-.25,-.1)],a); L.call([Vector2(-.5,-.33),Vector2(-.5,.13)],a); c.draw_circle(p+Vector2(.5,-.1)*r,r*.17,a)
		"lock": c.draw_arc(p+Vector2(0,-.25)*r,r*.42,-PI,0,16,w,t,true); F.call([Vector2(-.62,-.2),Vector2(.62,-.2),Vector2(.62,.8),Vector2(-.62,.8)],w)
