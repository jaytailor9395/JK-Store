shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
#include "res://shaders/cut.gdshaderinc"
uniform float wind = 1.0;
void vertex(){ float k=UV.y*wind; VERTEX.z+=sin(TIME*1.7+VERTEX.x*3.1+VERTEX.y)*0.045*k; VERTEX.x+=sin(TIME*1.3+VERTEX.z*2.7)*0.035*k; }
void fragment(){
	vec3 cw=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; if(!IN_SHADOW_PASS && cut_out(cw,FRAGCOORD.xy)) discard;
 float f=0.86+0.14*sin(UV.x*21.0); if(!FRONT_FACING) NORMAL=-NORMAL; ALBEDO=COLOR.rgb*f; ROUGHNESS=0.95; BACKLIGHT=COLOR.rgb*0.35; }
