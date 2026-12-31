class_name Sfx extends Node
# Sound: positional hits, crowd that follows the game, dhol
var s:={}; var pool:=[]; var pi:=0; var bed:AudioStreamPlayer; var amb:AudioStreamPlayer; var mus:AudioStreamPlayer; var ui:AudioStreamPlayer; var voice:AudioStreamPlayer; var crowd:=[]; var ci:=0; var on:=true; var heat:=0.0; var sky:AudioStreamPlayer; var wx:=1; var thun:=9.0; var world:Node3D
func _ready():
	for f in ["net","whistle","whistle2","whistle_long","cheer_big","cheer_mid","ohh","crowd_bed","amb_day","amb_night","slide","land","chant","dhol","dhol_hit","ui","good","perfect","rain","wind","thunder","heart","breath","gulp","shutter","bottle","gate","s_setpt","s_set","s_win","s_lose","s_time","coin","logo","back","switch","swish","wipe","v_rick","v_bike","v_car"]: s[f]=load("res://snd/%s.ogg"%f)
	for f in ["bump","set","spike","serve","block","floor"]:
		for i in 6: s[f+str(i)]=load("res://snd/%s%d.ogg"%[f,i])
	for i in 3: s["claps%d"%i]=load("res://snd/claps%d.ogg"%i); s["horn%d"%i]=load("res://snd/horn%d.ogg"%i)
	for i in 6: s["step%d"%i]=load("res://snd/step%d.ogg"%i)
	for k in ["crowd_bed","amb_day","amb_night","dhol","rain","wind","v_rick","v_bike","v_car"]: s[k].loop=true
	say=Say.new(); say.sfx=self; add_child(say); talk=mk(); bed=mk(); amb=mk(); mus=mk(); ui=mk(); voice=mk(); sky=mk()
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
func v(n:String,p:Vector3,db:=0.0,pt:=1.0): at(n+str(alt(n)),p,db,pt)
var was:={}
func alt(n:String)->int: var i=randi()%6; i=(i+1)%6 if i==was.get(n,-1) else i; was[n]=i; return i # never the very same hit twice in a row
func one(a:AudioStreamPlayer,n:String,db:=0.0,pt:=1.0):
	if not on: return
	a.stream=s[n]; a.volume_db=db; a.pitch_scale=pt; a.play()
func cr(n:String,db:=0.0,pt:=1.0): one(crowd[ci],n,db,pt); ci=(ci+1)%crowd.size()
var talk:AudioStreamPlayer; var said:=-9.0; var say:Say
func pack()->int: return int(Cfg.d.spk) # 0 ground, 1 dhol, 2 quiet
func comm(i:int,force:=false,name:="")->bool: return say.comm(Say.CM[i],force,name) # commentary: one line at a time, never on top of another voice
func comm_k(k:String,force:=true)->bool: return say.comm(k,force)
func coach(c:int,i:int,db:=-1.0): say.coach(c,i,db)
func play_(a:AudioStreamPlayer,st:AudioStream,db:=0.0,pt:=1.0): a.stream=st; a.volume_db=db; a.pitch_scale=pt; a.play()
func play3(st:AudioStream,p:Vector3,db:=0.0,pt:=1.0):
	if not on or pool.is_empty(): return
	var a=pool[pi]; pi=(pi+1)%pool.size(); a.stream=st; a.position=p; a.volume_db=db; a.pitch_scale=pt; a.play()
func fire(): one(crowd[ci],"dhol_hit",-9,.5); ci=(ci+1)%crowd.size()
func click(): one(ui,"ui",-6)
func tick(): one(ui,"switch",-8)
func back(): one(ui,"back",-7)
func page(): one(crowd[ci],"swish",-12); ci=(ci+1)%crowd.size()
func sting(n:String,db:=-4.0): one(voice if not voice.playing else ui,n,db)
func ambience(night:bool,match_on:bool):
	if not on: bed.stop(); amb.stop(); sky.stop(); return
	weather(wx)
	one(amb,"amb_night" if night else "amb_day",-15); one(bed,"crowd_bed",-13 if match_on else -20)
func weather(k:int):
	wx=k; sky.stop()
	if k==3: one(sky,"rain",-9)
	elif k==5: one(sky,"wind",-11)
func music(b:bool):
	if b and on:
		if not mus.playing: one(mus,"dhol",-7)
	elif mus.playing:
		var tw=create_tween(); tw.tween_property(mus,"volume_db",-40,.7); tw.tween_callback(mus.stop)
func _process(dt:float):
	heat=move_toward(heat,0.0,dt*.22)
	if bed.playing: bed.volume_db=lerpf(bed.volume_db,[-15.0,-14.0,-24.0][pack()]+heat*[9.0,10.0,6.0][pack()]-(3.5 if talk.playing or say.ump.playing else 0.0),1.0-exp(-4.0*dt))
	if wx==3 and on:
		thun-=dt
		if thun<0.0: thun=randf_range(14.0,34.0); one(voice if not voice.playing else ui,"thunder",randf_range(-13,-6),randf_range(.85,1.1))
