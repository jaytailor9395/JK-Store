extends SceneTree
# Real internet check, no pictures. args: host|guest CODE rtc|relay seconds
var m; var fr:=0; var a; var st:=0; var t0:=0; var tapw:=-1.0; var ch:=-1.0; var last:=""; var delays:=[]
func _init():
	a=OS.get_cmdline_user_args(); t0=Time.get_ticks_msec()
	if OS.has_environment("MQ"): Mqtt.HOSTS=[OS.get_environment("MQ")]
func el()->float: return (Time.get_ticks_msec()-t0)/1000.0
func say(s): print("%s %.1f %s"%[a[0],el(),s])
func bot():
	var s=m.sim; if s==null or m.hud==null or not is_instance_valid(m.hud) or m.hud.intro or s.ctl<0: return
	if s.ph==Sim.AIM and s.server==s.ctl:
		if s.me.charge_t<0 and s.t-s.ph_t>0.8 and ch!=s.ph_t: ch=s.ph_t; m.hud.down.call()
		elif s.me.charge_t>0 and s.power_now(s.ctl)>0.70: m.hud.up.call()
	var i=s.ideal(s.ctl)
	if i>0 and s.me.tap_t<0:
		if tapw<0: tapw=randfn(0,.03)
		if s.t>=i+tapw: m.hud.down.call(); tapw=-1.0
	elif i<0: tapw=-1.0
func _process(_d):
	fr+=1
	if fr==1: m=load("res://src/main.tscn").instantiate(); root.add_child(m); return false
	if m.state=="load": return false
	if st==0:
		st=1; Cfg.d.tut=1; Cfg.d.me=0 if a[0]=="host" else 4; var r=Room.new(); m.hook(r); r.closed.connect(func(x): say("closed "+x)); r.start_link(); r.ln.no_lan=true; r.ln.relay_only=a[2]=="relay"; r.code=a[1]
		if a[0]=="host": r.host=true; var x=r.mine(); x["tm"]=0; r.M["me"]=x; r.ln.open(a[1],true); r.opts.pts=5; r.opts.casual=false
		else: r.ln.join(a[1])
		m.state="lobby"; r.ln.up.connect(func(c): say("connected "+c+" by "+r.ln.kind(c))); r.ln.note.connect(func(s): say("note "+s))
	if m.room and m.room.ln and m.room.ln.mq and fr%120==0 and st<3: say("brokers up %d members %d"%[m.room.ln.mq.up,m.room.M.size()])
	if a[0]=="host" and st==1 and m.room and m.room.M.size()>1: st=2; m.room.launch.call_deferred()
	if m.state=="match" and m.sim: st=3; bot(); var sc=str(m.sim.score); if sc!=last: last=sc; say("score %s"%sc)
	if st==3 and m.room and fr%60==0 and a[0]=="guest": delays.append(m.room.delay)
	if el()>float(a[3]) or m.state=="result": say("end state %s score %s delay avg %.3f max %.3f rtt %s"%[m.state,str(m.sim.score if m.sim else []),delays.reduce(func(p,q): return p+q,0.0)/maxi(1,delays.size()),delays.max() if delays.size() else 0.0,str(m.room.rtt if m.room else {})]); quit()
	return false
