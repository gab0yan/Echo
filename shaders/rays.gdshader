shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// Soft slanted light shafts behind the play layer.
uniform vec4 tint : source_color = vec4(1.0, 0.7, 0.55, 1.0);
uniform float power = 1.0;
uniform float seed = 0.0;
uniform float y_top = 14.0;
uniform float y_bottom = 0.0;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float x = UV.x;
	float s1 = 0.5 + 0.5 * sin(x * 21.0 + seed + TIME * 0.21);
	float s2 = 0.5 + 0.5 * sin(x * 47.0 + seed * 2.3 - TIME * 0.37);
	float shafts = pow(s1 * 0.6 + s2 * 0.4, 3.0);
	float side = smoothstep(0.0, 0.25, x) * smoothstep(1.0, 0.75, x);
	float k = clamp((wpos.y - y_bottom) / max(0.1, y_top - y_bottom), 0.0, 1.0);
	float fall = k * k * smoothstep(1.0, 0.9, k);
	float breathe = 0.8 + 0.2 * sin(TIME * 0.5 + seed);
	ALBEDO = tint.rgb * shafts * side * fall * breathe * power;
}
