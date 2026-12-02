shader_type spatial;

uniform vec3 top_color : source_color = vec3(0.80, 0.56, 0.44);
uniform vec3 side_color : source_color = vec3(0.62, 0.34, 0.26);
uniform vec3 deep_color : source_color = vec3(0.30, 0.14, 0.16);
uniform vec3 rim_color : source_color = vec3(1.0, 0.8, 0.62);
uniform vec3 vein_color : source_color = vec3(0.4, 0.95, 1.0);
uniform float darken = 0.0;
uniform float veins = 1.0;
// Main terrain only: a map of which cells are rock, so the shader knows which block
// edges face open air (lips, bevels) and how deep inside the ground a pixel is.
uniform bool use_map = false;
uniform sampler2D solid_map : filter_nearest, repeat_disable;
uniform vec2 map_size = vec2(1.0, 1.0);
uniform vec2 map_origin = vec2(-1.0, 0.0);

varying vec3 wpos;
varying vec3 wnorm;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float solid_at(vec2 cell) {
	vec2 p = cell - map_origin;
	if (p.y < 0.0) {
		return 1.0;
	}
	if (p.y >= map_size.y) {
		return 0.0;
	}
	if (p.x < 0.0 || p.x >= map_size.x) {
		return 1.0;
	}
	return texture(solid_map, (p + 0.5) / map_size).r;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	bool front = abs(wnorm.z) > 0.5;
	vec2 uv = front ? wpos.xy : (abs(wnorm.x) > 0.5 ? wpos.zy : wpos.xz);
	float n = noise(uv * 1.7) * 0.55 + noise(uv * 4.3 + 7.0) * 0.3 + noise(uv * 11.0) * 0.15;
	float strata = 0.5 + 0.5 * sin(wpos.y * 5.0 + noise(uv * 0.6) * 4.0);
	vec3 c = mix(side_color, deep_color, clamp((1.0 - n) * 0.7 + strata * 0.25, 0.0, 1.0));
	float top = smoothstep(0.55, 0.85, wnorm.y);
	c = mix(c, top_color * (0.82 + 0.35 * n), top);
	float crater = smoothstep(0.78, 0.8, noise(uv * 2.3 + 3.0)) * (1.0 - top);
	c *= 1.0 - crater * 0.25;
	vec3 glow = vec3(0.0);
	if (use_map && front && wnorm.z > 0.0) {
		vec2 cell = floor(wpos.xy);
		vec2 f = wpos.xy - cell;
		float up = solid_at(cell + vec2(0.0, 1.0));
		float up2 = solid_at(cell + vec2(0.0, 2.0));
		float lf = solid_at(cell + vec2(-1.0, 0.0));
		float rt = solid_at(cell + vec2(1.0, 0.0));
		// How far below the open surface this pixel is, in blocks (0 at the surface).
		float dv = (1.0 - f.y) + up * (1.0 + up2);
		float dh = min(mix(9.0, f.x, 1.0 - lf), mix(9.0, 1.0 - f.x, 1.0 - rt));
		float depth = min(dv, dh);
		float edge_n = noise(vec2(wpos.x * 7.0, wpos.y * 3.0)) * 0.08;
		// Dusty lip on edges that face the sky, with a thin sunlit rim.
		float lip = (1.0 - up) * smoothstep(0.84 - edge_n, 0.9 - edge_n, f.y);
		c = mix(c, top_color * (0.9 + 0.25 * n), lip);
		glow += rim_color * (1.0 - up) * smoothstep(0.955, 0.995, f.y) * 0.3;
		// Bevel on open side walls: lit on the left, shaded on the right.
		c *= 1.0 + (1.0 - lf) * smoothstep(0.08, 0.0, f.x) * 0.35;
		c *= 1.0 - (1.0 - rt) * smoothstep(0.92, 1.0, f.x) * 0.3;
		// Ground gets darker and cooler the deeper it goes.
		float deep = smoothstep(0.15, 2.6, depth);
		c = mix(c, deep_color * vec3(0.55, 0.5, 0.75) * (0.7 + 0.5 * n), deep * 0.72);
		// Faint echo-crystal veins and glints deep in the rock.
		float ridge = 1.0 - abs(noise(wpos.xy * 1.3 + 4.0) * 2.0 - 1.0);
		float vein = smoothstep(0.93, 0.985, ridge) * smoothstep(0.8, 1.8, depth);
		float sp = hash(floor(wpos.xy * 14.0));
		float glint = step(0.992, sp) * (0.5 + 0.5 * sin(TIME * 2.2 + sp * 60.0)) * smoothstep(0.5, 1.5, depth);
		glow += vein_color * (vein * 0.35 + glint * 1.4) * veins * (0.75 + 0.25 * sin(TIME * 1.3 + wpos.x * 0.7));
	}
	ALBEDO = c * (1.0 - darken);
	EMISSION = glow * (1.0 - darken);
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
	RIM = 0.15 * (1.0 - darken);
	RIM_TINT = 0.8;
}
