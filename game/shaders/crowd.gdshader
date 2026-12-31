shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://shaders/cut.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D vp : filter_nearest, repeat_disable; uniform sampler2D vn : filter_nearest, repeat_disable;
uniform float fr = 20.0; uniform float fps = 10.0; uniform vec4 ex = vec4(0.0); uniform float tm = 0.0; uniform float dim = 1.0;
void vertex(){
	vec4 u=INSTANCE_CUSTOM; float e=u.y<0.5?ex.x:(u.y<1.5?ex.y:ex.z); int id=VERTEX_ID; float wa=0.0;
	if(ex.w>=0.0){ vec3 o=(MODEL_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz; float a=atan(o.x,o.z)/6.2831853+0.5; float d=abs(fract(a-ex.w+0.5)-0.5); wa=smoothstep(0.085,0.015,d); e=max(e,wa*0.98); }
	float f=(tm*(0.88+0.24*u.x)+u.x*7.0)*fps; float a=mod(f,fr); int i0=int(a); int i1=int(mod(a+1.0,fr)); float k=fract(a);
	float st=0.0; float r=u.z; float w=smoothstep(r-0.06,r+0.10,e); float ch=e>r*0.55+0.5?2.0:1.0; int o=int(ch)*int(fr);
	vec3 p=mix(texelFetch(vp,ivec2(id,i0),0).xyz,texelFetch(vp,ivec2(id,i1),0).xyz,k); vec3 n=texelFetch(vn,ivec2(id,i0),0).xyz*2.0-1.0;
	if(w>0.01){ vec3 q=mix(texelFetch(vp,ivec2(id,i0+o),0).xyz,texelFetch(vp,ivec2(id,i1+o),0).xyz,k); p=mix(p,q,w); n=mix(n,texelFetch(vn,ivec2(id,i0+o),0).xyz*2.0-1.0,w); if(ch>1.5) p.y+=max(abs(sin(f*0.62+u.x*9.0))*0.11*step(0.5,u.w),wa*0.16)*w; }
	VERTEX=p; NORMAL=normalize(n);
}
void fragment(){
	vec3 cw=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; if(!IN_SHADOW_PASS && cut_out(cw,FRAGCOORD.xy)) discard;
	vec4 c=texture(tex,UV); ALBEDO=c.rgb*dim; ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=0.4; ROUGHNESS=0.9; }
