extends "res://tools/apptest.gd"
# the sponsor pages, every place of the walk and the cards in a match. Uses user://spon/list.json; nothing is fetched. env LG, GFX
var k:=0; var w:=0; var tour
func _init(): super(); limit=99999; seed(5)
func run():
	if m.state=="load" or m.ads==null: return
	m.ads.info=m.ads.info
	if w>0: w-=1; return
	match st:
		0:
			Cfg.d.lang=OS.get_environment("LG") if OS.has_environment("LG") else "gu"; Txt.lang=Cfg.d.lang
			if fr<400 and not m.has_meta("lit"): m.set_meta("lit",1); Cfg.d.time=3; m.world.apply_time(16.8)
			if m.ads.art.is_empty(): return
			st=1; w=20; print("ads ",m.ads.art.size()," real ",m.ads.real.size()," seq ",m.ads.seq," ways ",m.ads.ways," count ",m.ads.count)
		1: m.pg.sponsors(); st=2; w=12
		2: save("sp_page"); st=3; w=3
		3: m.pg.ad_make(); st=4; w=12
		4: save("sp_make"); st=5; w=3
		5: m.sfx.click(); var d=Cfg.d.adp; d.name="ગણેશ ક્લાસીસ"; d.line="ધોરણ 8 થી 12, ઉત્રાણ"; d.off="ફ્રી ડેમો"; d.ic="book"; d.st="rays"; d.c1="1849a9"; d.c2="ffc12e"; d.tr="wipe"; print("code ",m.pg.ad_code(d)); m.ads.demo=d.duplicate(); m.ads.demo["real"]=true; m.ads.demo["line"]=d.line; m.ads.demo["gu"]=d.line; m.ads.again(); st=6; w=90
		6: tour=load("res://src/adtour.gd").open(m,m.pg.sponsors); tour.hold=true; st=7; w=6; k=0
		7: tour.i=k; tour.t=2.6; tour.move(); save("sp_t%02d"%k); k+=1; w=3; if k>=tour.S.size(): st=8
		8: tour.leave(); m.ads.demo={}; m.ads.again(); w=90; st=9
		9: print("after: real ",m.ads.real.size()); quit()
