extends SceneTree
# script time of each big thing the front page is made of
func _init():
	RenderingServer.render_loop_enabled=false; root.size=Vector2i(1280,720); go.call_deferred()
func t(n:String,f:Callable): var a=Time.get_ticks_usec(); f.call(); print("%-22s %7.1f ms"%[n,(Time.get_ticks_usec()-a)/1000.0])
var w; var c; var s; var x
func go():
	Cfg.load_(); Cfg.d.gfx=int(OS.get_environment("GFX"))
	t("sfx",func(): s=Sfx.new(); root.add_child(s)); t("world",func(): w=World.new(17.0,int(OS.get_environment("GFX"))); root.add_child(w)); t("court",func(): c=Court.new(); root.add_child(c); c.build()); t("street",func(): x=Street.new(); x.q=int(OS.get_environment("GFX")); root.add_child(x); x.build(); x.hear(s)); t("gate",func(): var g=Node3D.new(); root.add_child(g); x.gate_(g)); t("style",func(): Style.apply(c,w)); t("fest",func(): var f=Fest.new(); f.world=w; root.add_child(f)); t("rig",func(): Rig.skeleton()); t("athlete1",func(): var a=Athlete.new(); root.add_child(a); a.setup("b0",0,GD.home_kit(),"26","JAY",1.05)); t("athlete2",func(): var a=Athlete.new(); root.add_child(a); a.setup("b0",3,GD.home_kit(),"26","JAY",1.05)); t("athlete2b",func(): var a=Athlete.new(); root.add_child(a); a.setup("b0",3,GD.home_kit(),"26","JAY",1.05)); t("coach",func(): var a=Athlete.new(); root.add_child(a); a.setup_coach(1))
	t("crew_",func(): var k=Crew.new(); k.world=w; k.m=self; root.add_child(k)); t("led",func(): var l=Led.new(); l.crew=null; root.add_child(l)); t("ads",func(): var a=Ads.new(); a.world=w; root.add_child(a)); t("ads2",func(): var a=Ads.new(); a.world=w; root.add_child(a))
	quit()
