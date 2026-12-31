class_name Gate extends Node
# Asked when the game opens and between matches, never during one: is the game under repair, is a new version compulsory, did it come from JK Store?
const RAW="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/store/"; const PKG="com.jk.volleyball"
var m; var maint:={}; var newest:=0; var at:=-9999.0; var why:=""; var outside:=false; var real:=false
static func boot(): return Engine.get_meta("boot") if Engine.has_meta("boot") else null
static func code()->int: return int(ProjectSettings.get_setting("jk/code",0))
static func patch()->int: var b=boot(); return int(b.n) if b else 0
static func ver()->String: var n=patch(); return str(ProjectSettings.get_setting("application/config/version"))+("  "+Txt.p("પેચ %d","पैच %d")%n if n>0 else "")
func _ready():
	real=Phone.pkg()==PKG # the test copy is handed over by hand, so only the real one asks these two questions
	outside=real and Phone.from()!="com.jk.store"; newest=int(Cfg.d.get("ver",0)); look()
static func open_at(u:String)->float:
	# "2027-01-05 18:00" India time -> seconds
	var r=RegEx.new(); r.compile("^(\\d{4}-\\d\\d-\\d\\d)[ T]?(\\d\\d:\\d\\d)?"); var q=r.search(u); return float(Time.get_unix_time_from_datetime_string(q.get_string(1)+"T"+(q.get_string(2) if q.get_string(2)!="" else "23:59")+":00"))-19800.0 if q else 0.0
func look():
	at=Time.get_ticks_msec()/1000.0; var base=OS.get_environment("GATE") if OS.has_environment("GATE") else RAW
	fetch(base+PKG+"/maintenance.json",func(j): maint=j if j.get("on",false) is bool and j.get("on",false) else {}; judge())
	if real: fetch(base+"apps.json",func(j):
		for a in j.get("apps",[]): if a is Dictionary and a.get("package","")==PKG: newest=int(a.get("versionCode",0)); Cfg.d["ver"]=newest; Cfg.save()
		judge())
func fetch(u:String,cb:Callable):
	var r=HTTPRequest.new(); r.timeout=10.0; add_child(r); r.request_completed.connect(func(res,c,_h,body): r.queue_free(); var j=JSON.parse_string(body.get_string_from_utf8().trim_prefix("\ufeff")) if res==0 and c==200 else null; if j is Dictionary: cb.call(j))
	r.request(u+("?t=%d"%int(Time.get_unix_time_from_system()/60.0) if u.begins_with("https") else ""))
func shut()->String:
	# "" = come in
	if outside: return "outside"
	if real and newest>code(): return "update"
	if not maint.is_empty(): var u=open_at(str(maint.get("until",""))); if u==0.0 or Time.get_unix_time_from_system()+Prog.skew<u: return "maint"
	return ""
func judge():
	# an answer came: close the menus or open them again; a match or a room is never touched
	var s=shut()
	if s!="" and m.state in ["home","page","setup","team","ask"]: page()
	elif s=="" and m.state=="shut": m.home()
func _process(_d):
	# the menu stays honest when it is left open
	if m.state in ["home","shut"] and Time.get_ticks_msec()/1000.0-at>(60.0 if m.state=="shut" else 600.0): look()
func page():
	var k=shut(); m.state="shut"; var s=m.screen(); var bg=ColorRect.new(); bg.color=Color(.03,.09,.11,.90); m.put(bg,0,0,1,1); var v=VBoxContainer.new(); v.alignment=BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation",20); m.put(v,0,0,1,1,140,30,-140,-30); s.move_child(bg,0)
	var gu=Txt.lang=="gu"; var h={"outside":Txt.p("આ ગેમ JK Store માંથી ઇન્સ્ટોલ કરો","यह गेम JK Store से इंस्टॉल करो"),"update":Txt.p("અપડેટ જરૂરી છે","अपडेट ज़रूरी है"),"maint":Txt.p("થોડી વાર માં પાછા આવીએ","थोड़ी देर में लौटते हैं")}[k]
	var b={"outside":Txt.p("JK Store ખોલો અને Verify દબાવો. તમારી રમત સચવાયેલી રહેશે.","JK Store खोलो और Verify दबाओ। आपका खेल सुरक्षित रहेगा।"),"update":Txt.p("JK Store માં નવું વર્ઝન તૈયાર છે. તમારી રમત સચવાયેલી રહેશે.","JK Store में नया वर्ज़न तैयार है। आपका खेल सुरक्षित रहेगा।"),"maint":str(maint.get("gu" if gu else "hi","")) if str(maint.get("gu" if gu else "hi",""))!="" else Txt.p("ગેમ માં કામ ચાલુ છે. તમારી રમત સચવાયેલી છે.","गेम में काम चल रहा है। आपका खेल सुरक्षित है।")}[k]
	m.pg.text(v,h,50,UI.AMB,1); m.pg.text(v,b,28,UI.WHITE,1); if k=="maint" and str(maint.get("until",""))!="": m.pg.text(v,Txt.p("ક્યાં સુધી: ","कब तक: ")+str(maint.until),24,Color(1,1,1,.75),1)
	var f=HBoxContainer.new(); f.alignment=BoxContainer.ALIGNMENT_CENTER; f.add_theme_constant_override("separation",18); v.add_child(f)
	var o=UI.btn(Txt.p("ફરી તપાસો","फिर देखो") if k=="maint" else Txt.p("JK Store ખોલો","JK Store खोलो"),func(): m.sfx.click(); if k=="maint": look() elif OS.shell_open("jkstore://app?id="+PKG)!=OK: OS.shell_open("https://jaytailor9395.github.io/app/"+PKG+"/"),30,UI.RED); o.custom_minimum_size=Vector2(320,70); f.add_child(o); f.add_child(UI.btn(Txt.p("બંધ કરો","बंद करो"),func(): get_tree().quit(),24,Color(1,1,1,.12)))
