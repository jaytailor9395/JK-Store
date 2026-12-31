shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha, diffuse_burley;
uniform sampler2D base : source_color, filter_linear_mipmap;
uniform vec3 hairc = vec3(0.0); uniform float hairk = 0.0;
void fragment(){
	vec4 b = texture(base, UV); b.rgb = mix(b.rgb, hairc * (0.25 + 7.0 * dot(b.rgb, vec3(0.33))), hairk);
	ALBEDO = b.rgb; ALPHA = b.a; ROUGHNESS = 0.6; SPECULAR=0.2;
}
