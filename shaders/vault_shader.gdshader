shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// Grid alignment (match to your ColorRect's columns and rows)
uniform vec2 grid_cells = vec2(8.0, 7.0);
uniform float sub_divisions : hint_range(1.0, 4.0, 1.0) = 2.0;
uniform vec4 subgrid_color : source_color = vec4(0.0, 0.85, 1.0, 0.25);

// Screen / Monitor look
uniform vec4 screen_bg_tint : source_color = vec4(0.03, 0.11, 0.14, 1.0);
uniform vec4 screen_ink_tint : source_color = vec4(0.15, 0.9, 1.0, 1.0);
uniform float pixel_grid_strength : hint_range(0.0, 1.0) = 0.25;
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.2;
uniform float bezel_shadow : hint_range(0.0, 1.0) = 0.65;
uniform float glass_glare : hint_range(0.0, 0.5) = 0.08;

void fragment() {
	// 1. Sample background (kept unwarped so Point buttons stay aligned with intersections)
	vec4 bg = texture(screen_texture, SCREEN_UV);
	
	// Convert grey/white background into a dark backlit screen with glowing lines
	// Bright grey cells become dark screen glass; dark axes stay high-contrast
	float lum = dot(bg.rgb, vec3(0.299, 0.587, 0.114));
	vec3 screen_color = mix(screen_ink_tint.rgb, screen_bg_tint.rgb, smoothstep(0.15, 0.75, lum));

	// 2. Aligned sub-grid locked to ColorRect UV
	vec2 total_cells = grid_cells * sub_divisions;
	vec2 grid_uv = UV * total_cells;
	vec2 grid_dist = abs(fract(grid_uv - 0.5) - 0.5) / fwidth(grid_uv);
	float grid_line = 1.0 - min(min(grid_dist.x, grid_dist.y), 1.0);
	screen_color = mix(screen_color, subgrid_color.rgb, grid_line * subgrid_color.a);

	// 3. LCD pixel matrix & horizontal scanlines
	vec2 pixel_pos = UV / TEXTURE_PIXEL_SIZE;
	float scanline = sin(UV.y * 240.0 * 3.14159 - TIME * 4.0) * 0.5 + 0.5;
	float pixel_mask = sin(UV.x * 320.0 * 3.14159) * 0.5 + 0.5;
	screen_color *= 1.0 - (scanline * scanline_strength);
	screen_color *= 1.0 - (pixel_mask * pixel_grid_strength);

	// 4. Diagonal glass reflection
	float glare_band = smoothstep(0.35, 0.65, UV.x * 0.7 + UV.y * 0.3);
	float glare_edge = smoothstep(0.66, 0.65, UV.x * 0.7 + UV.y * 0.3);
	screen_color += vec3(0.7, 0.95, 1.0) * (glare_band * glare_edge) * glass_glare;

	// 5. Recessed inner screen bezel shadow
	vec2 edge_dist = min(UV, 1.0 - UV);
	float border = smoothstep(0.0, 0.06, min(edge_dist.x, edge_dist.y));
	screen_color *= mix(1.0 - bezel_shadow, 1.0, border);

	COLOR = vec4(screen_color, 1.0);
}