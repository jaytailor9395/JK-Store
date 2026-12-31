extends SceneTree
func _init():
	var l=load("res://res/anims.res"); var o=[]
	for n in l.get_animation_list(): o.append("%s %.1f"%[n,l.get_animation(n).length])
	print(", ".join(o)); quit()
