// What a program draws: 0 painted geometry, 1 to 11 and 14 to 19 parts of a figure, 12 textured objects and 13 rain. With
// a constant the compiler drops everything that only other surfaces need, and all pixels get faster.
#ifdef RPC_SURFACE
uniform int submitted;      // keeps the layout of the draw block
const int surface = RPC_SURFACE;
#else
uniform int surface;
#endif
