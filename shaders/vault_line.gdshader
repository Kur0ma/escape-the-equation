shader_type canvas_item;

uniform vec4 base_color : source_color = vec4(0.0, 0.85, 1.0, 1.0);
uniform vec4 core_color : source_color = vec4(0.8, 1.0, 1.0, 1.0);
uniform float pulse_speed : hint_range(0.0, 20.0) = 6.0;
uniform float pulse_frequency : hint_range(0.01, 0.5) = 0.08;
uniform float core_thickness : hint_range(0.05, 2.5) = 0.8;

void fragment() {
	// Distance from the center of the line (0.0 at center, 1.0 at edges)
	float dist_from_center = abs(UV.y - 0.5) * 3.0;
	
	// Soft outer glow and sharp inner core
	float glow = pow(1.0 - dist_from_center, 2.0);
	float core = 1.0 - smoothstep(core_thickness - 0.05, core_thickness + 0.05, dist_from_center);
	
	// Traveling data pulses along the length of the line
	float pulse = sin(UV.x * pulse_frequency - TIME * pulse_speed) * 0.5 + 0.5;
	pulse = smoothstep(0.6, 1.0, pulse);
	
	// Combine colors
	vec3 final_rgb = mix(base_color.rgb, core_color.rgb, core + (pulse * 0.5));
	float final_alpha = clamp(glow + core * 0.5, 0.0, 1.0) * base_color.a;
	
	COLOR = vec4(final_rgb, final_alpha);
}