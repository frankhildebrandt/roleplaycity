#version 330

#include "projection.glsl"
#include "tone.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D scene;
uniform sampler2D bloom;
// The mood from games/linden/environment/look.lua. Keep the order in step with native/graphics/grade.hpp.
uniform vec3 shadows;
uniform float saturation;
uniform vec3 lights;
uniform float contrast;
uniform float exposureShift;
uniform float bloomStrength;

// Colour the dark and the bright tones apart. Black and white stay clean, and zero changes nothing.
vec3 graded(vec3 color) {
    float tone = luma(color);
    float middle = 4.0 * tone * (1.0 - tone);
    color += middle * mix(shadows, lights, tone);
    color = mix(vec3(luma(color)), color, 1.0 + saturation);
    color = clamp(color, 0.0, 1.0);
    return mix(color, color * color * (3.0 - 2.0 * color), contrast);
}

// Develop the light of the scene into display values. The lens and the edges follow in post.fs.
void main() {
    vec3 light = textureLod(scene, renderUV(fragTexCoord), 0.0).rgb;
    if (bloomStrength > 0.0) light += bloomStrength * textureLod(bloom, renderUV(fragTexCoord), 0.0).rgb;
    finalColor = vec4(graded(display(light * (1.0 + exposureShift))), 1.0);
}
