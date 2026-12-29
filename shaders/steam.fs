#version 330

#include "view_depth.glsl"
in vec2 corner;
in vec2 grain;
in vec3 lit;
flat in float cover;
flat in float away;
flat in float depth;
flat in float grit;
flat in float near;
out vec4 finalColor;
uniform sampler2D depthMap;
uniform sampler2D noiseMap;
uniform vec2 depthScale;    // turns stored depth into metres

// Ragged billows without a border. They thin out before a surface cuts through them and in front of the eye.
void main() {
    float behind = viewDepth(texelFetch(depthMap, ivec2(gl_FragCoord.xy), 0).r, depthScale.x, depthScale.y) - away;
    float open = smoothstep(-0.2 * depth, 0.6 * depth, behind) * smoothstep(0.25, near, away);
    float billow = 0.8 * texture(noiseMap, grain).r + 0.2 * texture(noiseMap, 2.3 * grain + 0.3).r;
    float drops = texture(noiseMap, 9.0 * grain + 0.7).r;
    float body = smoothstep(1.0, 0.0, length(corner) + 1.9 * (billow - 0.5));
    float alpha = cover * open * body * smoothstep(1.0, 0.7, length(corner));
    alpha *= mix(1.0, 0.35 + 1.5 * smoothstep(0.35, 0.7, drops), grit);
    if (alpha < 0.002) discard;
    finalColor = vec4(lit * (0.7 + 0.6 * billow) * alpha, alpha);
}
