#version 330

#include "projection.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D spread;   // from bokeh_far.fs
uniform sampler2D layer;    // from bokeh_split.fs
uniform float reach;        // largest radius of a disc in pixels of the layer

// Close the gaps between the points of a disc. They are a fifth of its radius apart.
void main() {
    vec2 uv = renderUV(fragTexCoord);
    float blur = textureLod(layer, uv, 0.0).a;
    float radius = reach * (blur < 0.0 ? 1.0 : min(blur, 1.0));
    vec2 gap = min(0.13 * radius, 1.0) / vec2(textureSize(spread, 0));
    vec4 sum = vec4(0.0);
    for (int i = 0; i < 9; ++i) sum += textureLod(spread, uv + gap * (vec2(i % 3, i / 3) - 1.0), 0.0);
    finalColor = sum / 9.0;
}
