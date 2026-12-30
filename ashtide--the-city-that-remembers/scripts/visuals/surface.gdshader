shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 base : source_color;
uniform sampler2D asphalt : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D apartments : source_color, repeat_enable, filter_linear_mipmap;
uniform int kind = 0;
varying vec3 wp;
varying vec3 wn;

void vertex(){
	wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float hash(vec2 cell){
	vec3 p=fract(cell.xyx*vec3(0.1031,0.1030,0.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
void fragment(){
	vec2 p = abs(wn.y)>0.6 ? wp.xz : vec2(abs(wn.x)>0.6 ? wp.z : wp.x,wp.y);
	vec3 tex = texture(grain,p*0.165).rgb;
	vec3 dust = texture(grain,p*0.61).rgb;
	float detail = (dust.g-0.5)*0.32+(tex.b-0.5)*0.22;
	float grime = texture(grain,p*vec2(0.45,0.048)).r;
	vec3 pigment = base*(0.59+tex.r*0.48+detail+0.26*grime);
	vec3 light = vec3(0.0);
	float gloss = 0.63;
	float metal = 0.13;
	if (kind==1 && wn.y>0.6) {
		// The long streaks are local, view-dependent approximations of nearby lights.
		float patch = texture(grain,p*vec2(0.069,0.104)).r;
		float wet = smoothstep(0.36,0.71,patch+0.2*(tex.r-0.5)+detail*0.15);
		vec3 ray = normalize(wp-CAMERA_POSITION_WORLD);
		vec2 mirror = p+ray.xz*3.1/max(0.18,-ray.y);
		float scatter = texture(grain,p*vec2(0.12,1.5)).r-0.5;
		mirror+=vec2(scatter*1.45,detail)*1.8;
		float period = abs(wp.x)<15.0 ? 20.0 : 24.0;
		float offset = abs(wp.x)<15.0 ? 0.0 : 230.0;
		vec2 d = vec2(abs(mirror.x-offset)-(offset>0.0?8.0:3.1),mod(mirror.y,period)-period*0.5);
		vec3 hue = mirror.x<offset ? vec3(1.0,0.49,0.19):vec3(0.19,0.76,0.92);
		float streak = 1.0/(1.0+d.x*d.x*2.1+d.y*d.y*0.08);
		float fresnel = pow(1.0-abs(ray.y),3.0);
		light=(hue*streak*(0.32+fresnel)+vec3(0.085,0.155,0.2)*fresnel)*(0.14+0.86*wet);
		vec3 grit=texture(asphalt,p*0.153).rgb;
		pigment=grit*vec3(0.66,0.76,0.82)*(0.96-wet*0.52);
		light*=0.64+grit.g*0.75;
		// Stagger a single expanding drop per wet cell. Fade before the ring aliases.
		vec2 cell = p*1.65;
		float seed = hash(floor(cell));
		float age = fract(TIME*(0.72+seed*0.54)+seed*21.0);
		vec2 center = fract(cell)-vec2(.31+.38*seed,.31+.38*fract(seed*37.));
		float edge = length(center)-age*.30;
		float ring = (1.0-smoothstep(.003,.028,abs(edge)))*(1.0-age);
		ring *= wet*smoothstep(.03,.33,-ray.y)*smoothstep(.0,.09,age);
		light += vec3(.18,.29,.34)*ring;
		gloss=mix(0.61,0.18,wet);
		metal=0.22;
		NORMAL=normalize(NORMAL+vec3(tex.g-0.5,dust.r-0.5,detail)*(0.17-0.12*wet));
	} else if (kind==3 && wn.y>.6) {
		vec2 plank = vec2(p.x, p.y*3.);
		float id = floor(plank.y);
		float warp = texture(grain,vec2(plank.x*.26,id*.07)).r;
		float wood = texture(grain,vec2(plank.x*.22,plank.y*2.+warp*.63)).r;
		float split = smoothstep(.45,.50,abs(fract(plank.y)-.5));
		pigment = mix(vec3(.073,.042,.022),vec3(.47,.31,.17),wood)*(.64+.38*hash(vec2(id,1.)))*(1.-split*.88);
		gloss=.29+wood*.29;
		metal=.03;
	} else if (abs(wn.y)<0.6) {
		vec2 grid = p/vec2(1.8,1.15);
		vec2 edge = abs(fract(grid)-0.5);
		float gap = smoothstep(0.486,0.5,max(edge.x,edge.y));
		float rust = smoothstep(0.67,0.88,grime+0.18*(dust.r-0.5));
		pigment = mix(pigment,vec3(0.32,0.155,0.085),rust*0.58);
		pigment *= (1.0-0.52*gap)*(0.83+0.24*hash(floor(grid)));
		pigment *= mix(0.43,1.0,smoothstep(0.0,1.8,wp.y));
		gloss=0.35+0.36*tex.r;
		if (kind==2 && wp.y>2.8){
			vec3 wall=texture(apartments,vec2(p.x/16.0,0.56-fract(wp.y/5.5)*0.55)).rgb;
			pigment=wall*0.61;
			light=wall*(0.14+0.7*smoothstep(0.42,0.9,wall.r));

		}
	}
	ALBEDO=pigment;
	EMISSION=light;
	METALLIC=metal;
	ROUGHNESS=gloss;
}
