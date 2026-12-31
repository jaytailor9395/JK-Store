shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// printed cloth: a flag on a pole (mode 0) or a long banner held at both ends (mode 1)
#include "res://shaders/cut.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform float ex = 0.2; uniform float tm = 0.0; uniform float wind = 1.0; uniform float mode = 0.0; uniform vec2 uvs = vec2(1.0); 
varying float cl; varying float dk; varying vec2 uo;
void vertex(){
	vec4 u=INSTANCE_CUSTOM; vec3 p=VERTEX; cl=step(-0.5,UV.x); dk=0.0; uo=u.zw;
	if(mode<0.5){
		float t=tm*(2.0+u.x*0.9)+u.y*40.0; float am=0.08+0.36*ex; if(cl>0.5){ float k=UV.x; float w=sin(UV.x*7.0-tm*(7.0+3.0*wind)+u.y*20.0+UV.y*1.2); p.z+=w*0.09*k*(0.7+0.5*wind); p.y-=k*k*0.08; dk=w*0.13*k; }
		float a=sin(t)*am; float c=cos(a); float s=sin(a); p=vec3(p.x*c-p.y*s,p.x*s+p.y*c,p.z); p.y+=0.05*ex*abs(sin(t*1.7));
	} else { float w=sin(UV.x*9.0-tm*(3.5+2.0*wind)+u.x*9.0)*sin(UV.x*3.1416); p.z+=w*0.05*wind; p.y+=0.10*ex*abs(sin(tm*3.1+u.x*20.0+UV.x*1.5))-0.05*sin(UV.x*3.1416); dk=w*0.10; }
	VERTEX=p;
}
void fragment(){
	vec3 cw=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; if(!IN_SHADOW_PASS && cut_out(cw,FRAGCOORD.xy)) discard;
 vec3 c=vec3(0.36,0.26,0.16); if(cl>0.5){ vec2 q=UV; if(!FRONT_FACING) q.x=1.0-q.x; c=texture(tex,q*uvs+uo*(1.0-uvs)).rgb*(1.0+dk); } ALBEDO=c; ROUGHNESS=0.95; if(!FRONT_FACING) NORMAL=-NORMAL; BACKLIGHT=c*0.25*cl; }
