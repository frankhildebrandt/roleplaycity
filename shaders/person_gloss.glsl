// Bend the normal along a relief that rises by this much towards the next pixel on the right and below, in metres.
vec3 sloped(vec3 n, vec2 rise) {
    vec3 x = dFdx(offset), y = dFdy(offset);
    vec3 across = cross(y, n), along = cross(n, x);
    float area = dot(x, across);
    vec3 slope = sign(area) * (rise.x * across + rise.y * along);
    return normalize(max(abs(area), 1e-12) * n - slope);
}

// The same for a fine relief in metres. Derivatives replace stored tangents. Hair has gaps cut by discard, where they
// are undefined, so it must stay out.
vec3 dented(vec3 n, float height) {
    return sloped(n, vec2(dFdx(height), dFdy(height)));
}

bool cloth() {
    return surface == 4 || surface == 14 || (surface == 15 && !leather()) || (surface == 16 && !skinSurface());
}

#include "garment_cloth.glsl"

// Loose fibres stand off the cloth and catch light that skims over it, so its outline never ends flat.
// Water glues them down.
vec3 fuzz(vec3 base, vec3 n, vec3 v) {
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    return 0.55 * optics().w * (1.0 - wetness) * edge * edge * edge * mix(vec3(luma(base)), base, 0.6);
}

// The sky, the ground and the room show on a figure. A film of oil mirrors them, most of all near the outline.
vec3 surroundingGloss(vec3 base, vec3 n, vec3 v, float open) {
    vec3 image = ambientLight(reflect(-v, n), open);
    if (cloth()) return (fuzz(base, n, v) + clothMirror(n, v)) * image;
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    float squared = edge * edge;
    if (leather()) return (0.05 + 0.30 * squared * edge) * image;
    if (skinSurface()) return (0.05 + 0.06 * secondary.x + 0.12 * (secondary.y + gleam) + 0.34 * squared * squared) * image;
    return hair() ? (0.03 + 0.12 * squared * edge) * hairDepth * image : vec3(0.0);
}
