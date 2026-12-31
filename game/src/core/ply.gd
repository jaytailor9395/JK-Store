class_name Ply extends RefCounted
# One player inside the rules simulation
var i:=0; var team:=0; var name:=""; var num:=""; var role:="OH"; var head:=0; var body:="b0"; var h:=1.0
var spd:=0.6; var jmp:=0.6; var pw:=0.6; var rec:=0.6; var st:=0.6; var blk:=0.6; var srv:=0.6
var pos:=Vector2.ZERO; var vel:=Vector2.ZERO; var yaw:=0.0; var tgt:=Vector2.ZERO; var fast:=1.0; var react:=0.0
var y:=0.0; var vy:=0.0; var t_jump:=-1.0 # planned take-off time
var eye:=-1; var hurt:=false # between rallies: who he is facing; sitting hurt
var act:=""; var act_t0:=0.0; var act_sp:=1.0; var busy:=0.0 # animation clip, its start time, locked until
var stance:="ready"; var lunge:=Vector2.ZERO; var lunge_t:=0.0
var hand:=0.0; var knee:=0.0; var zip:=0.0; var slowt:=0.0 # a stinging palm, sore knees (0..1), and how long the glucose still works (points)
var via:=[]; var idx:=-1; var off:=false; var sta:=1.0; var look:={}; var cele:="cheer"; var who:="" # off: this place is empty; sta: stamina; who: person playing it in a room
var stats:={"kill":0,"block":0,"ace":0,"dig":0,"set":0,"err":0}
func down()->bool: return act in ["dive","pancake","sprawl"]
func air()->bool: return y>0.001 or vy>0.0
func reach()->float: return 2.28*h

func eff()->float: return lerpf(0.74,1.0,clampf(sta/0.55,0.0,1.0))*(1.0-0.05*knee)*(1.03 if zip>0.0 else 1.0) # tired legs and sore knees: slower and lower
const SWAP:=["name","num","head","body","h","spd","jmp","pw","rec","st","blk","srv","look","cele","sta","stats","nm","idx","hand","knee","zip"]
var nm:="" # name printed on the shirt, when it is not the player's own
