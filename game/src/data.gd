class_name GD
# Teams, players, kits
const ROLES=["S","OH","MB","OP","OH","MB"]
# name, shirt number (exactly as given), face, height, role, attributes spd jmp pw rec st blk srv
const HOME=[
	["JAY","26",0,1.055,"OP",.74,.86,.90,.68,.62,.80,.88],["Dhruv","45",1,1.02,"MB",.60,.80,.74,.52,.50,.86,.55],["Parth","18",2,1.0,"S",.80,.62,.52,.72,.90,.60,.66],["Mohit","01",3,1.01,"OH",.74,.74,.78,.76,.58,.62,.70],
	["Asli","07",4,0.99,"OH",.82,.76,.74,.80,.60,.58,.72],["Meet","03",5,1.03,"MB",.62,.82,.76,.50,.48,.82,.58],["Harshil","05",6,0.98,"OH",.80,.68,.66,.84,.62,.52,.60],["Sunny","05",7,1.0,"OP",.68,.76,.84,.58,.56,.68,.80],
	["Neel","11",8,0.97,"S",.86,.58,.50,.78,.86,.50,.62],["Ankit","15",9,1.02,"MB",.64,.78,.72,.56,.50,.80,.56],["Hiren","13",10,1.01,"OP",.66,.74,.82,.60,.55,.70,.74],["Krish","15",11,0.98,"OH",.84,.70,.68,.82,.62,.54,.64],
	["Montu","2",12,0.99,"S",.76,.60,.56,.74,.82,.56,.68],["Pratik","22",13,1.03,"MB",.60,.80,.80,.52,.48,.84,.60]]
const TEAMS=[ # key, kit colours, body
	{"k":"amroli","c":["C8321A","26324A","ffffff","ffffff"]},{"k":"motavarachha","c":["2b3f9e","f2c12e","ffffff","ffffff"]},{"k":"katargam","c":["e27a16","1d1d22","ffffff","ffffff"]},{"k":"adajan","c":["5a2a82","f0f0f0","f0b429","ffffff"]},{"k":"rander","c":["1f8a4c","f4f4f0","f2c21b","ffffff"]},{"k":"dabholi","c":["20242c","c8321a","ffffff","ffffff"]},
	{"k":"sunrise","c":["f08a1d","5a1d0a","ffe08a","ffffff"]},{"k":"kiritnagar","c":["2f6db0","ffffff","0d1b36","ffffff"]},{"k":"devikrupa","c":["b01e4a","f2d9a0","ffffff","ffffff"]},{"k":"kosad","c":["3d7a2a","1a2a12","ffffff","ffffff"]}]
const ONAMES=["Vicky","Raju","Bhavin","Kano","Jigo","Chintan","Lalo","Darshan","Mitul","Tejas","Bharat","Sagar","Kalpesh","Nikul"]
static func kit(c:Array)->Array: return [Color(c[0]),Color(c[1]),Color(c[2]),Color(c[3])]
static func home_kit()->Array: return Style.home_kit()
static func ply(i:int,role:String)->Dictionary:
	var p=HOME[i]; var d={"name":p[0],"num":p[1],"head":p[2],"h":p[3],"role":role,"spd":p[5],"jmp":p[6],"pw":p[7],"rec":p[8],"st":p[9],"blk":p[10],"srv":p[11],"body":"b0"}; var L=Cfg.d.looks.get(str(i),{}); d["look"]=L; d["h"]=float(L.get("h",p[3])); d["num"]=str(L.get("num",p[1])); d["nm"]=str(L.get("nm",p[0])); d["cele"]=L.get("cele",["pointname","fist","cheer1","garba","flex","cheer3","plane","dance1","thumb","salute","arrow","cheer1","namaste","fist"][i%14]); d["idx"]=i
	if role!=p[4]: # out of position costs a little
		for k in ["pw","rec","st","blk"]: d[k]*=0.9
	return d
static func home_team(line:Array)->Array:
	var o=[]
	for i in line.size(): o.append(ply(line[i],ROLES[i]))
	return o
static func bench(line:Array)->Array: # everybody who is not on court
	var o=[]
	for i in HOME.size():
		if not i in line: var d=ply(i,HOME[i][4]); d["sta"]=1.0; d["stats"]={"kill":0,"block":0,"ace":0,"dig":0,"set":0,"err":0}; o.append(d)
	return o
static func libero(out:Array,_tm:int)->Dictionary: # the best receiver among those who are not in the six
	var b=-1
	for i in HOME.size():
		if not i in out and HOME[i][4]!="MB" and (b<0 or HOME[i][8]>HOME[b][8]): b=i
	if b<0: return {}
	var d=ply(b,HOME[b][4]); d["role"]="L"; d["rec"]=minf(.98,d.rec+.08); d["sta"]=1.0; d["stats"]={"kill":0,"block":0,"ace":0,"dig":0,"set":0,"err":0}; return d
static func away_lib(lv:float,team:Array)->Dictionary:
	var hd=[14,15,16,17,18,19,20].filter(func(h): return not team.any(func(q): return q.head==h)); var nm=ONAMES.filter(func(n): return not team.any(func(q): return q.name==n)); var no=1+randi()%28
	while team.any(func(q): return q.num==str(no)): no=1+randi()%28
	var b=.42+lv*.4; var d={"name":nm[randi()%nm.size()],"num":str(no),"head":hd[randi()%hd.size()],"role":"L","body":"b1","h":.97,"sta":1.0,"stats":{"kill":0,"block":0,"ace":0,"dig":0,"set":0,"err":0}}
	for k in ["spd","jmp","pw","rec","st","blk","srv"]: d[k]=clampf(b+randf_range(-.10,.12),.3,.95)
	d.rec=minf(.97,b+.26); d.spd=minf(.95,b+.18); return d
static func team_i(k:String)->int:
	for i in TEAMS.size():
		if TEAMS[i].k==k: return i
	return 0
static func away_team(lv:float,sd:int)->Array:
	var r=RandomNumberGenerator.new(); r.seed=sd; var o=[]; var hd=[14,15,16,17,18,19,20]; var nm=ONAMES.duplicate(); var used=[]
	for i in 6:
		var h=hd.pop_at(r.randi()%hd.size()); var n=str(r.randi_range(1,28))
		while n in used: n=str(r.randi_range(1,28))
		used.append(n); var b=0.42+lv*0.4; var d={"name":nm.pop_at(r.randi()%nm.size()),"num":n,"head":h,"role":ROLES[i],"body":"b1","h":r.randf_range(.98,1.04)}
		for k in ["spd","jmp","pw","rec","st","blk","srv"]: d[k]=clampf(b+r.randf_range(-.14,.16),0.3,0.95)
		if ROLES[i]=="S": d.st=clampf(b+.25,0,.95)
		if ROLES[i]=="MB": d.blk=clampf(b+.2,0,.95); d.h=1.04
		o.append(d)
	return o
static func best_line()->Array: return [2,3,1,0,4,5]

static func rate(st:Dictionary,won:bool)->float: # out of 10
	return clampf(5.6+st.kill*.34+st.block*.48+st.ace*.55+st.dig*.20+st.set*.045-st.err*.32+(.4 if won else -.1),3.0,10.0)
