shader_type sky;
uniform vec3 top : source_color; uniform vec3 hor : source_color; uniform vec3 gnd : source_color; uniform vec3 sun_col : source_color; uniform vec3 cloud_lit : source_color; uniform vec3 cloud_dark : source_color;
uniform vec3 sun_dir = vec3(0.3,0.6,0.4); uniform float cover = 0.45; uniform float stars = 0.0; uniform float glow = 1.0;
uniform sampler2D cl : repeat_enable, filter_linear_mipmap;
float h(vec2 p){ return fract(sin(dot(p,vec2(41.3,289.1)))*45758.5453); }
void sky(){
	vec3 d=EYEDIR; float y=max(d.y,0.0); vec3 c=mix(hor,top,pow(y,0.42)); float s=max(dot(d,normalize(sun_dir)),0.0);
	c+=sun_col*(pow(s,6.0)*0.10+pow(s,60.0)*0.35)*glow;
	if(stars>0.0&&d.y>0.0){ vec2 q=floor(d.xz/(d.y+0.35)*150.0); float r=h(q); c+=vec3(step(0.9965,r)*(0.35+0.65*h(q+1.0)))*stars*smoothstep(0.03,0.3,d.y); }
	if(d.y>0.01){ vec2 p=d.xz/(d.y+0.16); float n=texture(cl,p*0.11+vec2(0.13,0.4)).r*0.62+texture(cl,p*0.31).g*0.28+texture(cl,p*0.9).g*0.10; float k=smoothstep(1.0-cover,1.0-cover+0.30,n)*smoothstep(0.015,0.16,d.y); float lit=clamp(0.55+(texture(cl,p*0.11+vec2(0.13,0.4)+normalize(sun_dir.xz+vec2(0.001))*0.012).r-n)*-2.2+0.25*pow(s,3.0),0.0,1.0); c=mix(c,mix(cloud_dark,cloud_lit,lit),k*0.88); }
	c+=sun_col*smoothstep(0.99935,0.99975,s)*14.0*glow*step(0.0,d.y);
	COLOR=mix(gnd,c,smoothstep(-0.03,0.01,d.y));
}
