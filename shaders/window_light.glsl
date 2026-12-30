#ifdef RPC_GPU
uniform sampler3D windowVolume;

#include "window_reach.glsl"
const float GLOW = 2.2;     // the patch in front of a window compared with the look of the room behind it

// The light that lit windows throw out here at dusk, and where most of it comes from. It ends softly at the border of
// the block of air around the player.
LampRay windowRay() {
    float night = windowGlow * (1.0 - smoothstep(-0.12, 0.10, skySun.y));
    LampRay ray = LampRay(vec3(0.0, 1.0, 0.0), vec3(0.0));
    if (night == 0.0) return ray;
    vec3 q = (position - skylight.xyz) / vec3(span, voxel * glowLayers, span);
    vec3 border = clamp(vec3(16.0, 7.0, 16.0) * min(q, 1.0 - q), 0.0, 1.0);
    float inside = min(border.x, border.z) * (q.y < 0.5 ? step(0.0, q.y) : border.y);
    if (inside == 0.0) return ray;
    vec4 light = texture(windowVolume, vec3(q.xz, q.y));
    float strength = light.x + light.y;
    if (strength < 0.0005) return ray;
    vec2 toward = light.zw / strength;
    ray.direction = vec3(toward.x, sqrt(max(1.0 - dot(toward, toward), 0.0)), toward.y);
    ray.energy = GLOW * night * inside * (light.x * warmBulb + light.y * coolBulb);
    return ray;
}
#else
LampRay windowRay() {
    return LampRay(vec3(0.0, 1.0, 0.0), vec3(0.0));
}
#endif
