// What people hang behind their windows. The number of a room decides, so everybody sees the same and no level of detail
// changes it.

// White and cream are common, then grey, wood and a few strong colours.
vec3 clothOf(float pick) {
    if (pick < 0.38) return vec3(0.86, 0.85, 0.81);
    if (pick < 0.62) return linen;
    if (pick < 0.80) return vec3(0.36, 0.37, 0.38);
    if (pick < 0.92) return oak;
    return pick < 0.96 ? rust : vec3(0.10, 0.30, 0.33);
}

// The five tints of klint/window_rooms.lua. Offices on one storey share theirs.
float tintStep() {
    return clamp((tint.r * 255.0 - 40.0) / 32.0, 0.0, 1.0);
}

// The folds of a curtain. The fine ones give way to broad ones before they are thinner than a pixel.
float foldsAt(float across, float seed, float coarse) {
    float broad = sin(across * 21.0 + 2.1 * sin(across * 5.3 + 40.0 * seed));
    return 0.20 * sin(across * 63.0) * (1.0 - smoothstep(0.02, 0.06, coarse)) + 0.10 * broad * (1.0 - smoothstep(0.04, 0.09, coarse));
}

// Roller blinds and slatted ones at any height, some of them hanging askew. An office storey keeps one height and colour
// apart from a few rooms. A few homes cover the lower part of the pane with paper instead.
vec3 blinded(Room room, Pane pane, vec2 cloth, vec3 inside, vec3 front, float coarse) {
    float habit = fract(room.seed * 17.3), shut = fract(room.seed * 29.9), pick = fract(room.seed * 13.7);
    bool alike = room.strip && habit < 0.80, slatted = room.strip || habit > 0.20, paper = !room.strip && habit < 0.04;
    float share = alike ? 0.10 + 0.72 * tintStep() : mix(0.10, 1.04, shut * shut);
    vec3 color = alike ? mix(vec3(0.80, 0.80, 0.77), vec3(0.42, 0.43, 0.43), step(0.5, fract(1.6 * tintStep()))) : clothOf(pick);
    float skew = slatted && fract(room.seed * 41.1) > 0.74 ? 0.5 * pick - 0.25 : 0.0;
    float down = 0.5 * pane.size.y + (paper ? cloth.y : -cloth.y), lowered = pane.size.y * share;
    down += skew * cloth.x * down / pane.size.y;
    float shade = (1.0 - 0.3 * smoothstep(0.9, 0.0, down)) * (1.0 - 0.45 * edgeInk(abs(down - lowered + 0.02) - 0.02));
    float dense = 1.0;
    if (slatted) {
        float slat = mix(0.72, edgeInk(abs(mod(down, 0.07) - 0.035) - 0.025), 1.0 - smoothstep(0.012, 0.030, coarse));
        shade *= 0.72 + 0.28 * slat;
        dense = mix(slat, 1.0, fract(room.seed * 7.9) > 0.45 ? 0.85 : 0.2);
    }
    return mix(inside, front * color * shade, dense * edgeInk(down - lowered));
}

// Two curtains, each drawn as far as its owner left it, or a sheer one across the whole pane.
vec3 draped(Room room, Pane pane, vec2 cloth, vec3 inside, vec3 front, float coarse) {
    float habit = fract(room.seed * 17.3), down = 0.5 * pane.size.y - cloth.y;
    vec2 pulled = vec2(fract(room.seed * 4.7), fract(room.seed * 29.9));
    pulled = pane.size.x * (0.05 + (room.bedside ? 0.50 : 0.42) * pulled * pulled);
    if (!tall(pane)) pulled += 0.048 * abs(cloth.y + room.sill + 0.5 * pane.size.y - 1.10);
    vec2 hem = 0.5 * pane.size.x + vec2(cloth.x, -cloth.x);
    float fold = foldsAt(min(hem.x, hem.y) + 0.013 * cloth.y, room.seed, coarse), shade = 1.0 - 0.3 * smoothstep(0.9, 0.0, down);
    if (habit > 0.84) inside = mix(inside, front * linen * (0.62 + 0.7 * fold) * shade, 0.58);
    float drawn = max(edgeInk(hem.x - pulled.x), edgeInk(hem.y - pulled.y));
    return mix(inside, front * clothOf(fract(room.seed * 13.7)) * (0.74 + fold) * shade, 0.94 * drawn);
}

vec3 curtained(Room room, Pane pane, vec3 inside, vec3 front, float coarse) {
    if (room.shop || room.style == club || room.style == stairwell) return inside;
    vec2 cloth = room.opening + room.ray * 0.19;
    float habit = fract(room.seed * 17.3);
    if (room.strip || habit < 0.46) return blinded(room, pane, cloth, inside, front, coarse);
    bool naked = habit > 0.93 || (room.assigned && room.style == 2);
    return naked ? inside : draped(room, pane, cloth, inside, front, coarse);
}

// Plain panes far away have no room. Their paler tints stand for drawn blinds, so a distant wall stays as uneven as a near one.
vec3 distantBlinds(vec3 rgb, vec3 front, float dist) {
    float drawn = smoothstep(0.235, 0.285, tint.r) * smoothstep(90.0, 200.0, dist);
    return mix(rgb, front * linen, 0.6 * drawn);
}

// Every pane hangs a little askew, so neighbours mirror different parts of the sky and the street. Old glass is wavy too.
vec2 askewOf(Room room, Pane pane, float dist) {
    vec2 hung = 0.05 * (1.0 - 0.7 * smoothstep(60.0, 240.0, dist)) * (fract(room.seed * vec2(31.7, 53.9)) - 0.5);
    float old = tall(pane) ? 0.0 : 0.007 * smoothstep(0.3, 0.9, fract(room.seed * 19.1));
    old *= 1.0 - smoothstep(0.02, 0.06, max(pane.pixel.x, pane.pixel.y));
    return hung + old * sin(pane.at * vec2(8.3, 5.1) + 1.9 * sin(pane.at.yx * 3.7) + 40.0 * room.seed);
}

// The share that a pane mirrors from straight ahead. Storey-high glass is coated, old panes are single.
float shineOf(Room room, Pane pane) {
    return tall(pane) ? 0.20 : mix(0.09, 0.17, fract(room.seed * 3.1));
}

// Dust dries along the edges of panes that nobody cleans.
float dustOn(Room room, Pane pane) {
    vec2 edge = min(pane.at, pane.size - pane.at);
    float rim = 1.0 - smoothstep(0.0, 0.34, min(edge.x, 0.7 * edge.y));
    return (tall(pane) ? 0.0 : 0.16) * smoothstep(0.55, 1.0, fract(room.seed * 23.9)) * (0.3 + 0.7 * rim);
}
