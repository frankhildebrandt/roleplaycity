#include "room_sets.glsl"

// The ceiling, floor and side walls clip the furniture at oblique viewing angles.
vec3 roomBody(vec2 p, vec2 ray, vec2 size, float high, float seed, vec3 wood, int style, bool shop) {
    float halfSpan = max(1.48, 0.5 * size.x + 0.74);
    float depth = 1.70 + seed * 0.48;
    vec2 gap = vec2(halfSpan - sign(ray.x) * p.x, ray.y > 0.0 ? high - p.y : p.y);
    vec2 exitAt = gap / max(abs(ray), 0.0001);
    float t = min(depth, min(exitAt.x, exitAt.y));
    vec2 q = p + ray * t;
    vec3 wall = mix(linen, vec3(0.43, 0.61, 0.57), fract(seed * 3.43));
    if (t == depth) {
        if (shop) {
            wall = showroom(q, wall, wood, shopStock());
        } else if (style == stairwell) {
            wall *= mix(0.57, 1.0, step(1.43, q.y));
        } else if (style == bedroom || style == suite) {
            wall = printFrame(q - vec2(0.0, 1.99), wall);
        } else if (style == boardroom) {
            wall = pinboard(q, wall, seed);
        } else if (style == workshop || style == warehouse) {
            wall = cartons(q, wall, seed);
        } else if (style == club) {
            wall = speakers(q, wall * 0.26);
        } else if (style == 0) {
            wall = printFrame(q - vec2(-0.12, 1.77), wall);
        } else if (style == 1) {
            wall = kitchenette(q, wall, wood);
        } else {
            vec2 shelves = q;
            if (style == 2) shelves.x -= 2.42;
            wall = library(shelves, wall);
        }
        wall *= 0.69 + 0.31 * smoothstep(0.0, 1.65, q.y);
        wall *= 0.5 + 0.5 * smoothstep(0.0, 0.57, min(halfSpan - abs(q.x), high - q.y));
    } else if (exitAt.x < exitAt.y) {
        wall *= (0.54 + 0.19 * t) * (0.56 + 0.44 * smoothstep(0.0, 0.34, depth - t));
        wall = mix(wood * 0.4, wall, smoothstep(0.84, 0.88, q.y));
        if (style == warehouse || style == workshop) wall = cartons(vec2(t, q.y), wall, seed);
        else if (style != 0 && style != club && style != stairwell) wall = printFrame(vec2(t - 0.87, q.y - 1.63), wall);
    } else if (ray.y > 0.0) {
        wall = linen * (0.50 + 0.20 * smoothstep(0.0, 0.6, depth - t));
    } else {
        wall = oak * (0.49 + 0.18 * fract(q.x * 4.6)) * (0.48 + 0.52 * smoothstep(0.0, 0.17, abs(t - 0.94)));
    }
    if (t > 0.94) {
        vec2 near = p + ray * 0.94;
        if (shop || style == club) wall = counter(near, wall, wood);
        else if (style == stairwell) wall = stairs(near, wall);
        else if (style == bedroom || style == suite) wall = bedding(near, wall, wood, style == suite);
        else if (style == boardroom) wall = meetingTable(near, wall, wood);
        else if (style == workshop) wall = workbench(near, wall);
        else if (style == warehouse) {
            if (near.y < 1.24 && abs(near.x) < 0.8) wall = cartons(near, wall, seed + 3.0);
        } else wall = furniture(near, wall, style == reading ? 0 : style, wood);
    }
    return wall * (1.0 - 0.20 * smoothstep(0.26, 0.85, abs(q.x - 0.15 * q.y)));
}

// The same projected pixel covers a fraction of the pane in UV and a length in metres.
vec3 room(vec3 n, vec3 v, vec2 pixel, bool lit, float night, float sky, float visible) {
    vec3 width = abs(stepX) + abs(stepY);
    vec2 size = vec2(width.x + width.z, width.y) / max(pixel, vec2(0.000001));
    pen = clamp(1.6 * max(width.x + width.z, width.y), 0.005, 0.065);
    float key = round(secondary.x / max(secondary.y, 0.000001));
    float seed = grain(vec2(key, 63.4));
    int style = roomStyle();
    bool assigned = style >= 0;
    bool shop = !assigned && size.y > 2.30 && size.x > 1.47;
    float reverse = fract(seed * 11.37) > 0.5 ? -1.0 : 1.0;
    vec3 side = vec3(n.z, 0.0, -n.x) * reverse;
    vec2 ray = -vec2(dot(side, v), v.y) / max(dot(n, v), 0.12);
    vec2 opening = (uv - 0.5) * size * vec2(reverse, 1.0);
    float sill = max(0.23, 1.48 - size.y * 0.49);
    vec2 p = opening + vec2(0.0, sill + size.y * 0.5);
    vec3 wood = mix(vec3(0.11, 0.34, 0.32), vec3(0.22, 0.33, 0.45), fract(seed * 9.24));
    if (shop || assigned) wood = mix(wood, rust, fract(seed * 23.7) * 0.74);
    float high = max(2.82, sill + size.y + 0.27);
    if (!assigned) style = shop ? (seed < 0.38 ? 1 : 3) : int(key) & 3;
    if (style == suite) wood = vec3(0.42, 0.12, 0.11);
    vec3 wall = roomBody(p, ray, size, high, seed, wood, style, shop);

    // Shop displays already have their own pendant in front of the glass.
    float hanging = 1.98 + 0.29 * fract(seed * 7.7);
    vec2 lamp = p + ray * 0.61 - vec2(0.46, hanging);
    float shade = 0.0;
    bool bedside = style == suite || style == bedroom;
    bool strip = assigned && (style == 3 || style == boardroom || style == workshop || style == warehouse);
    if (shop) {
        lamp.x = mod(lamp.x + 1.06, 2.12) - 1.06;
    } else if (bedside) {
        lamp = p + ray * 0.94;
        lamp.x = (style == suite ? abs(lamp.x) : lamp.x) - 0.53;
        lamp.y -= 1.56;
        wall = mix(wall, oak, panel(lamp, 0.0, -0.17, 0.044, 0.24));
        shade = panel(lamp, 0.0, 0.0, 0.29 - 0.42 * lamp.y, 0.23);
        wall = mix(wall, linen, shade);
    } else if (strip) {
        lamp = p + ray * 0.71 - vec2(0.0, high - 0.54);
        shade = panel(lamp, 0.0, 0.0, 1.39, 0.091);
        wall = mix(wall, ink, panel(vec2(abs(lamp.x), lamp.y), 0.54, 0.27, 0.016, 0.54));
        wall = mix(wall, linen, shade);
    } else {
        shade = edgeInk(max(length(lamp * vec2(0.86, 1.1)) - 0.159, -lamp.y - 0.028));
        float cord = high - hanging;
        wall = mix(wall, ink, panel(lamp, 0.0, 0.5 * cord, 0.018, cord));
        wall = mix(wall, linen, shade);
    }
    if (assigned) night = 1.0 - smoothstep(-0.15, 0.03 + 0.18 * seed, skySun.y);
    float power = night * (lit ? 0.76 + 0.40 * fract(seed * 7.1) : (shop ? 0.21 : 0.0));
    vec3 bulb = mix(vec3(1.56, 0.85, 0.37), vec3(0.71, 0.96, 1.17), step(0.75, fract(seed * 5.31)));
    if (strip) bulb = vec3(0.85, 1.0, 1.18);
    if (bedside) bulb = vec3(1.54, 0.74, 0.31);
    if (style == club) bulb = mix(vec3(1.8, 0.14, 0.53), vec3(0.29, 0.41, 2.3), seed);
    float halo = 1.0 / (1.0 + 2.8 * dot(lamp, lamp));
    vec3 light = 0.98 * domeLight * (0.6 + 0.4 * sky) + 0.13 * sunLight * visible * max(0.0, dot(n, sun));
    vec3 result = wall * (light + bulb * power * (0.54 + 1.08 * halo)) + bulb * power * (shade * 1.7 + 0.12 * halo);

    // Linen curtain, recessed reveal and oak sill.
    vec3 front = light + bulb * power * 0.52;
    if (strip) {
        float down = sill + size.y - (p.y + ray.y * 0.19);
        float blind = edgeInk(down - size.y * (0.07 + 0.51 * seed));
        float slat = edgeInk(mod(down, 0.094) - 0.062);
        result = mix(result, front * linen * 0.63, blind * slat * 0.86);
    } else if (!shop && (!assigned || style != 2) && style != club && style != stairwell) {
        vec2 cloth = p + ray * 0.19;
        float hem = 0.5 * size.x - abs(cloth.x);
        float fold = sin(hem * 63.0 + 0.84 * cloth.y);
        float drop = 0.075 + 0.18 * fract(seed * 4.7) + 0.048 * abs(cloth.y - 1.10);
        if (bedside) drop += size.x * (seed < 0.23 ? 0.47 : 0.17 * seed);
        vec3 curtain = mix(linen, wood, 0.5 * fract(seed * 13.0)) * (0.76 + 0.20 * fold);
        result = mix(result, front * curtain, 0.91 * edgeInk(hem - drop));
    }
    vec2 reveal = size * 0.5 - abs(opening + ray * 0.125);
    vec3 trim = uv.y < 0.5 && reveal.y < reveal.x ? oak : linen * 0.47;
    result = mix(result, front * trim, edgeInk(min(reveal.x, reveal.y) - 0.028));
    vec2 edge = min(uv, 1.0 - uv) * size;
    return result * (0.46 + 0.54 * smoothstep(0.0, 0.085, min(edge.x, edge.y)));
}
