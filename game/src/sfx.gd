class_name Sfx extends Node
# Sound: positional hits, crowd that follows the game, dhol
var s:={}; var pool:=[]; var pi:=0; var bed:AudioStreamPlayer; var amb:AudioStreamPlayer; var mus:AudioStreamPlayer; var ui:AudioStreamPlayer; var voice:AudioStreamPlayer; var crowd:=[]; var ci:=0; var on:=true; var heat:=0.0; var sky:AudioStreamPlayer; var wx:=1; var thun:=9.0; var world:Node3D
func _ready():
	for f in ["net","whistle","whistle2","whistle_long","cheer_big","cheer_mid","ohh","crowd_bed","amb_day","amb_night","slide","land","v_out","v_ace","v_block","v_kill","v_mine","v_setpoint","v_matchpoint","v_win","v_lose","v_set","v_rally","chant","dhol","dhol_hit","ui","good","perfect","rain","wind","thunder","heart"]: s[f]=load("res://snd/%s.ogg"%f)
	for f in ["bump","set","spike","serve","block","floor"]:
		for i in 4: s[f+str(i)]=load("res://snd/%s%d.ogg"%[f,i])
	for i in 6: s["step%d"%i]=load("res://snd/step%d.ogg"%i)
	for i in 14: s["call%d"%i]=load("res://snd/call%d.ogg"%i)
	for k in ["crowd_bed","amb_day","amb_night","dhol","rain","wind"]: s[k].loop=true
	for c in 3:
		for i in 7: s["co%d_%d"%[c,i]]=load("res://snd/co%d_%d.ogg"%[c,i])
	for i in 20: s["cm%d"%i]=load("res://snd/cm%d.ogg"%i)
	talk=mk(); bed=mk(); amb=mk(); mus=mk(); ui=mk(); voice=mk(); sky=mk()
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
var talk:AudioStreamPlayer; var said:=-9.0; var last_cm:=-1
func pack()->int: return int(Cfg.d.spk) # 0 ground, 1 dhol, 2 quiet
func comm(i:int,force:=false)->bool: # commentary: one line at a time, never on top of another voice
	if not on or not Cfg.d.comm: return false
	var n=Time.get_ticks_msec()*.001
	if not force and (talk.playing or voice.playing or n-said<5.0 or i==last_cm): return false
	said=n; last_cm=i; one(talk,"cm%d"%i,-2.5,[.93,1.0,1.08][clampi(int(Cfg.d.commv),0,2)]); return true
func coach(c:int,i:int,db:=-1.0):
	if talk.playing and not i in [0,1,6]: return
	one(talk,"co%d_%d"%[c,i],db); said=Time.get_ticks_msec()*.001
func fire(): one(crowd[ci],"dhol_hit",-9,.5); ci=(ci+1)%crowd.size()
func click(): one(ui,"ui",-6)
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
	if bed.playing: bed.volume_db=lerpf(bed.volume_db,[-15.0,-14.0,-24.0][pack()]+heat*[9.0,10.0,6.0][pack()]-(3.5 if talk.playing else 0.0),1.0-exp(-4.0*dt))
	if wx==3 and on:
		thun-=dt
		if thun<0.0: thun=randf_range(14.0,34.0); one(voice if not voice.playing else ui,"thunder",randf_range(-13,-6),randf_range(.85,1.1))
