extends SceneTree
# where each head ends at the neck, by direction (rest pose, metres)
func _init():
	var show=func(n:String,ymin:float,ymax:float,low:bool):
		var m:Mesh=load("res://res/%s.res"%n); var o=[]
		var B=[]; for i in 12: B.append([9.0 if low else -9.0,0.0,0.0,0.0])
		for s in m.get_surface_count():
			var a=m.surface_get_arrays(s); var V=a[Mesh.ARRAY_VERTEX]
			for v in V:
				if v.y<ymin or v.y>ymax: continue
				var c=Vector2(v.x,v.z+0.02); var k=int(fposmod(atan2(c.x,c.y),TAU)/TAU*12)%12
				if low and v.y<B[k][0] or not low and v.y>B[k][0]: B[k]=[v.y,c.length(),v.x,v.z]
		for b in B: o.append("%.3f/%.3f"%[b[0],b[1]])
		print("%-5s "%n," ".join(o))
	print("angle 0 = front (+z), 30 degree steps; y / radius of the lowest point")
	for i in 24: if ResourceLoader.exists("res://res/h%d.res"%i): show.call("h%d"%i,1.3,1.75,true)
	show.call("neck",1.3,1.75,true); show.call("neck",1.3,1.75,false); show.call("b0",1.30,1.60,false); show.call("b1",1.30,1.60,false)
	quit()
