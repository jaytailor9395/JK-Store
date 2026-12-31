shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://shaders/cut.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D vp : filter_nearest, repeat_disable; uniform sampler2D vn : filter_nearest, repeat_disable;
uniform float fr = 20.0; uniform float fps = 6.0; uniform float tm = 0.0; uniform float off = 0.0; uniform float clap = 0.0; uniform vec3 vest : source_color = vec3(1.0,0.35,0.05);
void vertex(){
	int id=VERTEX_ID; float a=mod(tm*fps+off,fr); int i0=int(a); int i1=int(mod(a+1.0,fr)); float k=fract(a);
	vec3 p=mix(texelFetch(vp,ivec2(id,i0),0).xyz,texelFetch(vp,ivec2(id,i1),0).xyz,k); vec3 n=texelFetch(vn,ivec2(id,i0),0).xyz*2.0-1.0;
	if(clap>0.01){ float b=mod(tm*10.0+off,fr); int j0=int(b)+int(fr); int j1=int(mod(b+1.0,fr))+int(fr); vec3 q=mix(texelFetch(vp,ivec2(id,j0),0).xyz,texelFetch(vp,ivec2(id,j1),0).xyz,fract(b)); p=mix(p,q,clap); n=mix(n,texelFetch(vn,ivec2(id,j0),0).xyz*2.0-1.0,clap); }
	VERTEX=p; NORMAL=normalize(n);
}
void fragment(){
	vec3 cw=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; if(!IN_SHADOW_PASS && cut_out(cw,FRAGCOORD.xy)) discard;
 vec4 c=texture(tex,UV); float l=dot(c.rgb,vec3(0.33)); ALBEDO=mix(c.rgb,vest*(0.45+l*1.3),COLOR.r); ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=0.4; ROUGHNESS=0.9; }
