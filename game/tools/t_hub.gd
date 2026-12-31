extends "res://tools/apptest.gd"
# opening picture frame by frame, then every place of the front page. args: hour lang
var A; var k:=0; var i:=0; var FR=[1,8,14,24,40,60,85,120]
func _init(): super(); A=OS.get_cmdline_user_args(); limit=99999; root.disable_3d=true
func run():
	if st==0: Cfg.d.time=int(A[0]); Cfg.d.lang=A[1]; Txt.lang=A[1]; st=1
	if st==1 and fr==3: snap("spl")
	if st==1 and m.state=="home": st=2; k=0; root.disable_3d=false
	if st==2:
		k+=1
		if i<FR.size() and k==FR[i]: snap("op%d"%i); i+=1
		root.disable_3d=not (i<FR.size() and k+2>=FR[i]) and i<FR.size()
		if i>=FR.size() and k>150: st=3; i=0; k=0; root.disable_3d=true
	if st==3:
		if k==0: m.hub.goal=i; m.hub.u=float(i)+(.0 if i<6 else -.55); m.hub.fill(); root.disable_3d=false
		k+=1
		if i==6: m.hub.goal=0; m.hub.u=.45; m.hub.drag=0; m.hub.moved=true
		if k>=5: snap("hub%d"%i); k=0; i+=1; root.disable_3d=true
		if i>6: quit()
