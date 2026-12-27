// Fine stone chips in dark binder, worn flat by the traffic.
Sample asphalt(vec2 uv) {
    float dust = fbm(uv, 13, 3, 5, 0.6), speck = noise(uv, 230, 5);
    Cell chip = cells(uv, ivec2(150), 1);
    float stone = smoothstep(0.02, 0.26, chip.boundary);
    float tone = 0.36 + stone * (0.07 + 0.20 * chip.id * chip.id) + 0.24 * (dust - 0.5) + 0.08 * (speck - 0.5);
    tone += 0.14 * step(0.985, chip.id) * stone;
    return Sample(mix(vec3(0.17, 0.17, 0.18), vec3(0.86, 0.85, 0.82), clamp(tone, 0.0, 1.0)),
                  0.45 + 0.35 * stone + 0.2 * dust, 0.88 - 0.12 * stone, 0.80 + 0.20 * stone, 0.0022);
}

// Cast concrete with faint clouds, sand in the skin and a few open pores.
Sample concrete(vec2 uv) {
    float cloud = fbm(uv, 5, 0, 5, 0.55), sandy = fbm(uv, 90, 9, 3, 0.7);
    Cell pore = cells(uv, ivec2(37), 4);
    float hole = step(0.90, pore.id) * (1.0 - smoothstep(0.04, 0.13, pore.radius));
    float tone = 0.62 + 0.42 * (cloud - 0.5) + 0.30 * (sandy - 0.5) - 0.32 * hole;
    return Sample(mix(vec3(0.36, 0.35, 0.33), vec3(0.88, 0.87, 0.84), clamp(tone, 0.0, 1.0)),
                  0.6 + 0.35 * (sandy - 0.5) - 0.5 * hole, 0.84, 1.0 - 0.5 * hole, 0.0035);
}
