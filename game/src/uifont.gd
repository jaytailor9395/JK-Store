class_name UiFont
static var _c:={}
static func f(w:=700)->Font:
	if _c.has(w): return _c[w]
	var a:FontFile=load("res://ui/g%d.woff2"%w); a=a.duplicate(); a.fallbacks=[load("res://ui/d%d.woff2"%w),load("res://ui/l%d.woff2"%w)]
	_c[w]=a; return a
