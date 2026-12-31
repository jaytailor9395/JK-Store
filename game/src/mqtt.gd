class_name Mqtt extends Node
# Tiny MQTT-over-WebSocket client. Phones on different networks use a free public broker only to find each other;
# everything sent through it is locked with a key made from the room code.
signal got(topic:String,data:PackedByteArray,b:int)
signal ready_(b:int)
static var HOSTS:=["wss://broker.emqx.io:8084/mqtt","wss://broker.hivemq.com:8884/mqtt","wss://test.mosquitto.org:8081/mqtt"]
var S:=[]; var subs:=[]; var up:=0
func open():
	for h in HOSTS: S.append({"ws":null,"ok":false,"t":0.0,"h":h,"buf":PackedByteArray(),"wait":0.0,"sent":false})
static func s16(t:String)->PackedByteArray: var u=t.to_utf8_buffer(); var o=PackedByteArray([u.size()>>8,u.size()&255]); o.append_array(u); return o
static func pk(h:int,b:PackedByteArray)->PackedByteArray:
	var o=PackedByteArray([h]); var n=b.size()
	while true:
		var d=n&127; n>>=7; o.append(d|128 if n>0 else d)
		if n==0: break
	o.append_array(b); return o
func sub(t:String):
	subs.append(t)
	for x in S: if x.ok: put_sub(x,t)
func unsub(t:String):
	if not t in subs: return
	subs.erase(t); var b=PackedByteArray([0,9]); b.append_array(s16(t))
	for x in S: if x.ok: x.ws.send(pk(0xA2,b))
func put_sub(x:Dictionary,t:String): var b=PackedByteArray([0,1+subs.find(t)]); b.append_array(s16(t)); b.append(0); x.ws.send(pk(0x82,b))
func pub(t:String,d:PackedByteArray,only:=-1,keep:=false)->bool: # keep: the broker holds the last one for whoever comes later
	var b=s16(t); b.append_array(d); var p=pk(0x31 if keep else 0x30,b); var ok=false
	for i in S.size(): if S[i].ok and (only<0 or only==i): ok=S[i].ws.send(p)==OK or ok
	return ok
func _process(dt:float):
	for i in S.size():
		var x=S[i]
		if x.ws==null:
			x.wait-=dt
			if x.wait>0.0: continue
			x.ws=WebSocketPeer.new(); x.ws.supported_protocols=PackedStringArray(["mqtt"]); x.ws.inbound_buffer_size=1<<18; x.ws.outbound_buffer_size=1<<18; x.sent=false; x.buf.clear(); x.t=0.0
			if x.ws.connect_to_url(x.h)!=OK: x.ws=null; x.wait=6.0; continue
		x.ws.poll(); x.t+=dt
		match x.ws.get_ready_state():
			WebSocketPeer.STATE_OPEN:
				if not x.sent: x.sent=true; x.t=0.0; var b=s16("MQTT"); b.append_array([4,2,0,40]); b.append_array(s16("jkvb%08x%04x"%[randi(),randi()&0xffff])); x.ws.send(pk(0x10,b))
				if x.ok and x.t>15.0: x.t=0.0; x.ws.send(PackedByteArray([0xC0,0]))
				while x.ws.get_available_packet_count()>0: x.buf.append_array(x.ws.get_packet())
				eat(x,i)
			WebSocketPeer.STATE_CLOSED: x.ws=null; x.wait=4.0; if x.ok: x.ok=false; up-=1
			WebSocketPeer.STATE_CONNECTING: if x.t>9.0: x.ws.close(); x.ws=null; x.wait=5.0
func eat(x:Dictionary,i:int):
	while x.buf.size()>=2:
		var n=0; var m=0; var k=1
		while true:
			if k>=x.buf.size(): return
			n|=(x.buf[k]&127)<<m; m+=7; k+=1
			if x.buf[k-1]<128 or k>4: break
		if x.buf.size()<k+n: return
		var h=x.buf[0]; var b:PackedByteArray=x.buf.slice(k,k+n); x.buf=x.buf.slice(k+n)
		match h>>4:
			2:
				if b.size()>1 and b[1]==0:
					x.ok=true; up+=1
					for t in subs: put_sub(x,t)
					ready_.emit(i)
			3: var L=b[0]<<8|b[1]; got.emit(b.slice(2,2+L).get_string_from_utf8(),b.slice(2+L),i)
func close():
	for x in S: if x.ws: x.ws.close()
	S.clear(); up=0
