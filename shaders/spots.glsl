// Lamps that shine one way. The dipped light of a car ends at a line that climbs toward its own side of the road.
float spotLobe(vec3 ray, Spot spot, vec3 right, vec3 up) {
    float depth = dot(ray, spot.axis);
    if (depth <= 0.02) return 0.0;
    vec2 at = vec2(dot(ray, right), dot(ray, up)) / depth;
    float aside = abs(at.x) / spot.slope;
    if (spot.lift > spot.slope) {
        float away = length(at) / spot.slope;
        return exp(-2.0 * away * away) * (1.0 - smoothstep(0.7, 1.0, away));
    }
    float below = spot.lift + 0.22 * clamp(at.x, 0.0, 0.24) - at.y;
    // Most of the light goes far. The eye gets used to the bright patch right before the car.
    float beam = exp(-11.0 * max(below, 0.0) - 2.2 * aside * aside) * depth / (depth + 10.0);
    return smoothstep(-0.004, 0.014, below) * beam * (1.0 - smoothstep(0.75, 1.0, aside));
}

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
    float light = 0.5 * (spotLobe(ray + spot.twin * right, spot, right, up) + spotLobe(ray - spot.twin * right, spot, right, up));
    light = max(light - 0.002, 0.0);
    if (light == 0.0) return 0.0;
    float open = spot.shade > 0.0 ? spotOpen(spot, ray, n, right, up) : 1.0;
    float walled = 1.0 - smoothstep(spot.stop + 0.3, spot.stop + 0.6, depth);
    return light * mix(walled, open, spot.shade);
}
