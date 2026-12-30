class_name Sfx extends Node
# Sound: positional hits, crowd that follows the game, dhol
var s:={}; var pool:=[]; var pi:=0; var bed:AudioStreamPlayer; var amb:AudioStreamPlayer; var mus:AudioStreamPlayer; var ui:AudioStreamPlayer; var voice:AudioStreamPlayer; var crowd:=[]; var ci:=0; var on:=true; var heat:=0.0; var world:Node3D
func _ready():
	for f in ["net","whistle","whistle2","whistle_long","cheer_big","cheer_mid","ohh","crowd_bed","amb_day","amb_night","slide","land","v_out","v_ace","v_block","v_kill","v_mine","v_setpoint","v_matchpoint","v_win","v_lose","v_set","v_rally","chant","dhol","dhol_hit","ui","good","perfect"]: s[f]=load("res://snd/%s.ogg"%f)
	for f in ["bump","set","spike","serve","block","floor"]:
		for i in 4: s[f+str(i)]=load("res://snd/%s%d.ogg"%[f,i])
	for i in 6: s["step%d"%i]=load("res://snd/step%d.ogg"%i)
	for i in 14: s["call%d"%i]=load("res://snd/call%d.ogg"%i)
	for k in ["crowd_bed","amb_day","amb_night","dhol"]: s[k].loop=true
	bed=mk(); amb=mk(); mus=mk(); ui=mk(); voice=mk()
	for i in 4: crowd.append(mk())
func mk()->AudioStreamPlayer:
	var a=AudioStreamPlayer.new(); add_child(a); return a
func attach(w:Node3D):
	world=w; pool.clear()
	for i in 14:
		var p=AudioStreamPlayer3D.new(); p.unit_size=14.0; p.max_db=3.0; p.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE; p.panning_strength=.8; w.add_child(p); pool.append(p)
func at(n:String,p:Vector3,db:=0.0,pt:=1.0):
	if not on or pool.is_empty(): return
	var a=pool[pi]; pi=(pi+1)%pool.size(); a.stream=s[n]; a.position=p; a.volume_db=db; a.pitch_scale=pt*randf_range(.96,1.04); a.play()
func v(n:String,p:Vector3,db:=0.0,pt:=1.0): at(n+str(randi()%4),p,db,pt)
func one(a:AudioStreamPlayer,n:String,db:=0.0,pt:=1.0):
	if not on: return
	a.stream=s[n]; a.volume_db=db; a.pitch_scale=pt; a.play()
func cr(n:String,db:=0.0,pt:=1.0): one(crowd[ci],n,db,pt); ci=(ci+1)%crowd.size()
func click(): one(ui,"ui",-6)
func ambience(night:bool,match_on:bool):
	if not on: bed.stop(); amb.stop(); return
	one(amb,"amb_night" if night else "amb_day",-15); one(bed,"crowd_bed",-13 if match_on else -20)
func music(b:bool):
	if b and on:
		if not mus.playing: one(mus,"dhol",-7)
	elif mus.playing:
		var tw=create_tween(); tw.tween_property(mus,"volume_db",-40,.7); tw.tween_callback(mus.stop)
func _process(dt:float):
	heat=move_toward(heat,0.0,dt*.22)
	if bed.playing: bed.volume_db=lerpf(bed.volume_db,-15.0+heat*9.0,1.0-exp(-4.0*dt))
