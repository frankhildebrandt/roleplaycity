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
// The mood from games/linden/environment/look.lua. Keep the order in step with native/graphics/grade.hpp.
uniform vec3 shadows;
uniform float saturation;
uniform vec3 lights;
uniform float contrast;
uniform float exposureShift;
uniform float bloomStrength;
uniform vec2 depthScale;    // zero when no light cone is in view

// Colour the dark and the bright tones apart. Black and white stay clean, and zero changes nothing.
vec3 graded(vec3 color) {
    float tone = luma(color);
    float middle = 4.0 * tone * (1.0 - tone);
    color += middle * mix(shadows, lights, tone);
    color = mix(vec3(luma(color)), color, 1.0 + saturation);
    color = clamp(color, 0.0, 1.0);
    return mix(color, color * color * (3.0 - 2.0 * color), contrast);
}

// Enlarge the light cones from half the size. Neighbours at another depth belong to another surface.
vec3 shaftLight() {
    float depth = viewDepth(textureLod(depthMap, renderUV(fragTexCoord), 0.0).r, depthScale.x, depthScale.y);
    ivec2 size = textureSize(shafts, 0);
    vec2 place = renderUV(fragTexCoord) * vec2(size) - 0.5;
    ivec2 base = ivec2(floor(place));
    vec2 part = place - vec2(base);
    vec4 sum = vec4(0.0);
    for (int i = 0; i < 4; ++i) {
        ivec2 corner = ivec2(i & 1, i >> 1);
        vec4 light = texelFetch(shafts, clamp(base + corner, ivec2(0), size - 1), 0);
        vec2 share = mix(1.0 - part, part, vec2(corner));
        sum += vec4(light.rgb, 1.0) * (share.x * share.y + 0.001) / (0.02 + abs(light.a - depth) / depth);
    }
    return sum.rgb / sum.a;
}

// Develop the light of the scene into display values. The lens and the edges follow in post.fs.
void main() {
    vec3 light = textureLod(scene, renderUV(fragTexCoord), 0.0).rgb;
    if (bloomStrength > 0.0) light += bloomStrength * textureLod(bloom, renderUV(fragTexCoord), 0.0).rgb;
    if (depthScale.x > 0.0) light += shaftLight();
    finalColor = vec4(graded(display(light * (1.0 + exposureShift))), 1.0);
}
