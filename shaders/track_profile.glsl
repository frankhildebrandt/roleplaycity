// Distance to an ellipse. Its centre and size count in lengths and widths of the mark.
float disc(vec2 p, vec2 centre, vec2 size) {
    vec2 whole = vec2(form.x, abs(form.y)), q = p - centre * whole, r = size * whole;
    float k = length(q / r);
    return k * (k - 1.0) / max(length(q / (r * r)), 0.001);
}

float melt(float a, float b, float soft) {
    float h = clamp(0.5 + 0.5 * (b - a) / soft, 0.0, 1.0);
    return mix(b, a, h) - soft * h * (1.0 - h);
}

// Distance in metres, negative inside. A foot points along x, its big toe lies towards -y.
float outline(vec2 p) {
    if (form.z == TYRE) return abs(p.y) - 0.5 * abs(form.y);
    if (form.z == SOLE)
        return melt(disc(p, vec2(0.18, -0.04), vec2(0.32, 0.50)), disc(p, vec2(-0.32, 0.02), vec2(0.18, 0.38)), 0.035);
    float bare = melt(disc(p, vec2(0.14, -0.02), vec2(0.17, 0.46)), disc(p, vec2(-0.35, 0.02), vec2(0.15, 0.32)), 0.01);
    bare = melt(bare, disc(p, vec2(-0.08, 0.20), vec2(0.28, 0.15)), 0.02);
    bare = min(bare, disc(p, vec2(0.41, -0.30), vec2(0.085, 0.15)));
    for (int i = 0; i < 4; ++i)
        bare = min(bare, disc(p, vec2(0.42 - 0.0125 * float(i * (i + 1)), -0.07 + 0.145 * float(i)), vec2(0.05, 0.08)));
    return bare;
}

// Fade narrow grooves before a pixel spans a whole tread block. Measure the unwrapped pitch.
float groove(float phase, float span) {
    float line = 1.0 - smoothstep(0.04, 0.13, abs(fract(phase) - 0.5));
    return line * (1.0 - smoothstep(0.08, 0.38, span));
}

// Whole repeats meet at the ends of consecutive tyre segments, even when their lengths change.
float treadContact(vec2 pixel) {
    if (form.z == FOOT) return 1.0;
    vec2 size = vec2(form.x, abs(form.y)), p = spot / size, span = pixel / size;
    if (form.z == TYRE) {
        float ribs = groove(4.0 * p.y, 4.0 * span.y);
        float blocks = max(1.0, floor(form.x / (0.014 + 0.24 * size.y) + 0.5));
        float cuts = groove(blocks * (p.x + 0.5) - 1.8 * abs(p.y), blocks * span.x + 1.8 * span.y);
        float shoulder = smoothstep(0.12, 0.38, abs(p.y));
        return 1.0 - 0.30 * ribs - (form.w == RUBBER ? 0.08 : 0.32) * shoulder * cuts;
    }
    float arch = 1.0 - smoothstep(0.02, 0.15, abs(p.x + 0.12));
    float chevron = groove(10.0 * p.x + (p.x < -0.12 ? -1.0 : 1.0) * abs(p.y), 10.0 * span.x + span.y);
    return 1.0 - 0.28 * chevron - 0.46 * arch * (1.0 - smoothstep(-0.15, 0.36, p.y));
}
