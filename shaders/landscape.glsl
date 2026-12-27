// Stable world-space texture detail. The geometry stores distance and station, not an image per tile.
float grain(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float variation(vec2 p) {
    vec2 k = floor(p);
    vec2 a = fract(p);
    a = a * a * (3.0 - 2.0 * a);
    return mix(mix(grain(k), grain(k + vec2(1,0)), a.x),
               mix(grain(k + vec2(0,1)), grain(k + 1.0), a.x), a.y);
}

vec3 foliage(vec3 color, float distanceToEye) {
    vec2 p = position.xz + position.y * vec2(0.61, 0.89);
    float clump = variation(p * 2.1) - 0.5;
    float leaf = variation(p * 11.5) - 0.5;
    return color * (1.0 + (0.38 * clump + 0.31 * leaf) * (1.0 - smoothstep(25.0, 80.0, distanceToEye)));
}

float stripe(float from, float halfWidth, float pixel) {
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(from));
}

vec3 landscape(vec3 color, float distanceToEye) {
    vec2 p = position.xz;
    float near = 1.0 - smoothstep(26.0, 90.0, distanceToEye);
    float broad = (variation(p * 0.12) - 0.5) * 0.14;
    float speckle = (grain(floor(p * 35.0)) - 0.5) * near;
    float fine = (variation(p * 2.8) - 0.5) * near;
    vec3 base = color * (1.0 + broad + 0.18 * fine + 0.115 * speckle);
    float pixel = clamp(0.65 * length(fwidth(p)), 0.008, 1.4);
    if (color.r > 0.69 && color.g > 0.62 && color.b > 0.64) {
        vec2 slabs = p * vec2(1.0, 1.6);
        slabs.x += floor(slabs.y) * 0.5;
        vec2 edge = abs(fract(slabs) - 0.5);
        float line = smoothstep(0.485 - pixel, 0.488 + pixel, max(edge.x, edge.y));
        base = color * (0.99 + broad * 0.42 + 0.065 * (grain(floor(slabs)) - 0.5) * near);
        base -= near * (0.078 * line + 0.036 * speckle);
    } else if (color.r > color.g && color.b < 0.5) {
        float rows = sin(dot(p, vec2(3.43, -0.65)));
        base += vec3(0.049, 0.038, 0.012) * rows * (1.0 - smoothstep(40.0, 115.0, distanceToEye));
    }
    float verge = uv.x;
    if (verge > 2.4) return base;
    float style = secondary.y;
    float track = abs(uv.y);
    float station = secondary.x;
    float paving = 1.0 - smoothstep(-pixel, pixel, verge);
    float shoulder = 1.0 - smoothstep(0.42, 1.35, verge + fine * 0.38 + speckle * 0.21);
    vec3 dirt = vec3(0.61, 0.53, 0.39) * (1.0 + 0.25 * fine + 0.17 * speckle + broad);
    float road = smoothstep(-1.85, -1.23, style);
    bool city = style < -0.5;
    float wheel = smoothstep(0.12, 0.38, abs(abs(track - 1.95) - 0.74));
    vec3 asphalt = vec3(0.329, 0.355, 0.37) + 0.012 * wheel + 0.024 * fine + 0.069 * speckle + broad * 0.32;
    if (city) {
        shoulder = 1.0 - smoothstep(0.12 - pixel, 0.12 + pixel, verge);
        dirt = vec3(0.81, 0.79, 0.71);
    }
    float line = stripe(verge + 0.32, 0.071, pixel);
    float dash = stripe(mod(station + 0.2, 8.0) - 4.0, 1.65, min(pixel, 0.42));
    float interior = smoothstep(1.68, 3.04, -verge);
    float seam = fwidth(station) / max(0.01, length(fwidth(p)));
    float centre = stripe(track, 0.081, pixel) * dash * interior * (1.0 - smoothstep(2.0, 5.0, seam));
    float paint = max(centre, line * (city ? 0.22 : 0.88));
    paint *= 1.0 - smoothstep(0.085, 0.39, pixel);
    asphalt = mix(asphalt, vec3(0.91, 0.90, 0.81) + speckle * 0.07, 0.94 * paint);
    return mix(mix(base, dirt, shoulder * mix(0.86, 1.0, road)), asphalt, paving * road);
}
