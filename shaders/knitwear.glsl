// Knit and darn the panels cut in underwear/shifts.py. All distances are in bind-pose metres.
vec3 shiftPanel(int role, vec3 fabric, float along) {
    if (role == 9) {
        float weft = layerRib(rest.y, 0.0075);
        float warp = layerRib(along, 0.0065);
        return fabric * (0.98 + 0.12 * (weft + warp) - 0.09 * weft * warp);
    }
    if (role == 10) {
        vec2 p = vec2(rest.x + 0.13 * rest.y, rest.y - 0.13 * rest.x);
        float stitch = smoothstep(0.36, 0.86, layerRib(p.y, 0.009));
        float dash = smoothstep(-0.45, 0.1, layerRib(p.x + 0.63 * p.y, 0.012));
        vec3 repair = mix(vec3(0.68, 0.26, 0.12), fabric, 0.23);
        return mix(repair, vec3(1.0, 0.84, 0.58), stitch * dash);
    }
    if (role == 11) {
        float stripe = smoothstep(-0.09, 0.09, layerRib(rest.y, 0.064));
        vec3 yarn = colDiffuse.r > 0.48 ? vec3(0.10, 0.08, 0.14) : vec3(0.84, 0.10, 0.27);
        return mix(fabric, yarn, 0.91 * stripe) * (1.0 + 0.15 * layerRib(along, 0.0058));
    }
    if (role == 12) return vec3(0.30, 0.98, 0.82);
    return mix(fabric, vec3(0.046, 0.044, 0.12), 0.76);
}

// Each leg has its own angular origin. Whole repeats close at the rear seam.
vec3 knitSock(int style, vec3 cloth, bool second) {
    vec2 radial = vec2(abs(rest.x) - (second ? 0.182 : 0.204), (second ? 0.121 : 0.137) - uv.x);
    float u = atan(radial.x, radial.y) * 0.15915494;
    float h = uv.y;
    float cuff = smoothstep(-0.002, 0.001, h);
    float toe = 1.0 - smoothstep(-0.021, -0.018, uv.x);
    float heel = smoothstep(0.115, 0.120, uv.x - 0.54 * (h + 0.2));
    vec3 cream = vec3(0.94, 0.88, 0.73);
    vec3 ink = vec3(0.09, 0.08, 0.14);
    vec3 yarn = dot(colDiffuse.rgb, vec3(0.26, 0.63, 0.11)) > 0.52 ? ink : cream;
    if (style == 1) {
        float marl = layerRib(rest.z + h + abs(rest.x), 0.0045);
        cloth *= 1.0 + 0.22 * marl + 0.13 * layerRib(32.0 * u, 1.0);
        cloth = mix(cloth, yarn, 0.91 * cuff);
        float edge = max(layerLine(h - 0.012, 0.002), layerLine(h + 0.007, 0.001));
        cloth = mix(cloth, vec3(0.75, 0.28, 0.10), max(edge, max(toe, heel)));
    } else if (style == 2) {
        float squares = layerRib(6.0 * u, 1.0) * layerRib(h, 0.041);
        float checks = smoothstep(-0.15, 0.15, squares) * smoothstep(-0.127, -0.124, h);
        cloth = mix(cloth, yarn, 0.91 * checks);
        cloth = mix(cloth, ink, max(cuff, toe));
        cloth = mix(cloth, vec3(0.90, 0.10, 0.30), max(layerLine(h - 0.007, 0.002), heel));
    } else if (style == 3) {
        float tape = layerLine(abs(h + 0.057 + 0.085 * abs(u)) - 0.011, 0.003);
        float arch = layerLine(uv.x + 0.43 * h + 0.025, 0.013);
        cloth = mix(cloth, ink, max(arch, max(heel, cuff)));
        cloth = mix(cloth, vec3(0.68, 1.0, 0.19), max(max(tape, toe), layerLine(h - 0.015, 0.0018)));
    } else {
        vec2 p = vec2(5.0 * u, 13.0 * h);
        float diamond = dot(abs(fract(p) - 0.5), vec2(1.0));
        float w = max(0.022, 0.6 * (0.796 * length(fwidth(normalize(radial))) + 13.0 * fwidth(h)));
        float pin = min(abs(fract(p.x + p.y) - 0.5), abs(fract(p.x - p.y) - 0.5));
        float line = smoothstep(-w, w, pin + 0.023) - smoothstep(-w, w, pin - 0.023);
        float fill = 1.0 - smoothstep(0.455 - w, 0.455 + w, diamond);
        vec3 plaid = mix(cloth, vec3(0.18, 0.56, 0.53), fill);
        plaid = mix(plaid, yarn, 0.86 * line);
        cloth = mix(cloth, plaid, smoothstep(-0.126, -0.120, h) * (1.0 - cuff));
        cloth = mix(cloth, vec3(0.71, 0.45, 0.19), max(max(toe, heel), layerLine(h - 0.005, 0.0015)));
    }
    return cloth * (1.0 + 0.11 * cuff * layerRib(44.0 * u, 1.0) - 0.20 * layerLine(uv.x + 0.019, 0.001));
}
