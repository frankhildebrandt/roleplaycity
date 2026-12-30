// Thin cloth shows the colour and the edges of the layer below it. native/graphics/sheer_map.cpp projects that
// layer onto a front and a back view of the bind pose.
const vec4 sheerFrame = vec4(0.89, 0.58, -0.10, 0.35);

bool sheer() {
    return clothCode() > 31;
}

vec4 sheerTexel(vec2 at, float view, float row, float lod) {
    float inset = exp2(lod) / 256.0;
    vec2 tile = clamp(at, inset, 1.0 - inset);
    return textureLod(fabricSheet, 0.5 * (tile + vec2(view, row)), lod);
}

// The slider closes the holes between threads. Lace and crochet keep a fine gauze backing.
float openStitches(inout vec3 base) {
    int cloth = material();
    bool gauze = cloth == CROCHET || (cloth >= FLORAL && cloth <= DIAMONDS);
    float open = (1.0 - lodBacking) * sheerness() / 0.80 * (gauze ? 0.72 : 1.0);
    float cover = mix(1.0, threads, open);
    if (cover <= 0.0) discard;
    // Only the backing is darker. A subpixel thread keeps its dye as its coverage falls.
    base *= mix(0.42, 1.0, mix(threads / cover, 1.0, lodBacking));
    return cover;
}

// Blend both views by how close each comes to this point, so the side seams show no border.
void showBelow(inout vec3 base, inout vec3 n, vec3 v) {
    bool skin = surface == 1;
    if (skin && (rest.y < sheerFrame.y || rest.y > sheerFrame.y + sheerFrame.x)) return;
    vec2 at = vec2(rest.x / sheerFrame.x + 0.5, (rest.y - sheerFrame.y) / sheerFrame.x);
    float lod = max(0.0, log2(512.0 * 0.5 * max(length(dFdx(at)), length(dFdy(at)))));
    vec4 front = sheerTexel(at, 0.0, 0.0, lod), back = sheerTexel(at, 1.0, 0.0, lod);
    // The views run edge-on along the sides. A smooth depth keeps their border from fraying.
    float calm = max(lod, 3.0);
    vec2 depth = vec2(sheerTexel(at, 0.0, 0.0, calm).b, sheerTexel(at, 1.0, 0.0, calm).b) * sheerFrame.w + sheerFrame.z;
    vec2 gaps = abs(vec2(-rest.z, rest.z) - depth);
    float side = smoothstep(0.15, 0.85, gaps.x / max(gaps.x + gaps.y, 0.0001));
    // A cover follows the tattoo rig, independent of the motion or width of the garment.
    if (skin) {
        float cover = smoothstep(0.35, 0.65, mix(front.r, back.r, side));
        vec3 dye = mix(sheerTexel(at, 0.0, 1.0, lod), sheerTexel(at, 1.0, 1.0, lod), side).rgb;
        base = mix(base, dye, cover);
        return;
    }
    if (clothCode() >= 192) {
        if (mix(front.a, back.a, side) < 0.5) discard;
        return;
    }
    float flank = 4.0 * side * (1.0 - side);
    float gap = min(gaps.x, gaps.y) * (1.0 - 0.6 * flank);
    // Light spreads between two layers, so a loose fold shows a paler and softer shape.
    float soft = max(lod, clamp(log2(1.0 + 130.0 * gap), 0.0, 3.0) + 2.0 * flank);
    vec4 below = mix(sheerTexel(at, 0.0, 1.0, soft), sheerTexel(at, 1.0, 1.0, soft), side);
    float touch = exp(-gap / 0.016);
    float facing = clamp(dot(n, v), 0.0, 1.0);
    float seam = trimmed() ? 0.35 : 1.0;
    float open = sheerness() * seam * mix(0.30, 1.0, touch) * smoothstep(0.0, 0.75, facing);
    base = mix(base, base * below.rgb, open);
    float relief = mix(front.g, back.g, side);
    n = dented(n, 0.0020 * relief * touch * seam * (1.0 - flank));
}
