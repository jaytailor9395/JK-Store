shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha, diffuse_burley;
uniform sampler2D base : source_color, filter_linear_mipmap;
void fragment(){
	vec4 b = texture(base, UV);
	ALBEDO = b.rgb; ALPHA = b.a; ROUGHNESS = 0.6; SPECULAR=0.2;
}
