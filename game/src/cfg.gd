class_name Cfg
static var d:={"lang":"gu","gfx":0,"fps":0,"repv":0,"brd":1,"lib":true,"swe":true,"hr":18.0,"rainy":1,"down":0,"cam":1,"snd":true,"mus":true,"rep":true,"slow":true,"vib":true,"one":false,"me":0,"line":[2,3,1,0,4,5],"opp":-1,"lev":0,"len":0,"best":0,"pts":15,"wx":0,"rcam":0,"sens":1,"joy":true,"b2":true,"ring":true,"hints":true,"swap":false,"bsz":1,"tut":0,"votes":{},"s_ball":0,"s_kit":0,"s_court":0,"s_net":0,"s_light":0,"s_trail":0,"ckit":["0e7c86","16283c","f5a524","ffffff"],"cb":false,"emb":{"sh":0,"sy":0,"c1":"0e7c86","c2":"f5a524","tx":"GP"},"looks":{},"coach":0,"mini":false,"windk":true,"drs":true,"sta":true,"stab":true,"realwx":true,"gp2":[],"note":true,"askn":false,"nick":"","tips":true,"spk":0,"comm":true,"commv":1,"hist":[],"P":{},"mix":{},"mixes":[],"me_id":"","bday":"","club":"ગોવિંદ પાર્ક","time":0,"seen":{},"wins":0,"played":0,"soc":{},"key":"","uid":"","ver":0,"pat":0,"vst":-1,"cwho":0,"umpv":true,"subt":true,"masti":1,"medi":true,"wall":true,"ledlive":true,"msgs":[],"savehl":true,"feel":true,"paani":true,"camb":true,"recq":1,"recon":false}
static func load_():
	var f=FileAccess.open("user://jkvb.json",FileAccess.READ)
	if f:
		var j=JSON.parse_string(f.get_as_text())
		if j is Dictionary:
			for k in j: d[k]=j[k]
	if int(d.gfx)<0: d.gfx=0 # the old "automatic"
	if int(d.get("g8",0))==0: d["g8"]=1; d.gfx=0; d.down=0 # 0.8: everybody starts light and smooth
	var l=[]
	for x in d.line: l.append(int(x))
	d.line=l; Txt.lang=d.lang
static func save():
	var f=FileAccess.open("user://jkvb.json",FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))
