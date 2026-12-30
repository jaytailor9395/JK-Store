shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float shake = 0.0; uniform vec2 at = vec2(0.0,0.0);
void vertex(){
	float edge = clamp(1.0-abs(VERTEX.x)/4.9,0.0,1.0);
	float d = length(vec2(VERTEX.x-at.x, VERTEX.y-at.y));
	VERTEX.z += sin(TIME*0.9+VERTEX.x*0.8)*0.012*edge + shake*exp(-d*0.9)*edge*cos(d*5.0-TIME*22.0)*0.16;
}
void fragment(){ vec4 c=texture(tex,UV); ALBEDO=c.rgb; ALPHA=c.a; ROUGHNESS=0.9; }
