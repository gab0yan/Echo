shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 tint : source_color = vec4(0.4, 1.0, 0.8, 1.0);
uniform float power = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float soft = pow(1.0 - x, 2.0);
	float core = pow(1.0 - x, 10.0);
	float pulse = 0.8 + 0.2 * sin(TIME * 3.0 + UV.y * 10.0);
	// Bright motes rising up the beam.
	vec2 g = vec2(UV.x * 6.0, UV.y * 18.0 + TIME * 2.2);
	vec2 id = floor(g);
	vec2 fr = fract(g) - 0.5;
	float mote = step(0.82, hash(id)) * smoothstep(0.22, 0.0, length(fr)) * (1.0 - x);
	float fade = (1.0 - UV.y) * smoothstep(0.0, 0.08, 1.0 - UV.y);
	ALBEDO = tint.rgb * (soft * 0.75 + core * 0.9 + mote * 0.9) * fade * pulse * power;
}
