extends SceneTree
func _init(): go.call_deferred()
func bench(n:String,mk:Callable):
	var box=VBoxContainer.new(); for i in 10: box.add_child(mk.call(i))
	await process_frame; var a=Time.get_ticks_usec(); root.add_child(box); var b=Time.get_ticks_usec(); await process_frame; await process_frame; print("%-26s add %.1f  frames %.1f ms"%[n,(b-a)/1000.0,(Time.get_ticks_usec()-b)/1000.0]); box.queue_free()
func go():
	RenderingServer.render_loop_enabled=false; var f=UiFont.f(800); var W="અમરોલી ઉત્રાણ"
	await bench("empty controls",func(i): return Control.new()); await bench("empty controls",func(i): return Control.new())
	var lab=func(i): var l=Label.new(); l.text=W+str(i); l.add_theme_font_override("font",f); return l
	var lab2=func(i): var l=Label.new(); l.add_theme_font_override("font",f); l.text=W+str(i); return l
	var lat=func(i): var l=Label.new(); l.text="Amroli"+str(i); l.add_theme_font_override("font",f); return l
	var btn=func(i): var l=Button.new(); l.text=W+str(i); l.add_theme_font_override("font",f); return l
	var btn2=func(i): var l=Button.new(); l.add_theme_font_override("font",f); l.text=W+str(i); return l
	await bench("label",lab); await bench("no translate",func(i): var l=Label.new(); l.auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED; l.text=W+str(i); l.add_theme_font_override("font",f); return l)
	await bench("size 20",func(i): var l=Label.new(); l.text=W+str(i); l.add_theme_font_override("font",f); l.add_theme_font_size_override("font_size",20); return l)
	await bench("settings",func(i): var l=Label.new(); var q=LabelSettings.new(); q.font=f; q.font_size=20; l.label_settings=q; l.text=W+str(i); return l)
	await bench("space only",func(i): var l=Label.new(); l.text="અમરોલીઉત્રાણ"+str(i); l.add_theme_font_override("font",f); return l)
	await bench("one letter",func(i): var l=Label.new(); l.text="અ"; l.add_theme_font_override("font",f); return l)
	await bench("hindi",func(i): var l=Label.new(); l.text="अमरोली"; l.add_theme_font_override("font",f); return l)
	await bench("é",func(i): var l=Label.new(); l.text="é"; l.add_theme_font_override("font",f); return l)
	var a=Time.get_ticks_usec(); for i in 10: var l=lab.call(i); l.get_minimum_size()
	print("min size off tree ms ",(Time.get_ticks_usec()-a)/1000.0)
	await bench("hidden",func(i): var l=lab.call(i); l.visible=false; return l)
	await bench("linebutton",func(i): var l=LinkButton.new(); l.text=W; l.add_theme_font_override("font",f); return l)
	quit()
