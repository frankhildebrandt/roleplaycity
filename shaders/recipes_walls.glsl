// Scraped render: grains stand out and leave short furrows.
Sample plaster(vec2 uv) {
    float cloud = fbm(uv, 4, 2, 4, 0.5), grit = fbm(uv, 70, 7, 3, 0.75);
    Mark scrape = marks(uv, 33, 5, vec2(1.7, 0.16), 0.4, 0.45);
    float tone = 0.60 + 0.20 * (cloud - 0.5) + 0.36 * (grit - 0.5) - 0.10 * scrape.cover;
    return Sample(mix(vec3(0.45), vec3(0.95), tone), 0.5 + 0.7 * (grit - 0.5) - 0.18 * scrape.cover, 0.93,
                  0.82 + 0.18 * smoothstep(0.35, 0.55, grit), 0.0045);
}

// Running bond with weathered edges, recessed mortar and bricks fired to different tones.
Sample brick(vec2 uv) {
    float grain = fbm(uv, 37, 2, 4, 0.7);
    vec2 p = uv * vec2(8.0, 24.0) + vec2(0.020, 0.045) * (grain - 0.5);
    float row = floor(p.y);
    p.x += 0.5 * mod(row, 2.0);
    vec2 edge = 0.5 - abs(fract(p) - 0.5);
    float clay = smoothstep(0.03, 0.10, min(edge.x * 3.0, edge.y) + 0.06 * (grain - 0.5));
    float id = hashAt(wrap(ivec2(floor(p.x), row), ivec2(8, 24)), 0, 1);
    float burnt = smoothstep(0.86, 0.94, id);
    vec3 fired = mix(vec3(0.42, 0.18, 0.13), vec3(0.80, 0.45, 0.31), clamp(0.55 * id + 0.80 * grain - 0.16, 0.0, 1.0));
    fired = mix(fired, vec3(0.30, 0.16, 0.15), 0.7 * burnt);
    vec3 mortar = mix(vec3(0.50, 0.46, 0.41), vec3(0.80, 0.75, 0.67), grain);
    return Sample(mix(mortar, fired, clay), 0.18 * grain + clay * (0.62 + 0.16 * id), 0.92 - 0.2 * clay - 0.2 * burnt,
                  0.55 + 0.45 * clay, 0.0055);
}

// Rows of curved clay tiles. The scalloped front of each one laps over the row below and shades it.
Sample roof(vec2 uv) {
    float grain = fbm(uv, 41, 3, 4, 0.65);
    vec2 p = uv * vec2(8.0, 6.0);
    float wave = fract(p.x), bow = 0.5 - 0.5 * cos(6.2831853 * wave);
    p.y += 0.16 * bow;
    float row = floor(p.y), lap = fract(p.y);
    float id = hashAt(wrap(ivec2(floor(p.x), row), ivec2(8, 6)), 0, 5);
    float rise = 0.34 * (1.0 - lap) + 0.50 * bow;
    float gap = max(smoothstep(0.86, 1.0, lap), 0.6 * (1.0 - smoothstep(0.0, 0.07, min(wave, 1.0 - wave))));
    float moss = smoothstep(0.62, 0.78, fbm(uv, 9, 31, 4, 0.6)) * (1.0 - bow);
    float tone = 0.46 + 0.24 * (id - 0.5) + 0.42 * (grain - 0.5) + 0.10 * bow - 0.34 * gap;
    vec3 color = mix(mix(vec3(0.20), vec3(0.92), clamp(tone, 0.0, 1.0)), vec3(0.42, 0.45, 0.30), 0.5 * moss);
    return Sample(color, rise + 0.05 * grain, 0.72 + 0.2 * moss, 1.0 - 0.6 * gap, 0.030);
}

// Fine growth rings bend around the darker eyes of knots.
float grainOf(vec2 uv, int seed) {
    float curl = field(uv, ivec2(6, 3), seed), knot = smoothstep(0.61, 0.96, curl);
    float x = uv.x + 0.061 * curl + 0.032 * knot;
    float ring = fract(29.0 * x + 0.34 * field(vec2(x, uv.y), ivec2(53, 3), seed + 1));
    float late = smoothstep(0.55, 0.92, ring) * (1.0 - smoothstep(0.92, 1.0, ring));
    return 0.32 + 0.49 * field(vec2(x, uv.y), ivec2(260, 12), seed + 2) + 0.21 * curl - 0.34 * late - 0.43 * knot;
}

// Upright weathered boards with their own stain, a groove in between and nails at both ends.
Sample planks(vec2 uv) {
    vec2 p = vec2(uv.x * 10.0, uv.y);
    float column = floor(p.x);
    p.y += 0.37 * mod(column, 3.0);
    float id = hashAt(wrap(ivec2(column, floor(p.y)), ivec2(10, 1)), 0, 3);
    vec2 edge = 0.5 - abs(fract(p) - 0.5);
    float board = smoothstep(0.015, 0.07, min(edge.x, edge.y * 10.0));
    float sap = grainOf(uv + vec2(id, 0.0), 7);
    float nail = 1.0 - smoothstep(0.035, 0.055, length(vec2(edge.x - 0.22, edge.y * 10.0 - 0.45)));
    float tone = 0.28 + 0.55 * sap + 0.22 * (id - 0.5);
    vec3 color = mix(vec3(0.24, 0.17, 0.12), vec3(0.88, 0.74, 0.58), clamp(tone, 0.0, 1.0)) * mix(0.30, 1.0, board);
    return Sample(mix(color, vec3(0.22), 0.7 * nail), board * (0.70 + 0.12 * id + 0.12 * sap), 0.86 - 0.12 * board,
                  0.40 + 0.60 * board, 0.007);
}
