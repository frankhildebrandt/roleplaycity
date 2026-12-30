uniform vec4 blend;
float grain(vec3 p);

// Keep palette order in sync with games/linden/character/cosmetics.lua. Index zero is bare skin.
const vec3 lipColors[7] = vec3[7](
    vec3(0.85, 0.39, 0.46), vec3(0.90, 0.33, 0.24), vec3(0.75, 0.085, 0.13),
    vec3(0.64, 0.12, 0.32), vec3(0.43, 0.065, 0.11), vec3(0.63, 0.29, 0.25), vec3(0.42, 0.13, 0.30)
);
const vec3 shadowColors[7] = vec3[7](
    vec3(0.93, 0.75, 0.51), vec3(0.63, 0.34, 0.16), vec3(0.60, 0.35, 0.49),
    vec3(0.37, 0.16, 0.34), vec3(0.37, 0.49, 0.36), vec3(0.15, 0.23, 0.38), vec3(0.20, 0.18, 0.21)
);
const vec3 cheekColors[3] = vec3[3](
    vec3(1.0, 0.51, 0.28), vec3(0.93, 0.29, 0.40), vec3(0.81, 0.20, 0.11)
);

// Preserve the painted strands and the original transparency of uncoated lashes.
vec3 lashColor(float alpha, out float opacity) {
    // Bold make-up adds four. Its mascara leaves no gaps in the hairs.
    bool bold = detail.w > 3.5;
    float mascara = bold ? detail.w - 4.0 : detail.w;
    if (bold) alpha = smoothstep(0.05, 0.60, alpha);
    if (mascara == 0.0 && !bold) {
        opacity = alpha * 0.58;
        return vec3(0.105, 0.063, 0.051);
    }
    bool upper = uv.y < (rest.x < 0.0 ? 0.64 : 0.40);
    float coat = mascara == 1.0 ? 1.06 : (mascara == 2.0 ? 1.43 : 1.13);
    opacity = min(bold ? 0.97 : 0.91, alpha * (upper ? coat : bold ? 0.95 : 0.71));
    return mascara == 1.0 ? vec3(0.059, 0.034, 0.026) : vec3(0.045, 0.032, 0.033);
}

// The wetness map also covers the inner mouth. Trace the bow and taper the color at the corners.
float lipEdge(vec2 p) {
    float bow = 2.5 * (1.0 - smoothstep(0.0, 5.8, p.x));
    float upper = 894.8 + bow + 0.0235 * p.x * p.x;
    float lower = 924.1 - 0.026 * p.x * p.x;
    return min(p.y - upper, lower - p.y);
}

float lipMask(vec2 p) {
    return smoothstep(-1.4, 1.8, lipEdge(p)) * (0.85 + 0.15 * secondary.y);
}

float lipDepth(vec2 p) {
    return smoothstep(0.5, 6.0, lipEdge(p));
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

// Bold make-up draws the chosen brow as a filled shape in place of its loose hairs. Every shape has its own half height, arch and fall of the tail.
const vec3 browShapes[5] = vec3[5](
    vec3(3.7, 0.0, 5.0), vec3(3.0, 1.2, 4.2), vec3(2.1, 3.0, 4.4), vec3(4.8, 0.2, 5.6), vec3(4.7, 1.2, 5.0)
);

float browMask(vec2 p, int brow, out float strand) {
    vec3 form = browShapes[brow - 1];
    float along = clamp((p.x - 10.0) / 44.0, 0.0, 1.0);
    float peak = (p.x - 40.0) / (p.x < 40.0 ? 30.0 : 15.0);
    float line = 822.6 - form.y + (p.x < 40.0 ? 3.6 : form.z) * peak * peak;
    // Hairs rise outwards. They roughen the edge and stay visible in the pencil until they are smaller than a pixel.
    float across = 0.9 * p.x + 0.55 * (p.y - line);
    float width = fwidth(across), cell = floor(across);
    strand = mix(grain(vec3(cell, 3.0, 7.0)), grain(vec3(cell + 1.0, 3.0, 7.0)), smoothstep(0.0, 1.0, fract(across))) - 0.5;
    strand *= 1.0 - smoothstep(0.5, 1.5, width);
    float height = (form.x + 0.8 * strand) * (1.0 - 0.74 * smoothstep(0.52, 1.0, along));
    float ends = smoothstep(8.0, 13.0, p.x + 0.35 * (p.y - line)) * (1.0 - smoothstep(52.0, 57.0, p.x));
    return ends * (1.0 - smoothstep(height - 1.0, height + 0.5, abs(p.y - line)));
}

// Both rigs share the same upper lid arc in the face atlas, including closed-eye targets.
vec3 eyeMakeup(vec3 base, vec2 p, int shadowIndex, int liner, bool bold, float value) {
    float x = p.x - 34.6;
    float lid = 834.25 + 0.024 * x * x - p.y;
    if (bold && shadowIndex > 0) {
        // A smoky eye. The lid line drops beyond the corner. A wing leaves it in a straight line towards the temple.
        vec3 smoke = 0.28 * shadowColors[shadowIndex - 1] * value;
        float past = max(0.0, p.x - 43.0);
        float rise = 834.25 + 0.024 * pow(min(x, 8.4), 2.0) - 0.26 * past - p.y;
        float reach = mix(7.0, 13.0, smoothstep(24.0, 43.0, p.x)) - 0.66 * past;
        float end = liner == 3 ? 62.0 : 53.0;
        float side = smoothstep(17.0, 27.0, p.x) * (1.0 - smoothstep(end - 6.0, end, p.x));
        float shade = smoothstep(-1.5, 0.8, rise) * (1.0 - smoothstep(0.5 * reach, max(reach, 1.0), rise));
        base = mix(base, smoke, 0.94 * side * shade);
        float below = p.y - 842.0 + 0.010 * x * x;
        float under = smoothstep(17.0, 24.0, p.x) * (1.0 - smoothstep(47.0, 54.0, p.x));
        base = mix(base, smoke, 0.70 * under * step(lid, 0.0) * (1.0 - smoothstep(1.0, 6.5, below)));
    } else if (shadowIndex > 0) {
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

// The MakeHuman face is sideways in UV0. Mirror across the nose and work in thousandths of the atlas.
vec3 cosmetics(vec3 base) {
    vec2 p = vec2(abs(uv.y - 0.516832), uv.x) * 1000.0;
    if (p.y < 812.0 || p.y > 926.0 || p.x > 90.0) return base;
    int fields = int(detail.w) >> 6;
    int lip = fields & 7;
    int blush = (fields >> 6) & 3;
    int brow = (fields >> 14) & 7;
    // Foundation evens out the redness of the cheeks.
    if (brow > 0) base *= 1.0 + vec3(-0.03, 0.07, 0.08) * tint.b;
    float value = 0.36 + 1.06 * dot(base, vec3(0.35, 0.54, 0.11));
    if (p.y < (brow > 0 ? 852.0 : 846.0)) {
        base = eyeMakeup(base, p, (fields >> 3) & 7, (fields >> 8) & 3, brow > 0, value);
        if (brow == 0) return base;
        float strand, mask = browMask(p, brow, strand);
        return mix(base, detail.rgb * (0.60 + 0.45 * strand) * value, 0.90 * mask);
    }
    if (blush > 0 && p.y < 891.0) {
        vec2 cheek = p - vec2(49.0, 868.0);
        cheek.y += 0.31 * cheek.x;
        float falloff = 1.0 - smoothstep(0.0, 1.0, length(cheek / vec2(40.0, 21.0)));
        base = mix(base, cheekColors[blush - 1] * value, 0.22 * tint.b * falloff);
    }
    if (lip > 0 && p.y > 892.0) {
        vec3 rouge = lipColors[lip - 1] * value;
        // A darker pencil surrounds the lips. Their middle catches the light.
        if (brow > 0) {
            rouge = mix(rouge, vec3(dot(rouge, vec3(0.35, 0.54, 0.11))), 0.20);
            rouge *= mix(vec3(0.60, 0.50, 0.52), vec3(1.04, 1.10, 1.10), lipDepth(p));
        }
        base = mix(base, rouge, (brow > 0 ? 0.74 : 0.82) * lipMask(p));
    }
    return base;
}
