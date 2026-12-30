// The materials that mirror the scenery: painted windows with their rooms, water and the sky. They need the largest part of
// the program for scenery and would slow every other surface down, so on a GPU shaders/mirror.fs draws them on its own.
// Keep the tags in step with isMirror in native/graphics/geometry.cpp.
bool mirrorTag(int tag) {
    return tag == 0x03 || (tag >= 0x06 && tag <= 0x0b) || tag == 0x15 || tag == 0x16 || tag == 0x19 || tag == 0x1a;
}

// Whether the program at hand never draws this material. With a constant tag the compiler drops everything behind it.
bool drawnElsewhere(int tag) {
#if !defined(RPC_GPU) || defined(RPC_FADE)
    return false;
#elif defined(RPC_MIRROR)
    return !mirrorTag(tag);
#else
    return mirrorTag(tag);
#endif
}
