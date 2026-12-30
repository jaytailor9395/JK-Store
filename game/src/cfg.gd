class_name Cfg
static var d:={"lang":"gu","gfx":-1,"down":0,"cam":1,"snd":true,"mus":true,"rep":true,"slow":true,"vib":true,"one":false,"me":0,"line":[2,3,1,0,4,5],"opp":-1,"lev":0,"len":0,"best":1,"pts":15,"wx":0,"rcam":0,"sens":1,"joy":true,"b2":true,"ring":true,"hints":true,"swap":false,"bsz":1,"tut":0,"votes":{},"time":0,"seen":{},"wins":0,"played":0}
static func load_():
	var f=FileAccess.open("user://jkvb.json",FileAccess.READ)
	if f:
		var j=JSON.parse_string(f.get_as_text())
		if j is Dictionary:
			for k in j: d[k]=j[k]
	var l=[]
	for x in d.line: l.append(int(x))
	d.line=l; Txt.lang=d.lang
static func save():
	var f=FileAccess.open("user://jkvb.json",FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))
