shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://shaders/cut.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform float wind = 1.0;
void vertex(){
	float k=smoothstep(1.0,6.0,VERTEX.y); float t=TIME*1.3;
	VERTEX.x+=(sin(t+VERTEX.x*0.7+VERTEX.z)*0.05+sin(t*2.7+VERTEX.y*3.0+VERTEX.x*5.0)*0.018)*k*wind; VERTEX.z+=cos(t*0.9+VERTEX.z*0.8)*0.04*k*wind;
}
void fragment(){
	vec3 cw=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; if(!IN_SHADOW_PASS && cut_out(cw,FRAGCOORD.xy)) discard;
	vec4 c=texture(tex,UV); if(!FRONT_FACING) NORMAL=-NORMAL; ALBEDO=c.rgb*COLOR.rgb; ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=0.38; ROUGHNESS=0.7; BACKLIGHT=c.rgb*vec3(0.45,0.55,0.18); AO=COLOR.r; AO_LIGHT_AFFECT=0.2; }
