#version 330

#include "smaa.glsl"
uniform sampler2D picture;
out vec4 finalColor;

// Mark the left and the upper edge of every pixel. Expects display values.
void main() {
    vec2 uv = gl_FragCoord.xy * metrics.xy;
    vec4 around[3];
    SMAAEdgeDetectionVS(uv, around);
    finalColor = vec4(SMAALumaEdgeDetectionPS(uv, around, picture), 0.0, 0.0);
}
