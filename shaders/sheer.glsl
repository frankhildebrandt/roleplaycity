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

// The holes of an open cloth show the layer below or, further down the slider, a lining. Seen at a slant they close.
void fillHoles(inout vec3 base, vec3 below, float facing) {
    float slant = 1.0 - facing;
    vec3 hole = mix(0.42 * base, below, sheerness() / 0.80);
    base = mix(hole, base, mix(threads, 1.0, 0.8 * slant * slant * slant));
}

// Blend both views by how close each comes to this point, so the side seams show no border.
void showBelow(inout vec3 base, inout vec3 n, vec3 v) {
    vec2 at = vec2(rest.x / sheerFrame.x + 0.5, (rest.y - sheerFrame.y) / sheerFrame.x);
    float lod = max(0.0, log2(512.0 * 0.5 * max(length(dFdx(at)), length(dFdy(at)))));
    vec4 front = sheerTexel(at, 0.0, 0.0, lod), back = sheerTexel(at, 1.0, 0.0, lod);
    // The views run edge-on along the sides. A smooth depth keeps their border from fraying.
    float calm = max(lod, 3.0);
    vec2 depth = vec2(sheerTexel(at, 0.0, 0.0, calm).b, sheerTexel(at, 1.0, 0.0, calm).b) * sheerFrame.w + sheerFrame.z;
    vec2 gaps = abs(vec2(-rest.z, rest.z) - depth);
    float side = smoothstep(0.15, 0.85, gaps.x / max(gaps.x + gaps.y, 0.0001));
    float flank = 4.0 * side * (1.0 - side);
    float gap = min(gaps.x, gaps.y) * (1.0 - 0.6 * flank);
    // Light spreads between two layers, so a loose fold shows a paler and softer shape.
    float soft = max(lod, clamp(log2(1.0 + 130.0 * gap), 0.0, 3.0) + 2.0 * flank);
    vec4 below = mix(sheerTexel(at, 0.0, 1.0, soft), sheerTexel(at, 1.0, 1.0, soft), side);
    float touch = exp(-gap / 0.016);
    float facing = clamp(dot(n, v), 0.0, 1.0);
    float bodyHere = mix(front.a, back.a, side);
    // A shaped studio cover on a bare torso discards everything outside the chosen cover shape.
    if (bodyHere < 0.5 && rest.y >= 0.88) discard;
    if (holed()) {
        // Where a loose skirt or dress hangs clear of the hips: nets and chain mail are fully transparent,
        // while lace and crochet rest on a light sheer gauze backing (depth-safe screen-space tulle).
        if (bodyHere < 0.5 && sheerness() >= 0.60) {
            int cloth = material();
            if (cloth == FINE_NET || cloth == NET || cloth == WIDE_NET || cloth == CHAIN) {
                if (threads < 0.35) discard;
                return;
            }
            if (threads < 0.35) {
                ivec2 px = ivec2(gl_FragCoord.xy) & 1;
                if (px.x != px.y) discard;
                base *= 0.82;
            }
            return;
        }
        fillHoles(base, below.rgb * mix(0.62, 1.0, exp(-gap / 0.05)), facing);
        return;
    }
    float seam = trimmed() ? 0.35 : 1.0;
    float open = sheerness() * seam * mix(0.30, 1.0, touch) * smoothstep(0.0, 0.75, facing);
    base = mix(base, base * below.rgb, open);
    float relief = mix(front.g, back.g, side);
    n = dented(n, 0.0020 * relief * touch * seam * (1.0 - flank));
}
