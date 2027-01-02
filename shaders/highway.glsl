// Decks and ramps of the expressways count the metres from their middle in blue. Green tells ramps from decks.
// Keep the codes in step with klint/expressway/asphalt.lua and the measures with its neighbour deck.lua.
const float HIGHWAY_REACH = 20.4;

bool tagged(int value);

bool isHighway() {
    return tagged(0x14) && tint.r < 0.05;
}

// Lanes polished in pairs of tracks, a seam beside the lane line and dirt washed against the rail.
void highwayWear(vec4 bends, inout vec3 color, inout float gloss) {
    bool ramp = tint.g > 0.03;
    float across = abs(tint.b - 0.5) * HIGHWAY_REACH, pixel = length(vec2(dFdx(tint.b), dFdy(tint.b))) * HIGHWAY_REACH;
    float middle = ramp ? across : abs(abs(across - 4.59) - 2.05), edge = ramp ? 3.5 : 8.6;
    float near = 1.0 - smoothstep(0.7, 2.0, pixel), uneven = 0.65 + 1.4 * (bends.a - 0.5);
    float wheel = near * wheelPath(middle), oil = near * oilStrip(middle);
    float dirt = near * smoothstep(edge, edge + 0.7, across + 0.8 * (bends.r - 0.5));
    color *= 1.0 + 0.13 * wheel - 0.17 * oil * uneven;
    color *= 1.0 - (ramp ? 0.0 : 0.55) * hairline(across - 4.27 + 0.06 * (bends.g - 0.5), 0.008, pixel);
    color *= mix(vec3(1.0), vec3(0.66, 0.63, 0.57), dirt);
    gloss += 0.05 * wheel + 0.05 * oil - 0.05 * dirt;
}
