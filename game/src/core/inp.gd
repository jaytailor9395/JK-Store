class_name Inp extends RefCounted
# What one person is pressing. The phone's own player and every friend in a room each have one.
var mv:=Vector2.ZERO; var tap_t:=-9.0; var tap2:=false; var charge_t:=-1.0; var jump:=false; var lag:=0.0; var q:=-1.0
func clear(): tap_t=-9.0; tap2=false
