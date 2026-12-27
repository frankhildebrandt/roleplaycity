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

const vec3 mist = vec3(0.77, 0.853, 0.88);
vec3 skyColor(vec3 ray) {
    float blue = pow(clamp(ray.y, 0.0, 1.0), 0.58);
    vec3 sky = mix(mist, vec3(0.28, 0.563, 0.795), min(blue * 1.52, 1.0));
    float light = max(0.0, dot(ray, sun));
    sky += vec3(0.26, 0.19, 0.095) * pow(light, 9.0);
    if (ray.y > 0.019) {
        vec2 p = ray.xz * (1.6 / (ray.y + 0.094));
        p += vec2(time * 0.003, time * 0.0016);
        float cloud = variation(p) * 0.55 + variation(p * 2.5) * 0.26 +
                      variation(p * 5.2) * 0.13 + variation(p * 12.0) * 0.06;
        float cover = smoothstep(0.517, 0.78, cloud) * smoothstep(0.02, 0.16, ray.y);
        vec3 vapor = mix(vec3(0.77, 0.83, 0.87), vec3(1.0, 0.982, 0.94), smoothstep(0.38, 0.66, cloud));
        sky = mix(sky, vapor, cover);
        sky += vec3(1.0, 0.90, 0.71) * (0.5 * pow(light, 150.0) + smoothstep(0.9995, 0.9999, light));
    }
    return sky;
}

vec3 seaColor(vec3 ray, float dist) {
    vec2 p = position.xz;
    float soft = 1.0 - smoothstep(80.0, 420.0, dist);
    float a = sin(p.y * 1.5 + time * 0.57 + 1.4 * sin(p.x * 0.67));
    float b = sin(p.y * 5.8 - p.x * 2.9 + time * 1.86 + a + sin(p.x * 1.84 - time));
    float ripple = a * 0.46 + b * 0.54;
    float facing = pow(1.0 - abs(ray.y), 4.0);
    vec3 water = mix(vec3(0.095, 0.47, 0.475), vec3(0.22, 0.47, 0.60), smoothstep(0.0, 100.0, dist));
    water = mix(water, mist, 0.27 * facing);
    float cap = smoothstep(0.80, 1.0, ripple) * (0.23 + 0.16 * sin(p.x + time));
    return water + soft * (ripple * vec3(0.044, 0.064, 0.064) + cap);
}
