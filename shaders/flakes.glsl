// The outline of a leaf, a sheet of paper or a mote inside its triangle.
float flakeShape(int kind, vec2 p) {
    float edge = kind == 1 ? 0.44 * (1.0 - p.x * p.x) - abs(p.y)
               : kind == 2 ? min(0.80 - abs(p.x), 0.58 - abs(p.y)) : 1.0 - length(p);
    return kind == 3 ? smoothstep(0.0, 0.8, edge) : clamp(edge / max(fwidth(edge), 0.001) + 0.5, 0.0, 1.0);
}

// The sun shines through thin things. Motes are hard to see until they float in front of the light.
vec4 flakeColor() {
    int kind = int(-secondary.y / 100.0 + 0.5);
    vec2 p = vec2(1.7320508 * uv.x, 3.0 * uv.y - 1.0);
    float cover = secondary.x * flakeShape(kind, p);
    if (cover < 0.004) discard;
    float dist = length(offset), visible = sunlight(vec3(0, 1, 0));
    vec3 v = -offset / dist, n = normalize(normal), base = linear(tint.rgb);
    if (kind == 3) {
        float glow = pow(max(dot(-v, sun), 0.0), 6.0);
        cover *= 0.15 + 0.85 * glow * visible;
        base *= 0.35 * domeLight + sunLight * visible * (0.3 + 4.0 * glow);
    } else {
        float facing = abs(dot(n, sun));
        vec3 lamps = lampLight(base, vec3(0, 1, 0), v, vec3(0.0), 0.0, 0.0);
        base = base * (0.85 * domeLight + sunLight * visible * (0.25 + 0.75 * facing)) + lamps;
        if (kind == 1) base *= 1.0 - 0.3 * smoothstep(0.09, 0.03, abs(p.y));
        base *= 1.0 - 0.35 * weather.w;
    }
    return developed(display(mix(base, airColor(-v), hazeAt(dist))), cover, airLight);
}
