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

// Wrap a denser knit around the ankle and split the calf ribs under a wide soft welt.
vec3 compressionKnit(vec3 cloth, vec3 yarn, vec2 at, vec2 pixel, float depth) {
    float turn = cos(6.2831853 * at.x);
    float ankle = at.y - 0.029 * turn;
    float w = pixel.y + 0.183 * pixel.x;
    float support = stockingLine(ankle - 0.126, 0.030, w);
    float seam = stockingLine(abs(ankle - 0.126) - 0.026, 0.0016, w);
    float panel = smoothstep(0.10, 0.25, at.y) * (1.0 - smoothstep(0.37, 0.44, at.y));
    float welt = 1.0 - smoothstep(0.050 - pixel.y, 0.050 + pixel.y, depth);
    float warp = 32.0 * at.x + 0.75 * panel * sin(12.56637 * at.x);
    float rib = stockingStripe(warp, 0.19, 42.0 * pixel.x + 12.0 * pixel.y);
    float weft = stockingStripe(118.0 * ankle, 0.21, 118.0 * w);
    float stitches = mix(rib, weft, support);
    float edge = stockingLine(depth - 0.048, 0.002, pixel.y);
    cloth *= 0.88 + 0.22 * stitches - 0.13 * welt - 0.08 * support;
    return mix(cloth, yarn, 0.28 * max(edge, seam) + 0.06 * panel * rib);
}
