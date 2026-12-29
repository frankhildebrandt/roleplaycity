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
        if (style != 0) wall = printFrame(vec2(t - 0.87, q.y - 1.63), wall);
    } else if (ray.y > 0.0) {
        wall = linen * (0.50 + 0.20 * smoothstep(0.0, 0.6, depth - t));
    } else {
        wall = oak * (0.49 + 0.18 * fract(q.x * 4.6)) * (0.48 + 0.52 * smoothstep(0.0, 0.17, abs(t - 0.94)));
    }
    if (t > 0.94) {
        vec2 near = p + ray * 0.94;
        wall = shop ? counter(near, wall, wood) : furniture(near, wall, style, wood);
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
    bool shop = size.y > 2.30 && size.x > 1.47;
    float reverse = fract(seed * 11.37) > 0.5 ? -1.0 : 1.0;
    vec3 side = vec3(n.z, 0.0, -n.x) * reverse;
    vec2 ray = -vec2(dot(side, v), v.y) / max(dot(n, v), 0.12);
    vec2 opening = (uv - 0.5) * size * vec2(reverse, 1.0);
    float sill = max(0.23, 1.48 - size.y * 0.49);
    vec2 p = opening + vec2(0.0, sill + size.y * 0.5);
    vec3 wood = mix(vec3(0.11, 0.34, 0.32), vec3(0.22, 0.33, 0.45), fract(seed * 9.24));
    if (shop) wood = mix(wood, rust, fract(seed * 23.7) * 0.74);
    float high = max(2.82, sill + size.y + 0.27);
    int style = shop ? (seed < 0.38 ? 1 : 3) : int(key) & 3;
    vec3 wall = roomBody(p, ray, size, high, seed, wood, style, shop);

    // Shop displays already have their own pendant in front of the glass.
    float hanging = 1.98 + 0.29 * fract(seed * 7.7);
    vec2 lamp = p + ray * 0.61 - vec2(0.46, hanging);
    float shade = 0.0;
    if (shop) {
        lamp.x = mod(lamp.x + 1.06, 2.12) - 1.06;
    } else {
        shade = edgeInk(max(length(lamp * vec2(0.86, 1.1)) - 0.159, -lamp.y - 0.028));
        float cord = high - hanging;
        wall = mix(wall, ink, panel(lamp, 0.0, 0.5 * cord, 0.018, cord));
        wall = mix(wall, linen, shade);
    }
    float power = night * (lit ? 0.76 + 0.40 * fract(seed * 7.1) : (shop ? 0.21 : 0.0));
    vec3 bulb = mix(vec3(1.56, 0.85, 0.37), vec3(0.71, 0.96, 1.17), step(0.75, fract(seed * 5.31)));
    float halo = 1.0 / (1.0 + 2.8 * dot(lamp, lamp));
    vec3 light = 0.98 * domeLight * (0.6 + 0.4 * sky) + 0.13 * sunLight * visible * max(0.0, dot(n, sun));
    vec3 result = wall * (light + bulb * power * (0.54 + 1.08 * halo)) + bulb * power * (shade * 1.7 + 0.12 * halo);

    // Linen curtain, recessed reveal and oak sill.
    vec3 front = light + bulb * power * 0.52;
    if (!shop) {
        vec2 cloth = p + ray * 0.19;
        float hem = 0.5 * size.x - abs(cloth.x);
        float fold = sin(hem * 63.0 + 0.84 * cloth.y);
        float drop = 0.075 + 0.18 * fract(seed * 4.7) + 0.048 * abs(cloth.y - 1.10);
        vec3 curtain = mix(linen, wood, 0.5 * fract(seed * 13.0)) * (0.76 + 0.20 * fold);
        result = mix(result, front * curtain, 0.91 * edgeInk(hem - drop));
    }
    vec2 reveal = size * 0.5 - abs(opening + ray * 0.125);
    vec3 trim = uv.y < 0.5 && reveal.y < reveal.x ? oak : linen * 0.47;
    result = mix(result, front * trim, edgeInk(min(reveal.x, reveal.y) - 0.028));
    vec2 edge = min(uv, 1.0 - uv) * size;
    return result * (0.46 + 0.54 * smoothstep(0.0, 0.085, min(edge.x, edge.y)));
}
