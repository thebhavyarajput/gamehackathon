shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D skyline : source_color, filter_linear_mipmap, repeat_disable;
void fragment(){
	vec3 ray = mat3(INV_VIEW_MATRIX)*(-VIEW);
	float yaw = atan(ray.x,-ray.z);
	float u=1.0-abs(fract(yaw/PI+0.25)*2.0-1.0);
	float v=0.808-asin(clamp(ray.y,-1.0,1.0))*1.35;
	vec3 sky=texture(skyline,vec2(u,clamp(v,0.001,0.999))).rgb;
	ALBEDO=mix(vec3(0.044,0.099,0.12),sky*vec3(0.75,0.85,0.88),smoothstep(-0.18,0.06,v));
}
