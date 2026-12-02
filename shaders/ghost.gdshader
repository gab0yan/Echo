shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;

uniform vec4 tint : source_color = vec4(0.35, 0.95, 1.0, 1.0);
uniform float strength = 1.0;
uniform float flicker = 1.0;

varying vec3 wpos;

float hash(float n) {
	return fract(sin(n) * 43758.5453);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Rare hologram glitch: a thin slice of the body jumps sideways for a frame or two.
	float slice = floor(wpos.y * 7.0);
	float beat = floor(TIME * 12.0);
	float g = step(0.965, hash(slice * 17.3 + beat * 3.7)) * flicker;
	VERTEX.x += g * 0.07 * (hash(beat + slice) * 2.0 - 1.0);
}

void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	// Scan lines live in world space, so they look the same at any render resolution.
	float scan = 0.72 + 0.28 * sin(wpos.y * 58.0 - TIME * 9.0);
	float sweep = 1.0 - smoothstep(0.0, 0.07, abs(fract(wpos.y * 0.45 - TIME * 0.5) - 0.5));
	float fl = mix(1.0, 0.84 + 0.16 * sin(TIME * 37.0 + wpos.y * 3.0), flicker);
	vec3 col = tint.rgb * (0.15 + f * 1.8 + sweep * 0.45) * scan * fl;
	col += vec3(1.0) * pow(f, 4.0) * 0.25;
	ALBEDO = col * strength;
}
