shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// static world: tiled texture x tint x baked sky light, plus dirt near the ground
#include "res://shaders/cut.gdshaderinc"
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D lm : filter_linear;
uniform float rough = 0.85; uniform float nd = 1.0; uniform float use_lm = 1.0; uniform float grime = 0.0; uniform float spec = 0.25;
uniform float wet = 0.0; uniform float night = 0.0; uniform float is_facade = 0.0;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=NORMAL; }
float h1(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
void fragment(){
	if(!IN_SHADOW_PASS && cut_out(wp,FRAGCOORD.xy)) discard;
	vec3 t=texture(tex,UV).rgb; vec3 c=t*COLOR.rgb;
	vec3 l=mix(vec3(1.0),texture(lm,UV2).rgb,use_lm);
	float g=grime*smoothstep(1.3,0.0,wp.y+0.35*sin(wp.x*1.7)+0.25*sin(wp.z*2.3))*0.45; c=mix(c,c*vec3(0.50,0.40,0.30),g);
	c*=mix(1.0,0.74,wet); ALBEDO=c; AO=clamp(l.g/mix(0.52,0.96,clamp(wn.y,0.0,1.0)),0.0,1.0); AO_LIGHT_AFFECT=0.12; ROUGHNESS=mix(rough,rough*0.6,wet); SPECULAR=spec; NORMAL_MAP=texture(nrm,UV).rgb; NORMAL_MAP_DEPTH=nd;
	if(is_facade>0.5 && night>0.01){ // some windows glow at night
		float cell=floor(UV.x*4.0)+4.0*floor(UV.y*2.0); vec2 id=floor(wp.xz*0.45)+floor(wp.y*0.34)*7.0; float on=step(0.42,h1(id));
		if(cell>1.5&&cell<5.5) EMISSION=(t*2.2+vec3(0.35,0.26,0.13))*vec3(1.0,0.74,0.42)*on*night*(0.35+0.5*h1(id+3.0));
	}
}
