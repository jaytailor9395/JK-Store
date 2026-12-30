extends "res://tools/apptest.gd"
func run():
	if fr==8: save("splash")
	if m.state=="home" and st==0: st=1; wait=fr+20
	if st==1 and fr==wait: save("home"); tap(Txt.t("team")); wait=fr+10; st=2
	if st==2 and fr==wait: save("team"); tap(Txt.t("back")); wait=fr+12; st=3
	if st==3 and fr==wait: tap(Txt.t("settings")); wait=fr+10; st=4
	if st==4 and fr==wait: save("settings"); tap("हिन्दी"); wait=fr+10; st=5
	if st==5 and fr==wait: save("settings_hi"); tap("ગુજરાતી"); wait=fr+8; st=6
	if st==6 and fr==wait: tap(Txt.t("back")); wait=fr+8; st=7
	if st==7 and fr==wait: tap(Txt.t("play")); wait=fr+8; st=8
	if st==8 and fr==wait: save("setup"); tap(Txt.t("start")); wait=fr+45; st=9
	if st==9 and fr==wait: save("intro1"); wait=fr+110; st=10
	if st==10 and fr==wait: save("intro2"); quit()
