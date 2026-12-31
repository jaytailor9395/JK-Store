class_name Gif
# Animated GIF writer: one palette of 256 colours from the pictures themselves, LZW packing. Runs in a thread.
static func encode(fr:Array,delay_cs:int,prog:Callable=Callable())->PackedByteArray:
	var w:int=fr[0].get_width(); var h:int=fr[0].get_height(); var data=[]
	for f in fr: f.convert(Image.FORMAT_RGB8); data.append(f.get_data())
	# histogram on 5 bits a channel, then cut the longest box until there are 256
	var hist=PackedInt32Array(); hist.resize(32768); var n=w*h*3
	for k in [0,data.size()/3,data.size()*2/3,data.size()-1]:
		var d:PackedByteArray=data[k]
		for i in range(0,n,9): var c=(d[i]>>3)<<10|(d[i+1]>>3)<<5|(d[i+2]>>3); hist[c]+=1
	var cols=[]
	for c in 32768: if hist[c]>0: cols.append(c)
	var boxes=[mk(cols,hist)]
	while boxes.size()<256:
		var bi=-1; var bs=0.0
		for i in boxes.size(): var b=boxes[i]; if b.c.size()>1 and b.s>bs: bs=b.s; bi=i
		if bi<0: break
		var b=boxes[bi]; var sh=[10,5,0][b.ax]; b.c.sort_custom(func(x,y): return (x>>sh)&31<(y>>sh)&31); var half=b.n/2; var acc=0; var cut=1
		for i in b.c.size()-1:
			acc+=hist[b.c[i]]; cut=i+1
			if acc>=half: break
		boxes[bi]=mk(b.c.slice(0,cut),hist); boxes.append(mk(b.c.slice(cut),hist))
	var pal=PackedByteArray(); pal.resize(768); var lut=PackedInt32Array(); lut.resize(32768); lut.fill(-1); var np=boxes.size()
	for i in np:
		var r=0; var g=0; var bl=0; var t=0
		for c in boxes[i].c: var q=hist[c]; r+=((c>>10)&31)*q; g+=((c>>5)&31)*q; bl+=(c&31)*q; t+=q; lut[c]=i
		pal[i*3]=mini(255,int(r*8.226/t)); pal[i*3+1]=mini(255,int(g*8.226/t)); pal[i*3+2]=mini(255,int(bl*8.226/t))
	var o=PackedByteArray(); o.append_array("GIF89a".to_ascii_buffer()); o.append_array([w&255,w>>8,h&255,h>>8,0xF7,0,0]); o.append_array(pal); o.append_array([0x21,0xFF,11]); o.append_array("NETSCAPE2.0".to_ascii_buffer()); o.append_array([3,1,0,0,0])
	var tab=PackedInt32Array(); tab.resize(4096*256)
	for k in data.size():
		o.append_array([0x21,0xF9,4,0,delay_cs&255,delay_cs>>8,0,0,0x2C,0,0,0,0,w&255,w>>8,h&255,h>>8,0,8]); var bits=lzw(data[k],n,lut,pal,np,tab); var at=0
		while at<bits.size(): var m=mini(255,bits.size()-at); o.append(m); o.append_array(bits.slice(at,at+m)); at+=m
		o.append(0)
		if prog.is_valid(): prog.call_deferred(float(k+1)/data.size())
	o.append(0x3B); return o
static func mk(c:Array,hist:PackedInt32Array)->Dictionary:
	var lo=[31,31,31]; var hi=[0,0,0]; var n=0
	for x in c:
		n+=hist[x]; var v=[(x>>10)&31,(x>>5)&31,x&31]
		for a in 3: lo[a]=mini(lo[a],v[a]); hi[a]=maxi(hi[a],v[a])
	var ax=0; var L=0.0
	for a in 3: var e=(hi[a]-lo[a])*[1.0,1.25,.8][a]; if e>L: L=e; ax=a
	return {"c":c,"n":n,"ax":ax,"s":L*sqrt(float(n))}
static func lzw(d:PackedByteArray,n:int,lut:PackedInt32Array,pal:PackedByteArray,np:int,tab:PackedInt32Array)->PackedByteArray:
	var o=PackedByteArray(); o.resize(n/2+4096); var op=0; tab.fill(0); var next=258; var size=9; var acc=256; var nb=9; var pre=-1
	for i in range(0,n,3):
		var c=(d[i]>>3)<<10|(d[i+1]>>3)<<5|(d[i+2]>>3); var px=lut[c]
		if px<0: px=near(c,pal,np); lut[c]=px
		if pre<0: pre=px; continue
		var k=pre<<8|px; var q=tab[k]
		if q>0: pre=q; continue
		acc|=pre<<nb; nb+=size
		while nb>=8: o[op]=acc&255; op+=1; acc>>=8; nb-=8
		if next<4096:
			tab[k]=next; next+=1
			if next>(1<<size) and size<12: size+=1
		else:
			acc|=256<<nb; nb+=size
			while nb>=8: o[op]=acc&255; op+=1; acc>>=8; nb-=8
			tab.fill(0); next=258; size=9
		pre=px
		if op>o.size()-64: o.resize(o.size()*2)
	acc|=pre<<nb; nb+=size; next+=1
	if next>(1<<size) and size<12: size+=1
	acc|=257<<nb; nb+=size
	while nb>0: o[op]=acc&255; op+=1; acc>>=8; nb-=8
	o.resize(op); return o
static func near(c:int,pal:PackedByteArray,np:int)->int:
	var r=((c>>10)&31)*8; var g=((c>>5)&31)*8; var b=(c&31)*8; var bi=0; var bd=1<<30
	for i in np:
		var x=pal[i*3]-r; var y=pal[i*3+1]-g; var z=pal[i*3+2]-b; var e=x*x+y*y+z*z
		if e<bd: bd=e; bi=i
	return bi
