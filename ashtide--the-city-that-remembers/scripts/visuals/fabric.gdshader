shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D fabric : source_color, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D wardrobe : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D coat_backs : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 motion = vec3(0.0);
void vertex(){
	float fold = max(0.0,0.90-VERTEX.y)*motion.z;
	VERTEX.z += fold*.49;
	VERTEX.y += fold*.85;
	float hem = (1.0-smoothstep(0.38,0.96,VERTEX.y))*motion.y;
	VERTEX.z += hem*(0.24+0.10*cos(motion.x*2.0+VERTEX.y*4.0));
	VERTEX.x += hem*0.082*sin(motion.x+VERTEX.y*3.0);
}
void fragment(){
	// UV tiles 0, 2, 4 and 6 hold accessories, jacket fronts, exposed skin and coat backs.
	bool coat = UV.x > 1.5 && UV.x < 3.5;
	bool neck = UV.x > 3.5 && UV.x < 5.5;
	vec3 tex = coat ? texture(wardrobe,UV-vec2(2.,0.)).rgb : texture(fabric,fract(UV)).rgb;
	if (UV.x > 5.5) tex = texture(coat_backs,UV-vec2(6.,0.)).rgb;
	float nap = texture(grain,UV*7.0).g-0.5;
	float wet = texture(grain,UV*1.6).r;
	ALBEDO = tex*(neck ? .49 : .62+nap*.076);
	float beads = smoothstep(.71,.85,wet+nap*.35);
	ROUGHNESS = neck ? .86 : mix(.79,.44,beads);
	SPECULAR = neck ? .045 : .18+beads*.16;
	EMISSION = tex*(neck ? vec3(.38,.255,.18) : vec3(.32,.35,.37));
	float rim = pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
	EMISSION += vec3(.031,.055,.064)*rim*smoothstep(-.4,.65,NORMAL.y-NORMAL.x*.52);
}
