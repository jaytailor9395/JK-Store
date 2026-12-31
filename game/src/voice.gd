class_name Voice extends Node
# Talking during a room match: 8 kHz, 4 bits a sample, only while the mic is on and somebody is really speaking
signal out(b:PackedByteArray)
var on:=false; var cap:AudioEffectCapture; var src:AudioStreamPlayer; var pl:={}; var left:=PackedFloat32Array(); var pos:=0.0; var rest:=PackedVector2Array(); var st:=[0,0]; var hang:=0.0; var level:=0.0
const STEP=[7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767]
const IDX=[-1,-1,-1,-1,2,4,6,8]
func talk(v:bool):
	if v==on: return
	if v and not Phone.mic(): return
	on=v
	if v:
		if AudioServer.get_bus_index("Mic")<0: var i=AudioServer.bus_count; AudioServer.add_bus(i); AudioServer.set_bus_name(i,"Mic"); AudioServer.set_bus_mute(i,true); cap=AudioEffectCapture.new(); cap.buffer_length=.5; AudioServer.add_bus_effect(i,cap)
		else: cap=AudioServer.get_bus_effect(AudioServer.get_bus_index("Mic"),0)
		src=AudioStreamPlayer.new(); src.stream=AudioStreamMicrophone.new(); src.bus="Mic"; add_child(src); src.play(); cap.clear_buffer()
	elif src: src.stop(); src.queue_free(); src=null
func _process(_dt:float):
	if on and cap and cap.get_frames_available()>0: feed(cap.get_buffer(cap.get_frames_available()),AudioServer.get_mix_rate())
func feed(f:PackedVector2Array,rate:float): # down to 8 kHz by averaging, then 40 ms pieces
	var k=rate/8000.0; if rest.size(): var g=rest.duplicate(); g.append_array(f); f=g
	while pos+k<=f.size():
		var a=0.0; var i0=int(pos); var n=maxi(1,int(pos+k)-i0)
		for i in n: a+=f[i0+i].x+f[i0+i].y
		left.append(a*.5/n); pos+=k
	var u=mini(int(pos),f.size()); rest=f.slice(u); pos-=u
	while left.size()>=320:
		var p=left.slice(0,320); left=left.slice(320); var e=0.0
		for x in p: e+=x*x
		level=sqrt(e/320.0); hang=.35 if level>.012 else hang-.04
		if hang>0.0: out.emit(enc(p))
func enc(p:PackedFloat32Array)->PackedByteArray: # IMA ADPCM; every piece starts from a known state, so a lost one does no harm
	var o=PackedByteArray(); o.resize(3+p.size()/2); var v=clampi(int(p[0]*30000),-32768,32767); var ix:int=st[1]; o.encode_s16(0,v); o[2]=ix
	for i in p.size():
		var s=STEP[ix]; var d=clampi(int(p[i]*30000),-32768,32767)-v; var c=0
		if d<0: c=8; d=-d
		var q=s>>3
		if d>=s: c|=4; d-=s; q+=s
		if d>=s>>1: c|=2; d-=s>>1; q+=s>>1
		if d>=s>>2: c|=1; q+=s>>2
		v=clampi(v-q if c&8 else v+q,-32768,32767); ix=clampi(ix+IDX[c&7],0,88); var b=3+(i>>1); o[b]=c if i%2==0 else o[b]|c<<4
	st[1]=ix; return o
static func dec(b:PackedByteArray)->PackedFloat32Array:
	var o=PackedFloat32Array(); var v=b.decode_s16(0); var ix=clampi(b[2],0,88)
	for i in (b.size()-3)*2:
		var c=(b[3+(i>>1)]>>(4*(i%2)))&15; var s=STEP[ix]; var q=s>>3
		if c&4: q+=s
		if c&2: q+=s>>1
		if c&1: q+=s>>2
		v=clampi(v-q if c&8 else v+q,-32768,32767); ix=clampi(ix+IDX[c&7],0,88); o.append(v/30000.0)
	return o
func play(who:String,b:PackedByteArray):
	if b.size()<5: return
	if not pl.has(who): var a=AudioStreamPlayer.new(); var g=AudioStreamGenerator.new(); g.mix_rate=8000; g.buffer_length=.6; a.stream=g; a.volume_db=4.0; add_child(a); a.play(); pl[who]=a
	var pb=pl[who].get_stream_playback() as AudioStreamGeneratorPlayback
	if pb==null: return
	var f=dec(b); var fr=PackedVector2Array(); fr.resize(f.size())
	for i in f.size(): fr[i]=Vector2(f[i],f[i])
	if pb.can_push_buffer(f.size()): pb.push_buffer(fr)
