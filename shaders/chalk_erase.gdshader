shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform int rows = 3;               // eraser sweeps
uniform float softness = 0.12;      // edge blur, in row units
uniform float roughness = 0.3;      // edge irregularity, in row units
uniform float ghost_strength : hint_range(0.0, 0.3) = 0.07;
uniform vec3 dust_color : source_color = vec3(0.85);

varying float node_alpha;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	node_alpha = COLOR.a;
}

void fragment() {
	float n = noise(UV * vec2(60.0, 30.0));
	float r = float(rows);

	// Which sweep erases this pixel, and when (zigzag path)
	float y = clamp(UV.y + (noise(UV * 12.0) - 0.5) * 0.4 / r, 0.0, 0.999);
	float row = floor(y * r);
	float x = mod(row, 2.0) < 0.5 ? UV.x : 1.0 - UV.x;
	float when_t = (row + x + (n - 0.5) * roughness) / r;

	float soft = softness / r;
	float margin = (softness + roughness * 0.5) / r;
	float p = mix(-margin, 1.0 + margin, progress);
	float erased = smoothstep(when_t - soft, when_t + soft, p);

	// Horizontally smeared leftover dust
	float smear = 0.0;
	for (int i = -4; i <= 4; i++) {
		smear += texture(TEXTURE, UV + vec2(float(i) * 0.008, 0.0)).a;
	}
	float ghost = smear / 9.0 * ghost_strength * (0.5 + n) * node_alpha;

	COLOR.rgb = mix(COLOR.rgb, dust_color, erased);
	COLOR.a = mix(COLOR.a, ghost, erased);
}
