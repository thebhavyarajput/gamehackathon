shader_type canvas_item;
render_mode unshaded;
uniform sampler2D view_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment(){
	vec2 uv=SCREEN_UV;
	vec3 c=textureLod(view_tex,uv,0.0).rgb;
	vec3 near_light=textureLod(view_tex,uv,2.0).rgb;
	vec3 far_light=textureLod(view_tex,uv,4.0).rgb;
	vec3 local=textureLod(view_tex,uv,1.0).rgb;
	float edge=smoothstep(0.10,0.43,length(c-local));
	c=mix(c,local,edge*0.38)+0.028*(c-near_light);
	c+=0.21*max(near_light-0.54,vec3(0.0))+0.27*max(far_light-0.4,vec3(0.0));
	float y=dot(c,vec3(0.2126,0.7152,0.0722));
	c=mix(vec3(y),c,0.83);
	c=max(vec3(0.0),c*1.045-0.022);
	c*=mix(vec3(0.958,1.012,1.02),vec3(1.018,1.0,0.98),smoothstep(0.17,0.86,y));
	// Roll off bright rain reflections without clipping individual color channels.
	float peak = max(c.r,max(c.g,c.b));
	float over = max(0.0,peak-0.74);
	c *= (peak-over+over/(1.0+3.65*over))/max(peak,0.0001);
	vec2 r=uv-0.5;
	c*=1.0-0.48*dot(r,r);
	float grain=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00583))));
	COLOR=vec4(c+vec3(0.009,0.014,0.021)+(grain-0.5)*0.018,1.0);
}
