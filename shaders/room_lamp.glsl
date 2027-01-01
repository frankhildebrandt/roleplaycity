// Match the reserved glass palette in klint/window_rooms.lua. Other towns keep their original selection.
int roomStyle() {
    ivec3 rgb = ivec3(round(tint.rgb * 255.0));
    int style = rgb.b - rgb.r - 24;
    if (rgb.r < 40 || rgb.r > 72 || (rgb.r & 7) != 0 || rgb.g != rgb.r + 16) return -1;
    return style >= 0 && style <= 12 ? style : -1;
}

const int bedroom = 4, boardroom = 5, workshop = 6, warehouse = 7, reading = 8, suite = 9, club = 10, stairwell = 11, bare = 12;

// Most rooms have warm bulbs, a quarter of them cold ones. The number of the room decides. Bedrooms have reading lamps,
// work rooms tubes and clubs coloured light.
vec3 bulbOf(float seed, int style, bool assigned) {
    if (style == club) return mix(vec3(1.8, 0.14, 0.53), vec3(0.29, 0.41, 2.3), seed);
    if (style == suite || style == bedroom) return vec3(1.54, 0.74, 0.31);
    if (assigned && (style == 3 || style == boardroom || style == workshop || style == warehouse)) return vec3(0.85, 1.0, 1.18);
    return mix(vec3(1.56, 0.85, 0.37), vec3(0.71, 0.96, 1.17), step(0.75, fract(seed * 5.31)));
}

// How bright a room is while its lamp is on.
float bulbPower(float seed) {
    return 0.76 + 0.40 * fract(seed * 7.1);
}
