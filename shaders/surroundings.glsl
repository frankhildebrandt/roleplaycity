uniform sampler3D skyVolume;

#include "skylight_grid.glsl"

// Look up the block of air around the player: visible sky and shelter from rain. Outside of it all is open.
vec2 surroundings(vec3 n) {
    if (skylight.w == 0.0) return vec2(1.0, 0.0);
    vec3 place = position - skylight.xyz + n * 1.2;
    float layer = layerAt(place.y);
    vec2 q = place.xz / span, border = 8.0 * min(q, 1.0 - q);
    float inside = clamp(min(min(border.x, border.y), min(layer / 2.0, (layers - layer) / 3.0)), 0.0, 1.0);
    return mix(vec2(1.0, 0.0), texture(skyVolume, vec3(q, layer / layers)).rg, inside);
}

// Towers keep the sky away from the street between them, the more the deeper it lies. Rooms have their own light.
float gorge(vec2 around, float dist) {
    float depth = 1.0 - smoothstep(0.12, 0.52, around.x);
    return 1.0 - 0.5 * depth * (1.0 - around.y) * (1.0 - smoothstep(24.0, 72.0, dist));
}

// The sky lights a surface from above, sunlit ground from below. By day it yields to the sun, so shadows stay deep. Rooms
// keep little of the sky and of a flash. Their windows and lamps do the rest.
vec3 ambientLight(vec3 n, float open) {
    vec3 ground = mix(vec3(0.23, 0.20, 0.16), vec3(0.62, 0.66, 0.72), 0.9 * snow) * (domeLight + 0.55 * sunLight * max(sun.y, 0.0));
    vec3 outside = mix(ground, domeLight, 0.5 + 0.5 * n.y);
    vec2 side = normalize(sun.xz + 0.0001);
    outside += (0.06 * sunLight + 0.08 * airLight) * max(dot(n.xz, side), 0.0);
    vec3 indoor = (0.15 * domeLight - 0.20 * flashLight() + 0.05 * sunLight) * (0.86 + 0.14 * n.y);
    return mix(indoor, outside * (1.0 - 0.20 * smoothstep(0.6, 1.0, daylight())), open);
}
