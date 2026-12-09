shader_type canvas_item;

// Aspect ratio of your ColorRect (width / height) so circles stay round
uniform float rect_aspect = 1.32;
uniform float zoom : hint_range(0.2, 24.0) = 1.0;
uniform int active_stage = 0; // 0 = Naturals, 1 = Integers, 2 = Rationals

// Ring radii in zoomed space
uniform float radius_n = 0.36;
uniform float radius_z = 0.68;
uniform float radius_q = 1.02;

// Colors
uniform vec4 bg_color : source_color = vec4(0.04, 0.09, 0.12, 1.0);
uniform vec4 grid_color : source_color = vec4(0.0, 0.8, 1.0, 0.08);
uniform vec4 color_n : source_color = vec4(0.2, 0.95, 0.55, 1.0);
uniform vec4 color_z : source_color = vec4(0.2, 0.75, 1.0, 1.0);
uniform vec4 color_q : source_color = vec4(0.85, 0.45, 1.0, 1.0);

float ring_stroke(float dist, float radius, float thickness) {
	float aa = fwidth(dist);
	return 1.0 - smoothstep(thickness - aa, thickness + aa, abs(dist - radius));
}

float ring_fill(float dist, float radius) {
	float aa = fwidth(dist);
	return 1.0 - smoothstep(radius - aa, radius + aa, dist);
}

void fragment() {
	// Center UV at (0,0) across the ColorRect and apply zoom
	vec2 uv = (UV - 0.5) * vec2(rect_aspect, 1.0);
	vec2 z_uv = uv * zoom;
	float dist = length(z_uv);

	// 1. Background + coordinate grid that scales with zoom
	vec3 screen_col = bg_color.rgb;
	vec2 grid = abs(fract(z_uv * 6.0 - 0.5) - 0.5) / fwidth(z_uv * 6.0);
	float grid_line = 1.0 - min(min(grid.x, grid.y), 1.0);
	screen_col = mix(screen_col, grid_color.rgb, grid_line * grid_color.a);

	// 2. Concentric set fills (Q -> Z -> N)
	float fill_q = ring_fill(dist, radius_q);
	float fill_z = ring_fill(dist, radius_z);
	float fill_n = ring_fill(dist, radius_n);

	float alpha_q = (active_stage == 2) ? 0.18 : 0.06;
	float alpha_z = (active_stage == 1) ? 0.18 : 0.08;
	float alpha_n = (active_stage == 0) ? 0.20 : 0.10;

	screen_col = mix(screen_col, color_q.rgb, fill_q * alpha_q);
	screen_col = mix(screen_col, color_z.rgb, fill_z * alpha_z);
	screen_col = mix(screen_col, color_n.rgb, fill_n * alpha_n);

	// 3. Ring borders
	float pulse = 0.85 + 0.15 * sin(TIME * 4.0);
	float stroke_q = ring_stroke(dist, radius_q, active_stage == 2 ? 0.014 : 0.008);
	float stroke_z = ring_stroke(dist, radius_z, active_stage == 1 ? 0.014 : 0.008);
	float stroke_n = ring_stroke(dist, radius_n, active_stage == 0 ? 0.014 : 0.008);

	screen_col = mix(screen_col, color_q.rgb * (active_stage == 2 ? pulse : 0.7), stroke_q);
	screen_col = mix(screen_col, color_z.rgb * (active_stage == 1 ? pulse : 0.7), stroke_z);
	screen_col = mix(screen_col, color_n.rgb * (active_stage == 0 ? pulse : 0.7), stroke_n);

	// 4. Scanlines & inner bezel shadow
	float scanline = sin(UV.y * 220.0 * 3.14159) * 0.5 + 0.5;
	screen_col *= 1.0 - (scanline * 0.12);

	vec2 edge_dist = min(UV, 1.0 - UV);
	float border = smoothstep(0.0, 0.04, min(edge_dist.x, edge_dist.y));
	screen_col *= mix(0.45, 1.0, border);

	COLOR = vec4(screen_col, 1.0);
}