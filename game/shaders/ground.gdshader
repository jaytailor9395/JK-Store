shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lm : filter_linear;
uniform vec3 lines : source_color = vec3(0.93,0.92,0.87);
uniform float wet = 0.0; uniform float pool = 0.0; uniform float dropk = 1.0; uniform float tm = 0.0; uniform vec2 hs = vec2(4.5,9.0); uniform vec4 tin : source_color = vec4(1.0,1.0,1.0,0.0); uniform vec4 tout : source_color = vec4(1.0,1.0,1.0,0.0);
uniform sampler2D prm : filter_linear, hint_default_transparent, repeat_disable; uniform float prk = 0.0; uniform vec2 sd = vec2(0.5,0.3); // what the players' feet have done to the ground
varying vec3 wp;
float h21(vec2 q){ q=fract(q*vec2(0.1031,0.1030)); q+=dot(q,q.yx+33.33); return fract((q.x+q.y)*q.x*13.7); }
float vn(vec2 q){ vec2 i=floor(q); vec2 f=fract(q); f=f*f*(3.0-2.0*f); return mix(mix(h21(i),h21(i+vec2(1.0,0.0)),f.x),mix(h21(i+vec2(0.0,1.0)),h21(i+vec2(1.0,1.0)),f.x),f.y); } // low and high places of the plot
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
float seg(vec2 p, vec2 a, vec2 b, float w){ vec2 q=abs(p-(a+b)*0.5)-abs(b-a)*0.5; return max(q.x,q.y)-w; }
void fragment(){
	vec2 p=wp.xz; vec3 a=texture(tex,UV).rgb; vec3 b=texture(tex,UV*0.37+vec2(0.31,0.17)).rgb; vec3 c=mix(a,b,0.42);
	// play wears the soil: smoother and a little lighter inside the court
	float inn=smoothstep(1.2,-1.5,max(abs(p.x)-hs.x-0.1,abs(p.y)-hs.y-0.2)); c=mix(c,c*vec3(1.13,1.09,1.03)+vec3(0.018,0.012,0.0),inn*0.8);
	{ // painted or matted courts: the soil's grain stays visible under the colour
		float lu=dot(a,vec3(0.3,0.5,0.2)); float box=max(abs(p.x)-hs.x,abs(p.y)-hs.y); float fe=max(fwidth(box),0.01); float ii=smoothstep(fe,-fe,box); float oo=(1.0-ii)*smoothstep(1.55,1.35,box);
		c=mix(c,tin.rgb*(0.55+1.35*lu),tin.a*ii); c=mix(c,tout.rgb*(0.55+1.35*lu),tout.a*oo); }
	vec2 q0=abs(p); float d=min(max(abs(q0.x-hs.x+0.025),q0.y-hs.y),max(abs(q0.y-hs.y+0.025),q0.x-hs.x)); d=min(d,max(q0.y,q0.x-hs.x)); if(hs.y>8.0) d=min(d,max(abs(q0.y-3.0),q0.x-hs.x)); d-=0.025;
	float w=max(fwidth(d),0.004); float wear=smoothstep(0.18,0.62,texture(tex,p*0.9).g*1.35+texture(tex,p*0.13).g*0.25);
	float ln=smoothstep(w,-w*0.4,d-0.012+0.02*(1.0-texture(tex,p*2.3).g))*mix(0.55,0.97,wear);
	c=mix(c,lines*(0.72+0.4*a.g),ln);
	if(prk>0.0){ // footprints, slides and ball marks: pressed soil is darker, the pushed-up edge catches the light
		vec2 u=(p+vec2(7.0,12.0))/vec2(14.0,24.0);
		if(u.x>0.0&&u.y>0.0&&u.x<1.0&&u.y<1.0){
			vec4 q=texture(prm,u); float hx=texture(prm,u+vec2(0.0012,0.0)).g-texture(prm,u+vec2(0.0012,0.0)).r-(q.g-q.r); float hz=texture(prm,u+vec2(0.0,0.0007)).g-texture(prm,u+vec2(0.0,0.0007)).r-(q.g-q.r);
			float box=max(abs(p.x)-hs.x,abs(p.y)-hs.y); float mat=max(tin.a*step(box,0.0),tout.a*step(0.0,box)*step(box,1.45)); float li=clamp(-(hx*sd.x+hz*sd.y)*0.7,-0.28,0.28);
			vec3 soil=c*(1.0-0.34*q.r+0.16*q.g+li); vec3 dusty=mix(c,vec3(0.62,0.47,0.31)*(0.7+0.5*a.g),clamp(q.r*0.55+q.g*0.22,0.0,0.62)); c=mix(c,mix(soil,dusty,mat),prk); }
	}
	vec3 l=texture(lm,UV2).rgb; ALBEDO=c; AO=clamp(l.g*1.04,0.0,1.0); AO_LIGHT_AFFECT=0.12; ROUGHNESS=0.95; SPECULAR=0.12;
	NORMAL_MAP=texture(nrm,UV).rgb; NORMAL_MAP_DEPTH=mix(1.0,0.35,ln);
	if(wet>0.01){ // rain: dark soil, then mud, then standing water that mirrors the sky; drops ring in it
		float n=vn(p*0.62+vec2(40.0,71.0))*0.62+vn(p*1.7+vec2(90.0,31.0))*0.26+vn(p*5.1+vec2(20.0,57.0))*0.12+(a.g-0.2)*0.25; float th=mix(0.10,0.70,pool)-0.05*inn*(1.0-pool); float pud=smoothstep(th+0.018,th-0.022,n)*wet; float rim=smoothstep(th+0.11,th,n)*wet;
		vec3 dk=c*mix(vec3(1.0),vec3(0.50,0.46,0.44),wet); vec3 mud=mix(vec3(0.115,0.075,0.045),vec3(0.21,0.145,0.092),a.g)*(0.75+0.5*b.g); float painted=max(tin.a*inn,tout.a*(1.0-inn)); dk=mix(dk,mud,rim*(0.35+0.55*pool)*mix(1.0,0.62,painted));
		if(prk>0.0){ vec2 u2=(p+vec2(7.0,12.0))/vec2(14.0,24.0); if(u2.x>0.0&&u2.y>0.0&&u2.x<1.0&&u2.y<1.0){ float pr=texture(prm,u2).r; dk=mix(dk,mud*0.72,pr*wet*(0.45+0.4*pool)); pud=max(pud,pr*smoothstep(0.45,0.9,pool)*0.7*wet); } }
		float sh=smoothstep(th-0.16,th,n); ALBEDO=mix(dk,mix(c*0.20,mud*0.50,0.45+0.35*pool)*(0.65+0.6*sh),pud); ROUGHNESS=mix(mix(0.95,0.58,wet),0.05,pud); SPECULAR=mix(0.12,mix(0.26,0.55,pud),wet);
		vec2 g=floor(p*2.6); float r0=fract(sin(dot(g,vec2(12.7,78.2)))*43758.5); float ph=fract(tm*(0.8+0.5*r0)+r0*7.0); vec2 o=fract(p*2.6)-0.5-(vec2(r0,fract(r0*17.0))-0.5)*0.5; float rg=length(o); float rr=smoothstep(0.05,0.0,abs(rg-ph*0.42))*(1.0-ph)*pud*step(fract(r0*91.0),0.15+0.85*dropk);
		float sp=smoothstep(0.030,0.0,rg)*step(ph,0.10)*step(fract(r0*91.0),dropk)*wet*(1.0-pud);
		NORMAL_MAP_DEPTH=mix(NORMAL_MAP_DEPTH,0.05,pud); ALBEDO+=rr*0.16+sp*0.10;
	}
}
