extends SceneTree
func _init():
	var M=load("res://src/main.gd")
	for n in ["Adreno (TM) 610","Adreno (TM) 618","Adreno (TM) 619","Adreno (TM) 642L","Adreno (TM) 650","Adreno (TM) 710","Adreno (TM) 740","Adreno (TM) 830","Adreno (TM) 506","Mali-G52 MC2","Mali-G57 MC2","Mali-G68 MC4","Mali-G615 MC2","Mali-G77 MC9","Mali-G610","Mali-T830","Immortalis-G715","PowerVR Rogue GE8320","Xclipse 920","Mali-G51","Mali-G72 MP3"]: print(n," -> ",M.chip(n))
	quit()
