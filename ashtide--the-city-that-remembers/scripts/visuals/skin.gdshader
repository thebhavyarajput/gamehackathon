shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D fabric : source_color, filter_linear_mipmap;
uniform sampler2D portraits : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float blink = 0.0;
uniform float speech = 0.0;

void fragment() {
	// Front faces use the second offset tile. Eye and lip landmarks are
	// expressed in pixels on the shared 1254px portrait sheet.
	bool front = UV.x > 1.5 && UV.x < 3.5;
	vec2 uv = UV - vec2(2.,0.);
	bool lower = uv.y > .5;
	bool right = uv.x > .5;
	vec4 landmarks = lower ? (right ? vec4(962,900,66,1043) : vec4(342,859,71,1004))
	                       : (right ? vec4(952,229,62,336) : vec4(340,251,70,397));
	vec2 p = uv * 1254. - landmarks.xy;
	float eye_y = p.y - (lower && !right ? p.x*.082 : -p.x*.018);
	float eye = 1. - smoothstep(.65,1.,length(vec2((abs(p.x)-landmarks.z)/39.,eye_y/20.)));
	vec2 sample_uv = uv;
	float gap = speech * 4.5 * (1.-smoothstep(0.,49.,abs(p.x)));
	float lip = uv.y*1254. - landmarks.w;
	sample_uv.y -= clamp(lip,-gap,gap)*(1.-smoothstep(8.,43.,abs(lip)))/1254.;
	vec3 tex = front ? texture(portraits,sample_uv).rgb : texture(fabric,UV).rgb;
	// Back of the head uses longitudinal strands with a softer hairline.
	if (UV.x > 3.5) {
		float wave = UV.x + .022*sin(21.*UV.y+UV.x*19.);
		float hair = texture(grain,vec2(wave*19.,UV.y*1.8)).r;
		if (UV.x > 4.5) hair = texture(grain,UV*8.0).r;
		tex = (UV.y > .47 ? vec3(.35,.345,.34) : (UV.x > 4.5 ? vec3(.24,.225,.216) : vec3(.115,.104,.099)))*(.2+hair*1.56);
		if (UV.x > 5.0) {
			float fiber = texture(grain, vec2(UV.x*60.0, UV.y*3.0)).r;
			tex = vec3(.174,.146,.132)*(.48+.79*fiber+.29*hair);
		}
	}
	if (front) {
		vec3 lid = texture(portraits,uv-vec2(0.,(eye_y+22.)/1254.)).rgb;
		tex = mix(tex,lid*(.9-.7*exp(-pow(abs(eye_y-4.)*.32,2.))),blink*eye);
		tex *= 1. - .8*smoothstep(0.,1.5,gap-abs(lip));
	}
	float shine = front ? eye*(1.-blink) : 0.;
	float pores = texture(grain,UV*18.).g-.5;
	ALBEDO = tex*(.53+pores*.026);
	ROUGHNESS = mix(.70,.33,shine);
	SPECULAR = mix(.08,.19,shine);
	EMISSION = tex * vec3(.51,.46,.43);
	float rim = pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
	EMISSION += vec3(.036,.052,.061)*rim*smoothstep(-.4,.65,NORMAL.y-NORMAL.x*.52);
}
