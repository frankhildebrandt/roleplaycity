#version 330

#include "projection.glsl"
#include "frame.glsl"
#include "view_depth.glsl"
#include "light.glsl"
#include "enlarged.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D rays;         // see sunrays.fs, half the size of the scene
uniform sampler2D depthMap;
uniform vec2 depthScale;        // turns stored depth into metres

// Lit air adds light, air in the shadow of a tree or a cloud takes some of the haze away. Fog lies close to the ground
// and dims the sun on every surface, but the air above it still sees the sun.
void main() {
    float depth = viewDepth(texelFetch(depthMap, ivec2(gl_FragCoord.xy), 0).r, depthScale.x, depthScale.y);
    vec4 air = enlarged(rays, 3, depth, fragTexCoord);
    vec3 light = sunColor() * (1.0 + 3.6 * weather.z);
    float share = clamp(luma(light) / (0.6 * luma(horizonColor()) + luma(light)), 0.0, 1.0);
    finalColor = vec4(light * air.r, 0.8 * share * air.g);
}
