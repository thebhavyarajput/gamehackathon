shader_type spatial;
render_mode cull_disabled;
uniform sampler2D panel : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 region = vec4(0.,0.,1.,1.);
uniform float warmth=1.0;
void fragment(){
	vec2 uv=region.xy+UV*region.zw;
	vec3 skin=texture(panel,uv).rgb;
	float bulb=smoothstep(0.35,0.84,max(skin.r,skin.g))*smoothstep(0.055,0.38,abs(skin.r-skin.b));
	ALBEDO=skin*vec3(0.67,0.72,0.77);
	ROUGHNESS=0.62-0.24*skin.g;
	METALLIC=0.18;
	EMISSION=skin*(0.21+bulb*warmth);
}
