shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ripple : repeat_enable, filter_linear_mipmap;
uniform float vessel = 1000.0;
varying vec3 wp;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	VERTEX.y+=0.018*sin(wp.z*2.7+TIME*1.8)+0.012*sin(wp.x*3.0+wp.z*1.7-TIME);
}
void fragment(){
	vec2 p=wp.xz;
	float t=TIME*0.036;
	vec2 swell=texture(ripple,p*vec2(0.043,0.12)+vec2(t,-t)).rg-0.5;
	float wave=texture(ripple,p*vec2(0.115,0.58)+vec2(-t,t)+swell.x*0.04).r-0.5;
	float chop=texture(ripple,p*vec2(0.21,1.21)+vec2(t,-t)).r-0.5;
	vec3 eye=normalize(CAMERA_POSITION_WORLD-wp);
	float fresnel=pow(1.0-abs(eye.y),3.0);
	float x=p.x-eye.x*2.2/max(abs(eye.y),0.17)+wave*2.7+chop*0.54;
	float irregular=texture(ripple,vec2(x*0.023,0.58)).r;
	float band=abs(fract(x/7.0+irregular*0.6)-0.5);
	float shine=exp(-band*13.0)*smoothstep(-0.29,0.32,wave+chop+0.16)*irregular*0.67;
	vec3 tint=mix(vec3(0.12,0.52,0.64),vec3(1.0,0.54,0.19),smoothstep(0.42,0.75,irregular));
	vec2 hit=p-eye.xz*2.4/max(0.1,eye.y)+vec2(wave,chop)*4.0;
	float ferry=(1.0-smoothstep(5.0,7.0,abs(hit.x-vessel)))*(1.0-smoothstep(0.0,3.0,abs(hit.y-2.3)));
	float wake=exp(-abs(abs(p.y)-2.7+0.18*(p.x-vessel+7.0)+wave)*4.0)*smoothstep(6.0,9.0,vessel-p.x)*(1.0-smoothstep(9.0,18.0,vessel-p.x));
	vec3 sky=mix(vec3(0.016,0.07,0.09),vec3(0.12,0.23,0.28),fresnel);
	EMISSION=vec3(0.87,0.57,0.29)*ferry*(0.34+0.22*sin(hit.x*5.0))+vec3(0.39,0.57,0.62)*wake+sky*(0.68+wave*0.5+chop*0.34)+tint*shine*(0.5+fresnel);
	ALBEDO=vec3(0.023,0.083,0.105);
	ROUGHNESS=0.19;
	METALLIC=0.63;
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(wave*0.28,0.0,chop*0.37+swell.x*0.22));
	ALPHA=0.91;
}
