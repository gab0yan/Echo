shader_type canvas_item;

// Scene transition: a slanted, jagged wipe with a glowing edge.
// progress 0 -> 1 covers the screen, 1 -> 2 uncovers it in the same direction.
uniform float progress = 0.0;
uniform vec3 fill : source_color = vec3(0.02, 0.02, 0.05);
uniform vec3 edge : source_color = vec3(0.35, 0.95, 1.0);

void fragment() {
	float band = floor(UV.y * 14.0);
	float off = fract(sin(band * 12.9898) * 43758.5453) * 0.1;
	float s = (UV.x * 0.78 + (1.0 - UV.y) * 0.12 + off) / 1.0;
	float a;
	float b;
	if (progress <= 1.0) {
		b = progress * 1.12 - 0.02;
		a = step(s, b);
	} else {
		b = (progress - 1.0) * 1.12 - 0.02;
		a = step(b, s);
	}
	float glow = (1.0 - smoothstep(0.0, 0.012, abs(s - b))) * step(0.001, progress) * step(progress, 1.999);
	vec3 col = mix(fill, edge, glow);
	COLOR = vec4(col, max(a, glow));
}
