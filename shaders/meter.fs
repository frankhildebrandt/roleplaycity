#version 330

#include "projection.glsl"
#include "tone.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D scene;

// How many times the light around this point doubles. A lamp covers few pixels and counts no more than a sunlit wall,
// so it cannot pull the whole picture along.
void main() {
    vec2 cell = vec2(fwidth(fragTexCoord.x), fwidth(fragTexCoord.y));
    float sum = 0.0;
    for (int i = 0; i < 64; ++i) {
        vec2 part = (vec2(i & 7, i >> 3) - 3.5) * 0.125;
        sum += log2(clamp(luma(textureLod(scene, renderUV(fragTexCoord + part * cell), 0.0).rgb), 0.002, 3.0));
    }
    finalColor = vec4(sum / 64.0);
}
