shader_type canvas_item;

uniform vec4 holo_color : source_color = vec4(0.25, 0.85, 1.0, 1.0);
uniform float text_darkness : hint_range(0.0, 1.0) = 0.3; // Lower this value to make text darker
uniform float scanline_speed = 2.0;
uniform float scanline_count = 120.0;
uniform float scanline_strength = 0.25;
uniform float flicker_speed = 18.0;
uniform float flicker_amount = 0.08;
uniform float blur_scale = 1.5; // Increase for softer, floatier edges

void fragment() {
    // Read the raw font texture
    vec4 text_tex = texture(TEXTURE, UV);
    
    // Create a small multi-sample blur using the texture's pixel size
    vec2 p_size = TEXTURE_PIXEL_SIZE * blur_scale;
    float blur_alpha = text_tex.a;
    blur_alpha += texture(TEXTURE, UV + vec2(p_size.x, 0.0)).a;
    blur_alpha += texture(TEXTURE, UV + vec2(-p_size.x, 0.0)).a;
    blur_alpha += texture(TEXTURE, UV + vec2(0.0, p_size.y)).a;
    blur_alpha += texture(TEXTURE, UV + vec2(0.0, -p_size.y)).a;
    
    // Average the samples to create the soft floating edge
    blur_alpha /= 5.0; 
    
    // Calculate scanlines and flicker
    float scan = 0.5 + 0.5 * sin((UV.y * scanline_count) - TIME * scanline_speed);
    float scanline = mix(1.0, scan, scanline_strength);
    float flicker = 1.0 - flicker_amount * (0.5 + 0.5 * sin(TIME * flicker_speed));
    
    // Multiply by text_darkness to drop the brightness of the letters
    vec3 final_color = COLOR.rgb * holo_color.rgb * text_darkness * scanline * flicker;
    
    // Apply the blurred alpha mask so only the text is affected, ignoring background panels
    COLOR = vec4(final_color, blur_alpha * COLOR.a * holo_color.a * flicker);
}
