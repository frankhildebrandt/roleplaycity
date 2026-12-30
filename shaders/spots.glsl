#include "spot_lobe.glsl"

// The picture of the lamp looks along the same axes as Spots::clip.
float spotOpen(Spot spot, vec3 ray, vec3 n, vec3 right, vec3 up) {
    float near = 0.3, depth = dot(ray, spot.axis);
    ray += n * (0.012 + 0.004 * depth);
    depth = dot(ray, spot.axis);
    vec2 at = vec2(dot(ray, right), dot(ray, up)) / (depth * spot.slope);
    if (depth < near || max(abs(at.x), abs(at.y)) > 0.995) return 1.0;
    vec2 place = vec2(mod(spot.picture, 2.0), floor(spot.picture / 2.0));
    float compare = spot.range / (spot.range - near) * (1.0 - near / (depth * 0.998 - 0.01));
    return texture(lampShadow, vec4((place + renderUV(at * 0.5 + 0.5)) / 2.0, 6.0, compare));
}

// The share of its light that a cone sends here, given the way to the lamp. Without a shadow it ends at the first wall.
float spotShare(int i, vec3 way, vec3 n) {
    vec3 ray = -way;
    float depth = dot(ray, spots[i].axis), aside = dot(ray.xz, spots[i].right);
    if (depth <= 0.02 || abs(aside) > depth * spots[i].slope + spots[i].twin) return 0.0;
    Spot spot = spots[i];
    vec3 right = vec3(spot.right.x, 0.0, spot.right.y), up = cross(right, spot.axis);
    if (dot(ray, up) > depth * (min(spot.lift, spot.slope) + 0.06)) return 0.0;
    float light = max(twinLobe(ray, spot, right, up) - 0.002, 0.0);
    if (light == 0.0) return 0.0;
    float open = spot.shade > 0.0 ? spotOpen(spot, ray, n, right, up) : 1.0;
    float walled = 1.0 - smoothstep(spot.stop + 0.3, spot.stop + 0.6, depth);
    return light * mix(walled, open, spot.shade);
}

// The way from the middle to the lamp on the right, zero for a single one.
vec3 spotTwin(int i) {
    return spots[i].twin * vec3(spots[i].right.x, 0.0, spots[i].right.y);
}
