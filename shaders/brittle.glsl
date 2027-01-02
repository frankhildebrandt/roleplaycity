// How easily the edges of a surface break, from zero for paint, glass and leaves to one for stone. The alpha
// of the recorded colour keeps it for chipped.fs. Shelter runs from zero in the open to one in a room, where
// plaster keeps crisp edges. Exterior walls wear in any case. Cut stone on a building keeps its edges better than paving.
float brittleness(int tag, float shelter) {
    int layer = tag >= 0x36 && tag <= 0x3a ? tag - 0x30 : tag - 0x20;
    if (tag == 0x36) return 0.35;
    if (layer == CONCRETE || layer == ROCK || tag == 0x17) return 1.0;
    if (layer == BRICK || tag == 0x3c || tag == 0x1e) return 0.8;
    if (layer == PLASTER) return tag < 0x30 && shelter > 0.5 ? 0.0 : 0.6;
    if (layer == ROOF || tag == 0x14) return 0.5;
    return layer == PLANKS ? 0.3 : 0.0;
}
