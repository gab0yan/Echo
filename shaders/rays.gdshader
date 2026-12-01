shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// Soft shafts of light falling through the dust behind the level.
uniform vec4 tint : source_color = vec4(1.0, 0.72, 0.58, 1.0);
uniform float power = 0.16;
uniform float seed = 0.0;

void fragment() {
	float x = UV.x;
	float edge = smoothstep(0.0, 0.4, x) * smoothstep(1.0, 0.6, x);
	float fade = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.2, UV.y);
	float flick = 0.7 + 0.3 * sin(TIME * 0.37 + seed * 6.0) * sin(TIME * 0.21 + seed * 2.0);
	float streak = 0.65 + 0.35 * sin(x * 17.0 + seed * 11.0 + TIME * 0.15);
	ALBEDO = tint.rgb * edge * fade * flick * streak * power;
}
