shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// Low drifting mist between the play layer and the background, for depth.
uniform vec4 tint : source_color = vec4(0.55, 0.25, 0.55, 1.0);
uniform float power = 1.0;
uniform float drift = 0.15;
uniform float base_y = -1.0;
uniform float height = 4.0;

varying vec3 wpos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = vec2(wpos.x * 0.18 + TIME * drift, wpos.y * 0.5);
	float n = noise(p) * 0.65 + noise(p * 2.3 + vec2(TIME * drift * 0.7, 3.0)) * 0.35;
	float k = clamp((wpos.y - base_y) / height, 0.0, 1.0);
	float band = smoothstep(0.0, 0.2, k) * (1.0 - k);
	ALBEDO = tint.rgb * band * band * (0.35 + 0.65 * n) * power;
}
