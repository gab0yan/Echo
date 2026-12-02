shader_type canvas_item;

// Cinematic overlay drawn over the game: vignette, faint edge tint and film grain.
// It never reads the screen, so it costs one cheap blended pass.
uniform vec3 edge_tint : source_color = vec3(0.02, 0.0, 0.05);
uniform float vignette = 0.6;
uniform float grain = 0.03;
uniform float aspect = 1.7778;

void fragment() {
	vec2 p = UV - 0.5;
	p.x *= aspect / 1.7778;
	float v = smoothstep(0.32, 0.86, length(p * vec2(1.0, 1.2))) * vignette;
	float n = fract(sin(dot(floor(FRAGCOORD.xy * 0.5) + floor(TIME * 24.0) * vec2(17.0, 31.0), vec2(12.9898, 78.233))) * 43758.5453);
	float ga = grain * (1.0 - v);
	float a = v + ga;
	vec3 rgb = (edge_tint * v + vec3(n) * ga) / max(a, 1e-4);
	COLOR = vec4(rgb, a);
}
