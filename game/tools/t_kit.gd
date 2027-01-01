extends "res://tools/apptest.gd"
# the walk past all places as a film to show a sponsor. PREV=1: one still of each place
var tour; var f:=0; var L:=[{"name":"તમારી દુકાન","line":"ઉત્રાણ, સુરત","off":"20% છૂટ","ph":"98XXX XXXXX","ic":"shop","st":"band","c1":"0e7c86","c2":"f5a524","tr":"flip"},{"name":"તમારી હોટલ","line":"નાસ્તો, ચા અને જમવાનું","ic":"food","st":"rays","c1":"b3261e","c2":"ffd34d","tr":"slide"},{"name":"તમારો ક્લાસ","line":"ધોરણ 1 થી 12","off":"ફ્રી ડેમો","ic":"book","st":"card","c1":"1849a9","c2":"ffc12e","tr":"open"}]
func _init(): super(); limit=1<<30; seed(3); root.disable_3d=true
func run():
	if m.state=="load" or m.ads==null or m.ads.art.is_empty(): return
	m.fps_t=0.0; m.fps_n=0; root.scaling_3d_scale=1.0
	match st:
		0:
			Cfg.d.lang="gu"; Txt.lang="gu"; Cfg.d.gfx=1; Cfg.d.time=3; m.world.apply_time(16.6)
			for a in L: a["gu"]=a.line
			st=1; f=0; m.ads.info={"list":L}; m.ads.again()
		1:
			f+=1
			if f>90: st=2; tour=load("res://src/adtour.gd").open(m,func(): pass); tour.per=3.2; tour.clean=true; f=0; m.sfx.music(true); print("MARK kit start %d"%fr); root.disable_3d=OS.has_environment("PREV")
		2:
			if tour.bar: tour.bar.visible=false
			var per=int(3.2*30)
			if OS.has_environment("PREV"): root.disable_3d=not (f%per>=per/2 and f%per<=per/2+4); if f%per==per/2+4: snap("kit%02d"%int(f/per))
			f+=1
			if f>=per*tour.S.size(): print("MARK kit end %d"%fr); quit()
