extends SceneTree
func t(n:String,f:Callable): f.call(); var a=Time.get_ticks_usec(); for i in 20: f.call()
func bench(n:String,s:String,f:Font,lang:=""):
	var a=Time.get_ticks_usec(); for i in 40: var l=TextLine.new(); l.add_string(s+str(i%7),f,20,lang); l.get_size()
	print("%-30s %.3f ms each"%[n,(Time.get_ticks_usec()-a)/40000.0])
func _init():
	var f=UiFont.f(800); var W="અમરોલી ઉત્રાણ"
	bench("latin","Amroli Utran",f); bench("latin é","Amroli é tran",f); bench("gu",W,f); bench("gu again",W,f); bench("gu lang en",W,f,"en"); bench("gu lang gu",W,f,"gu"); bench("hindi","अमरोली उत्राण",f)
	var g:FontFile=load("res://ui/g800.ttf"); bench("gu plain file",W,g); var d:FontFile=load("res://ui/d800.ttf"); bench("hindi plain file","अमरोली उत्राण",d); var e:Font=ThemeDB.fallback_font; bench("gu engine font",W,e); bench("latin plain l","Amroli",load("res://ui/l800.ttf"))
	print(TextServerManager.get_primary_interface().get_name()," gsub ",g.get_supported_feature_list().size()," ",g.get_supported_variation_list())
	var ts=TextServerManager.get_primary_interface(); var a=Time.get_ticks_usec(); for i in 40: var r=ts.create_shaped_text(); ts.shaped_text_add_string(r,W+str(i%7),f.get_rids(),20); var b=Time.get_ticks_usec(); ts.shaped_text_shape(r); if i==39: print("shape only ",(Time.get_ticks_usec()-b)/1000.0)
	print("rid way ",(Time.get_ticks_usec()-a)/40000.0); quit()
