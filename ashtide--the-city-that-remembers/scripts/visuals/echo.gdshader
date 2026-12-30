shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 source;
uniform float radius;
uniform float strength;
void vertex() {
	POSITION = vec4(VERTEX.xy, 1., 1.);
}
void fragment() {
	float z = textureLod(depth,SCREEN_UV,0.).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV*2.-1.,mix(CLIP_SPACE_FAR,1.,z),1.);
	vec3 point = (INV_VIEW_MATRIX*vec4(v.xyz/v.w,1.)).xyz;
	float d = length(point-source);
	float age = radius-d;
	float edge = min(1.,length(vec2(dFdx(d),dFdy(d)))*3.);
	float trail = smoothstep(-.35,0.,age)*(1.-smoothstep(.0,13.,age));
	float line = 1.-smoothstep(.015,.18+fwidth(d),abs(age));
	vec3 c = textureLod(scene,SCREEN_UV,0.).rgb;
	float grey = dot(c,vec3(.23,.68,.09));
	vec3 ghost = mix(c,grey*vec3(.62,1.1,1.21),.73);
	ghost += vec3(.45,.84,.91)*(.32*line+trail*(.07+.34*edge));
	ALBEDO = mix(c,ghost,strength*smoothstep(1.,2.2,d));
}
