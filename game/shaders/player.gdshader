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
uniform float wet = 0.35; uniform float sweat = 0.0; uniform float dirt = 0.0;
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
	float nn = texture(nrm, UV*3.1).r*0.6 + texture(base, UV*2.3).g*0.4; float back = 1.0 - smoothstep(0.42, 0.58, fb);
	if (sweat > 0.01) { // the shirt gets dark where a body really sweats: chest, back, under the arms
		float a1 = exp(-pow(p.x/0.085,2.0)-pow((p.y-1.36)/0.13,2.0))*(1.0-back); float a2 = exp(-pow(p.x/0.115,2.0)-pow((p.y-1.27)/0.20,2.0))*back; float a3 = exp(-pow((abs(p.x)-0.185)/0.05,2.0)-pow((p.y-1.33)/0.075,2.0));
		float sw = smoothstep(0.62, 0.30, 1.0 - max(max(a1,a2),a3)*(0.55+0.75*sweat)*step(0.3,sweat*3.0) - (nn-0.4)*0.35) * clamp(sweat*1.4,0.0,1.0) * kit; col *= 1.0 - 0.30*sw*(1.0-0.75*n); }
	if (dirt > 0.01) { // soil from diving: knees, elbows, chest
		float kn = exp(-pow((p.y-0.50)/0.10,2.0))*smoothstep(0.45,0.7,fb); float ch = exp(-pow((p.y-1.18)/0.17,2.0))*smoothstep(0.5,0.8,fb)*0.9; float el = exp(-pow((abs(p.x)-0.42)/0.10,2.0))*step(1.0,p.y)*0.8; float dm = smoothstep(0.35, 0.75, max(max(kn,ch),el)*(0.5+dirt) + (nn-0.45)*0.9) * clamp(dirt*1.3,0.0,0.85);
		col = mix(col, vec3(0.30,0.19,0.105)*(0.7+0.6*nn), dm); }
	ALBEDO = col;
	NORMAL_MAP = texture(nrm, UV).rgb;
	NORMAL_MAP_DEPTH = 0.9;
	ROUGHNESS = mix(0.62 - (wet+sweat*0.75)*0.35, 0.78 - sweat*0.10, kit);
	SPECULAR = mix(0.42 + sweat*0.22, 0.25, kit);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = col * f * 0.06;
}
