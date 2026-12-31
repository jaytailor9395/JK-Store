shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// one surface for a whole vehicle or building piece: colour and baked shade in COLOR, UV = roughness, metal, UV2 = lamp, paint
#include "res://shaders/cut.gdshaderinc"
uniform vec3 paint : source_color = vec3(0.8); uniform float night = 0.0; uniform float dusty = 0.0; uniform float wet = 0.0;
varying float hy;
void vertex(){ hy = VERTEX.y; }
void fragment(){
	vec3 cw=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz; if(!IN_SHADOW_PASS && cut_out(cw,FRAGCOORD.xy)) discard;

	vec3 c = COLOR.rgb * mix(vec3(1.0), paint, UV2.y); float d = dusty * smoothstep(0.75, 0.05, hy) * (0.55 + 0.45*sin(hy*31.0+UV.x*9.0)); // road dust low on the body
	ALBEDO = mix(c, vec3(0.33,0.25,0.17)*(0.35+0.65*COLOR.g), clamp(d,0.0,0.6)); ROUGHNESS = clamp(mix(UV.x, 0.85, d) - wet*0.25, 0.04, 1.0); METALLIC = UV.y * (1.0 - d); SPECULAR = mix(0.5, 0.65, UV2.y);
	EMISSION = COLOR.rgb * UV2.x * mix(0.05, 2.4, night);
}
