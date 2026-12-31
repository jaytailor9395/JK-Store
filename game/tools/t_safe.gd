extends SceneTree
# the lock itself: speed, a changed letter, a repeated message, a wrong code
func _init():
	var t=Time.get_ticks_usec(); var k=Safe.slow("TEST7"); print("slow key ms ",(Time.get_ticks_usec()-t)/1000.0); t=Time.get_ticks_usec(); var pr=Crypto.new().generate_rsa(2048); print("rsa ms ",(Time.get_ticks_usec()-t)/1000.0)
	var sec=Safe.rnd(32); var n=Safe.rnd(48); var A=Safe.road(sec,true,n); var B=Safe.road(sec,false,n); print("digits ",A.digits," ",B.digits); var snap=PackedByteArray(); snap.resize(254); var d=["s",snap]; t=Time.get_ticks_usec(); var last
	for i in 1000: last=A.seal(d)
	print("seal us ",(Time.get_ticks_usec()-t)/1000.0," size ",last.size()); t=Time.get_ticks_usec()
	for i in 1000: var o=A.seal(d); if B.open(o)!=d: print("BAD open")
	print("seal+open us ",(Time.get_ticks_usec()-t)/1000.0); var o=A.seal(["hi",7]); var x=o.duplicate(); x[20]^=1; print("changed: ",B.open(x)," once: ",B.open(o)," again: ",B.open(o)," back to sender: ",A.open(A.seal([1])))
	var e=Safe.cr.encrypt(pr,sec); t=Time.get_ticks_usec(); print("rsa ok ",Safe.cr.decrypt(pr,e)==sec," ms ",(Time.get_ticks_usec()-t)/1000.0); quit()
