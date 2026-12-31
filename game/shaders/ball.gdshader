shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic;
uniform vec3 c1 : source_color = vec3(0.95,0.94,0.87); uniform vec3 c2 : source_color = vec3(0.96,0.68,0.12); uniform vec3 c3 : source_color = vec3(0.02,0.42,0.48); uniform float glow = 0.10; uniform float metal = 0.0;
void fragment(){
	vec3 b=texture(tex,UV).rgb; float w=smoothstep(0.32,0.58,b.b); float y=(1.0-w)*smoothstep(0.25,0.45,b.r); float t=1.0-w-y; float sh=w*clamp(b.g/0.86,0.0,1.1)+y*clamp(b.r/0.86,0.0,1.1)+t*clamp(b.b/0.19,0.12,1.1);
	vec3 c=(c1*w+c2*y+c3*t)*sh; ALBEDO=c; NORMAL_MAP=texture(nrm,UV).rgb; ROUGHNESS=mix(0.5,0.28,metal); METALLIC=metal*0.75; EMISSION=c*glow;
}
