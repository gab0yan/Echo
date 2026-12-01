shader_type canvas_item;
render_mode unshaded;

// Full-screen grade over the 3D view: lens aberration, colour grade, vignette, grain,
// plus two pulses driven from code: "glitch" when the timeline rewinds, "hurt" on death.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float aberration = 0.0006;
uniform float vignette = 0.55;
uniform float grain = 0.03;
uniform float glitch = 0.0;
uniform float hurt = 0.0;
uniform vec3 shadow_tint : source_color = vec3(0.10, 0.05, 0.20);
uniform vec3 high_tint : source_color = vec3(1.05, 0.98, 0.93);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - 0.5;
	float r2 = dot(c, c);
	float row = floor(uv.y * 48.0);
	float tear = step(0.72, hash(vec2(row, floor(TIME * 20.0))));
	uv.x += glitch * (tear * (hash(vec2(row, TIME)) - 0.5) * 0.07 + sin(uv.y * 120.0 + TIME * 50.0) * 0.0025);
	float ab = aberration * (0.4 + r2 * 7.0) + glitch * 0.01 + hurt * 0.004;
	vec2 dir = c * ab * 2.0;
	vec3 col;
	col.r = texture(screen_tex, uv + dir).r;
	col.g = texture(screen_tex, uv).g;
	col.b = texture(screen_tex, uv - dir).b;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col += shadow_tint * pow(1.0 - clamp(lum, 0.0, 1.0), 3.0) * 0.35;
	col = mix(col, col * high_tint, smoothstep(0.35, 0.95, lum));
	col = mix(col, col * vec3(0.75, 1.05, 1.2) * (0.86 + 0.14 * sin(SCREEN_UV.y * 900.0)), glitch * 0.8);
	col = mix(col, vec3(lum) * vec3(1.35, 0.45, 0.5), hurt * 0.4);
	col *= 1.0 - smoothstep(0.08, 0.55, r2) * vignette;
	col += (hash(SCREEN_UV * 900.0 + fract(TIME * 7.0) * 61.0) - 0.5) * grain;
	COLOR = vec4(col, 1.0);
}
