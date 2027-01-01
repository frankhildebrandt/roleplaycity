float sheltered = 0.0;      // how far this place lies inside a building, set by main()
#ifdef RPC_GPU
uniform sampler3D windowVolume;

#include "window_reach.glsl"
#include "neon_light.glsl"
const float GLOW = 2.2;     // the patch in front of a window compared with the look of the room behind it
const float VIEW = 1.3;     // light through a clear pane compared with the plain sky, with all that the street sends back
const float NEON = 5.0;     // the light of a tube compared with its own look

// What the volume holds here. It ends softly at the border of the block of air around the player.
vec4 throughWindows() {
    vec3 q = (position - skylight.xyz) / vec3(span, voxel * glowLayers, span);
    vec3 border = clamp(vec3(16.0, 7.0, 16.0) * min(q, 1.0 - q), 0.0, 1.0);
    float inside = min(border.x, border.z) * (q.y < 0.5 ? step(0.0, q.y) : border.y);
    float layer = clamp(q.y * glowLayers, 0.5, glowLayers - 0.5);
    return inside == 0.0 ? vec4(0.0) : inside * texture(windowVolume, vec3(q.xz, layer / (glowLayers + neonLayers)));
}

// The light of tubes and letters. Look it up a little in front of the surface, so a wall takes it from its own side and
// what turns away gets less.
vec3 neonLight(vec3 n) {
    float night = neon * skySun.w;
    if (night == 0.0) return vec3(0.0);
    vec3 q = (position + 0.6 * n - skylight.xyz - vec3(0.0, neonFloor, 0.0)) / vec3(span, neonVoxel * neonLayers, span);
    vec3 border = clamp(vec3(16.0, 7.0, 16.0) * min(q, 1.0 - q), 0.0, 1.0);
    float inside = border.x * border.y * border.z;
    if (inside == 0.0) return vec3(0.0);
    float layer = glowLayers + clamp(q.y * neonLayers, 0.5, neonLayers - 0.5);
    return NEON * night * inside * texture(windowVolume, vec3(q.xz, layer / (glowLayers + neonLayers))).rgb;
}

// Where most of the light comes from, for the given sum of its shares.
vec3 fromWindow(vec4 stored, float strength) {
    vec2 toward = stored.zw / strength;
    return vec3(toward.x, sqrt(max(1.0 - dot(toward, toward), 0.0)), toward.y);
}

// The light that lit windows throw out here at dusk, and where most of it comes from.
LampRay windowRay() {
    float night = windowGlow * (1.0 - smoothstep(-0.12, 0.10, skySun.y));
    LampRay ray = LampRay(vec3(0.0, 1.0, 0.0), vec3(0.0), vec3(0.0));
    if (night == 0.0) return ray;
    vec4 light = throughWindows();
    float day = daylightIn(light), warm = max(light.x - day, 0.0), cool = max(light.y, 0.0);
    if (warm + cool < 0.0005) return ray;
    ray.direction = fromWindow(light, warm + cool + day);
    ray.energy = GLOW * night * (warm * warmBulb + cool * coolBulb);
    return ray;
}

// The daylight that falls through clear panes into a room. Sun that shines straight in lights the floor, and the floor
// everything around it.
LampRay daylightRay() {
    LampRay ray = LampRay(vec3(0.0, 1.0, 0.0), vec3(0.0), vec3(0.0));
    if (windowDay * sheltered == 0.0 || pass > 1) return ray;
    vec4 light = throughWindows();
    float day = daylightIn(light);
    if (day < 0.0005) return ray;
    ray.direction = fromWindow(light, day);
    float straight = max(dot(ray.direction.xz, sun.xz), 0.0);
    vec3 view = domeLight + sunLight * (0.16 * max(sun.y, 0.0) + 0.22 * straight);
    ray.energy = VIEW * sheltered * day * view;
    return ray;
}

// Lamps look weak beside a bright window. Walls and ceiling throw the light of a lamp back, so indoors it needs less.
float lampsBeside(LampRay daylight) {
    return (1.0 - 0.60 * sheltered) * (1.0 - 0.85 * smoothstep(0.0, 0.55, luma(daylight.energy)));
}
#else
LampRay windowRay() {
    return LampRay(vec3(0.0, 1.0, 0.0), vec3(0.0), vec3(0.0));
}

LampRay daylightRay() {
    return windowRay();
}

vec3 neonLight(vec3 n) {
    return vec3(0.0);
}

float lampsBeside(LampRay daylight) {
    return 1.0;
}
#endif
