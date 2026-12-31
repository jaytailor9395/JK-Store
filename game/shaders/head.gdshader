shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform sampler2D base : source_color, filter_linear_mipmap;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap;
uniform float wet = 0.35;
uniform vec3 tint = vec3(1.0); uniform vec3 hairc = vec3(0.0); uniform float hairk = 0.0;
void fragment(){
	vec3 b0 = texture(base, UV).rgb; float h0 = 1.0 - smoothstep(0.03, 0.12, dot(b0, vec3(0.33))); vec3 b = mix(b0 * tint, mix(b0, hairc * (0.25 + 9.0 * dot(b0, vec3(0.33))), hairk), h0);
	ALBEDO = b;
	NORMAL_MAP = texture(nrm, UV).rgb;
	float hair = 1.0 - smoothstep(0.02, 0.10, dot(b, vec3(0.33)));
	ROUGHNESS = mix(0.60 - wet*0.35, 0.55, hair);
	SPECULAR = mix(0.42, 0.3, hair);
}
