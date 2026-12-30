shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform sampler2D base : source_color, filter_linear_mipmap;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap;
uniform float wet = 0.35;
uniform vec3 tint = vec3(1.0);
void fragment(){
	vec3 b = texture(base, UV).rgb * tint;
	ALBEDO = b;
	NORMAL_MAP = texture(nrm, UV).rgb;
	float hair = 1.0 - smoothstep(0.02, 0.10, dot(b, vec3(0.33)));
	ROUGHNESS = mix(0.60 - wet*0.35, 0.55, hair);
	SPECULAR = mix(0.42, 0.3, hair);
}
