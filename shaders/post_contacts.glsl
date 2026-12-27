// March a view-space ray toward the key light. Only the visible surface has known depth.
float traceContact(vec3 origin, vec3 direction, int steps) {
    float shadow = 0.0;
    for (int i = 1; i <= steps; ++i) {
        float u = (float(i) - 0.5) / float(steps);
        float travel = 0.55 * u * (0.35 + 0.65 * u);
        vec3 point = origin + direction * travel;
        if (point.z >= -nearDistance()) break;
        vec2 uv = (point.xy * focalScale() / -point.z - cameraProjection[2].xy) * 0.5 + 0.5;
        vec2 border = min(uv, 1.0 - uv);
        float edge = min(border.x, border.y);
        if (edge <= 0.0) break;
        float behind = -point.z - depthAt(uv);
        float thickness = 0.07 + 0.18 * travel;
        if (behind <= 0.003 || behind >= thickness) continue;
        float hit = smoothstep(0.003, 0.025, behind) * (1.0 - smoothstep(0.04, thickness, behind));
        float fade = smoothstep(0.0, 0.025, edge) * (1.0 - smoothstep(0.12, 0.55, travel));
        shadow = max(shadow, hit * fade);
        if (shadow >= 0.99) break;
    }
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
