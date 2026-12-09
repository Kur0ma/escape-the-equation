shader_type canvas_item;

// 0 = facing you, PI/2 = fully to the right, -PI/2 = fully to the left
uniform float angle = 0.0;

void fragment() {
	float c = cos(angle);
	float s = sin(angle);

	// Slight zoom mid-turn so there are no gaps above and below the corner
	vec2 p = (UV * 2.0 - 1.0) / (c + abs(s));

	float depth = p.x * s + c;
	float u = (p.x * c - s) / depth;
	float v = p.y / depth;

	if (depth <= 0.0 || abs(u) > 1.001) {
		discard;
	}
	COLOR = texture(TEXTURE, vec2(u, v) * 0.5 + 0.5);
}