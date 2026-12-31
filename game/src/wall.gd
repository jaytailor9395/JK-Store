class_name Wall extends Control
# Several cameras at once, each in its own square box: beside a replay, during a review, when somebody is hurt and in the time-out
var mv; var court; var vps:=[]; var fi:=0; var k:=0.0; var mode:=""; var tk:=0.0; var names:=[]; var edge:=0.0 # when a film is made: half the width of the film
const SET={"replay":["line","net","hero","spider"],"review":["line","spider","net"],"drama":["face","crowd","umpire"],"break":["court","huddle","coach"]}
func _ready(): set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE
var pool:=[]; var per:=1; var film:=false # the four cameras are made once, before the match; opening the boxes then costs nothing
func warm():
	if pool.size(): return
	var z=224 if m_q()>0 else 168
	for i in 4:
		var v=SubViewport.new(); v.size=Vector2i(z,z); v.msaa_3d=Viewport.MSAA_DISABLED; v.render_target_update_mode=SubViewport.UPDATE_DISABLED; v.positional_shadow_atlas_size=0; v.mesh_lod_threshold=3.0; add_child(v); var c=Camera3D.new(); c.far=70; c.near=.08; v.add_child(c); c.current=true; pool.append(v)
func m_q()->int: return clampi(mv.court.get_parent().quality(),0,2) if mv and mv.court and mv.court.get_parent().has_method("quality") else 1
static func style()->int: return int(Cfg.d.get("repv",0)) # 0 the game decides, 1 four boxes, 2 one camera
func boxes(m:String)->bool:
	if not Cfg.d.get("wall",true): return false
	if m in ["replay","review"]: return style()==1 or style()==0 and (film or m_q()>0 and Engine.get_frames_per_second()>=48)
	return m_q()>0 or m=="break"
func open(m:String):
	if m==mode: return
	mode=m; for v in vps: v.render_target_update_mode=SubViewport.UPDATE_DISABLED
	vps=[]; names=[]; k=0.0; queue_redraw()
	if m=="" or not boxes(m): return
	warm(); names=SET.get(m,[]); vps=pool.slice(0,names.size()); fi=0
	for i in vps.size(): var c=vps[i].get_child(0); c.cull_mask=0xFFFFF if names[i] in ["crowd","coach","face","court"] or m_q()>1 else 0xFFFFD; place(c,names[i]); vps[i].render_target_update_mode=SubViewport.UPDATE_ONCE if i<2 or film else SubViewport.UPDATE_DISABLED
func rect(i:int)->Rect2:
	var n=vps.size(); var z=clampf(size.y*.235,120,190); var x=(size.x if edge<=0.0 else size.x*.5+edge)-z-22; var y0=96.0 if mode!="replay" else 84.0
	if mode=="break": x=22.0
	return Rect2(x+(1.0-k)*(z+40)*(-1.0 if mode=="break" else 1.0),y0+i*(z+9),z,z) if n<4 else Rect2(x-(i%2)*(z+9)+(1.0-k)*(2*z+60),y0+(i/2)*(z+9),z,z)
func place(c:Camera3D,n:String):
	if n in ["line","net","hero","spider"] and mv.rep.size()>0:
		var md=mv.rep_mode; mv.rep_mode=n; var V=mv.rep_view(); mv.rep_mode=md; c.fov=V[2]; c.look_at_from_position(V[0],V[1]); return
	var b:Vector3=mv.court.ballp.position; var S=mv.sim
	match n:
		"line":
			var L:Vector3=mv.rv.e.pos if not mv.rv.is_empty() else b; var sl=absf(absf(L.x)-Sim.HW)<absf(absf(L.z)-Sim.HL); var q=Vector3(signf(L.x)*Sim.HW,.26,L.z+(2.4 if absf(L.z)<6 else -signf(L.z)*2.4)) if sl else Vector3(L.x-signf(L.x+.01)*2.4,.26,signf(L.z)*Sim.HL); c.fov=32; c.look_at_from_position(q,Vector3(L.x,.12,L.z))
		"net": c.fov=46; c.look_at_from_position(Vector3(-6.0,3.0,0.0),Vector3(b.x*.7,2.0,b.z*.3))
		"spider": c.fov=48; c.look_at_from_position(Vector3(b.x*.6+.01,8.8,b.z*.7+.5),Vector3(b.x*.7,0,b.z*.8))
		"face": var a=mv.ath[mv.drama.who[mv.drama.who.size()-1 if mv.drama.kind!="medical" else 0]]; var h=a.bone_pos("Head"); var fy=a.rotation.y-(.55 if mv.drama.kind=="medical" else 0.0); var f=Vector3(sin(fy),.06,cos(fy)); c.fov=30; c.look_at_from_position(h+f*1.5+Vector3(0,.02,0),h+Vector3(0,-.02,0))
		"umpire": c.fov=30; c.look_at_from_position(Vector3(-3.0,3.1,1.0),Vector3(-6.15,2.75,0))
		"crowd": c.fov=34; var a=tk*.05; c.look_at_from_position(Vector3(5.4,1.7,-2.0),Vector3(9.6,1.45,-2.0+sin(a)*4.0))
		"coach": if mv.coach: var h=mv.coach.bone_pos("Head"); var cy=mv.coach.rotation.y+.75; c.fov=42; c.look_at_from_position(h+Vector3(sin(cy),.10,cos(cy))*.95,h)
		"court": var a=tk*.10; c.fov=52; c.look_at_from_position(Vector3(sin(a)*2.0,7.4,13.6*(-1.0 if mv.flip else 1.0)),Vector3(0,0.0,.8))
		"huddle": # over the heads of our team, wherever it is
			var g=Vector2.ZERO; var L=S.on[maxi(S.human,0)]
			for i in L: g+=S.pl[i].pos/L.size()
			c.fov=50; c.look_at_from_position(Vector3(g.x+.02,5.2,g.y+.8),Vector3(g.x,.9,g.y))
func _process(dt:float):
	tk+=dt
	if vps.is_empty() or mv==null or not is_instance_valid(mv): return
	k=lerpf(k,1.0,1.0-exp(-7.0*dt)); var f=Engine.get_frames_per_second(); acc+=dt*minf(110.0,(vps.size()*(30.0 if m_q()>0 else 20.0))) # so many box pictures a second, shared out evenly: every box moves smoothly
	if f<45.0 and not film: acc=minf(acc,1.0)
	var n=mini(int(acc),2 if not film else 4); acc=minf(acc-n,1.0)
	for j in n:
		var i=fi%vps.size(); fi+=1; place(vps[i].get_child(0),names[i]); vps[i].render_target_update_mode=SubViewport.UPDATE_ONCE
	if k<.995 or int(tk*2.0)!=int((tk-dt)*2.0): queue_redraw() # the frames around them hardly ever change
var acc:=0.0
func _draw():
	if vps.is_empty(): return
	var f=UiFont.f(800); var T={"court":Txt.p("મેદાન","मैदान"),"line":Txt.p("લાઇન કેમેરા","लाइन कैमरा"),"net":Txt.p("નેટ","नेट"),"hero":Txt.t("c_hero"),"spider":Txt.p("ઉપર થી","ऊपर से"),"face":Txt.p("નજીક થી","पास से"),"umpire":Txt.p("અમ્પાયર","अंपायर"),"crowd":Txt.p("પબ્લિક","पब्लिक"),"coach":Txt.t("coach"),"huddle":Txt.t("team")}
	for i in vps.size():
		var r=rect(i); draw_rect(r.grow(4),Color("f7f3ea")); draw_texture_rect(vps[i].get_texture(),r,false); var s=str(T.get(names[i],"")); var w=f.get_string_size(s,0,-1,15).x+30; draw_rect(Rect2(r.position,Vector2(w,24)),Color("0b2f36")); draw_circle(r.position+Vector2(12,12),4.0,Color("ff3b2a") if fmod(tk,1.0)<.6 else Color("7a2417")); draw_string(f,r.position+Vector2(22,18),s,0,-1,15,Color.WHITE); draw_string(f,r.position+Vector2(r.size.x-22,r.size.y-7),str(i+1),0,-1,18,Color("f5a524"))
