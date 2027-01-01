float stripe(float from, float halfWidth, float pixel) {
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(from));
}

// Slabs in running bond. Each one keeps its own tone and sits a little higher or lower than the next.
void slabs(vec2 grid, float near, float pixel, inout vec3 color, inout Finish finish) {
    grid.x += floor(grid.y) * 0.5;
    vec2 edge = abs(fract(grid) - 0.5);
    float joint = smoothstep(0.485 - pixel, 0.490 + pixel, max(edge.x, edge.y));
    vec2 tone = vec2(grain(floor(grid)), grain(floor(grid) + 31.7)) - 0.5;
    apply(material(CONCRETE, level, tone), level, color, finish);
    finish.normal = normalize(finish.normal + near * vec3(tone.x, 0.0, tone.y) * 0.022);
    color *= 1.0 + near * (0.15 * tone.x - 0.34 * joint);
}

// Water levels the grain of a road. Dry chips stand out, and the pits between them swallow most of the shine.
Grain dryGrain(Grain grain) {
    float dry = 1.0 - smoothstep(0.0, 0.30, reliefWater);
    grain.slope *= 1.0 + 1.8 * dry;
    grain.tone = pow(grain.tone, vec3(1.0 + 0.9 * dry));
    grain.gloss *= 1.0 - 0.5 * dry;
    return grain;
}

// Old and new patches, polished where the wheels run.
void asphalt(float wheel, float near, inout vec3 color, inout Finish finish) {
    vec4 patches = noiseOn(level, 0.023);
    float mottling = noiseOn(level, 0.147).r - 0.5;
    color = mix(color, vec3(dot(color, vec3(0.333))), 0.5) * vec3(0.96, 0.95, 0.93);
    color *= 1.0 + 0.35 * (patches.a - 0.5) + near * 0.24 * mottling + 0.045 * wheel;
    repair(near, color);
    apply(dryGrain(material(ASPHALT, level, vec2(0.0))), level, color, finish);
    finish.gloss += 0.027 * wheel + 0.04 * (patches.r - 0.5);
}

#include "forest_floor.glsl"
#include "ground_mix.glsl"
#include "blossom.glsl"

// Fresh and dry tufts colour both the ground and the blades that grow on it.
float groundTint(vec4 patches, inout vec3 color, out float field) {
    vec4 broad = noiseOn(level, 0.0067);
    float green = smoothstep(0.01, 0.09, color.g - max(color.r, color.b));
    float dry = smoothstep(0.42, 0.66, 0.55 * broad.r + 0.45 * patches.r);
    field = smoothstep(0.28, 0.35, color.r - color.b) * (1.0 - green);
    color *= mix(vec3(1.0), mix(vec3(0.93, 0.93, 0.90), vec3(1.10, 1.02, 0.86), dry), green);
    color *= 1.0 + 0.26 * (broad.a - 0.5) + 0.20 * (patches.a - 0.5);
    return green;
}

// Add the ploughed rows last so they never steer the projection of the underlying material.
void furrows(float dist, float field, inout vec3 color, inout vec3 normal) {
    if (field <= 0.0 || dist >= 115.0) return;
    const vec2 plough = vec2(3.43, -0.65);
    float row = dot(offset.xz, plough) + mod(dot(origin.xz, plough), 6.2831853);
    float fade = field * (1.0 - smoothstep(40.0, 115.0, dist));
    color *= 1.0 + 0.13 * sin(row) * fade;
    normal = normalize(normal + vec3(0.17, 0.0, -0.03) * cos(row) * fade);
}

// Use the original paint and slope for all layers. Share the relief between terrain and road gravel.
void openGround(float dist, float wet, inout vec2 weights, inout vec3 color, inout Finish finish) {
    vec3 paint = color, terrainNormal = finish.normal;
    vec4 patches = noiseOn(level, 0.041);
    float field;
    float green = groundTint(patches, color, field);
    ForestCover forest = forestFloor(paint, patches, color);
    float uneven = patches.a - 0.5 + 0.45 * (patches.g - 0.5);
    float share[GROUND_COUNT];
    groundLayers(paint, terrainNormal.y, uneven, wet, forest, share);
    weights = reliefWeights(share, weights);
    groundCover(share, green, weights.x, color, finish);
    finish.gloss *= 1.0 - forest.litter;
    furrows(dist, field, color, finish.normal);
}

// Blades share the meadow's tint but only sample grass. They stand upright, so no pixel averages the grain of the ground
// far away, and it fades out before it flickers. Blossoms keep their own colour.
void blade(float dist, inout vec3 color, inout Finish finish) {
    if (secondary.y > 0.5) {
        color = petalShade(color, uv);
        return;
    }
    vec3 up = finish.normal;
    float field;
    groundTint(noiseOn(level, 0.041), color, field);
    color *= mix(material(GRASS, level, vec2(0.0)).tone, vec3(1.0), smoothstep(5.0, 20.0, dist));
    furrows(dist, field, color, finish.normal);
    color *= mix(1.0, mix(0.84, 1.32, uv.x), uv.y);
    finish = Finish(up, 0.0, mix(1.0, mix(0.82, 1.0, uv.x), uv.y));
}

// Match the hedge contour in scenery/nature/species.lua even on a 48 m terrain grid.
// World coordinates keep crop rows, clearings and scree fixed when a patch changes level.
void distantGround(inout vec3 color, vec3 normal) {
    vec4 broad = noiseOn(level, 0.00094);
    vec4 grain = noiseOn(level, 0.0071);
    vec4 speckle = noiseOn(level, 0.025);
    float field = smoothstep(0.315, 0.38, color.r - color.b);
    float forest = smoothstep(0.05, 0.125, color.g - color.r) * (1.0 - smoothstep(0.40, 0.54, color.g));
    float stone = 1.0 - smoothstep(0.04, 0.14, color.g - color.b);
    vec2 p = position.xz;
    float shade = 0.32 * (broad.r - 0.5) + 0.25 * (grain.a - 0.5) + 0.15 * (speckle.a - 0.5);
    float slope = 1.0 - normal.y;
    float ridge = (grain.g - 0.5) * 0.48 + (speckle.g - 0.5) * 0.25;
    vec3 rock = mix(vec3(0.88, 0.91, 0.96), vec3(1.09, 1.06, 0.98), broad.a);
    color *= mix(vec3(1.0), rock * (1.0 + ridge - min(0.24, slope)), stone);
    color *= 1.0 + shade + forest * 0.48 * (speckle.r - 0.6);
    if (field > 0.0) {
        float shift = p.y * 0.19 + sin(p.y / 133.0) * 17.0 + sin(p.y / 23.0) * 2.0;
        float column = floor((p.x - shift) / 138.0 + 0.5);
        float edge = abs(p.x - shift - column * 138.0);
        float row = floor(p.y / 260.0);
        float strip = mod(column + row, 5.0);
        vec3 crop = strip < 1.0 ? vec3(0.53, 0.61, 0.30) : vec3(0.81, 0.71, 0.38);
        if (strip >= 1.0 && mod(column + row, 3.0) < 1.0) crop = vec3(0.69, 0.68, 0.35);
        float footprint = max(1.0, max(length(stepX.xz), length(stepY.xz)));
        float hedge = (1.0 - smoothstep(0.0, 4.0 + footprint, edge)) * 4.0 / (4.0 + footprint);
        crop *= 1.0 + shade + 0.055 * sin((p.x - p.y * 0.19) * 0.61) * (1.0 - smoothstep(1.5, 6.0, footprint));
        color = mix(color, mix(crop, vec3(0.19, 0.31, 0.14), hedge), field);
    }
}

// The tops of the stones reach past the bed of gravel. Rain darkens the fines between them first.
float looseStones(float cover, float road, float wet, Finish surface, inout vec3 color, inout Finish finish) {
    Grain stones = material(GRAVEL, level, vec2(0.0));
    vec3 dirt = mix(vec3(0.72, 0.63, 0.46), vec3(0.57, 0.49, 0.36), road);
    apply(stones, level, dirt, surface);
    float damp = wet * (1.0 - smoothstep(0.12, 0.52, stones.height));
    dirt *= 1.0 - 0.14 * damp;
    surface.gloss += 0.08 * damp;
    float raised = cover + 1.6 * cover * (1.0 - cover) * (stones.height - 0.40);
    float share = smoothstep(0.0, 1.0, raised);
    mixGround(dirt, surface, share, color, finish);
    return share;
}

// Only the narrow margin of the town paint needs both paving and soil.
float slabCover(vec3 paint) {
    float margin = min(paint.b - 0.64, min(paint.r - 0.69, paint.g - 0.62));
    return smoothstep(-0.02, 0.02, margin);
}

// The mesh stores the distance to the road's edge and centre, the station along it and its kind.
void landscape(float dist, float wet, inout vec3 color, inout Finish finish, out float paving) {
    float near = 1.0 - smoothstep(26.0, 90.0, dist);
    float footprint = length(fwidth(offset.xz));
    float pixel = clamp(0.65 * footprint, 0.008, 1.4);
    float verge = uv.x, style = secondary.y, station = secondary.x, track = abs(uv.y);
    float seam = fwidth(station) / max(0.01, footprint);
    float road = smoothstep(-1.85, -1.23, style);
    RoadEdge edge = roadEdge(verge, style, road, pixel, near);
    float cover = edge.asphalt;
    bool city = style < -0.5;
    Finish flatFinish = finish;
    paving = cover;
    vec2 weights = vec2(0.0, 1.0);
    if (cover < 1.0 && edge.gravel < 1.0) {
        float town = slabCover(color);
        vec3 paved = color;
        if (town < 1.0) {
            weights = vec2((1.0 - edge.gravel) * (1.0 - town), edge.gravel);
            openGround(dist, wet, weights, color, finish);
        }
        if (town > 0.0) {
            Finish surface = flatFinish;
            paved *= 1.0 + 0.20 * (noiseOn(level, 0.047).r - 0.5);
            slabs(position.xz * vec2(1.0, 1.6), near, pixel, paved, surface);
            mixGround(paved, surface, town, color, finish);
            paving = mix(cover, 1.0, town);
        }
        color = mix(color, vec3(0.81, 0.79, 0.71), edge.kerb);
    }
    if (cover < 1.0 && edge.gravel > 0.0) {
        mineralShare = weights.y;
        float gravel = looseStones(edge.gravel, road, wet, flatFinish, color, finish);
        paving = mix(paving, cover, gravel);
    }
    mineralShare = 1.0;
    pavedShare = paving;
    if (cover <= 0.0) return;
    float wheel = 1.0 - smoothstep(0.12, 0.45, abs(abs(track - 1.95) - 0.74));
    vec3 deck = vec3(0.345, 0.355, 0.365);
    asphalt(wheel, near, deck, flatFinish);
    float line = stripe(verge + 0.32, 0.071, pixel);
    float dash = stripe(mod(station + 0.2, 8.0) - 4.0, 1.65, min(pixel, 0.42));
    float interior = smoothstep(1.68, 3.04, -verge);
    float centre = stripe(track, 0.081, pixel) * dash * interior * (1.0 - smoothstep(2.0, 5.0, seam));
    float marking = max(centre, line * (city ? 0.22 : 0.88)) * (1.0 - smoothstep(0.085, 0.39, pixel));
    if (marking > 0.0) marking *= 0.47 + 0.56 * smoothstep(0.28, 0.52, noiseOn(level, 0.83).r);
    deck = mix(deck, vec3(0.88, 0.87, 0.79), min(marking, 0.94));
    mixGround(deck, flatFinish, cover, color, finish);
}

// Quay paving and the asphalt in front of the shops.
void street(float dist, inout vec3 color, inout Finish finish) {
    float near = 1.0 - smoothstep(18.0, 60.0, dist);
    vec2 p = position.xz;
    if (color.r < 0.6) {
        float track = abs(abs(mod(p.y + 11.5, 48.0) - 24.0) - 1.56);
        // The quay has straight wheel tracks. Dark city roads turn independently of the quay grid.
        float wheel = smoothstep(0.27, 0.36, color.r) * (1.0 - smoothstep(0.10, 0.50, abs(track - 0.76)));
        asphalt(wheel, near, color, finish);
        return;
    }
    vec2 slab = floor(p * vec2(0.5, 1.0));
    vec2 tone = vec2(grain(slab), grain(slab + 31.7)) - 0.5;
    apply(material(CONCRETE, level, tone), level, color, finish);
    finish.normal = normalize(finish.normal + near * vec3(tone.x, 0.0, tone.y) * 0.018);
    color *= 0.97 + 0.30 * (noiseOn(level, 0.071).r - 0.5) + near * 0.13 * tone.x;
}
