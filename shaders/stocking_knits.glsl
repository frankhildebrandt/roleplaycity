// The reinforced front panel tapers toward the ankle and leaves both sides in the chosen print.
vec3 shinPanel(vec3 cloth, vec3 yarn, vec2 at, vec2 pixel) {
    float width = 0.097 + 0.055 * smoothstep(0.16, 0.38, at.y);
    float edge = max(abs(at.x) - width, 2.3 * (abs(at.y - 0.298) - 0.126));
    float w = max(pixel.x, 2.3 * pixel.y);
    float pad = 1.0 - smoothstep(-w, w, edge);
    float rib = stockingStripe(at.y * 59.0, 0.34, pixel.y * 59.0);
    vec3 insert = mix(cloth, yarn, 0.29 + 0.25 * rib);
    float piping = stockingLine(edge, 0.006, w);
    return mix(mix(cloth, insert, pad), vec3(0.83, 0.37, 0.15), piping);
}

// Offset one leg by half a stripe and lace the outside seam with short crossed stitches.
vec3 punkKnit(vec3 cloth, vec2 at, vec2 pixel) {
    float row = at.y * 10.0 + (rest.x > 0.0 ? 0.5 : 0.0);
    float stripe = stockingStripe(row, 0.22, pixel.y * 10.0);
    vec3 yarn = detail.r > 0.48 ? vec3(0.10, 0.08, 0.14) : vec3(0.84, 0.10, 0.27);
    vec3 ground = mix(cloth, yarn, stripe * 0.93);
    float tape = stockingLine(at.x - 0.25, 0.038, pixel.x);
    float zig = abs(fract(27.0 * at.y) - 0.5) - 11.0 * abs(at.x - 0.25);
    float stitch = stockingLine(zig, 0.047, 27.0 * pixel.y + 11.0 * pixel.x);
    return mix(ground, mix(vec3(0.093, 0.07, 0.12), vec3(1.0, 0.86, 0.68), stitch), tape);
}

// A pair of narrow, reflected chevrons meet on the shin and continue around the calf.
vec3 clubKnit(vec3 cloth, vec2 at, vec2 pixel) {
    float h = at.y - 0.34 * abs(at.x);
    float w = pixel.y + 0.34 * pixel.x;
    float trim = stockingLine(abs(h - 0.182) - 0.010, 0.0026, w);
    float rail = stockingLine(abs(at.x) - 0.239, 0.009, pixel.x);
    vec3 dark = mix(cloth, vec3(0.071, 0.046, 0.15), 0.73);
    cloth = mix(cloth, dark, 1.0 - smoothstep(0.17 - w, 0.17 + w, h));
    return mix(cloth, vec3(0.29, 0.98, 0.81), max(rail, trim));
}
