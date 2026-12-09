shader_type canvas_item;
render_mode blend_add;

uniform vec4 arc_color : source_color = vec4(0.2, 0.85, 1.0, 1.0);
uniform float intensity : hint_range(0.5, 6.0) = 2.0;
uniform float fps = 24.0;
uniform float aspect = 2.4;                 // rect width / height (set from script)
uniform float amplitude : hint_range(0.0, 0.5) = 0.22;
uniform float strength : hint_range(0.0, 1.0) = 1.0;  // fade in/out

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float seg_dist(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h);
}

// Distance from pixel to a jagged polyline running left -> right
float bolt_dist(vec2 uv, float seed, float t) {
    const int N = 14;
    vec2 p = vec2(uv.x * aspect, uv.y);

    float y0 = 0.5 + (hash(vec2(seed, t)) - 0.5) * 0.3;
    float y1 = 0.5 + (hash(vec2(seed + 9.0, t)) - 0.5) * 0.3;

    vec2 prev = vec2(0.0, y0);
    float d = 1e3;
    for (int i = 1; i <= N; i++) {
        float x = float(i) / float(N);
        float env = pow(sin(x * 3.14159), 0.7);          // 0 at both bars
        float r = hash(vec2(float(i) + seed * 31.0, t)) - 0.5;
        float y = mix(y0, y1, x) + r * 2.0 * amplitude * env;
        vec2 cur = vec2(x * aspect, y);
        d = min(d, seg_dist(p, prev, cur));
        prev = cur;
    }
    return d;
}

float bolt(vec2 uv, float seed, float t, float width) {
    float d = bolt_dist(uv, seed, t);
    float core = smoothstep(width, 0.0, d);
    float glow = exp(-d * 28.0) * 0.35;
    return core + glow;
}

void fragment() {
    float t = floor(TIME * fps);
    float flicker = 0.65 + 0.35 * hash(vec2(t, 7.0));

    float e = bolt(UV, 1.0, t, 0.012);
    e += bolt(UV, 2.0, t, 0.009);
    // occasional third arc
    e += bolt(UV, 3.0, t, 0.007) * step(0.5, hash(vec2(t, 4.0)));

    e *= flicker * strength;

    // colored body + white-hot core
    vec3 col = arc_color.rgb * e * intensity + vec3(1.0) * pow(clamp(e, 0.0, 1.0), 4.0);
    COLOR = vec4(col, clamp(e, 0.0, 1.0));
}