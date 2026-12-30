shader_type canvas_item;
render_mode unshaded;
uniform sampler2D harbour : source_color, filter_linear_mipmap;
uniform bool paused_view = false;

float hash(float a) { return fract(sin(a*31.517)*1378.71); }
void fragment(){
	vec2 uv = UV;
	float shade = 1.0-smoothstep(.18,.70,uv.x);
	if (paused_view) {
		COLOR = vec4(.012,.036,.051,.56+.41*shade);
	} else {
		float aspect = SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x;
		vec2 span = vec2(min(1.,aspect/2.5),min(1.,2.5/aspect));
		vec2 p = (uv-vec2(.716,.55))*span+vec2(max(.526,span.x*.716),.55);
		float wave = smoothstep(.824,.98,p.y);
		float drift = sin(TIME*.136)*.006;
		p.x += drift * (1.-span.x) + wave*.0017*sin(510.*p.y+TIME*2.2+sin(p.x*38.));
		p.y += wave*.0015*sin(202.*p.y+TIME*1.6+p.x*9.);
		vec3 c = texture(harbour,p).rgb;
		float pulse = pow(max(0.,sin(TIME*.56)),48.)*.15;
		c *= vec3(.93,1.04,1.08)+pulse*smoothstep(.63,1.,uv.x);
		vec2 rain = vec2(uv.x*aspect+uv.y*.13,uv.y);
		float column = floor(rain.x*165.);
		float seed = hash(column);
		float fall = fract(rain.y*3.5-TIME*(1.4+seed*2.1)+seed*81.);
		float streak = max(0.,1.-abs(fract(rain.x*165.)-.5)*6.)*smoothstep(.89,1.,fall);
		c += vec3(.16,.21,.22)*streak*seed;
		c = mix(c,vec3(.009,.029,.04),shade*.925);
		c *= 1.-.77*smoothstep(.78,1.04,uv.y);
		COLOR = vec4(c,1.);
	}
}
