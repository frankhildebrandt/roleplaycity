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

// Storey-high panes stand in slim metal sashes of their own, wide ones in two that slide past each other.
const float slim = 0.055;
const vec3 metalSash = vec3(0.022, 0.024, 0.026);

bool tall(Pane pane) {
    return pane.size.y > 2.30;
}

// Bars thinner than a pixel would jump from one to the next while the camera moves. From there on the whole pane takes
// its average share of glass. Bright wood mixed into a pixel outshines the dark glass, so it counts for less there.
float settled(vec2 share, vec2 average, vec2 pixel) {
    float calm = 1.0 - 0.62 * (1.0 - average.x * average.y);
    return mix(share.x * share.y, calm, smoothstep(0.10, 0.24, max(pixel.x, pixel.y)));
}

// The share of glass in this pixel between the slim sashes of a storey-high pane.
float slimShare(Pane pane) {
    vec2 low = pane.at - 0.5 * pane.pixel, high = pane.at + 0.5 * pane.pixel;
    vec2 open = clamp(high, vec2(slim), pane.size - slim) - clamp(low, vec2(slim), pane.size - slim);
    if (pane.size.x > 2.6) {
        vec2 stile = 0.5 * pane.size.x + vec2(-0.6, 0.6) * slim;
        open.x -= max(min(high.x, stile.y) - max(low.x, stile.x), 0.0);
    }
    vec2 share = clamp(open / max(pane.pixel, vec2(0.00001)), 0.0, 1.0);
    return settled(share, 1.0 - vec2(pane.size.x > 2.6 ? 3.2 : 2.0, 2.0) * slim / pane.size, pane.pixel);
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
    return settled(share, (glass.size - bar) / (glass.size + 2.0 * casing), glass.pixel);
}
