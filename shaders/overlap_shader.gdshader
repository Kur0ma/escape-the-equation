shader_type canvas_item;

// Captura automaticamente o que está renderizado atrás do Sprite na tela
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
    // 1. Pega a cor do Sprite de cima (o Blend)
    vec4 blend_color = texture(TEXTURE, UV);
    
    // 2. Pega a cor do fundo da tela (o Base/Fundo)
    vec4 base_color = textureLod(screen_texture, SCREEN_UV, 0.0);

    // Mantém a opacidade original do Sprite de cima
    float alpha = blend_color.a;

    // 3. Fórmula matemática idêntica ao modo 'Overlay' do Photoshop
    vec3 overlay;
    if (base_color.r < 0.5) {
        overlay.r = 2.0 * base_color.r * blend_color.r;
    } else {
        overlay.r = 1.0 - 2.0 * (1.0 - base_color.r) * (1.0 - blend_color.r);
    }
    
    if (base_color.g < 0.5) {
        overlay.g = 2.0 * base_color.g * blend_color.g;
    } else {
        overlay.g = 1.0 - 2.0 * (1.0 - base_color.g) * (1.0 - blend_color.g);
    }
    
    if (base_color.b < 0.5) {
        overlay.b = 2.0 * base_color.b * blend_color.b;
    } else {
        overlay.b = 1.0 - 2.0 * (1.0 - base_color.b) * (1.0 - blend_color.b);
    }

    // 4. Mistura o efeito final com o fundo baseado no Alpha do Sprite de cima
    COLOR.rgb = mix(base_color.rgb, overlay, alpha);
    COLOR.a = base_color.a; // Mantém o fundo intacto
}
