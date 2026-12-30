shader_type spatial;
uniform sampler2D timber : source_color, filter_linear_mipmap_anisotropic;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=fract(wp.xz/vec2(1.7,1.15));
	vec3 wood=texture(timber,vec2(0.504)+p*0.49).rgb;
	ALBEDO=wood*vec3(0.9,0.87,0.82);
	EMISSION=wood*0.12;
	ROUGHNESS=0.3+wood.r*0.33;
}
