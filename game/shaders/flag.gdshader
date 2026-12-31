shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// a supporter's flag: the pole swings from the hands, the cloth ripples more towards its free end
#include "res://shaders/cut.gdshaderinc"
uniform vec3 c1 : source_color = vec3(0.05,0.45,0.5); uniform vec3 c2 : source_color = vec3(0.95,0.65,0.15); uniform vec3 c3 : source_color = vec3(1.0);
uniform sampler2D emb : source_color, hint_default_transparent, filter_linear_mipmap; uniform float useemb = 0.0; uniform float ex = 0.2; uniform float tm = 0.0; uniform float wind = 1.0;
varying float cl; varying float dk;
void vertex(){
	vec4 u=INSTANCE_CUSTOM; cl=step(-0.5,UV.x); float t=tm*(2.2+u.x*0.9)+u.y*40.0; float am=0.10+0.42*ex; vec3 p=VERTEX;
	if(cl>0.5){ float k=UV.x; float w=sin(UV.x*7.5-tm*(7.0+3.0*wind)+u.y*20.0+UV.y*1.2); p.z+=w*0.11*k*(0.7+0.5*wind); p.y-=k*k*0.10/(0.5+wind); dk=w*0.16*k; } else dk=0.0;
	float a=sin(t)*am+(u.z-0.5)*0.25; float c=cos(a); float s=sin(a); p=vec3(p.x*c-p.y*s,p.x*s+p.y*c,p.z+sin(t*0.7)*am*0.5*p.y*0.3);
	p.y+=0.05*ex*abs(sin(t*1.7)); VERTEX=p;
}
void fragment(){
	vec3 cw=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; if(!IN_SHADOW_PASS && cut_out(cw,FRAGCOORD.xy)) discard;

	vec3 c=vec3(0.42,0.30,0.18);
	if(cl>0.5){ // plain field, one slanted band, a volleyball in the middle
		vec2 q=(UV-vec2(0.5))*vec2(1.5,1.0); c=c1; if(abs(q.x*0.55+q.y)<0.17) c=c2; float d=length(q);
		if(useemb>0.5){ vec2 e=q/0.62+0.5; if(e.x>0.0&&e.x<1.0&&e.y>0.0&&e.y<1.0){ vec4 k=texture(emb,e); c=mix(c,k.rgb,k.a); } }
		else if(d<0.27){ c=c3; float l=min(abs(length(q-vec2(0.30,0.10))-0.27),min(abs(length(q-vec2(-0.24,0.21))-0.27),abs(length(q-vec2(-0.06,-0.31))-0.27))); if(l<0.013||d>0.247) c=c1*0.8; }
		c*=1.0+dk; }
	ALBEDO=c; ROUGHNESS=0.95; if(!FRONT_FACING) NORMAL=-NORMAL; BACKLIGHT=c*0.35*cl;
}
