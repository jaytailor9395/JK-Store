class_name Safe extends RefCounted
# The locked road between two phones. A fresh RSA pair is made for every room and forgotten afterwards; the room code proves who is asking;
# then every message, tap and voice piece is AES-256 locked and signed (HMAC-SHA256) with a counter, so nobody in between can read, change or repeat it.
const MAX_IN:=4096; const MAX_OUT:=400000
static var cr:Crypto=Crypto.new()
static func mac(k:PackedByteArray,d:PackedByteArray)->PackedByteArray: return cr.hmac_digest(HashingContext.HASH_SHA256,k,d)
static func u(s:String)->PackedByteArray: return s.to_utf8_buffer()
static func cat(L:Array)->PackedByteArray:
	var o=PackedByteArray()
	for x in L: o.append_array(x)
	return o
static func slow(s:String,n:=60000)->PackedByteArray: # a short room code turned into a key, made slow on purpose so that codes cannot be tried by the million
	var h=HashingContext.new(); var k=s.sha256_buffer(); var salt=u("jk volleyball room 5")
	for i in n: h.start(HashingContext.HASH_SHA256); h.update(k); h.update(salt); k=h.finish()
	return k
static func rnd(n:int)->PackedByteArray: return cr.generate_random_bytes(n)
static func sha(b:PackedByteArray)->PackedByteArray: var h=HashingContext.new(); h.start(HashingContext.HASH_SHA256); h.update(b); return h.finish()
static func same(a:PackedByteArray,b:PackedByteArray)->bool: return a.size()==b.size() and cr.constant_time_compare(a,b)
# ---------- one road: keys for each direction
var tx:PackedByteArray; var rx:PackedByteArray; var txm:PackedByteArray; var rxm:PackedByteArray; var tiv:PackedByteArray; var riv:PackedByteArray; var n:=0; var hi:=0; var seen:={}; var digits:=""; var bad:=0
static func road(secret:PackedByteArray,host:bool,say:PackedByteArray)->Safe:
	var s=Safe.new(); var a="h" if host else "g"; var b="g" if host else "h"
	var K=func(t): return mac(secret,u(t))
	s.tx=K.call(a+" key"); s.txm=K.call(a+" mac"); s.tiv=K.call(a+" iv"); s.rx=K.call(b+" key"); s.rxm=K.call(b+" mac"); s.riv=K.call(b+" iv")
	var q=mac(secret,cat([u("say"),say])); var v=(q[0]<<24|q[1]<<16|q[2]<<8|q[3])%1000000; s.digits="%03d %03d"%[v/1000,v%1000]; return s
func seal(d:Variant)->PackedByteArray:
	n+=1; var c=PackedByteArray(); c.resize(8); c.encode_u64(0,n); var b=var_to_bytes(d); var p=16-b.size()%16
	for i in p: b.append(p)
	var a=AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT,tx,mac(tiv,c).slice(0,16)); var o=PackedByteArray([2]); o.append_array(c); o.append_array(a.update(b)); a.finish(); o.append_array(mac(txm,o).slice(0,16)); return o
func open(o:PackedByteArray)->Variant: # null = not from our friend, or already seen
	var z=o.size()
	if z<41 or o[0]!=2 or (z-25)%16: return null
	if not same(mac(rxm,o.slice(0,z-16)).slice(0,16),o.slice(z-16)): bad+=1; return null
	var c=o.slice(1,9); var k=c.decode_u64(0)
	if k<=hi-1024 or seen.has(k): return null
	seen[k]=1; hi=maxi(hi,k)
	if seen.size()>2400: for q in seen.keys(): if q<=hi-1024: seen.erase(q)
	var a=AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT,rx,mac(riv,c).slice(0,16)); var b=a.update(o.slice(9,z-16)); a.finish(); var p=b[-1]
	return bytes_to_var(b.slice(0,b.size()-p)) if p>0 and p<=16 else null
