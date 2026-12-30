shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform sampler2D base : source_color, filter_linear_mipmap;
uniform sampler2D mask : filter_linear_mipmap;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap;
uniform sampler2D num : filter_linear_mipmap, repeat_disable, hint_default_transparent;
uniform vec3 c1 = vec3(0.02,0.42,0.45);
uniform vec3 c2 = vec3(0.05,0.12,0.2);
uniform vec3 c3 = vec3(1.0,0.65,0.1);
uniform vec3 cn = vec3(1.0);
uniform vec3 skin = vec3(1.0);
uniform float wet = 0.35;
varying float fb;
void vertex(){ fb = COLOR.r; }
void fragment(){
	vec3 b = texture(base, UV).rgb;
	vec4 m = texture(mask, UV);
	float kit = smoothstep(0.7, 0.85, m.a), sk = (1.0 - kit) * smoothstep(0.2, 0.4, m.a);
	vec3 cloth = (c1*m.r + c2*m.g + c3*m.b) / max(m.r+m.g+m.b, 0.001);
	vec2 p = UV2;
	float on = kit * step(0.86, p.y);
	vec2 bk = vec2((0.17 - p.x*-1.0) / 0.34, (1.455 - p.y) / 0.44);
	bk.x = (0.17 - p.x) / 0.34; 
	vec2 fr = vec2((0.075 + p.x) / 0.15, 0.36 + (1.31 - p.y) / 0.15 * 0.6);
	vec2 q = fb > 0.5 ? fr : bk;
	float ins = step(0.0,q.x)*step(q.x,1.0)*step(fb>0.5?0.36:0.0,q.y)*step(q.y,1.0);
	float n = texture(num, q).a * ins * on * smoothstep(0.12, 0.2, abs(fb - 0.5));
	cloth = mix(cloth, cn*0.80, n);
	float sh = b.g / 0.342; // fabric shade, linear of 0.62
	vec3 col = mix(b, b * skin, sk);
	col = mix(col, cloth * clamp(sh, 0.25, 1.7), kit);
	ALBEDO = col;
	NORMAL_MAP = texture(nrm, UV).rgb;
	NORMAL_MAP_DEPTH = 0.9;
	ROUGHNESS = mix(0.62 - wet*0.35, 0.78, kit);
	SPECULAR = mix(0.42, 0.25, kit);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = col * f * 0.06;
}
