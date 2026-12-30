// Frame and bars that the shader paints on the panes of Kit:framed. Each pixel gets exactly the share of wood that it
// covers, so distant windows grow paler instead of flickering, and no level of detail has to swap them for geometry.

#include "casing.glsl"
const float bar = 0.065;     // the width of the bars in metres
const vec3 joinery = vec3(0.945, 0.875, 0.737);

// A pane on the screen in metres from its lower left corner.
struct Pane {
    vec2 at, size, pixel;
};

// The same projected pixel covers a fraction of the pane in UV and a length in metres.
Pane paneHere(vec2 share) {
    vec3 width = abs(stepX) + abs(stepY);
    vec2 pixel = vec2(width.x + width.z, width.y), size = pixel / max(share, vec2(0.000001));
    return Pane(uv * size, size, pixel);
}

// The glass within the frame.
Pane glazing(Pane pane) {
    return Pane(pane.at - casing, pane.size - 2.0 * casing, pane.pixel);
}

// Metres of glass on the way to a place along each axis. The upright bar stands in the middle, the other one higher.
vec2 glassUpTo(vec2 at, vec2 size) {
    vec2 middle = size * vec2(0.5, 0.71);
    return clamp(at, vec2(0.0), middle - 0.5 * bar) + clamp(at, middle + 0.5 * bar, size);
}

// The share of glass in this pixel, given the glass within the frame.
float glassShare(Pane glass) {
    vec2 low = clamp(glass.at - 0.5 * glass.pixel, vec2(-casing), glass.size + casing);
    vec2 high = clamp(glass.at + 0.5 * glass.pixel, vec2(-casing), glass.size + casing);
    vec2 share = (glassUpTo(high, glass.size) - glassUpTo(low, glass.size)) / max(high - low, vec2(0.00001));
    return share.x * share.y;
}
