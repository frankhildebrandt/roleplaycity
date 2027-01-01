// The nearest lamps of a frame. Keep the structure in step with native/graphics/lamps.hpp.
struct Lamp {
    vec3 position;
    float core;     // one over the squared distance at which the light has halved
    vec3 light;
    float edge;     // one over the squared reach
    float place;    // in the atlas of depth cubes, -1 for none, below that one of the spots
    float shade;    // strength of that shadow
    float halo;     // one for lamps in the open, two for those of a skyline, which burn whenever the street lamps do
    float mover;    // row of its cube of people and vehicles plus the strength of their shadow, -1 for none
};
// The direction of a lamp that shines only one way. Keep the structure in step with native/graphics/spots.hpp.
struct Spot {
    vec3 axis;
    float stop;     // metres to the first wall
    float slope;    // half the width at a distance of one
    float lift;     // slope of the line above which a dipped headlight stays dark
    float twin;     // half the distance between two headlights
    float picture;  // in the last layer of the atlas
    float shade;    // strength of that shadow
    float range;
    vec2 right;     // level direction to the right of the axis, x and z
};
#ifdef RPC_GPU
layout(std140) readonly buffer Lamps {
#else
layout(std140) uniform Lamps {
#endif
    vec4 lampGrid[2];   // corner and cell size per grid, first size zero when no lights reach the view
    Spot spots[24];
    uvec4 moverCells[48];   // where the cubes of people and vehicles hold anything, a bit per cell
#ifdef RPC_GPU
    Lamp lamp[];
#else
    Lamp lamp[255];
#endif
};
