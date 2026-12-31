// A GPU keeps room for the largest part of a program at every pixel, even where nothing needs it. So each kind of painted
// geometry has a small program of its own there, which defines RPC_KIND, and textured objects and rain have one for their
// surface. Vehicles carry rain and dirt on any material and share the program for lacquer.
// Keep the tags in step with layerOf in native/graphics/layers.cpp.
const int WALLS = 0, LACQUER = 1, GROUND = 2, WINDOWS = 3, WATER = 4, SKY = 5;

int kindOf(int tag) {
    if (tag == 0x08) return SKY;
    if (tag == 0x03 || tag == 0x06 || tag == 0x07) return WATER;
    if ((tag >= 0x09 && tag <= 0x0b) || tag == 0x15 || tag == 0x16 || tag == 0x19 || tag == 0x1a) return WINDOWS;
    if (tag == 0x10 || tag == 0x11 || tag == 0x14 || tag == 0x17 || tag == 0x1e || tag == 0x1f) return GROUND;
    return tag == 0x3d ? LACQUER : WALLS;
}

#if !defined(RPC_GPU) || (defined(RPC_FADE) && !defined(RPC_PANE))
// The OpenGL reference and the change between two levels of detail draw everything with a single program.
#include "surface.glsl"
const bool vehicles = true;
bool drawnElsewhere(int tag) { return false; }
#else
#ifndef RPC_SURFACE
#define RPC_SURFACE 0
#endif
#ifndef RPC_KIND
#define RPC_KIND WALLS
#endif
#include "surface.glsl"
const bool vehicles = surface == 0 && RPC_KIND == LACQUER;

// Whether the program at hand never draws this material. With a constant tag the compiler drops everything behind it.
bool drawnElsewhere(int tag) {
    int kind = kindOf(tag);
    return surface != 0 || (kind != RPC_KIND && !(vehicles && kind == WALLS));
}
#endif
