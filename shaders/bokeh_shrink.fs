#version 330

#include "projection.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D layer;    // from bokeh_split.fs or this shader, light and confusion

const float ownFigure = 1.5; // see bokeh_disc.glsl

// Halve a layer again for discs that are wider than a tile. Like bokeh_split.fs, keep only the most blurred surface.
void main() {
    vec2 pixel = 0.5 / vec2(textureSize(layer, 0)), uv = renderUV(fragTexCoord);
    vec4 taps[4];
    float chosen = 2.0;
    for (int i = 0; i < 4; ++i) {
        taps[i] = textureLod(layer, uv + pixel * (2.0 * vec2(i % 2, i / 2) - 1.0), 0.0);
        if (taps[i].a < ownFigure && (chosen > ownFigure || abs(taps[i].a) > abs(chosen))) chosen = taps[i].a;
    }
    vec4 sum = vec4(0.0);
    for (int i = 0; i < 4; ++i) sum += max(0.0, 1.0 - 4.0 * abs(taps[i].a - chosen)) * vec4(taps[i].rgb, 1.0);
    finalColor = vec4(sum.a > 0.0 ? sum.rgb / sum.a : taps[0].rgb, chosen);
}
