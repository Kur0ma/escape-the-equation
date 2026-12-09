shader_type canvas_item;

uniform vec4 neon_color : source_color = vec4(0.0, 1.0, 0.2, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 off_color : source_color = vec4(0.02, 0.12, 0.05, 0.35); // Lower the 4th value (Alpha) for transparency

// Brightness & Core Controls
uniform float base_brightness : hint_range(0.3, 1.0) = 0.65;
uniform float surge_peak : hint_range(1.0, 6.0) = 2.5;
uniform float core_intensity : hint_range(0.0, 2.0) = 0.8;

// Activation & Geometry
uniform float activation : hint_range(0.0, 1.0) = 1.0;
uniform bool vertical = true;
uniform float edge_softness : hint_range(0.0, 0.5) = 0.25;

// Humming Energy Controls
uniform float hum_speed : hint_range(1.0, 100.0) = 50.0;
uniform float hum_strength : hint_range(0.0, 1.0) = 0.45;
uniform float plasma_flow_speed : hint_range(-10.0, 10.0) = 4.0;
uniform float plasma_wave_density : hint_range(1.0, 20.0) = 6.0;

float hash(float n) {
    return fract(sin(n) * 43758.5453);
}

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    
    float cross_axis = vertical ? UV.x : UV.y;
    float fill_axis = vertical ? (1.0 - UV.y) : UV.x;
    float dist_from_center = abs(cross_axis - 0.5) * 2.0;
    
    // 1. High-contrast Humming & Plasma Waves
    float ac_buzz = sin(TIME * hum_speed) * 0.5 + 0.5;
    float micro_static = hash(floor(TIME * 40.0));
    float hum_pulse = mix(ac_buzz, micro_static, 0.3) * hum_strength;
    
    float raw_wave = sin((fill_axis * plasma_wave_density) - (TIME * plasma_flow_speed)) * 0.5 + 0.5;
    float plasma_bands = pow(raw_wave, 2.5);
    
    // 2. Tube Alpha Mask & Inner Core
    float dynamic_width = 1.0;
    float tube_mask = edge_softness <= 0.001 ? 1.0 : smoothstep(dynamic_width, dynamic_width - edge_softness, dist_from_center);
    
    float core_thickness = 0.55 + (hum_pulse * 0.2) + (plasma_bands * 0.15);
    float core_mask = smoothstep(core_thickness, 0.0, dist_from_center);
    
    // 3. Activation Fill & Turn-On Stutter
    float fill_progress = smoothstep(0.0, 0.85, activation);
    float is_filled = step(fill_axis, fill_progress);
    float tip = smoothstep(0.12, 0.0, abs(fill_axis - fill_progress)) * step(0.01, activation) * step(activation, 0.95);
    
    float startup_flicker = 1.0;
    if (activation > 0.0 && activation < 1.0) {
        float n = hash(floor(TIME * 35.0));
        startup_flicker = mix(0.25, 1.35, step(0.25, n));
    }
    
    float turn_on_surge = smoothstep(0.85, 0.95, activation) * (1.0 - smoothstep(0.95, 1.0, activation));
    
    // 4. Combine Colors & Alpha
    float energy_wave = clamp(hum_pulse + (plasma_bands * 0.65) + turn_on_surge, 0.0, 1.5);
    float current_intensity = mix(base_brightness, surge_peak, energy_wave);
    
    vec3 base_off = off_color.rgb;
    vec3 inner_core = core_color.rgb * (current_intensity * core_intensity) * core_mask;
    vec3 lit_color = (neon_color.rgb * current_intensity) + inner_core;
    
    float active_mask = clamp((is_filled * startup_flicker) + tip, 0.0, 1.0);
    vec3 final_rgb = mix(base_off, lit_color, active_mask);
    
    // Blend alpha between off_color.a (unlit) and 1.0 (active)
    float final_alpha = mix(off_color.a, 1.0, active_mask);
    
    COLOR = vec4(final_rgb, tex.a * tube_mask * final_alpha);
}