// FXAA for single-sample rendering. Leave low-contrast detail alone.
vec3 smoothEdge(vec2 uv, vec2 pixel, vec3 center) {
    float nw = luma(colorAt(uv + vec2(-pixel.x, pixel.y)));
    float ne = luma(colorAt(uv + pixel));
    float sw = luma(colorAt(uv - pixel));
    float se = luma(colorAt(uv + vec2(pixel.x, -pixel.y)));
    float low = min(luma(center), min(min(nw, ne), min(sw, se)));
    float high = max(luma(center), max(max(nw, ne), max(sw, se)));
    if (high - low < max(0.045, high * 0.15)) return center;
    vec2 edge = vec2(nw + ne - sw - se, sw + nw - se - ne);
    float bias = max(0.008, (nw + ne + sw + se) * 0.03125);
    edge = pixel * clamp(edge / (min(abs(edge.x), abs(edge.y)) + bias), -6.0, 6.0);
    vec3 inner = 0.5 * (colorAt(uv - edge / 6.0) + colorAt(uv + edge / 6.0));
    vec3 outer = 0.5 * inner + 0.25 * (colorAt(uv - edge * 0.5) + colorAt(uv + edge * 0.5));
    return luma(outer) < low || luma(outer) > high ? inner : outer;
}

// Give back the detail that an average of many frames loses. The neighbours bound it, so no bright rims appear.
vec3 crisp(vec2 uv, vec2 pixel, vec3 center) {
    vec3 n = colorAt(uv + vec2(0.0, pixel.y)), s = colorAt(uv - vec2(0.0, pixel.y));
    vec3 e = colorAt(uv + vec2(pixel.x, 0.0)), w = colorAt(uv - vec2(pixel.x, 0.0));
    vec3 low = min(center, min(min(n, s), min(e, w))), high = max(center, max(max(n, s), max(e, w)));
    return clamp(center + 0.25 * (4.0 * center - n - s - e - w), low, high);
}

// Reproject the current surface into the previous camera. Bound the shutter trail in pixels.
vec2 motionPixels(vec2 uv, vec3 position, vec2 size) {
    if (lens.x <= 0.0) return vec2(0.0);
    vec4 old = previousClip * vec4(position, 1.0);
    if (old.w < nearDistance()) return vec2(0.0);
    vec2 velocity = (old.xy / old.w * 0.5 + 0.5 - uv) * size * lens.x;
    float limit = min(20.0, size.y * 0.015);
    return velocity * min(1.0, limit / max(length(velocity), 0.001));
}

// Bright lamps keep their strength in a blur of light. Display values would wash them out.
vec3 blurTap(vec2 uv) {
    vec3 color = colorAt(uv);
    return lightBlur ? undisplay(color) : color;
}

// Test the visible silhouette, independent of the focus ray, camera distance and pose.
bool onSubject(vec2 uv, float alpha) {
#ifdef RPC_GPU
    vec4 sampleValue = textureLod(subjectMap, renderUV(uv), 0.0);
    return (antialias == 2 ? sampleValue.b : sampleValue.r) > 0.5;
#else
    return alpha < 0.5;
#endif
}

// Share the colour and depth taps between the shutter and a small disc of confusion.
vec3 lensColor(vec2 uv, vec3 position, vec2 size) {
    vec4 source = textureLod(texture0, renderUV(uv), 0.0);
    vec3 center = source.rgb;
    vec2 motion = motionPixels(uv, position, size);
    float depth = -position.z;
    // At the trace limit focus approaches infinity. A distant coast should stay as sharp as the horizon.
    float focus = max(lens.z, nearDistance());
    float power = (1.0 - smoothstep(24.0, 32.0, focus)) / focus;
    float defocus = smoothstep(0.08, 0.95, min(focus, 6.0) * abs(power - 1.0 / depth));
    float radius = lens.y * min(5.0, size.y * 0.004) * defocus;
    if (radius >= 0.35 && onSubject(uv, source.a)) radius = 0.0;
    if (radius < 0.35 && dot(motion, motion) < 0.49)
        return antialias == 0 ? center : antialias == 1 ? smoothEdge(uv, 1.0 / size, center) : crisp(uv, 1.0 / size, center);

    const vec2 disc[6] = vec2[6](vec2(0.21, 0.42), vec2(-0.91, 0.32), vec2(0.63, -0.25),
                                vec2(-0.25, -0.81), vec2(0.32, -0.54), vec2(0.76, 0.53));
    int taps = max(lens.x, lens.y) > 0.95 ? 6 : 4;
    vec3 sum = blurTap(uv);
    float weight = 1.0;
    for (int i = 0; i < taps; ++i) {
        vec2 offset = (radius * disc[i] + motion * (float(i) + 1.0) / float(2 * taps)) / size;
        for (int side = -1; side <= 1; side += 2) {
            vec2 tap = uv + float(side) * offset;
            float gap = abs(depthAt(tap) - depth) / depth;
            float w = 1.0 - smoothstep(0.035, 0.14, gap);
            sum += w * blurTap(tap);
            weight += w;
        }
    }
    return lightBlur ? display(sum / weight) : sum / weight;
}
