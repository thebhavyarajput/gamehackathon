shader_type spatial;
render_mode unshaded;

uniform vec4 tint : source_color;
varying vec2 panel;

void vertex() {
	panel = VERTEX.xy;
}

void fragment() {
	// Three arrow tubes and an illuminated edge on both faces of the projecting sign.
	vec2 p = abs(panel);
	float edge = abs(max(p.x - 0.285, p.y - 0.89));
	float arrow = abs(mod(panel.y + 0.24, 0.48) - 0.34 + p.x);
	float tube = min(edge, max(arrow, max(p.x - 0.185, p.y - 0.72)));
	float aa = clamp(fwidth(panel.y), 0.01, 0.09);
	float core = 1.0 - smoothstep(0.018, 0.028 + aa, tube);
	ALBEDO = vec3(0.025, 0.035, 0.09) + tint.rgb * (core + 0.58 * exp(-14.0 * tube));
}
