#version 330

#include "projection.glsl"
#include "tone.glsl"
#include "view_depth.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D scene;
uniform sampler2D bloom;
uniform sampler2D shafts;
uniform sampler2D depthMap;
uniform sampler2D occlusion;  // open share of the surroundings, depth and contact shadow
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

// Colour the dark and the bright tones apart. Black and white stay clean, and zero changes nothing.
vec3 graded(vec3 color) {
    float tone = luma(color);
    float middle = 4.0 * tone * (1.0 - tone);
    color += middle * mix(shadows, lights, tone);
    color = mix(vec3(luma(color)), color, 1.0 + saturation);
    color = clamp(color, 0.0, 1.0);
    return mix(color, color * color * (3.0 - 2.0 * color), contrast);
}

// Enlarge a picture of half the size that keeps its depth in one channel. Neighbours at another depth belong
// to another surface.
vec4 enlarged(sampler2D map, int channel, float depth) {
    ivec2 size = textureSize(map, 0);
    vec2 place = renderUV(fragTexCoord) * vec2(size) - 0.5;
    ivec2 base = ivec2(floor(place));
    vec2 part = place - vec2(base);
    vec4 sum = vec4(0.0);
    float weights = 0.0;
    for (int i = 0; i < 4; ++i) {
        ivec2 corner = ivec2(i & 1, i >> 1);
        vec4 texel = texelFetch(map, clamp(base + corner, ivec2(0), size - 1), 0);
        vec2 share = mix(1.0 - part, part, vec2(corner));
        float weight = (share.x * share.y + 0.001) / (0.02 + abs(texel[channel] - depth) / depth);
        sum += texel * weight;
        weights += weight;
    }
    return sum / weights;
}

// Light that bounces between the walls of a corner brightens it again and takes on their colour. The cubic fit
// comes from Jimenez et al. 2016. Alpha holds the share of light that came from the surroundings, and the contact
// shadow takes its part of the rest.
vec3 occluded(vec4 light, float open, float contact) {
    vec3 albedo = 0.45 * light.rgb / max(max(light.r, light.g), max(light.b, 0.0001));
    vec3 a = 2.0404 * albedo - 0.3324, b = -4.7951 * albedo + 0.6417, c = 2.7552 * albedo + 0.6903;
    vec3 kept = max(vec3(open), ((open * a + b) * open + c) * open);
    return light.rgb * mix(vec3(1.0 - 0.6 * contact), kept, clamp(light.a, 0.0, 1.0));
}

// Develop the light of the scene into display values. The lens and the edges follow in post.fs.
void main() {
    vec4 collected = textureLod(scene, renderUV(fragTexCoord), 0.0);
    float depth = hasShafts || hasOcclusion
        ? viewDepth(textureLod(depthMap, renderUV(fragTexCoord), 0.0).r, depthScale.x, depthScale.y) : 1.0;
    vec3 light = collected.rgb;
    if (hasOcclusion) {
        vec4 found = enlarged(occlusion, 1, depth);
        light = occluded(collected, found.r, found.b);
    }
    if (bloomStrength > 0.0) light += bloomStrength * textureLod(bloom, renderUV(fragTexCoord), 0.0).rgb;
    if (hasShafts) light += enlarged(shafts, 3, depth).rgb;
    finalColor = vec4(graded(display(light * (1.0 + exposureShift))), 1.0);
}
