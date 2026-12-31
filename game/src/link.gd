class_name Link extends Node
# One room, any road: same WiFi (ENet), internet phone-to-phone (WebRTC), or through the public broker when the network allows nothing else.
signal up(c:String); signal down(c:String); signal msg(c:String,d:Variant); signal note(s:String)
const PORT:=7717; const FIND:=7718; const ICE={"iceServers":[{"urls":["stun:stun.l.google.com:19302","stun:stun.cloudflare.com:3478","stun:global.stun.twilio.com:3478"]}]}
var host:=false; var code:=""; var en:ENetMultiplayerPeer; var rtc:WebRTCMultiplayerPeer; var mq:Mqtt; var udp:PacketPeerUDP; var ask:PacketPeerUDP; var ask_t:=0.0; var found:={}; var C:={} # c -> {k, id, b}
var info:=func()->Dictionary: return {}
var my:=0; var ice:={}; var hello_t:=0.0; var tried:=0.0; var state:=""; var seen:={}; var key:PackedByteArray; var base:=""; var relay_only:=false; var no_lan:=false; var wait:={}
var rk:PackedByteArray; var SS:={}; var hs:={}; var pair:CryptoKey; var pub:PackedByteArray; var th:Thread; var hk_t:=0.0; var hk_n:=0; var rate:={}; var stop_at:={}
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
	if th and not th.is_alive(): pair=th.wait_to_finish(); th=null; pub=Safe.u(pair.save_to_string(true))
	for c in rate.keys(): rate[c]=minf(260.0,rate[c]+140.0*dt)
	if not host and C.has("H") and not SS.has("H"): # the handshake is repeated until it is answered
		hk_t-=dt
		if hk_t<=0.0:
			hk_t=1.5; hk_n+=1
			if hk_n>7: note.emit("old"); return
			put("H",hs.H.k1)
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
	if p.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED: return
	p.poll()
	while p.get_available_packet_count()>0: var id=p.get_packet_peer(); inn("H" if not host else k+str(id),p.get_packet())
# ---------- host
func open(c:String,online:=true):
	host=true; code=c; rk=Safe.slow(code); make_pair(); Phone.lan(true); en=ENetMultiplayerPeer.new()
	if en.create_server(PORT,16)!=OK: en=null; note.emit("nolan")
	else: en.peer_connected.connect(func(id): C["L%d"%id]={"k":"L","id":id}); en.peer_disconnected.connect(func(id): gone("L%d"%id))
	udp=PacketPeerUDP.new(); udp.set_broadcast_enabled(true)
	if udp.bind(FIND,"0.0.0.0")!=OK: udp=null
	if online:
		start_mq(); mq.sub(base+"h")
		if rtc_ok(): rtc=WebRTCMultiplayerPeer.new(); rtc.create_server(); rtc.peer_connected.connect(func(id): C["R%d"%id]={"k":"R","id":id}); rtc.peer_disconnected.connect(func(id): gone("R%d"%id))
static func rtc_ok()->bool: return ClassDB.class_exists("WebRTCLibPeerConnection")
func gone(c:String):
	if not C.has(c): return
	var was=SS.has(c); C.erase(c); SS.erase(c); hs.erase(c)
	if was or not host: down.emit(c)
func start_mq():
	key=Safe.mac(rk,Safe.u("letters")); base="jkvb5/%s/"%Safe.mac(rk,Safe.u("place")).hex_encode().substr(0,24); mq=Mqtt.new(); add_child(mq); mq.got.connect(on_mq); mq.open()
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
				if not C.has(c) and C.size()<16: C[c]={"k":"M","id":id,"b":b}
				if C.has(c): to_c(id,{"mok":1},b)
			elif not ice.has(id) and not C.has("R%d"%id): offer(id)
			return
		if d is Dictionary and d.has("s"): signal_in(int(d.f),d); return
		if d is Array and d.size()==3 and d[0]=="m": var c="M%d"%int(d[1]); if C.has(c) and d[2] is PackedByteArray: C[c]["at"]=Time.get_ticks_msec(); inn(c,d[2])
	else:
		if d is Dictionary and d.has("mok"):
			if state!="" : state=""; C["H"]={"k":"M","id":1,"b":b}; hello()
		elif d is Dictionary and d.has("s"): signal_in(1,d)
		elif d is Array and d.size()==3 and d[0]=="m" and C.has("H") and d[2] is PackedByteArray: C.H["at"]=Time.get_ticks_msec(); inn("H",d[2])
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
		rtc=WebRTCMultiplayerPeer.new(); rtc.create_client(my); rtc.peer_connected.connect(func(_i): if state!="": state=""; C["H"]={"k":"R","id":1}; hello()); rtc.peer_disconnected.connect(func(_i): gone("H")); rtc.add_peer(new_ice(id),1)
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
func join(c:String): host=false; code=c.to_upper().strip_edges(); rk=Safe.slow(code); my=2+randi()%2000000000; scan(); state="look"; tried=0.0; hello_t=0.0
func join_lan(ip:String,port:int):
	en=ENetMultiplayerPeer.new()
	if en.create_client(ip,port)!=OK: en=null; return
	en.peer_connected.connect(func(id): if id==1: state=""; C["H"]={"k":"L","id":1}; hello()); en.peer_disconnected.connect(func(id): if id==1: gone("H"))
func go_net():
	start_mq(); mq.sub(base+"c%d"%my)
	if not rtc_ok(): relay_only=true
# ---------- the locked road: who are you, here is a key, now everything is closed
func make_pair(): th=Thread.new(); th.start(func(): return Crypto.new().generate_rsa(2048))
func hello(): # the friend's phone begins
	var ng=Safe.rnd(16); hs["H"]={"ng":ng,"k1":pk1(["k1",ng,Safe.mac(rk,Safe.cat([Safe.u("1"),ng]))])}; hk_t=1.5; hk_n=0; put("H",hs.H.k1)
func pk1(a:Array)->PackedByteArray: var o=PackedByteArray([1]); o.append_array(var_to_bytes(a)); return o
func inn(c:String,b:PackedByteArray):
	if b.size()<4 or not C.has(c): return
	if host: # nobody can drown the host's phone in messages
		var r=float(rate.get(c,260.0))-1.0; rate[c]=r
		if r<0.0 or b.size()>Safe.MAX_IN:
			if r<-400.0: kick(c)
			return
	if b[0]==2:
		var s=SS.get(c); if s==null and not host and hs.has("H"): s=hs.H.get("s")
		if s==null: return
		var d=s.open(b)
		if d==null:
			if s.bad>60: kick(c)
			return
		if SS.has(c):
			if not (d is Array and d.size()>0 and d[0] is String and d[0]=="k4"): msg.emit(c,d)
		elif d is Array and d.size()==2 and d[0] is String and d[0]=="k4" and d[1] is PackedByteArray and Safe.sha(d[1])==hs.H.com:
			var S=Safe.road(hs.H.sec,false,Safe.cat([d[1],hs.H.ng,hs.H.nh])); s.digits=S.digits; SS[c]=s; up.emit(c)
	elif b[0]==1 and b.size()<4096: var d=bytes_to_var(b.slice(1)); if d is Array and d.size()>1 and d[0] is String: shake(c,d)
	elif host and b[0]==TYPE_DICTIONARY and not SS.has(c): put(c,var_to_bytes({"t":"bye","w":Txt.p("નવું વર્ઝન જોઈએ. JK Store માંથી અપડેટ કરો.","नया वर्ज़न चाहिए। JK Store से अपडेट करो।")})) # a phone with the older game
func shake(c:String,d:Array):
	for i in range(1,d.size()): if not d[i] is PackedByteArray: return
	if host:
		if int(stop_at.get(c,0))>6: kick(c); return
		if d[0]=="k1" and d.size()==3 and d[1].size()==16:
			if not Safe.same(Safe.mac(rk,Safe.cat([Safe.u("1"),d[1]])),d[2]): stop_at[c]=int(stop_at.get(c,0))+1; return
			if pub.is_empty(): return # the pair is still being made: he asks again
			if not hs.has(c) or hs[c].ng!=d[1]: var nf=Safe.rnd(16); hs[c]={"ng":d[1],"nh":Safe.rnd(16),"nf":nf,"com":Safe.sha(nf)}
			var h=hs[c]; put(c,pk1(["k2",pub,h.nh,h.com,Safe.mac(rk,Safe.cat([Safe.u("2"),h.ng,h.nh,h.com,pub]))]))
		elif d[0]=="k3" and d.size()==3 and hs.has(c):
			var h=hs[c]
			if not Safe.same(Safe.mac(rk,Safe.cat([Safe.u("3"),h.ng,h.nh,d[1]])),d[2]): stop_at[c]=int(stop_at.get(c,0))+1; return
			if h.has("s"): put(c,h.s.seal(["k4",h.nf])); return
			var sec=Safe.cr.decrypt(pair,d[1]); if sec.size()!=32: return
			var s=Safe.road(sec,true,Safe.cat([h.nf,h.ng,h.nh])); h["s"]=s; var was=SS.has(c); SS[c]=s; put(c,s.seal(["k4",h.nf])); if not was: up.emit(c)
	elif d[0]=="k2" and d.size()==5 and hs.has("H") and not SS.has("H"):
		var h=hs.H
		if not Safe.same(Safe.mac(rk,Safe.cat([Safe.u("2"),h.ng,d[2],d[3],d[1]])),d[4]): return
		if not h.has("k3") or h.nh!=d[2]:
			var k=CryptoKey.new(); if k.load_from_string(d[1].get_string_from_utf8(),true)!=OK: return
			h["sec"]=Safe.rnd(32); h["nh"]=d[2]; h["com"]=d[3]; var e=Safe.cr.encrypt(k,h.sec); h["s"]=Safe.road(h.sec,false,PackedByteArray()); h["k3"]=pk1(["k3",e,Safe.mac(rk,Safe.cat([Safe.u("3"),h.ng,h.nh,e]))])
		hk_t=1.5; put("H",h.k3)
func digits(c:String)->String: return SS[c].digits if SS.has(c) else ""
# ---------- both
func send(c:String,d:Variant,sure:=true): if C.has(c) and SS.has(c): put(c,SS[c].seal(d),sure)
func put(c:String,d:PackedByteArray,sure:=true): # locked already
	var x=C[c]
	if x.k=="M":
		if host: to_c(x.id,["m",1,d],x.b)
		else: mq.pub(base+"h",lock(["m",my,d]),x.b)
		return
	var p:MultiplayerPeer=en if x.k=="L" else rtc
	if p==null or p.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED: return
	p.set_target_peer(x.id); p.transfer_mode=MultiplayerPeer.TRANSFER_MODE_RELIABLE if sure else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE; p.put_packet(d)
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
	if th: th.wait_to_finish(); th=null
	pair=null; SS.clear(); hs.clear(); Phone.lan(false); en=null; rtc=null; udp=null; ask=null; state=""; C.clear(); ice.clear(); queue_free()
