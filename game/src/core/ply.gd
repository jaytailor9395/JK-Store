class_name Ply extends RefCounted
# One player inside the rules simulation
var i:=0; var team:=0; var name:=""; var num:=""; var role:="OH"; var head:=0; var body:="b0"; var h:=1.0
var spd:=0.6; var jmp:=0.6; var pw:=0.6; var rec:=0.6; var st:=0.6; var blk:=0.6; var srv:=0.6
var pos:=Vector2.ZERO; var vel:=Vector2.ZERO; var yaw:=0.0; var tgt:=Vector2.ZERO; var fast:=1.0; var react:=0.0
var y:=0.0; var vy:=0.0; var t_jump:=-1.0 # planned take-off time
var act:=""; var act_t0:=0.0; var act_sp:=1.0; var busy:=0.0 # animation clip, its start time, locked until
var stance:="ready"; var lunge:=Vector2.ZERO; var lunge_t:=0.0
var stats:={"kill":0,"block":0,"ace":0,"dig":0,"set":0,"err":0}
func down()->bool: return act in ["dive","pancake","sprawl"]
func air()->bool: return y>0.001 or vy>0.0
func reach()->float: return 2.28*h
