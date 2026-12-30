#version 330

#include "bokeh_disc.glsl"

const int fine = 5, coarse = 2;

// Share of a point at this distance, for a pixel in front of the focus or behind it.
float shareOf(float blur, float middle, float away) {
    if (blur > ownFigure) return 0.0;
    if (middle < 0.0) return smoothstep(0.1, 0.3, blur - middle);
    return blur > 0.0 ? clamp(reach * blur - away + 1.0, 0.0, 1.0) : 0.0;
}

// Blur what lies behind the focus. Sharp surfaces do not leak into it. Below a blurred foreground, collect what is
// visible around it and farther away, because its soft rim lets that shine through. A rough guess is enough there.
void main() {
    vec2 size = vec2(textureSize(layer, 0)), oval = ovalStep(size);
    vec4 center = layerAt(vec2(0.0), oval, size);
    bool covered = center.a < 0.0;
    float radius = reach * (covered ? 1.0 : center.a);
    if (center.a == 0.0 || center.a > ownFigure) {
        finalColor = vec4(0.0);
        return;
    }
    int rings = covered ? coarse : fine;
    vec4 sum = covered ? vec4(0.0) : vec4(center.rgb, 1.0);
    for (int ring = 1; ring <= rings; ++ring) {
        for (int i = 0; i < 6 * ring; ++i) {
            vec2 offset = radius * ringPoint(ring, i, rings);
            vec4 tap = layerAt(offset, oval, size);
            sum += shareOf(tap.a, center.a, length(offset)) * vec4(tap.rgb, 1.0);
        }
    }
    finalColor = sum.a > 0.0 ? vec4(sum.rgb / sum.a, 1.0) : vec4(0.0);
}
