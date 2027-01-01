extends "res://tools/apptest.gd"
# which sponsor is on which place, counted for many lists, and a picture of each place. env LG, LIST (json file)
var k:=0; var w:=0; var tour; var bad:=0
func _init(): super(); limit=99999; seed(5)
func ok(a,b,t): if str(a)!=str(b): bad+=1; print("BAD ",t,": ",a," wanted ",b)
func sp(n:String,at=null)->Dictionary: 
	var d={"name":n,"c1":"0e7c86","c2":"f5a524","line":n}
	if at!=null: d.at=at
	return d
func logic():
	var A=m.ads; var keep=A.info
	A.take({"list":[]}); ok(A.list.size(),4,"own"); ok(A.share("wall",6),[[],[],[],[],[],[]],"nobody"); ok(A.rows[A.row([])][0].size(),8,"own row")
	A.take({"list":[sp("A")]}); ok(A.share("wall",3),[[0],[0],[0]],"all"); ok(A.rows[A.row([0])][0],PackedInt32Array([0,0,0,1,0,0,0,2]),"one"); ok(A.who("gate"),[0],"gate all")
	A.take({"list":[sp("A",["gate","wall:2"]),sp("B",["wall:3","ring"]),sp("C",[])]})
	var s=A.share("wall",6); var c=[0,0,0]
	for o in s: for x in o: c[x]+=1
	ok(c,[2,3,0],"quota"); ok(s.filter(func(o): return o.size()>1).size(),0,"nobody shares while boards are free"); ok(A.who("gate"),[0],"gate"); ok(A.who("ring"),[1],"ring"); ok(A.who("ump"),[],"ump"); ok(A.main_(),{},"start empty"); ok(A.of("result"),[],"result")
	for r in A.rows: for x in r[0]: if x<0 or x>=A.list.size(): ok(x,"in the list","row")
	A.take({"list":[sp("A",["wall:9"]),sp("B",["wall:0"]),sp("C",["wall:x"]),sp("D",["nowhere"]),sp("E"),sp("F",["hand:1"]),sp("G")]}); ok(A.real.size(),6,"six"); ok(A.list.size(),7,"own one at the end"); s=A.share("wall",6); ok(s.size(),6,"n")
	for o in s: ok(o.size()>=2,true,"E and A everywhere")
	A.take({"list":[sp("A","gate"),sp("B",{"x":1})]}); ok(A.who("gate"),[0,1],"a wrong at counts as none")
	var R=RandomNumberGenerator.new(); R.seed=3
	for t in 400:
		var L=[]
		for i in R.randi_range(0,6):
			var at=[]; L.append(sp("S%d"%i,null if R.randf()<.2 else at))
			for q in A.WHERE:
				if R.randf()<.5: at.append(q if R.randf()<.5 else q+":%d"%R.randi_range(1,7))
		A.take({"list":L})
		for q in [["wall",6],["ring",15],["ring",11],["floor",4],["led",3],["gate",2]]:
			s=A.share(q[0],q[1]); var n=[]; n.resize(A.real.size()); n.fill(0)
			for o in s: for x in o: n[x]+=1
			for i in n.size(): if n[i]!=A.has(A.real[i],q[0],q[1]): ok(n[i],A.has(A.real[i],q[0],q[1]),"share "+str(q))
			for o in s: for x in A.rows[A.row(o)][0]: if x<0 or x>=A.list.size() or x<A.real.size() and o.size()>0 and not o.has(x) or o.is_empty() and x<A.real.size(): ok(x,o,"stranger on a board")
	A.take(keep); print("logic: ",bad," bad")
func run():
	if m.state=="load" or m.ads==null: return
	if w>0: w-=1; return
	match st:
		0:
			Cfg.d.lang=OS.get_environment("LG") if OS.has_environment("LG") else "gu"; Txt.lang=Cfg.d.lang
			if fr<400 and not m.has_meta("lit"): m.set_meta("lit",1); Cfg.d.time=3; m.world.apply_time(16.8)
			if m.ads.art.is_empty(): return
			logic()
			if OS.has_environment("LIST"): m.ads.info=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("LIST")))
			m.ads.again(); st=1; w=90
		1: print("real ",m.ads.real.map(func(a): return a.name)," art ",m.ads.art.size()," rows ",m.ads.rows.map(func(r): return r[0])," led ",m.ads.led_r," brk ",m.ads.brk_r," count ",m.ads.count); tour=load("res://src/adtour.gd").open(m,m.pg.sponsors); tour.hold=true; st=7; w=6
		7: tour.i=k; tour.t=2.6; tour.move(); save("at_%02d"%k); k+=1; w=3; if k>=tour.S.size(): st=8
		8: tour.leave(); st=9; w=30
		9: print("done ",bad); quit()
