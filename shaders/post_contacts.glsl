// Compute the depth differences of adjacent taps while their independent reads are in flight.
float traceThree(vec3 origin, vec3 direction, vec3 t, float shadow, bool interior) {
    vec3 travel = 0.55 * t * (0.35 + 0.65 * t);
    vec3 d = -(origin.z + direction.z * travel);
    vec2 scale = focalScale();
    vec3 divisor = interior ? d : max(d, nearDistance());
    vec3 x = ((origin.x + direction.x * travel) * scale.x / divisor - cameraProjection[2].x) * 0.5 + 0.5;
    vec3 y = ((origin.y + direction.y * travel) * scale.y / divisor - cameraProjection[2].y) * 0.5 + 0.5;
    vec3 behind = d - vec3(depthAt(vec2(x.x, y.x)), depthAt(vec2(x.y, y.y)), depthAt(vec2(x.z, y.z)));
    // None of these taps can contribute below the lower edge of smoothstep.
    if (max(behind.x, max(behind.y, behind.z)) <= 0.003) return shadow;
    vec3 thickness = 0.07 + 0.18 * travel;
    vec3 hit = smoothstep(0.003, 0.018, behind) * (1.0 - smoothstep(vec3(0.04), thickness, behind));
    vec3 fade = 1.0 - smoothstep(0.12, 0.55, travel);
    if (!interior) {
        vec3 edge = min(min(x, 1.0 - x), min(y, 1.0 - y));
        fade *= smoothstep(0.0, 0.025, edge) * vec3(greaterThan(d, vec3(nearDistance())));
    }
    vec3 value = hit * fade;
    shadow = max(shadow, value.x);
    shadow = shadow >= 0.99 ? shadow : max(shadow, value.y);
    shadow = shadow >= 0.99 ? shadow : max(shadow, value.z);
    return shadow;
}

// Each trace moves monotonically towards the edge of the frustum. Taps past the edge have zero weight.
float traceContact(vec3 origin, vec3 direction, int steps) {
    // At positive depth, the projected trace stays between the two projected endpoints.
    vec3 last = origin + direction * 0.55;
    vec2 scale = focalScale();
    vec2 a = abs(origin.xy * scale + cameraProjection[2].xy * origin.z);
    vec2 b = abs(last.xy * scale + cameraProjection[2].xy * last.z);
    bool interior = -max(origin.z, last.z) > nearDistance() && max(a.x, a.y) < -0.949 * origin.z
                 && max(b.x, b.y) < -0.949 * last.z;
    float shadow = traceThree(origin, direction, vec3(0.5, 1.5, 2.5) / float(steps), 0.0, interior);
    if (shadow < 0.99) shadow = traceThree(origin, direction, vec3(3.5, 4.5, 5.5) / float(steps), shadow, interior);
    if (steps >= 9 && shadow < 0.99) shadow = traceThree(origin, direction, vec3(6.5, 7.5, 8.5) / float(steps), shadow, interior);
    if (steps == 12 && shadow < 0.99) shadow = traceThree(origin, direction, vec3(9.5, 10.5, 11.5) / 12.0, shadow, interior);
    return shadow;
}

// Recover the actual depth texel even when the picture and the depth map have different sizes.
vec2 contactTexel(vec3 point, vec2 size) {
    vec2 uv = (point.xy * focalScale() / -point.z - cameraProjection[2].xy) * 0.5 + 0.5;
    return floor(renderUV(uv) * size);
}

// Inverse depth is linear across a plane. For ambiguous slopes, mirror the derivative's
// neighbour (forward on even pixels, backward on odd ones) and measure the residual in metres.
float contactGap(vec3 position, vec3 delta, float coord, float limit) {
    float gap = abs(delta.z), depth = -position.z;
    if (gap <= limit || gap > 0.5 * depth) return gap;
    vec3 peer = (int(coord) & 1) == 0 ? position + delta : position - delta;
    vec2 size = vec2(textureSize(depthMap, 0));
    vec2 opposite = 2.0 * contactTexel(position, size) - contactTexel(peer, size);
    if (any(lessThan(opposite, vec2(0.0))) || any(greaterThanEqual(opposite, size))) return gap;
    float other = depthAt(renderUV((opposite + 0.5) / size));
    float residual = abs(depth + peer.z * (2.0 - depth / other));
    return min(gap, residual);
}

// Bias along the receiver normal to avoid tracing the surface we start from.
float contactShadow(vec3 position) {
    vec3 dx = dFdx(position), dy = dFdy(position);
    vec3 normal = normalize(cross(dx, dy));
#ifdef RPC_GPU
    // Screen derivatives increase downwards on SDL GPU and upwards on GL.
    normal = -normal;
#endif
    float facing = dot(normal, lightDirection);
    float depth = -position.z;
    float reach = rayCount > 2 ? 36.0 : 26.0;
    if (depth > reach || facing <= 0.05) return 0.0;
    float pixel = 2.0 * depth / (focalScale().y * float(textureSize(depthMap, 0).y));
    float limit = 0.01 + 4.0 * pixel;
    float gap = max(contactGap(position, dx, gl_FragCoord.x, limit),
                    contactGap(position, dy, gl_FragCoord.y, limit));
    float surface = 1.0 - smoothstep(limit, 0.04 + 8.0 * pixel, gap);
    if (surface == 0.0) return 0.0;
    vec3 origin = position + normal * (0.005 + min(0.0015 * depth, pixel));
    float shadow;
    if (rayCount == 1) {
        shadow = traceContact(origin, lightDirection, 6);
    } else {
        vec3 spread = cross(normal, lightDirection) * 0.055;
        int steps = rayCount > 2 ? 12 : 9;
        shadow = 0.5 * (traceContact(origin, lightDirection - spread, steps)
                      + traceContact(origin, lightDirection + spread, steps));
        if (rayCount > 2) shadow = mix(shadow, traceContact(origin, lightDirection, 12), 0.4);
    }
    return 0.24 * surface * shadow * smoothstep(0.05, 0.35, facing) * (1.0 - smoothstep(reach - 12.0, reach, depth));
}
