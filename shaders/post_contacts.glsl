// Compute the depth differences of adjacent taps while their independent reads are in flight.
float traceThree(vec3 origin, vec3 direction, vec3 t, float shadow) {
    vec3 travel = 0.55 * t * (0.35 + 0.65 * t);
    vec3 d = -(origin.z + direction.z * travel);
    vec2 scale = focalScale();
    vec3 divisor = max(d, nearDistance());
    vec3 x = ((origin.x + direction.x * travel) * scale.x / divisor - cameraProjection[2].x) * 0.5 + 0.5;
    vec3 y = ((origin.y + direction.y * travel) * scale.y / divisor - cameraProjection[2].y) * 0.5 + 0.5;
    vec3 behind = d - vec3(depthAt(vec2(x.x, y.x)), depthAt(vec2(x.y, y.y)), depthAt(vec2(x.z, y.z)));
    vec3 edge = min(min(x, 1.0 - x), min(y, 1.0 - y));
    vec3 thickness = 0.07 + 0.18 * travel;
    vec3 hit = smoothstep(0.003, 0.025, behind) * (1.0 - smoothstep(vec3(0.04), thickness, behind));
    vec3 fade = smoothstep(0.0, 0.025, edge) * (1.0 - smoothstep(0.12, 0.55, travel));
    vec3 value = hit * fade * vec3(greaterThan(d, vec3(nearDistance())));
    shadow = max(shadow, value.x);
    shadow = shadow >= 0.99 ? shadow : max(shadow, value.y);
    shadow = shadow >= 0.99 ? shadow : max(shadow, value.z);
    return shadow;
}

// Each trace moves monotonically towards the edge of the frustum. Taps past the edge have zero weight.
float traceContact(vec3 origin, vec3 direction, int steps) {
    float shadow = traceThree(origin, direction, vec3(0.5, 1.5, 2.5) / float(steps), 0.0);
    if (shadow < 0.99) shadow = traceThree(origin, direction, vec3(3.5, 4.5, 5.5) / float(steps), shadow);
    if (steps == 9 && shadow < 0.99) shadow = traceThree(origin, direction, vec3(6.5, 7.5, 8.5) / 9.0, shadow);
    return shadow;
}

// Screen derivatives increase downwards on SDL GPU and upwards on GL.
vec3 contactNormal(vec3 position) {
    vec3 normal = normalize(cross(dFdx(position), dFdy(position)));
#ifdef RPC_GPU
    normal = -normal;
#endif
    return normal;
}

// Bias along the receiver normal to avoid tracing the surface we start from.
float contactShadow(vec3 position) {
    vec3 normal = contactNormal(position);
    float facing = dot(normal, lightDirection);
    float depth = -position.z;
    if (depth > 26.0 || facing <= 0.05) return 0.0;
    vec3 origin = position + normal * (0.007 + 0.0015 * depth);
    float shadow;
    if (rayCount == 1) {
        shadow = traceContact(origin, lightDirection, 6);
    } else {
        vec3 spread = cross(normal, lightDirection) * 0.055;
        shadow = 0.5 * (traceContact(origin, lightDirection - spread, 9)
                      + traceContact(origin, lightDirection + spread, 9));
    }
    return 0.24 * shadow * smoothstep(0.05, 0.35, facing) * (1.0 - smoothstep(14.0, 26.0, depth));
}
