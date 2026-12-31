class_name Link extends Node
# One room, any road: same WiFi (ENet), internet phone-to-phone (WebRTC), or through the public broker when the network allows nothing else.
signal up(c:String); signal down(c:String); signal msg(c:String,d:Variant); signal note(s:String)
const PORT:=7717; const FIND:=7718; const ICE={"iceServers":[{"urls":["stun:stun.l.google.com:19302","stun:stun.cloudflare.com:3478","stun:global.stun.twilio.com:3478"]}]}
var host:=false; var code:=""; var en:ENetMultiplayerPeer; var rtc:WebRTCMultiplayerPeer; var mq:Mqtt; var udp:PacketPeerUDP; var ask:PacketPeerUDP; var ask_t:=0.0; var found:={}; var C:={} # c -> {k, id, b}
var info:=func()->Dictionary: return {}
var my:=0; var ice:={}; var hello_t:=0.0; var tried:=0.0; var state:=""; var seen:={}; var key:PackedByteArray; var base:=""; var relay_only:=false; var no_lan:=false; var wait:={}
func _process(dt:float):
	if en: poll(en,"L")
	if rtc: poll(rtc,"R")
	for k in ice.keys(): ice[k].c.poll()
	if udp:
		while udp.get_available_packet_count()>0:
			var p=udp.get_packet().get_string_from_utf8(); var ip=udp.get_packet_ip(); var po=udp.get_packet_port()
			if p.begins_with("jkvb?"): var d=info.call(); d["c"]=code; d["port"]=PORT; udp.set_dest_address(ip,po); udp.put_packet(JSON.stringify(d).to_utf8_buffer())
	if ask:
		ask_t-=dt
		if ask_t<=0.0:
			ask_t=.8; var A=["255.255.255.255","127.0.0.1"]
			for i in IP.get_local_interfaces():
				for a in i.addresses: if a.count(".")==3 and not a.begins_with("127."): A.append(a.substr(0,a.rfind("."))+".255")
			for a in A: ask.set_dest_address(a,FIND); ask.put_packet("jkvb?1".to_utf8_buffer())
		while ask.get_available_packet_count()>0: var j=JSON.parse_string(ask.get_packet().get_string_from_utf8()); if j is Dictionary and j.has("c"): j["ip"]=ask.get_packet_ip(); j["at"]=Time.get_ticks_msec(); found[j.c]=j
		for k in found.keys(): if Time.get_ticks_msec()-found[k].at>3500: found.erase(k)
	if state=="": return
	tried+=dt
	match state: # a phone trying to get in
		"look":
			if found.has(code): state="lan"; tried=0.0; join_lan(found[code].ip,int(found[code].get("port",PORT)))
			elif tried>1.7 or no_lan: state="net"; tried=0.0; note.emit("net"); go_net()
		"lan": if tried>5.0: en=null; state="net"; tried=0.0; note.emit("net"); go_net()
		"net":
			hello_t-=dt
			if hello_t<=0.0 and mq.up>0: hello_t=2.0; to_host({"j":my,"r":relay_only})
			if tried>9.0 and not relay_only: relay_only=true; hello_t=0.0; note.emit("relay")
			if tried>24.0: state=""; note.emit("fail")
func poll(p:MultiplayerPeer,k:String):
	p.poll()
	while p.get_available_packet_count()>0:
		var id=p.get_packet_peer(); var b=p.get_packet(); var d=bytes_to_var(b) if b.size()>=4 else null
		if d!=null: msg.emit("H" if not host else k+str(id),d)
# ---------- host
func open(c:String,online:=true):
	host=true; code=c; Phone.lan(true); en=ENetMultiplayerPeer.new()
	if en.create_server(PORT,16)!=OK: en=null; note.emit("nolan")
	else: en.peer_connected.connect(func(id): C["L%d"%id]={"k":"L","id":id}; up.emit("L%d"%id)); en.peer_disconnected.connect(func(id): gone("L%d"%id))
	udp=PacketPeerUDP.new(); udp.set_broadcast_enabled(true)
	if udp.bind(FIND,"0.0.0.0")!=OK: udp=null
	if online:
		start_mq(); mq.sub(base+"h")
		if rtc_ok(): rtc=WebRTCMultiplayerPeer.new(); rtc.create_server(); rtc.peer_connected.connect(func(id): C["R%d"%id]={"k":"R","id":id}; up.emit("R%d"%id)); rtc.peer_disconnected.connect(func(id): gone("R%d"%id))
static func rtc_ok()->bool: return ClassDB.class_exists("WebRTCLibPeerConnection")
func gone(c:String):
	if C.has(c): C.erase(c); down.emit(c)
func start_mq():
	key=("jkvb:"+code).sha256_buffer(); base="jkvb1/%s/"%("room"+code).sha256_text().substr(0,20); mq=Mqtt.new(); add_child(mq); mq.got.connect(on_mq); mq.open()
func lock(d:Variant)->PackedByteArray:
	var b=PackedByteArray(); b.resize(12); b.encode_u32(0,randi()); b.encode_u32(4,randi()); var v=var_to_bytes(d); b.encode_u32(8,v.size()); b.append_array(v); while b.size()%16: b.append(0)
	var iv=Crypto.new().generate_random_bytes(16); var a=AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT,key,iv); var o=iv.duplicate(); o.append_array(a.update(b)); a.finish(); return o
func unlock(o:PackedByteArray)->Variant:
	if o.size()<32 or o.size()%16: return null
	var a=AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT,key,o.slice(0,16)); var b=a.update(o.slice(16)); a.finish(); var id=b.decode_u64(0); var n=b.decode_u32(8)
	if seen.has(id) or n>b.size()-12: return null
	seen[id]=1; if seen.size()>600: for k in seen.keys().slice(0,300): seen.erase(k)
	return bytes_to_var(b.slice(12,12+n))
func to_host(d): mq.pub(base+"h",lock(d))
func to_c(id:int,d,b:=-1): mq.pub(base+"c%d"%id,lock(d),b)
func on_mq(_t:String,raw:PackedByteArray,b:int):
	var d=unlock(raw)
	if d==null: return
	if host:
		if d is Dictionary and d.has("j"):
			var id=int(d.j)
			if d.get("r",false) or not rtc:
				var c="M%d"%id
				if not C.has(c): C[c]={"k":"M","id":id,"b":b}; to_c(id,{"mok":1},b); up.emit(c)
				else: to_c(id,{"mok":1},b)
			elif not ice.has(id) and not C.has("R%d"%id): offer(id)
			return
		if d is Dictionary and d.has("s"): signal_in(int(d.f),d); return
		if d is Array and d.size()==3 and d[0]=="m": var c="M%d"%int(d[1]); if C.has(c): C[c]["at"]=Time.get_ticks_msec(); msg.emit(c,d[2])
	else:
		if d is Dictionary and d.has("mok"):
			if state!="" : state=""; C["H"]={"k":"M","id":1,"b":b}; up.emit("H")
		elif d is Dictionary and d.has("s"): signal_in(1,d)
		elif d is Array and d.size()==3 and d[0]=="m" and C.has("H"): C.H["at"]=Time.get_ticks_msec(); msg.emit("H",d[2])
func new_ice(id:int)->WebRTCPeerConnection:
	var p=WebRTCPeerConnection.new(); p.initialize(ICE)
	var send=func(d):
		if host: to_c(id,d)
		else: to_host(d)
	p.session_description_created.connect(func(ty,sdp): p.set_local_description(ty,sdp); send.call({"s":ty,"d":sdp,"f":my})); p.ice_candidate_created.connect(func(m,i,n): send.call({"s":"ice","m":m,"i":i,"n":n,"f":my})); ice[id]={"c":p,"q":[],"r":false}; return p
func offer(id:int): var p=new_ice(id); rtc.add_peer(p,id); p.create_offer()
func signal_in(id:int,d:Dictionary):
	if d.s=="offer" and not ice.has(id):
		if state!="net": return
		rtc=WebRTCMultiplayerPeer.new(); rtc.create_client(my); rtc.peer_connected.connect(func(_i): if state!="": state=""; C["H"]={"k":"R","id":1}; up.emit("H")); rtc.peer_disconnected.connect(func(_i): gone("H")); rtc.add_peer(new_ice(id),1)
	if not ice.has(id): return
	var x=ice[id]
	if d.s=="ice":
		if x.r: x.c.add_ice_candidate(d.m,d.i,d.n)
		else: x.q.append(d)
	elif not x.r:
		x.c.set_remote_description(d.s,d.d); x.r=true
		for q in x.q: x.c.add_ice_candidate(q.m,q.i,q.n)
		x.q.clear()
# ---------- guest
func scan():
	if ask: return
	Phone.lan(true); ask=PacketPeerUDP.new(); ask.set_broadcast_enabled(true); ask.bind(0,"0.0.0.0")
func join(c:String): host=false; code=c.to_upper().strip_edges(); my=2+randi()%2000000000; scan(); state="look"; tried=0.0; hello_t=0.0
func join_lan(ip:String,port:int):
	en=ENetMultiplayerPeer.new()
	if en.create_client(ip,port)!=OK: en=null; return
	en.peer_connected.connect(func(id): if id==1: state=""; C["H"]={"k":"L","id":1}; up.emit("H")); en.peer_disconnected.connect(func(id): if id==1: gone("H"))
func go_net():
	start_mq(); mq.sub(base+"c%d"%my)
	if not rtc_ok(): relay_only=true
# ---------- both
func send(c:String,d:Variant,sure:=true):
	if not C.has(c): return
	var x=C[c]
	if x.k=="M":
		if host: to_c(x.id,["m",1,d],x.b)
		else: mq.pub(base+"h",lock(["m",my,d]),x.b)
		return
	var p:MultiplayerPeer=en if x.k=="L" else rtc
	if p==null or p.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED: return
	p.set_target_peer(x.id); p.transfer_mode=MultiplayerPeer.TRANSFER_MODE_RELIABLE if sure else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE; p.put_packet(var_to_bytes(d))
func slow(c:String)->bool: return C.has(c) and C[c].k=="M"
func kind(c:String)->String: return C[c].k if C.has(c) else ""
func kick(c:String):
	if not C.has(c): return
	var x=C[c]
	if x.k=="L": en.disconnect_peer(x.id)
	elif x.k=="R": rtc.disconnect_peer(x.id)
	gone(c)
func close():
	for p in [en,rtc]: if p: p.close()
	if mq: mq.close()
	for u in [udp,ask]: if u: u.close()
	Phone.lan(false); en=null; rtc=null; udp=null; ask=null; state=""; C.clear(); ice.clear(); queue_free()
