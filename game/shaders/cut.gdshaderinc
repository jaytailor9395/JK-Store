// whatever stands between the camera and what it looks at becomes see-through (a fine dot pattern), so no tree or wall hides the play
global uniform vec3 cut_a; global uniform vec3 cut_b; global uniform float cut_k;
bool cut_out(vec3 w, vec2 fc){
	if(cut_k<0.01) return false;
	vec3 d=cut_b-cut_a; float t=dot(w-cut_a,d)/max(dot(d,d),0.01); if(t>0.93) return false;
	float u=clamp(t,0.0,1.0); float r=distance(w,cut_a+d*u); float R=cut_k>1.5?mix(3.0,7.0,u):mix(1.15,1.75,u)*cut_k; // 2 = looking around freely: a wide opening if(r>R) return false;
	return smoothstep(R*0.62,R,r)<fract(52.9829189*fract(dot(floor(fc),vec2(0.06711056,0.00583715))));
}
