// How easily the edges of a surface break, from zero for paint, glass and leaves to one for stone. The alpha
// of the recorded colour keeps it for chipped.fs.
float brittleness(int tag) {
    int layer = tag >= 0x36 && tag <= 0x3a ? tag - 0x30 : tag - 0x20;
    if (layer == CONCRETE || layer == ROCK || tag == 0x17) return 1.0;
    if (layer == BRICK || tag == 0x3c || tag == 0x1e) return 0.8;
    if (layer == PLASTER) return 0.6;
    if (layer == ROOF || tag == 0x14) return 0.5;
    return layer == PLANKS ? 0.3 : 0.0;
}
