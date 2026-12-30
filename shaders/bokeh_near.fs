#version 330

#include "bokeh_disc.glsl"

uniform sampler2D tiles;    // from bokeh_reach.fs

const int rings = 3;
const float points = 1.0 + 3.0 * float(rings * (rings + 1));

// The largest disc that can touch this pixel. No disc is wider than a tile.
float searched() {
    ivec2 tile = ivec2(gl_FragCoord.xy) / 16, last = textureSize(tiles, 0) - 1;
    float blur = 0.0;
    for (int i = 0; i < 9; ++i)
        blur = max(blur, texelFetch(tiles, clamp(tile + ivec2(i % 3, i / 3) - 1, ivec2(0), last), 0).r);
    return reach * blur;
}

// Every blurred point in front of the focus spreads over its own disc, also across the rim of its surface. Cover tells
// how much of the picture below disappears. What the camera owner hides is unknown and does not count.
void main() {
    vec2 size = vec2(textureSize(layer, 0)), oval = ovalStep(size);
    float widest = searched();
    if (widest < 0.25) {
        finalColor = vec4(0.0);
        return;
    }
    vec4 sum = vec4(0.0);
    float known = 0.0;
    for (int ring = 0; ring <= rings; ++ring) {
        for (int i = 0; i < max(1, 6 * ring); ++i) {
            vec2 offset = ring == 0 ? vec2(0.0) : widest * ringPoint(ring, i, rings);
            vec4 tap = layerAt(offset, oval, size);
            if (tap.a > ownFigure) continue;
            known += 1.0;
            float radius = reach * max(-tap.a, 0.0);
            float weight = clamp(radius - length(offset) + 1.0, 0.0, 1.0) * smoothstep(0.25, 1.0, radius);
            sum += weight * max(widest * widest, 1.0) / max(radius * radius, 1.0) * vec4(tap.rgb, 1.0);
        }
    }
    sum /= max(known, 0.25 * points);
    finalColor = sum / max(sum.a, 1.0);
}
