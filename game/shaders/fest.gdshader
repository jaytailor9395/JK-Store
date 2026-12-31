shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// kites (0), balloons (1), oil lamps (2), sky lanterns (3)
uniform float mode = 0.0; uniform float tm = 0.0; varying vec3 col; varying float em;
void vertex(){
	vec4 u=INSTANCE_CUSTOM; vec3 p=VERTEX; col=COLOR.rgb; em=0.0;
	if(mode<0.5){ float t=tm*(0.5+u.x*0.5)+u.y*30.0; float a=sin(t)*0.55; float c=cos(a); float s=sin(a); if(p.y<-0.55) p.x+=sin(p.y*3.0+tm*5.0+u.y*9.0)*0.16*(-0.55-p.y); p=vec3(p.x*c-p.y*s,p.x*s+p.y*c,p.z); p+=vec3(sin(t*0.7)*2.6,cos(t*0.9)*1.5,sin(t*0.4)*1.2); em=0.15; }
	else if(mode<1.5){ float t=tm*(0.8+u.x*0.4)+u.y*20.0; p.x+=sin(t)*0.10*max(p.y,0.0); p.z+=cos(t*0.8)*0.08*max(p.y,0.0); }
	else if(mode<2.5){ if(p.y>0.05){ p.x+=sin(tm*9.0+u.y*40.0)*0.008; p.y+=sin(tm*13.0+u.x*30.0)*0.012; em=3.0; } }
	else { float t=mod(tm*(0.35+u.x*0.2)+u.y*34.0,34.0); p.y+=t; p.x+=sin(t*0.3+u.x*9.0)*1.5; em=2.2; }
	VERTEX=p;
}
void fragment(){ ALBEDO=col; ROUGHNESS=0.8; EMISSION=col*em; }
