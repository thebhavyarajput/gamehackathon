shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;

uniform sampler2D scene : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth : hint_depth_texture, filter_nearest, repeat_disable;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float z = textureLod(depth, SCREEN_UV, 0.0).r;
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV*2.0-1.0, mix(CLIP_SPACE_FAR,1.0,z),1.0);
	float distance_m = -point.z / point.w;
	// Hold the face and shoulders in focus. Soften distant masonry and signage.
	float blur = smoothstep(1.43, 2.05, distance_m);
	vec3 color = textureLod(scene, SCREEN_UV, 3.2*sqrt(blur)).rgb;
	ALBEDO = color * (1.0 - 0.24*blur);
}
