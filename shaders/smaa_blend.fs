#version 330

#include "smaa.glsl"
uniform sampler2D picture;
uniform sampler2D weights;
out vec4 finalColor;

void main() {
    vec2 uv = gl_FragCoord.xy * metrics.xy;
    vec4 around;
    SMAANeighborhoodBlendingVS(uv, around);
    finalColor = SMAANeighborhoodBlendingPS(uv, around, picture, weights);
}
