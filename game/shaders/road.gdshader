shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// old society road: patched asphalt, worn centre dashes, dust along the sides, puddles in the rain
uniform float wet = 0.0; uniform float tm = 0.0;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
float h(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
float n2(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 p=wp.xz; float g=n2(p*38.0)*0.5+n2(p*9.0)*0.3+n2(p*1.7)*0.2; vec3 c=mix(vec3(0.125,0.122,0.120),vec3(0.27,0.26,0.245),g);
	vec2 q=p*vec2(0.17,0.42)+3.0; float pa=step(0.80,h(floor(q))); c*=mix(1.0,0.72,pa*smoothstep(0.02,0.06,min(min(fract(q.x),1.0-fract(q.x)),min(fract(q.y),1.0-fract(q.y)))));
	float cr=abs(n2(p*0.9+n2(p*3.0)*0.6)-0.5); c*=mix(0.55,1.0,smoothstep(0.0,0.012,cr));
	float dz=abs(p.y-21.9); float dust=smoothstep(1.7,2.8,dz+n2(p*0.8)*0.7); c=mix(c,vec3(0.40,0.32,0.22),dust*0.62);
	float dash=step(fract(p.x/3.2),0.45)*smoothstep(0.075,0.055,dz)*smoothstep(0.25,0.55,n2(p*13.0)+0.18); c=mix(c,vec3(0.78,0.77,0.72),dash*0.85);
	float pud=smoothstep(0.56,0.66,n2(p*0.55+7.0))*wet; c*=mix(1.0,0.55,wet); ALBEDO=mix(c,c*0.5,pud); ROUGHNESS=mix(mix(0.92,0.45,wet),0.05,pud); SPECULAR=mix(0.2,0.5,wet);
}
