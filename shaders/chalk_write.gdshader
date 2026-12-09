shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform int rows = 3;               // lines of text in the texture
uniform float softness = 0.03;      // edge blur, in line units
uniform float roughness = 0.06;     // edge irregularity, in line units
uniform float grain : hint_range(0.0, 1.0) = 0.25;

uniform float ghost_strength : hint_range(0.0, 0.3) = 0.0;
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
	float r = float(rows);
	float y = clamp(UV.y, 0.0, 0.999) * r;
	float row = floor(y);

	// Slanted, wavy front so it looks like strokes rather than a straight wipe
	float wiggle = sin(fract(y) * TAU * 2.0) * 0.012;
	float x = clamp(UV.x + wiggle, 0.0, 1.0);
	float when_t = (row + x + (noise(UV * 80.0) - 0.5) * roughness) / r;

	float soft = softness / r;
	float margin = (softness + roughness * 0.5) / r;
	float p = mix(-margin, 1.0 + margin, progress);
	float written = smoothstep(when_t - soft, when_t + soft, p);

	// Chalk grain
	float g = 1.0 - grain * hash(floor(UV / TEXTURE_PIXEL_SIZE / 2.0));

	// Dust left by the last erase, under the new writing
	float smear = 0.0;
	for (int i = -4; i <= 4; i++) {
		smear += texture(TEXTURE, UV + vec2(float(i) * 0.008, 0.0)).a;
	}
	float ghost = smear / 9.0 * ghost_strength * (0.5 + noise(UV * vec2(60.0, 30.0))) * node_alpha;

	COLOR.rgb = mix(dust_color, COLOR.rgb, written);
	COLOR.a = mix(ghost, COLOR.a * g, written);
}