extends Node
# Only on the emulator: the test app tries itself, in the order the phone script waits for
var o
func say(s:String): print("TT ",s)
func go():
	var J=o.jump; while o.m==null or o.m.state!="home" or not o.bar.visible: await get_tree().process_frame
	await J.wait(3.0); var v=o.bar.get_viewport_rect().size; var w=DisplayServer.window_get_size(); say("ready view %s window %s bar %s"%[v,w,o.bar.p])
	await J.until(func(): return o.marks.size()>0,120.0); say("marks %d %s"%[o.marks.size(),o.marks[-1].name if o.marks.size() else "-"]); await J.wait(4.0)
	o.look.begin(0)
	for k in ["p0","a1","c3","ball","bw","gate","v_rick","cup"]:
		for i in o.look.L.size():
			if o.look.L[i].k==k: o.look.i=i; o.look.show_(); await J.wait(3.0); say("look "+k); await J.wait(5.0)
	o.look.end(); await J.wait(1.0)
	for g in o.auto.pick_: o.auto.pick_[g]=g=="moment"
	say("auto"); o.auto.max_=6; await o.auto.start(); say("auto end "+o.auto.sum_())
	for q in o.auto.R: say("%s %s %s"%[q.k,q.ok,q.why])
	await J.wait(3.0); await o.rep.make(); say("report"); await J.wait(8.0); say("errors %d"%o.err.all.size())
	for e in o.err.all: say("E %s x%d %s | %s"%[e.kind,e.n,e.t.left(200),e.at.left(300).replace("\n"," ")])
	say("done")
