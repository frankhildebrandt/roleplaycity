// Deep, winding furrows between the scales of an old trunk.
Sample bark(vec2 uv) {
    float x = uv.x + 0.041 * field(uv, ivec2(7, 4), 0) + 0.012 * noise(uv, 25, 1);
    float rough = fbm(uv, 30, 11, 4, 0.7), grain = field(vec2(x, uv.y), ivec2(150, 17), 3);
    Cell scale = cells(vec2(x + 0.010 * rough, uv.y + 0.03 * rough), ivec2(16, 4), 2);
    float plate = smoothstep(0.0, 0.34, scale.boundary);
    float tone = 0.16 + 0.10 * scale.id + 0.34 * plate + 0.26 * grain + 0.40 * (rough - 0.4);
    return Sample(mix(vec3(0.15, 0.10, 0.08), vec3(0.78, 0.66, 0.54), clamp(tone, 0.0, 1.0)),
                  0.20 * grain + 0.25 * rough + plate * (0.35 + 0.26 * scale.id), 0.95, 0.35 + 0.65 * plate, 0.030);
}

// Leaves overlap in four depths. The lower ones lie in the shade of the upper ones.
Sample leaves(vec2 uv) {
    float bunch = fbm(uv, 4, 8, 3, 0.5), depth = 0.0;
    vec3 color = vec3(0.14, 0.19, 0.08);
    for (int i = 0; i < 4; ++i) {
        Mark leaf = marks(uv, 20 + 3 * i, 5 + 13 * i, vec2(1.6, 0.74), 0.7, 1.0);
        float light = 0.12 + 0.24 * float(i) + 0.18 * leaf.id;
        float fold = 1.0 - 0.16 * smoothstep(0.55, 0.95, leaf.along);
        color = mix(color, mix(vec3(0.16, 0.25, 0.08), vec3(0.66, 0.78, 0.36), light) * fold, leaf.cover);
        depth = mix(depth, light + 0.12 * leaf.along, leaf.cover);
    }
    return Sample(color * (0.80 + 0.40 * bunch), depth, 0.62, 0.30 + 0.70 * min(depth, 1.0), 0.022);
}

// Hanging sprays of short needles with fresh tips.
Sample needles(vec2 uv) {
    float bunch = fbm(uv, 6, 3, 4, 0.55), depth = 0.0;
    vec3 color = vec3(0.12, 0.17, 0.12);
    for (int i = 0; i < 4; ++i) {
        Mark spray = marks(uv, 34 + 6 * i, 2 + 9 * i, vec2(1.9, 0.20), 1.57, 0.28);
        float light = 0.10 + 0.20 * float(i) + 0.30 * spray.id;
        color = mix(color, mix(vec3(0.13, 0.22, 0.13), vec3(0.58, 0.72, 0.44), light), spray.cover);
        depth = mix(depth, light, spray.cover);
    }
    return Sample(color * (0.76 + 0.48 * bunch), depth, 0.75, 0.30 + 0.70 * min(depth, 1.0), 0.017);
}
