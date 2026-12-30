shader_type spatial;
render_mode unshaded, depth_draw_never, blend_mix, shadows_disabled;
uniform vec3 col : source_color = vec3(1.0,0.8,0.2);
uniform float k = 0.0; // 1 = far away in time, 0 = now
uniform float a = 1.0;
void fragment(){
	float r=length(UV-0.5)*2.0; float w=fwidth(r)*1.2;
	float inner=smoothstep(0.30+w,0.30,r)*0.22 + smoothstep(0.035+w,0.035,abs(r-0.29))*0.95;
	float R=mix(0.29,0.94,k); float o=smoothstep(0.028+w,0.028,abs(r-R))*0.95;
	float dot_=smoothstep(0.05+w,0.05,r);
	ALBEDO=col; ALPHA=clamp(max(max(inner,o),dot_),0.0,1.0)*a;
}
