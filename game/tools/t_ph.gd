extends "res://tools/apptest.gd"
# one clean photo of each of the 12 places with the same ad everywhere, for the sponsor page on GitHub
var k:=0; var w:=0; var tour
func _init(): super(); limit=99999; seed(5); root.size=Vector2i(1280,720)
func run():
	if m.state=="load" or m.ads==null: return
	if w>0: w-=1; return
	match st:
		0:
			Cfg.d.lang="gu"; Txt.lang="gu"
			if fr<400 and not m.has_meta("lit"): m.set_meta("lit",1); Cfg.d.time=3; m.world.apply_time(16.8)
			if m.ads.art.is_empty(): return
			m.ads.info={"list":[{"name":"તમારી જાહેરાત","line":"અહીં દેખાશે","gu":"અહીં દેખાશે","c1":"c8321a","c2":"ffd34d","ic":"shop","st":"band","tr":"fade"}]}; m.ads.again(); st=1; w=90
		1: tour=load("res://src/adtour.gd").open(m,m.pg.sponsors); tour.hold=true; tour.clean=true; st=2; w=6
		2: tour.bar.visible=false; tour.i=k; tour.t=2.2; m.ads.tm=17.2; tour.move(); tour.queue_redraw(); st=3; w=8
		3: tour.t=2.2; m.ads.tm=17.2; save("ph_%02d"%k); k+=1; st=2; w=2; if k>=12: st=4
		4: quit()
