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

// One light, or both headlights of a car.
float twinLobe(vec3 ray, Spot spot, vec3 right, vec3 up) {
    return 0.5 * (spotLobe(ray + spot.twin * right, spot, right, up) + spotLobe(ray - spot.twin * right, spot, right, up));
}
