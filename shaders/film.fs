#version 330

#include "projection.glsl"
#include "tone.glsl"
#include "view_depth.glsl"
#include "enlarged.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D scene;
uniform sampler2D bloom;
uniform sampler2D shafts;
uniform sampler2D depthMap;
uniform sampler2D occlusion;  // open share of the surroundings, depth and contact shadow
uniform sampler2D bounce;     // light from surfaces nearby and depth
uniform sampler2D albedoMap;  // square root of the share that a surface reflects
uniform sampler2D pupil;      // a single pixel with the exposure of an eye in green
// The mood from games/linden/environment/look.lua. Keep the order in step with native/graphics/grade.hpp.
uniform vec3 shadows;
uniform float saturation;
uniform vec3 lights;
uniform float contrast;
uniform float exposureShift;
uniform float bloomStrength;
uniform vec2 depthScale;
uniform bool hasShafts;
uniform bool hasOcclusion;
uniform bool hasBounce;
uniform bool adapts;

// Colour the dark and the bright tones apart. Black and white stay clean, and zero changes nothing.
vec3 graded(vec3 color) {
    float tone = luma(color);
    float middle = 4.0 * tone * (1.0 - tone);
    color += middle * mix(shadows, lights, tone);
    color = mix(vec3(luma(color)), color, 1.0 + saturation);
    color = clamp(color, 0.0, 1.0);
    return mix(color, color * color * (3.0 - 2.0 * color), contrast);
}

// Light that bounces between the walls of a corner brightens it again. The cubic fit from Jimenez et al. 2016
// guesses it from the colour of the surface itself. Where the picture shows what is around, the light found there
// replaces the guess. Alpha holds the share of light that came from the surroundings, and the contact shadow takes
// its part of the rest.
vec3 occluded(vec4 light, float open, float contact, vec3 found) {
    vec3 albedo = 0.45 * light.rgb / max(max(light.r, light.g), max(light.b, 0.0001));
    vec3 a = 2.0404 * albedo - 0.3324, b = -4.7951 * albedo + 0.6417, c = 2.7552 * albedo + 0.6903;
    vec3 kept = max(vec3(open), ((open * a + b) * open + c) * open);
    float share = clamp(light.a, 0.0, 1.0);
    vec3 soft = share * light.rgb;
    return light.rgb * (1.0 - share) * (1.0 - 0.6 * contact) + max(soft * kept, soft * open + found);
}

// Develop the light of the scene into display values. The lens and the edges follow in post.fs.
void main() {
    vec4 collected = textureLod(scene, renderUV(fragTexCoord), 0.0);
    float depth = hasShafts || hasOcclusion || hasBounce
        ? viewDepth(textureLod(depthMap, renderUV(fragTexCoord), 0.0).r, depthScale.x, depthScale.y) : 1.0;
    vec3 reflected = hasBounce ? texelFetch(albedoMap, ivec2(gl_FragCoord.xy), 0).rgb : vec3(0.0);
    vec3 found = hasBounce ? reflected * reflected * enlarged(bounce, 3, depth, fragTexCoord).rgb : vec3(0.0);
    vec4 corner = hasOcclusion ? enlarged(occlusion, 1, depth, fragTexCoord) : vec4(1.0, 0.0, 0.0, 0.0);
    vec3 light = occluded(collected, corner.r, corner.b, found);
    if (bloomStrength > 0.0) light += bloomStrength * textureLod(bloom, renderUV(fragTexCoord), 0.0).rgb;
    if (hasShafts) light += enlarged(shafts, 3, depth, fragTexCoord).rgb;
    if (adapts) light *= texelFetch(pupil, ivec2(0), 0).g;
    finalColor = vec4(graded(display(light * (1.0 + exposureShift))), 1.0);
}
