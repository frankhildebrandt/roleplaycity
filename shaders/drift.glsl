// Things so light that the wind carries them: leaves, sheets of paper and motes of pollen. The normal holds how far one
// sinks onto its place, how far it may slide from there and how much the ground rises. The second coordinates hold a
// number that sets it apart and the kind, see Geometry::drop. All of it follows from the clock, so everyone sees the same.
const int LEAF = 1, PAPER = 2, MOTE = 3;
const float LEAN = 0.3; // also in games/linden/scenery/drift/path.lua

struct Flake {
    vec3 point, facing, along;
    float size, cover;
};

// The share of leaves that let go grows with the wind.
float awake(float rank) {
    return smoothstep(rank - 0.06, rank + 0.06, 0.22 + 0.70 * min(breeze(), 1.0));
}

// Leaves and paper slide in hops. The gusts drive them, and where the free ground ends they stay.
vec3 slid(float seconds, float pace, inout float lift) {
    float reach = breeze() * (0.5 + 0.9 * breeze()) * carried(vertexPosition.xz, time, seconds) / pace;
    float way = pace * (reach - sin(6.2832 * reach) / 6.2832), run = vertexNormal.y;
    lift = 0.5 * (1.0 - cos(6.2832 * reach)) * smoothstep(0.0, 0.5, run - way);
    way = min(way, run);
    return vec3(downwind.x * way, vertexNormal.z * way / max(run, 0.01), downwind.y * way);
}

// In the wet a leaf sticks to the ground where it happens to lie. Each one changes over by shrinking away and growing
// back, at its own moment.
Flake leafAt(float n, bool paper) {
    float sink = 0.8 + 0.35 * dice(n), descent = vertexNormal.x / sink, cycle = descent + (paper ? 60.0 : 16.0);
    float age = fract(time / cycle + vertexTexCoord2.x) * cycle, left = max(descent - age, 0.0) * sink;
    float soak = max(weatherHere.y, weatherHere.w), limit = 0.14 + 0.4 * dice(n + 1.7), lift = 0.0;
    bool stuck = soak > limit;
    vec3 way = slid(max(age - descent, 0.0), 0.7 + 0.5 * dice(n + 2.9), lift);
    if (stuck) {
        way = vec3(downwind.x * vertexNormal.y, vertexNormal.z, downwind.y * vertexNormal.y) * dice(n + 2.9);
        left = lift = 0.0;
    }
    float loose = min(left, 1.0), turn = n + 1.1 * left + 2.0 * lift + (stuck ? 0.0 : 0.9 * length(way.xz));
    vec3 ahead = vec3(cos(turn), 0.0, sin(turn));
    float tilt = 0.18 + loose * 1.1 * sin(3.1 * left + n) + 1.4 * lift;
    vec3 facing = normalize(vec3(0.0, 1.0, 0.0) + tilt * ahead);
    vec3 point = vertexPosition - origin + way + vec3(0.0, left + 0.02 + (paper ? 0.16 : 0.09) * lift, 0.0);
    point.xz += loose * 0.24 * vec2(sin(1.6 * age + n), cos(1.2 * age + n)) - downwind * LEAN * left;
    float grown = abs(2.0 * smoothstep(limit - 0.1, limit + 0.1, soak) - 1.0) * (paper ? 1.0 : awake(dice(n + 4.1)));
    if (!stuck) grown *= smoothstep(0.0, 0.7, age) * smoothstep(cycle, cycle - 1.5, age);
    float size = paper ? 0.13 : 0.065 + 0.03 * dice(n + 5.3);
    return Flake(point, facing, normalize(ahead - facing * dot(ahead, facing)), size * grown, 1.0);
}

// A mote floats past at a height of its own and is gone in the rain.
Flake moteAt(float n) {
    float cycle = 8.0 + 5.0 * dice(n), age = fract(time / cycle + vertexTexCoord2.x);
    vec3 point = vertexPosition - origin;
    point.xz += downwind * (vertexNormal.y * age * min(0.4 + breeze(), 1.0));
    point.y += vertexNormal.x + vertexNormal.z * age + 0.10 * sin(6.2832 * age + n);
    vec3 view = eye - origin - point;
    vec3 facing = view / max(length(view), 0.05);
    float dry = 1.0 - smoothstep(0.05, 0.3, max(weatherHere.y, weatherHere.w));
    float fade = smoothstep(0.0, 0.2, age) * smoothstep(1.0, 0.8, age) * smoothstep(0.5, 1.3, length(view));
    return Flake(point, facing, normalize(vec3(facing.z, 0.0, -facing.x)), 0.007 + 0.006 * dice(n + 1.7), dry * fade);
}

// Return the corner of a triangle around the shape. Nothing gets thinner than a pixel, it only gets fainter.
vec3 drift(vec2 corner, out vec3 facing, out float cover) {
    int kind = int(-vertexTexCoord2.y / 100.0 + 0.5);
    float n = 127.1 * vertexTexCoord2.x + dot(vertexPosition.xz, vec2(0.37, 0.71));
    n = mod(n, 61.0);
    Flake flake = kind == MOTE ? moteAt(n) : leafAt(n, kind == PAPER);
    float away = distance(eye - origin, flake.point), reach = kind == MOTE ? 14.0 : 26.0;
    float size = max(flake.size, step(0.001, flake.size) * (kind == MOTE ? 0.0018 : 0.0011) * away);
    cover = flake.cover * smoothstep(reach, 0.7 * reach, away) * min(flake.size / max(size, 0.0001), 1.0);
    if (cover < 0.004) size = 0.0;
    facing = flake.facing;
    vec3 across = cross(facing, flake.along);
    return flake.point + size * (flake.along * corner.x * 1.7320508 + across * (3.0 * corner.y - 1.0));
}
