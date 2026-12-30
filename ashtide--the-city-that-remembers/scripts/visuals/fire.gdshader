shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D noise_tex: repeat_enable, filter_linear_mipmap;
void fragment(){
	vec2 p=UV;
	float flick=texture(noise_tex,vec2(p.x*2.2,p.y*0.45+TIME*0.36)).r;
	float curl=texture(noise_tex,vec2(p.x+0.09*flick,p.y*0.36+TIME*0.13)).r;
	float mask=smoothstep(0.,0.2,p.x)*smoothstep(0.,0.2,1.-p.x)*smoothstep(0.,0.3,p.y);
	float heat=smoothstep(0.79,1.34,p.y+flick*0.44+curl*0.18);
	vec3 coal=mix(vec3(0.06,0.07,0.075),vec3(0.75,0.17,0.025),heat);
	ALBEDO=mix(coal,vec3(1.,0.61,0.18),smoothstep(0.73,1.,heat));
	ALPHA=mask*clamp(heat+curl*0.77,0.,1.);
}
