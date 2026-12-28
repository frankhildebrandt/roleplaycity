// The nearest lamps of a frame. Keep the structure in step with native/graphics/lamps.hpp.
struct Lamp {
    vec3 position;
    float core;     // one over the squared distance at which the light has halved
    vec3 light;
    float edge;     // one over the squared reach
    float place;    // in the atlas of depth cubes
    float shade;    // strength of that shadow
    float halo;
    float spare;
};
#ifdef RPC_GPU
layout(std140) readonly buffer Lamps {
#else
layout(std140) uniform Lamps {
#endif
    vec4 lampGrid[2];   // corner and cell size per grid, first size zero when no lights reach the view
    Lamp lamp[255];
};
