#include "room_lamp.glsl"
#include "room_sets.glsl"

// By day the light falls in through the pane, so the floor and walls beside it are bright and the depth of the room is dark.
float daylightAt(float t) {
    return 0.16 + 1.25 / (1.0 + 3.2 * t * t);
}

// The ceiling, floor and side walls clip the furniture at oblique viewing angles. The last value is the daylight there.
vec4 roomBody(vec2 p, vec2 ray, vec2 size, float high, float seed, vec3 wood, int style, bool shop) {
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
        } else if (style == bare) {
            wall = linen * 0.9;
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
        else if (style != 0 && style != club && style != stairwell && style != bare) wall = printFrame(vec2(t - 0.87, q.y - 1.63), wall);
    } else if (ray.y > 0.0) {
        wall = linen * (0.50 + 0.20 * smoothstep(0.0, 0.6, depth - t));
    } else {
        wall = oak * (0.49 + 0.18 * fract(q.x * 4.6)) * (0.48 + 0.52 * smoothstep(0.0, 0.17, abs(t - 0.94)));
    }
    if (t > 0.94 && style != bare) {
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
    return vec4(wall * (1.0 - 0.20 * smoothstep(0.26, 0.85, abs(q.x - 0.15 * q.y))), daylightAt(t));
}

// What the number of a room decides, and where the view through its pane goes. Lengths are metres.
struct Room {
    float seed, sill, high;
    int style;
    bool assigned, shop, bedside, strip;
    vec2 ray, opening;
    vec3 wood;
};

Room roomBehind(Pane pane, vec3 n, vec3 v) {
    Room room;
    float key = round(secondary.x / max(secondary.y, 0.000001)), seed = grain(vec2(key, 63.4));
    room.seed = seed;
    room.style = roomStyle();
    room.assigned = room.style >= 0;
    room.shop = !room.assigned && pane.size.y > 2.30 && pane.size.x > 1.47;
    float reverse = fract(seed * 11.37) > 0.5 ? -1.0 : 1.0;
    vec3 side = vec3(n.z, 0.0, -n.x) * reverse;
    room.ray = -vec2(dot(side, v), v.y) / max(dot(n, v), 0.12);
    room.opening = (pane.at - 0.5 * pane.size) * vec2(reverse, 1.0);
    room.sill = max(0.23, 1.48 - pane.size.y * 0.49);
    room.high = max(2.82, room.sill + pane.size.y + 0.27);
    room.wood = mix(vec3(0.11, 0.34, 0.32), vec3(0.22, 0.33, 0.45), fract(seed * 9.24));
    if (room.shop || room.assigned) room.wood = mix(room.wood, rust, fract(seed * 23.7) * 0.74);
    if (!room.assigned) room.style = room.shop ? (seed < 0.38 ? 1 : 3) : int(key) & 3;
    if (room.style == suite) room.wood = vec3(0.42, 0.12, 0.11);
    room.bedside = room.style == suite || room.style == bedroom;
    room.strip = room.assigned && (room.style == 3 || room.style == boardroom || room.style == workshop || room.style == warehouse);
    return room;
}

// Daylight on whatever stands behind the pane.
vec3 roomDaylight(vec3 n, float sky, float visible) {
    return 0.98 * domeLight * (0.6 + 0.4 * sky) + 0.13 * sunLight * visible * max(0.0, dot(n, sun));
}

vec3 roomBulb(Room room, bool lit, float night) {
    if (room.assigned) night = 1.0 - smoothstep(-0.15, 0.03 + 0.18 * room.seed, skySun.y);
    return bulbOf(room.seed, room.style, room.assigned) * night * (lit ? bulbPower(room.seed) : (room.shop ? 0.21 : 0.0));
}

vec3 interior(Room room, Pane pane, vec3 light, vec3 bulb) {
    pen = clamp(1.6 * max(pane.pixel.x, pane.pixel.y), 0.005, 0.065);
    vec2 p = room.opening + vec2(0.0, room.sill + pane.size.y * 0.5);
    vec4 body = roomBody(p, room.ray, pane.size, room.high, room.seed, room.wood, room.style, room.shop);
    vec3 wall = body.rgb;

    // Shop displays already have their own pendant in front of the glass.
    float hanging = 1.98 + 0.29 * fract(room.seed * 7.7);
    vec2 lamp = p + room.ray * 0.61 - vec2(0.46, hanging);
    float shade = 0.0;
    if (room.shop) {
        lamp.x = mod(lamp.x + 1.06, 2.12) - 1.06;
    } else if (room.bedside) {
        lamp = p + room.ray * 0.94;
        lamp.x = (room.style == suite ? abs(lamp.x) : lamp.x) - 0.53;
        lamp.y -= 1.56;
        wall = mix(wall, oak, panel(lamp, 0.0, -0.17, 0.044, 0.24));
        shade = panel(lamp, 0.0, 0.0, 0.29 - 0.42 * lamp.y, 0.23);
        wall = mix(wall, linen, shade);
    } else if (room.strip) {
        lamp = p + room.ray * 0.71 - vec2(0.0, room.high - 0.54);
        shade = panel(lamp, 0.0, 0.0, 1.39, 0.091);
        wall = mix(wall, ink, panel(vec2(abs(lamp.x), lamp.y), 0.54, 0.27, 0.016, 0.54));
        wall = mix(wall, linen, shade);
    } else {
        shade = edgeInk(max(length(lamp * vec2(0.86, 1.1)) - 0.159, -lamp.y - 0.028));
        float cord = room.high - hanging;
        wall = mix(wall, ink, panel(lamp, 0.0, 0.5 * cord, 0.018, cord));
        wall = mix(wall, linen, shade);
    }
    float halo = 1.0 / (1.0 + 2.8 * dot(lamp, lamp));
    return wall * (light * (room.shop ? 1.0 : body.a) + bulb * (0.54 + 1.08 * halo)) + bulb * (shade * 1.7 + 0.12 * halo);
}

// From farther away only the large shapes of a room remain: a bright ceiling, one piece of furniture and the floor.
vec3 roomFromAfar(Room room, Pane pane, vec3 light, vec3 glowing) {
    pen = max(1.6 * max(pane.pixel.x, pane.pixel.y), 0.05);
    vec2 back = room.opening + vec2(0.0, room.sill + pane.size.y * 0.5) + room.ray * 1.9;
    vec3 wall = mix(linen, room.wood, 0.25 + 0.5 * fract(room.seed * 3.43)) * 0.5;
    wall = mix(wall, room.wood * 0.3, panel(back, 2.0 * room.seed - 1.0, 0.45, 1.9, 0.9));
    wall = mix(wall, oak * 0.4, edgeInk(back.y));
    wall = mix(wall, linen * 0.62, edgeInk(room.high - back.y));
    return light * wall + glowing * mix(vec3(luma(wall)), wall, 0.35);
}

#include "blinds.glsl"

// Curtain, recessed reveal and oak sill. They stay when the room behind them has faded out, only their finest lines
// go once they are thinner than a pixel.
vec3 dressed(Room room, Pane pane, vec3 inside, vec3 front) {
    float coarse = max(pane.pixel.x, pane.pixel.y), fine = 1.0 - smoothstep(0.02, 0.06, coarse);
    pen = max(1.6 * coarse, 0.005);
    inside = curtained(room, pane, inside, front, coarse);
    vec2 reveal = pane.size * 0.5 - abs(room.opening + room.ray * 0.125);
    vec3 trim = room.opening.y < 0.0 && reveal.y < reveal.x ? oak : linen * 0.47;
    inside = mix(inside, front * trim, fine * edgeInk(min(reveal.x, reveal.y) - 0.028));
    vec2 edge = min(pane.at, pane.size - pane.at);
    inside *= mix(1.0, 0.46 + 0.54 * smoothstep(0.0, 0.085, min(edge.x, edge.y)), 1.0 - smoothstep(0.02, 0.05, coarse));
    return mix(inside, 0.5 * front, dustOn(room, pane));
}
