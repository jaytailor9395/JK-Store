class_name UiFont
static var _c:={}
static func f(w:=700)->Font:
	if _c.has(w): return _c[w]
	var a:FontFile=load("res://ui/g%d.ttf"%w); a.fallbacks=[load("res://ui/d%d.ttf"%w),load("res://ui/l%d.ttf"%w),load("res://ui/s.ttf")]
	_c[w]=a; return a
