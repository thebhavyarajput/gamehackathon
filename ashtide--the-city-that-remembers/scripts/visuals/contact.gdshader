shader_type spatial;
render_mode unshaded,depth_draw_never;
void fragment(){
	ALBEDO=vec3(0.004,0.009,0.012);
	ALPHA=0.76*(1.0-smoothstep(0.04,0.48,length(UV-0.5)));
}
