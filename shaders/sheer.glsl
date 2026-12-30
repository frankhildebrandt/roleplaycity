// Thin cloth shows the colour and the edges of the layer below it. native/graphics/sheer_map.cpp projects that
// layer onto a front and a back view of the bind pose.
const vec4 sheerFrame = vec4(0.72, 0.75, -0.10, 0.35);

bool sheer() {
    return surface == 15 && detail.y > 0.0 && detail.y <= 1.0;
}

vec4 sheerTexel(vec2 at, float view, float row, float lod) {
    float inset = exp2(lod) / 256.0;
    vec2 tile = clamp(at, inset, 1.0 - inset);
    return textureLod(fabricSheet, 0.5 * (tile + vec2(view, row)), lod);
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
    float role = round(secondary.x);
    float seam = role >= 1.0 && role <= 4.0 ? 0.35 : 1.0;
    float open = detail.y * seam * mix(0.30, 1.0, touch) * smoothstep(0.0, 0.75, facing);
    base = mix(base, base * below.rgb, open);
    float relief = mix(front.g, back.g, side);
    n = dented(n, 0.0020 * relief * touch * seam * (1.0 - flank));
}
