#version 330

#include "projection.glsl"
#include "tone.glsl"
#include "view_depth.glsl"
#include "confusion.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D picture;
uniform sampler2D depthMap;
uniform sampler2D subjectMap;   // see motion.glsl
uniform sampler2D farLayer;     // both hold light times cover, and cover
uniform sampler2D nearLayer;
uniform vec2 depthScale;
uniform float focus;
uniform bool tracked;           // the mask shares its texture with the motion
uniform float reach;            // largest radius of a disc in pixels of the picture
uniform float aperture;         // of a real lens, which blurs the camera owner like everybody else
uniform float coarse;           // how much smaller the layers are than half the picture

// Lay the blurred background and then the blurred foreground over the sharp picture. The camera owner stays on top.
void main() {
    vec2 uv = renderUV(fragTexCoord);
    vec4 sharp = textureLod(picture, uv, 0.0), mask = textureLod(subjectMap, uv, 0.0);
    finalColor = sharp;
    if (aperture == 0.0 && (tracked ? mask.b : mask.r) > 0.5) return;
    float depth = viewDepth(textureLod(depthMap, uv, 0.0).r, depthScale.x, depthScale.y);
    float radius = reach * abs(confusion(depth, focus, aperture));
    vec4 behind = textureLod(farLayer, uv, 0.0), front = textureLod(nearLayer, uv, 0.0);
    float share = smoothstep(0.35 * coarse, 2.0 * coarse, radius) * min(4.0 * behind.a, 1.0);
    if (share == 0.0 && front.a == 0.0) return;
    vec3 light = mix(undisplay(sharp.rgb), behind.rgb / max(behind.a, 0.001), share);
    finalColor.rgb = display(light * (1.0 - front.a) + front.rgb);
}
