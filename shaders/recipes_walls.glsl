// The trowel flattens the grit and pushes up a lip. Dragged grains settle at the end of each furrow.
Sample plaster(vec2 uv) {
    float cloud = fbm(uv, 4, 2, 3, 0.5), grit = fbm(uv, 70, 7, 3, 0.75);
    float stroke = field(uv + vec2(0.0, 0.08 * cloud), ivec2(7, 21), 53);
    float skim = smoothstep(0.42, 0.78, stroke);
    Mark scrape = marks(uv, 33, 5, vec2(1.7, 0.16), 0.4, 0.45);
    float drag = scrape.cover * (0.40 + 0.60 * scrape.id) * (1.0 - 1.5 * smoothstep(0.65, 0.91, scrape.along));
    float grain = (grit - 0.5 - 0.25 * drag) * (1.0 - 0.4 * skim);
    float tone = 0.60 + 0.20 * (cloud - 0.5) + 0.36 * grain;
    float height = 0.50 + 0.62 * grain + 0.24 * skim * (1.0 - skim) - 0.05 * skim;
    float rough = 0.95 - 0.02 * skim - 0.06 * grain;
    return Sample(mix(vec3(0.45), vec3(0.95), tone), height, rough,
                  0.82 + 0.18 * smoothstep(-0.15, 0.05, grain), 0.0045);
}

// Chips cut through the darker fired rim into porous clay. Shifting the sand with the grain
// keeps its lattice from forming contrast bands against the bake texels.
Sample brick(vec2 uv) {
    float grain = fbm(uv, 37, 2, 3, 0.7);
    float sand = noise(uv + 0.013 * (grain - 0.5), 242, 53);
    vec2 p = uv * vec2(8.0, 24.0) + vec2(0.020, 0.045) * (grain - 0.5);
    float row = floor(p.y);
    p.x += 0.5 * mod(row, 2.0);
    vec2 edge = 0.5 - abs(fract(p) - 0.5);
    float joint = min(edge.x * 3.0, edge.y);
    float rim = 1.0 - smoothstep(0.14, 0.25, joint);
    float chip = rim * smoothstep(0.65, 0.86, grain + 0.16 * (sand - 0.5));
    float bevel = smoothstep(0.0, 0.16, joint - 0.035 * chip);
    float clay = smoothstep(0.0, 0.78, bevel);
    float id = hashAt(wrap(ivec2(floor(p.x), row), ivec2(8, 24)), 0, 1);
    float burnt = smoothstep(0.86, 0.94, id + 0.24 * rim * (1.0 - grain)) * (1.0 - chip);
    float tone = 0.55 * id + 0.69 * grain + 0.11 * sand - 0.16;
    vec3 fired = mix(vec3(0.42, 0.18, 0.13), vec3(0.80, 0.45, 0.31), clamp(tone, 0.0, 1.0));
    fired = mix(fired, vec3(0.30, 0.16, 0.15), 0.7 * burnt);
    fired = mix(fired, vec3(0.78, 0.45, 0.30) + 0.18 * (sand - 0.5), 0.65 * chip);
    vec3 mortar = mix(vec3(0.50, 0.46, 0.41), vec3(0.80, 0.75, 0.67), sand);
    float height = mix(0.06 + 0.10 * sand, 0.62 + 0.16 * id + 0.18 * grain - 0.24 * chip, bevel);
    float rough = mix(0.96 - 0.07 * sand, 0.72 - 0.18 * burnt + 0.14 * chip, clay);
    float open = mix(0.46 + 0.18 * sand, 1.0 - 0.16 * chip, clay);
    return Sample(mix(mortar, fired, clay), height, rough, open, 0.0055);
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

// Growth rings and the narrow splits between fibres bend around the eyes of knots.
float grainOf(vec2 uv, int seed, out float split) {
    float curl = field(uv, ivec2(6, 3), seed), knot = smoothstep(0.61, 0.96, curl);
    float x = uv.x + 0.061 * curl + 0.032 * knot;
    float ring = fract(29.0 * x + 0.34 * field(vec2(x, uv.y), ivec2(53, 3), seed + 1));
    float late = smoothstep(0.55, 0.92, ring) * (1.0 - smoothstep(0.92, 1.0, ring));
    float fibre = field(vec2(x, uv.y), ivec2(260, 12), seed + 2);
    split = 1.0 - smoothstep(0.06, 0.32, fibre);
    return 0.32 + 0.49 * fibre + 0.21 * curl - 0.34 * late - 0.43 * knot;
}

// Stagger the board ends within each tile. A nail head sits just above the wood it compressed.
Sample planks(vec2 uv) {
    vec2 p = vec2(uv.x * 10.0, uv.y);
    float column = mod(floor(p.x), 10.0);
    p.y += 0.37 * mod(column, 3.0);
    float id = hashAt(ivec2(column, 0), 0, 3);
    vec2 edge = (0.5 - abs(fract(p) - 0.5)) * vec2(1.0, 10.0);
    float bevel = smoothstep(0.0, 0.10, min(edge.x, edge.y));
    float board = smoothstep(0.0, 0.78, bevel);
    float split;
    float sap = grainOf(uv + vec2(id, 0.0), 7, split);
    float radius = length(edge - vec2(0.22, 0.45));
    float dent = 1.0 - smoothstep(0.035, 0.080, radius);
    float nail = 1.0 - smoothstep(0.025, 0.045, radius);
    float tone = 0.28 + 0.55 * sap + 0.22 * (id - 0.5) - 0.05 * split;
    vec3 wood = mix(vec3(0.24, 0.17, 0.12), vec3(0.88, 0.74, 0.58), clamp(tone, 0.0, 1.0));
    vec3 color = mix(wood * (1.0 - 0.20 * dent), vec3(0.22), nail);
    float height = 0.70 + 0.12 * id + mix(0.12 * sap - 0.06 * split - 0.19 * dent, -0.06, nail);
    float rough = mix(0.73 + 0.12 * split - 0.06 * dent, 0.44, nail);
    float open = mix(1.0 - 0.07 * split - 0.17 * dent, 0.93, nail);
    return Sample(mix(vec3(0.16, 0.11, 0.08), color, board), bevel * height, mix(0.86, rough, board),
                  mix(0.40, open, board), 0.007);
}
