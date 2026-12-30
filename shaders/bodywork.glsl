// Rain and dirt on vehicles. The numbers come with every mesh: how wet it is, how dirty, and which share of its full
// speed it moves with, on top of the state of its wipers in whole numbers. Two-wheelers have no cabin and say -0.5,
// wheels turn and say -1. Without the effect the dirt is below zero and only the panes get wet. Everything
// follows from the place on the mesh and the shared clock, so all players see the same drops and stains.

// One side of the body. The place counts metres, along the second axis in the direction in which water runs.
struct Side {
    vec3 normal;
    vec2 place;
};

// The normal in the frame of the mesh. Its axes only turned, so both frames share the winding of a pixel.
vec3 restNormal(vec3 n) {
    vec3 facing = cross(dFdx(rest), dFdy(rest));
    return facing * sign(dot(cross(stepX, stepY), n)) / max(length(facing), 1e-12);
}

// Standing water runs down.
Side standing(vec3 n) {
    vec3 a = abs(n);
    if (a.y > max(a.x, a.z)) return Side(n, vec2(rest.x, rest.z));
    return Side(n, vec2(a.x > a.z ? rest.z : rest.x, -rest.y));
}

// The wind of a drive pushes it to the tail, and up over the front.
Side driving(vec3 n) {
    vec3 a = abs(n);
    if (a.z > max(a.x, a.y)) return Side(n, vec2(rest.x, n.z < 0.0 ? rest.y : -rest.y));
    return Side(n, vec2(a.x > a.y ? rest.y : rest.x, rest.z));
}

// Tilt a normal by the slope of water that lies on the surface.
vec3 rippled(vec3 n, vec2 place, vec2 slope) {
    vec3 sideX = cross(stepY, n), sideY = cross(n, stepX);
    float area = dot(cross(stepX, stepY), n);
    vec3 climb = sideX * dot(slope, dFdx(place)) + sideY * dot(slope, dFdy(place));
    return normalize(n - climb * sign(area) / max(abs(area), 1e-12));
}

// Round beads that stay where they fell. Returns their slope and how much of the place they cover.
vec3 beadsOn(vec2 place, float size, float share, float pixel) {
    vec2 q = place / size, cell = floor(q);
    float chance = grain(cell + 7.1);
    float radius = 0.16 + 0.24 * grain(cell + 23.9);
    float fade = 1.0 - smoothstep(0.08, 0.30, pixel / size);
    if (chance >= share || fade <= 0.0) return vec3(0.0);
    vec2 middle = 0.5 + (0.5 - radius) * (2.0 * vec2(grain(cell + 41.3), grain(cell + 67.7)) - 1.0);
    vec2 from = (q - cell - middle) / radius;
    float inside = 1.0 - smoothstep(0.75, 1.0, length(from));
    return fade * inside * vec3(-0.75 * from, 1.0);
}

// Drops that run along the second axis and leave a trail which breaks up behind them.
vec3 runsOn(vec2 place, float share, float pixel) {
    const float lane = 0.034, stretch = 0.46;
    float column = floor(place.x / lane), seed = grain(vec2(column, 3.7));
    float turn = place.y / stretch + 9.0 * seed - time * (0.16 + 0.30 * seed);
    float age = 1.0 - fract(turn);
    float fade = 1.0 - smoothstep(0.0025, 0.0090, pixel);
    if (fade <= 0.0 || grain(vec2(column, mod(floor(turn), 512.0) + 0.5)) >= share) return vec3(0.0);
    float bend = 0.22 * sin(23.0 * place.y + 40.0 * seed) + 0.10 * sin(61.0 * place.y + 17.0 * seed);
    float from = fract(place.x / lane) - 0.5 - bend;
    float width = mix(0.20, 0.06, smoothstep(0.0, 0.09, age)) * (1.0 - 0.6 * age);
    float wide = max(width, 0.7 * pixel / lane);
    float inside = 1.0 - smoothstep(0.7, 1.0, abs(from) / wide);
    return fade * inside * width / wide * smoothstep(0.0, 0.02, age) * (1.0 - age * age) * vec3(-0.8 * from / wide, 0.0, 1.0);
}

vec4 stain(vec2 place, vec2 scale) {
    return textureGrad(noiseMap, place * scale, scale * dFdx(place), scale * dFdy(place));
}

// How thick the film of water is. Long streaks along its way still show when single drops are too small to see. Without
// a drive it stands in patches on a level roof.
float filmOn(Side still, Side moving, float level, float speed) {
    const vec2 streaks = vec2(1.9, 0.14);
    float resting = stain(still.place, mix(streaks, vec2(0.8), step(0.5, level))).r;
    return smoothstep(0.30, 0.70, mix(resting, stain(moving.place, streaks).r, speed));
}

// Lay the water on one side of the body for a share of wet surface and of full speed. Returns how much of it there is.
float waterOn(vec3 n, float wet, float speed, inout vec3 bent) {
    Side still = standing(n), moving = driving(n);
    float pixel = length(fwidth(rest)), running = clamp(1.4 * wet - 0.4, 0.0, 1.0);
    float level = smoothstep(0.75, 0.90, n.y);
    vec3 beads = beadsOn(still.place, 0.016, 0.85 * wet, pixel) + 0.7 * beadsOn(still.place + 3.3, 0.009, 0.7 * wet, pixel);
    vec3 down = (1.0 - speed) * (1.0 - level) * runsOn(still.place, 0.8 * running, pixel);
    vec3 back = speed * runsOn(moving.place, 0.95 * running, pixel);
    bent = rippled(bent, still.place, beads.xy + down.xy);
    bent = rippled(bent, moving.place, back.xy);
    return max(wet * (0.50 + 0.22 * filmOn(still, moving, level, speed)), max(beads.z, max(down.z, back.z)));
}

// Tell the outer skin from the cabin. The inside faces its middle, seats and dashboard stand well behind the panels.
float outside(vec3 n, bool lacquered) {
    if (lacquered || weathered.z < 0.0) return 1.0;
    float away = dot(n, rest - vec3(0.0, 0.75, 0.0));
    return max(smoothstep(0.50, 0.72, away), smoothstep(0.55, 0.40, rest.y) * smoothstep(0.0, 0.2, away));
}

// Wheels throw dirt against sills, arches and the tail. Higher up there is only dust.
float dirtOn(Side side, float speckle, float cloud) {
    if (weathered.z == -1.0) return 0.55 + 0.45 * cloud;
    float height = rest.y + 0.55 * (cloud - 0.5);
    float low = 1.0 - smoothstep(0.30, 0.92, height);
    float tail = smoothstep(0.35, 0.75, side.normal.z) * (1.0 - smoothstep(0.60, 1.60, height));
    float splashes = smoothstep(0.54, 0.66, speckle) * (1.0 - smoothstep(0.55, 1.20, height));
    return max(max(low, 0.90 * tail), max(0.85 * splashes, 0.30 * cloud + 0.05));
}

// Paint a vehicle with what the road left on it and lay the rain over it. Lettering, wraps and plates are plain paint
// and never lose more than a part of their contrast.
void driven(bool lacquered, inout vec3 base, inout Finish finish, inout float metal) {
    vec3 n = restNormal(finish.normal);
    float skin = outside(n, lacquered);
    if (skin <= 0.0) return;
    float wet = max(weathered.x, 0.0) * skin;
    if (weathered.y > 0.0) {
        Side side = standing(n);
        vec4 broad = stain(side.place, vec2(0.9)), fine = stain(side.place + 0.37, vec2(5.0));
        float cover = sqrt(weathered.y) * skin * dirtOn(side, fine.a, broad.r) * (0.75 + 0.50 * fine.r);
        cover = min(cover, 1.0) * (lacquered || weathered.z == -1.0 ? 0.88 : 0.42);
        vec3 dirt = mix(vec3(0.56, 0.50, 0.42), vec3(0.45, 0.39, 0.31), broad.a) * mix(1.0, 0.62, wet);
        base = mix(base, dirt, cover);
        finish.gloss *= 1.0 - 0.85 * cover;
        metal *= 1.0 - cover;
    }
    if (wet <= 0.0) return;
    float water = waterOn(n, wet, weathered.z < 0.0 ? 0.0 : fract(weathered.z), finish.normal);
    finish.gloss = mix(finish.gloss, 0.92, water);
    base *= 1.0 - 0.24 * water;
}
