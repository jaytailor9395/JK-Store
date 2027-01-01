shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;
// every printed board on the ground in one go: all sponsors lie in one stack of pictures, and each board turns them over by itself.
// Ways: 0 slides, 1 rolls up, 2 slats that turn round, 3 fades, 4 cut across, 5 opens from the middle, 6 small squares
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform int seq[32]; uniform int trn[32]; uniform int cnt = 1;
uniform float tm = 0.0; uniform float slot = 4.0; uniform float night = 0.0; uniform float dur = 0.85; uniform float bright = 1.0;
varying flat vec2 ph;
void vertex(){ ph=INSTANCE_CUSTOM.xy; }
vec3 P(float l, vec2 u, vec2 dx, vec2 dy){ return textureGrad(tex,vec3(u,l),dx,dy).rgb; }
void fragment(){
	float t=(tm-ph.x)/slot; float n=floor(t); float f=(t-n)*slot; float c=float(cnt); int i0=int(mod(n+ph.y,c)); int i1=int(mod(n+ph.y+1.0,c));
	float a=float(seq[i0]); float b=float(seq[i1]); int w=trn[i1]; float k=a==b?0.0:smoothstep(slot-dur,slot,f); vec2 u=UV; vec2 dx=dFdx(UV); vec2 dy=dFdy(UV); vec3 o;
	if(k<=0.0) o=P(a,u,dx,dy);
	else if(w==0){ o=u.x<1.0-k?P(a,u+vec2(k,0.0),dx,dy):P(b,u-vec2(1.0-k,0.0),dx,dy); }
	else if(w==1){ o=u.y<1.0-k?P(a,u+vec2(0.0,k),dx,dy):P(b,u-vec2(0.0,1.0-k),dx,dy); }
	else if(w==2){ float s=12.0; float j=floor(u.x*s); float q=clamp(k*1.5-j*0.5/s,0.0,1.0); float x=fract(u.x*s); float e=cos(q*1.5708); e=e/(e+sin(q*1.5708)); vec2 g=vec2(1.0/max(0.15,x<e?e:1.0-e),1.0);
		if(x<e) o=P(a,vec2((j+x/max(e,0.001))/s,u.y),dx*g,dy*g)*mix(0.5,1.0,1.0-q); else o=P(b,vec2((j+(x-e)/max(1.0-e,0.001))/s,u.y),dx*g,dy*g)*mix(0.5,1.0,q); }
	else if(w==4){ float e=u.x+0.35*u.y-k*1.35; o=e<0.0?P(b,u,dx,dy):P(a,u,dx,dy); o+=vec3(1.0,0.95,0.8)*smoothstep(0.03,0.0,abs(e))*0.7; }
	else if(w==5){ o=abs(u.x-0.5)*2.0<k?P(b,u,dx,dy):P(a,u,dx,dy); }
	else if(w==6){ vec2 g=floor(u*vec2(16.0,4.0)); o=fract(sin(dot(g,vec2(12.9898,78.233)))*43758.5453)<k?P(b,u,dx,dy):P(a,u,dx,dy); }
	else o=mix(P(a,u,dx,dy),P(b,u,dx,dy),k);
	float s=u.x+u.y*0.3-(f-0.9)*1.3; o+=o*smoothstep(0.10,0.0,abs(s))*0.35*step(0.5,float(k<=0.0)); // a light runs over a new picture once
	ALBEDO=o*0.56*bright; EMISSION=o*mix(0.46,0.86,night)*bright; ROUGHNESS=0.7;
}
