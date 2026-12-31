shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, skip_vertex_transform, shadows_disabled;
// one mesh of loose quads that always surrounds the camera: rain streaks, or dust and leaves in wind
uniform float mode = 0.0; uniform vec4 col : source_color = vec4(0.8,0.86,0.95,0.3); uniform float tm = 0.0; uniform float amt = 1.0;
varying float fa;
void vertex(){
	vec4 r=COLOR; vec3 cam=CAMERA_POSITION_WORLD; vec3 box=vec3(26.0,11.0,26.0); vec3 vel=mode<0.5?vec3(1.1,-11.5-3.0*r.a,0.4):vec3(4.2+2.5*r.a,-0.12+0.5*sin(tm*2.0+r.r*50.0),0.8);
	vec3 p=r.rgb*box+vel*tm; p.x=mod(p.x-cam.x,box.x)-box.x*0.5+cam.x; p.z=mod(p.z-cam.z,box.z)-box.z*0.5+cam.z; p.y=mod(p.y,mode<0.5?box.y:3.2);
	vec3 f=normalize(p-cam); vec3 ax=mode<0.5?normalize(vel):normalize(vec3(sin(tm*5.0+r.g*40.0),cos(tm*4.0+r.b*40.0),0.3)); vec3 sd=normalize(cross(ax,f)); vec2 q=UV-0.5;
	p+=mode<0.5?ax*q.y*0.62+sd*q.x*0.019:ax*q.y*0.055+sd*q.x*0.035; float d=length(p-cam); fa=smoothstep(1.2,3.0,d)*smoothstep(16.0,9.0,d);
	if(fract(r.a*7.31+r.r*3.7)>amt) p=vec3(0.0,-60.0,0.0);
	VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz; NORMAL=vec3(0.0,0.0,1.0);
}
void fragment(){ ALBEDO=col.rgb; ALPHA=col.a*fa*(mode<0.5?smoothstep(0.0,0.3,UV.y)*smoothstep(1.0,0.6,UV.y):1.0); }
