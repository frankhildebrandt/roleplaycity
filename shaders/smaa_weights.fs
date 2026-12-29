#version 330

#include "smaa.glsl"
uniform sampler2D edges;
uniform sampler2D area;    // how much of a pixel each shape of edge covers
uniform sampler2D search;  // how far the last step along an edge goes
out vec4 finalColor;

// Follow every edge to both of its ends and look up how much of the neighbours shows in the pixel.
void main() {
    vec2 uv = gl_FragCoord.xy * metrics.xy, pixel;
    vec4 around[3];
    SMAABlendingWeightCalculationVS(uv, pixel, around);
    finalColor = SMAABlendingWeightCalculationPS(uv, pixel, around, edges, area, search, vec4(0.0));
}
