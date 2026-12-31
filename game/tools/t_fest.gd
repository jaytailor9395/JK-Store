extends "res://tools/apptest.gd"
var k:=0; var i:=0; var F=["uttarayan","republic","holi","navratri","diwali"]
func _init(): super(); limit=99999; root.disable_3d=true
func run():
	if m.state!="home" and st==0: return
	if st==0: m.hub.opening=false; st=1; Cfg.d.lang="gu"; Txt.lang="gu"; m.pg.jkpass(1); k=0
	if st==1:
		k+=1
		if k==90: snap("pass"); st=2; k=0
	if st==2:
		if k==0: m.pg.fest_look(F[i])
		k+=1; root.disable_3d=k<92
		if k==100: snap("f_"+F[i]); i+=1; k=0; Fest.look=""
		if i>=F.size(): quit()
