uniform vec4 blend;
float grain(vec3 p);
float tissue(vec3 p);

// Keep palette order in sync with games/linden/character/cosmetics.lua. Index zero is bare skin.
const vec3 lipColors[15] = vec3[15](
    vec3(0.85, 0.39, 0.46), vec3(0.90, 0.33, 0.24), vec3(0.75, 0.085, 0.13),
    vec3(0.64, 0.12, 0.32), vec3(0.43, 0.065, 0.11), vec3(0.63, 0.29, 0.25), vec3(0.42, 0.13, 0.30),
    vec3(0.769, 0.537, 0.435), vec3(0.949, 0.541, 0.42), vec3(0.941, 0.337, 0.114),
    vec3(0.831, 0.122, 0.557), vec3(0.416, 0.173, 0.612), vec3(0.137, 0.267, 0.71),
    vec3(0.059, 0.129, 0.345), vec3(0.09, 0.075, 0.102)
);
const vec3 shadowColors[15] = vec3[15](
    vec3(0.93, 0.75, 0.51), vec3(0.63, 0.34, 0.16), vec3(0.60, 0.35, 0.49),
    vec3(0.37, 0.16, 0.34), vec3(0.37, 0.49, 0.36), vec3(0.15, 0.23, 0.38), vec3(0.20, 0.18, 0.21),
    vec3(0.953, 0.89, 0.812), vec3(0.851, 0.627, 0.184), vec3(0.941, 0.498, 0.69),
    vec3(0.659, 0.122, 0.173), vec3(0.122, 0.655, 0.659), vec3(0.141, 0.282, 0.769),
    vec3(0.059, 0.478, 0.298), vec3(0.071, 0.059, 0.075)
);
const vec3 cheekColors[3] = vec3[3](
    vec3(1.0, 0.51, 0.28), vec3(0.93, 0.29, 0.40), vec3(0.81, 0.20, 0.11)
);

// Preserve the painted strands and the original transparency of uncoated lashes.
vec3 lashColor(float alpha, out float opacity) {
    if (detail.w == 0.0) {
        opacity = alpha * 0.58;
        return vec3(0.105, 0.063, 0.051);
    }
    bool upper = uv.y < (rest.x < 0.0 ? 0.64 : 0.40);
    float coat = detail.w == 1.0 ? 1.06 : (detail.w == 2.0 ? 1.43 : 1.13);
    opacity = min(0.91, alpha * (upper ? coat : 0.71));
    return detail.w == 1.0 ? vec3(0.059, 0.034, 0.026) : vec3(0.045, 0.032, 0.033);
}

// The wetness map also covers the inner mouth. Trace the bow and taper the color at the corners.
float lipMask(vec2 p) {
    float bow = 2.5 * (1.0 - smoothstep(0.0, 5.8, p.x));
    float upper = 894.8 + bow + 0.0235 * p.x * p.x;
    float lower = 924.1 - 0.026 * p.x * p.x;
    float edge = min(p.y - upper, lower - p.y);
    return smoothstep(-1.4, 1.8, edge) * (0.85 + 0.15 * secondary.y);
}

// Compensate for stretching at the center of the lid as it closes. Keep the wing at the corner.
float linerMask(float x, float lid, int liner) {
    float wing = liner == 3 ? 8.0 * smoothstep(42.0, 53.0, x) : 0.0;
    float outer = liner == 3 ? 53.0 : 46.0;
    float side = smoothstep(22.0, 29.0, x) * (1.0 - smoothstep(outer - 4.0, outer, x));
    float width = liner == 1 ? 1.0 : 1.45;
    float stretch = 1.0 + 2.6 * blend.x * (1.0 - smoothstep(39.0, 45.0, x));
    float offset = lid - wing;
    float distanceToLine = abs(max(offset, offset * stretch) - 0.3);
    return side * (1.0 - smoothstep(width - 0.55, width + 0.55, distanceToLine));
}

// Both rigs share the same upper lid arc in the face atlas, including closed-eye targets.
vec3 eyeMakeup(vec3 base, vec2 p, int shadowIndex, int liner, float value) {
    float x = p.x - 34.6;
    float lid = 834.25 + 0.024 * x * x - p.y;
    if (shadowIndex > 0) {
        float side = smoothstep(18.5, 28.0, p.x) * (1.0 - smoothstep(41.0, 54.0, p.x));
        float shade = smoothstep(-3.2, 0.0, lid) * (1.0 - smoothstep(1.0, 12.0, lid));
        base = mix(base, shadowColors[shadowIndex - 1] * value, 0.73 * side * shade);
    }
    if (liner > 0) {
        vec3 ink = liner == 1 ? vec3(0.22, 0.10, 0.065) : vec3(0.042, 0.028, 0.035);
        base = mix(base, ink * value, 0.93 * linerMask(p.x, lid, liner));
    }
    return base;
}

// Smoky eyes surround the whole lid and darken towards the lashes. Smudged ones also reach below the eye.
vec3 smokyEyes(vec3 base, vec2 p, int shadowIndex, int style, float value) {
    vec2 eye = p - vec2(34.6, 839.5);
    eye.y += 0.10 * eye.x;
    float reach = eye.y < 0.0 ? 13.0 : (style == 3 ? 15.0 : 9.5);
    float rim = length(eye / vec2(19.5, reach)) + 0.10 * tissue(vec3(p * 0.21, 3.0));
    vec3 pigment = shadowIndex > 0 ? shadowColors[shadowIndex - 1] : vec3(0.075, 0.062, 0.075);
    vec3 kohl = min(pigment, vec3(0.10, 0.085, 0.10));
    base = mix(base, pigment * value, 0.86 * (1.0 - smoothstep(0.52, 1.02, rim)));
    return mix(base, kohl * value, 0.80 * (1.0 - smoothstep(0.40, 0.78, rim)));
}

// Tears carry the mascara down the cheek. Both sides differ in length and position.
vec3 mascaraTears(vec3 base, vec2 p, float side, float value) {
    float ink = 0.0;
    for (int i = 0; i < 3; i++) {
        vec3 seed = vec3(float(i), side, 7.0);
        float start = 27.0 + 6.2 * float(i) + 4.2 * (grain(seed) - 0.5);
        float fall = 13.0 + 36.0 * grain(seed + vec3(0.0, 0.0, 1.0));
        float t = (p.y - 843.0) / fall;
        if (t < 0.0 || t > 1.0) continue;
        float path = start + 1.8 * t + 0.55 * sin(p.y * 0.17 + float(i) * 2.1 + side);
        float width = mix(2.0, 0.75, smoothstep(0.0, 0.7, t));
        float line = 1.0 - smoothstep(0.15 * width, 1.4 * width, abs(p.x - path));
        ink = max(ink, line * (1.0 - smoothstep(0.55, 1.0, t)) * (0.72 + 0.5 * tissue(vec3(p * 0.33, 11.0))));
    }
    return mix(base, vec3(0.060, 0.050, 0.062) * value, 0.84 * clamp(ink, 0.0, 1.0));
}

// The MakeHuman face is sideways in UV0. Mirror across the nose and work in thousandths of the atlas.
vec3 cosmetics(vec3 base) {
    vec2 p = vec2(abs(uv.y - 0.516832), uv.x) * 1000.0;
    if (p.y < 820.0 || p.y > 926.0 || p.x > 90.0) return base;
    int fields = int(detail.w) >> 6;
    int later = fields >> 10;
    int lip = (fields & 7) + 8 * (later & 1);
    int shadowIndex = ((fields >> 3) & 7) + 4 * (later & 2);
    int style = ((later >> 2) & 3) + 1;
    int blush = (fields >> 6) & 3;
    float value = 0.36 + 1.06 * dot(base, vec3(0.35, 0.54, 0.11));
    if (style > 1 && p.y < 856.0) base = smokyEyes(base, p, shadowIndex, style, value);
    if (style == 4) base = mascaraTears(base, p, uv.y < 0.516832 ? 0.0 : 1.0, value);
    if (p.y < 846.0) return eyeMakeup(base, p, style > 1 ? 0 : shadowIndex, (fields >> 8) & 3, value);
    if (blush > 0 && p.y < 891.0) {
        vec2 cheek = p - vec2(49.0, 868.0);
        cheek.y += 0.31 * cheek.x;
        float falloff = 1.0 - smoothstep(0.0, 1.0, length(cheek / vec2(40.0, 21.0)));
        base = mix(base, cheekColors[blush - 1] * value, 0.22 * tint.b * falloff);
    }
    if (lip > 0 && p.y > 892.0) base = mix(base, lipColors[lip - 1] * value, 0.82 * lipMask(p));
    return base;
}
