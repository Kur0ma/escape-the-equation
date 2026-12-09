shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4  beam_color     : source_color = vec4(0.35, 0.9, 1.0, 1.0);
uniform float beam_length    = 400.0;   // local Y distance from projector to label
uniform float flow_speed     = 2.0;
uniform float beam_intensity = 0.6;
uniform float streak_density = 25.0;
uniform float flicker_amount = 0.06;

void fragment() {
    // VERTEX.y is in the Polygon2D's local space.
    // 0 at the projector (top of the wedge), beam_length at the label.
    float t = clamp(VERTEX.y / beam_length, 0.0, 1.0);

    // Bright at the lens, fades out as it reaches the label
    float fade = pow(1.0 - t, 1.4);

    // Streaks that flow from the projector toward the label
    float streak = sin(t * streak_density - TIME * flow_speed);
    streak = smoothstep(0.5, 1.0, streak) * 0.6 + 0.4;

    // Gentle global flicker so it feels alive
    float flick = 1.0 - flicker_amount * (0.5 + 0.5 * sin(TIME * 14.0));

    float a = fade * streak * beam_intensity * flick;
    COLOR = vec4(beam_color.rgb * a, a * beam_color.a);
}