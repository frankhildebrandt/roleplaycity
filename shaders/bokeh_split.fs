#version 330

#include "projection.glsl"
#include "tone.glsl"
#include "beyond_white.glsl"
#include "view_depth.glsl"
#include "confusion.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;            // light, then the confusion from -1 to 1 or 2 for the camera owner
uniform sampler2D picture;
uniform sampler2D depthMap;
uniform sampler2D subjectMap;   // see motion.glsl
uniform vec2 depthScale;
uniform float focus;
uniform bool tracked;           // the mask shares its texture with the motion
uniform float reach;
uniform float aperture;         // of a real lens, which blurs the camera owner like everybody else

const float lampGain = 7.0;     // display values hide how much brighter than white a lamp is

float confusionAt(vec2 uv) {
    vec4 mask = textureLod(subjectMap, uv, 0.0);
    if (aperture == 0.0 && (tracked ? mask.b : mask.r) > 0.5) return 2.0;
    return confusion(viewDepth(textureLod(depthMap, uv, 0.0).r, depthScale.x, depthScale.y), focus, aperture);
}

// Shrink the picture to half its size. A pixel on an edge shows only its most blurred surface, so the colours of
// sharp ones never reach a blur.
void main() {
    vec2 pixel = 0.5 / vec2(textureSize(picture, 0)), uv = renderUV(fragTexCoord);
    vec2 places[4] = vec2[4](uv - pixel, uv + vec2(pixel.x, -pixel.y), uv + vec2(-pixel.x, pixel.y), uv + pixel);
    float amounts[4], chosen = 2.0;
    for (int i = 0; i < 4; ++i) {
        amounts[i] = confusionAt(places[i]);
        if (amounts[i] < 1.5 && (chosen > 1.5 || abs(amounts[i]) > abs(chosen))) chosen = amounts[i];
    }
    vec4 sum = vec4(0.0);
    for (int i = 0; i < 4; ++i) {
        vec3 color = textureLod(picture, places[i], 0.0).rgb;
        float weight = max(0.0, 1.0 - 4.0 * abs(amounts[i] - chosen));
        sum += weight * vec4(undisplay(color) * (1.0 + lampGain * beyondWhite(color)), 1.0);
    }
    finalColor = vec4(sum.rgb / sum.a, chosen);
}
