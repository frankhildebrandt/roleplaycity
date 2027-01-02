// Streets on the grid of Klint. Their meshes carry no coordinates, so the cross-section follows from the grid itself and
// the colour tells them from other roads. Keep colours and measures in step with klint/lanes/profile.lua.
const vec3 AVENUE = vec3(0x5f, 0x5d, 0x5a) / 255.0, STREET = vec3(0x5f, 0x5d, 0x5b) / 255.0;
const vec3 BRIDGE = vec3(0x5f, 0x5d, 0x59) / 255.0, HIGHWAY = vec3(0x4f, 0x4e, 0x4c) / 255.0;
const float KERB = 7.5, LANE_LINE = 3.65, STOP_LINE = 12.6, STRETCH = 17.4;

bool isHighway();

bool painted(vec3 color) {
    return all(lessThan(abs(tint.rgb - color), vec3(0.0015)));
}

// Curved streets follow no grid, so they only share the tone.
bool cityRoad() {
    return painted(AVENUE) || painted(BRIDGE) || painted(STREET) || painted(HIGHWAY) || isHighway();
}

// Metres from the centreline and from the nearest crossing, the size of a pixel both ways, a number for the half of the
// road and the metres along it in the world.
struct Avenue {
    float across, along, side, station;
    vec2 pixel;
    bool inbound;
};

// Every bridge runs along X over a place where its streets would cross.
Avenue avenueHere(bool bridge) {
    vec2 from = mod(position.xz + vec2(24.0, 72.0), 96.0) - 48.0;
    vec2 pixel = abs(vec2(stepX.x, stepX.z)) + abs(vec2(stepY.x, stepY.z));
    bool column = !bridge && abs(from.x) < abs(from.y);
    vec2 place = column ? from : from.yx;
    float street = floor((column ? position.x : position.z + 48.0) / 96.0);
    return Avenue(abs(place.x), bridge ? 48.0 : abs(place.y), 2.0 * street + step(0.0, place.x) + (column ? 0.0 : 999.0),
                  column ? position.z : position.x, column ? pixel : pixel.yx, (from.x * from.y > 0.0) == column);
}

// Two lanes run each way. Tyres polish a pair of tracks, and oil drips between them.
float laneMiddle(float across) {
    return abs(across - (across < LANE_LINE ? 1.85 : 5.4));
}

float wheelPath(float middle) {
    return 1.0 - smoothstep(0.16, 0.56, abs(middle - 0.82));
}

float oilStrip(float middle) {
    return 1.0 - smoothstep(0.08, 0.52, middle);
}

// The share of a pixel that a line covers. It fades instead of breaking up once it is thinner than the pixel.
float hairline(float from, float halfWidth, float pixel) {
    float size = max(pixel, 0.004);
    return clamp((halfWidth - abs(from)) / size + 0.5, 0.0, 1.0) * min(1.0, 2.0 * halfWidth / size);
}

// A saw cut around a rectangle in metres, closed with fresh or faded asphalt and sealed along its edge.
float cutOut(vec2 from, vec2 halfSize, float pixel, float tone, inout vec3 color) {
    vec2 edge = abs(from) - halfSize;
    float outside = max(edge.x, edge.y), inside = clamp(0.5 - outside / max(pixel, 0.01), 0.0, 1.0);
    color *= mix(1.0, tone, inside) * (1.0 - 0.45 * hairline(outside, 0.022, pixel));
    return inside;
}

// Each arm of a crossing holds two stretches behind its stop line. Either may have a trench for pipes, along the lane or
// across it, and a smaller pit. All of them end inside their stretch.
float repairs(Avenue road, float ragged, inout vec3 color) {
    float behind = road.along - STOP_LINE - 0.5, second = step(STRETCH, behind), pixel = max(road.pixel.x, road.pixel.y);
    if (behind < 0.0) return 0.0;
    vec2 key = vec2(2.0 * floor((road.station + 24.0) / 48.0) + second, road.side);
    float size = grain(key + 3.1), place = grain(key + 17.7), kind = grain(key + 41.3);
    vec2 here = vec2(road.across, behind - STRETCH * second) + 0.02 * ragged;
    float closed = 0.0;
    if (kind < 0.34) closed = cutOut(here - vec2(5.3 + 0.9 * place, 8.7), vec2(0.42, 3.0 + 5.4 * size), pixel, 0.70, color);
    else if (kind < 0.50) closed = cutOut(here - vec2(3.3, 1.0 + 15.0 * place), vec2(3.5, 0.55), pixel, 0.76, color);
    if (size > 0.42) {
        vec2 middle = vec2(mix(1.6, 5.6, grain(key + 77.0)), 2.0 + 13.4 * grain(key + 91.0));
        float tone = kind > 0.72 ? 1.13 : 0.66;
        closed = max(closed, cutOut(here - middle, vec2(0.6, 0.5) + vec2(0.7, 1.2) * place, pixel, tone, color));
    }
    return closed;
}

// Traffic crosses a junction every way, so it stays plain apart from one pit in some of them.
void junction(Avenue road, float ragged, inout vec3 color) {
    vec2 centre = floor((position.xz + vec2(24.0, 72.0)) / 96.0);
    vec2 at = mod(position.xz + vec2(24.0, 72.0), 96.0) - 48.0, size = vec2(grain(centre + 7.0), grain(centre + 23.0));
    if (size.x + size.y > 1.0) return;
    vec2 middle = 6.0 * vec2(grain(centre + 61.0), grain(centre + 83.0)) - 3.0;
    cutOut(at - middle + 0.02 * ragged, vec2(0.7) + 1.3 * size, max(road.pixel.x, road.pixel.y), 0.74, color);
}

// Bitumen seals the seams between the paver's strips and the cracks that frost opens across the road.
// The red part is sealed, the green one still open.
vec2 cracks(Avenue road, vec4 bends, float ragged) {
    float stretch = floor(road.station / 13.0), cell = floor(road.station / 8.0);
    float seam = road.across - (road.across < 2.1 ? 0.46 : 3.98) + 0.30 * (bends.g - 0.5) + 0.018 * ragged;
    float state = grain(vec2(stretch, road.side + 5.0));
    vec2 sealing = vec2(step(state, 0.45), step(0.45, state) * step(state, 0.85));
    vec2 found = sealing * vec2(hairline(seam, 0.032, road.pixel.x), hairline(seam, 0.007, road.pixel.x));
    vec2 key = vec2(cell, road.side + 11.0);
    float from = road.station - 8.0 * (cell + 0.3 + 0.4 * grain(key)) + 2.4 * (bends.r - 0.5) + 0.03 * ragged;
    float kind = grain(key + 29.0), reach = step(abs(road.across - 7.5), 3.0 + 9.0 * grain(key + 53.0));
    vec2 open = vec2(step(kind, 0.30), step(0.30, kind) * step(kind, 0.62)) * reach;
    return max(found, open * vec2(hairline(from, 0.034, road.pixel.y), hairline(from, 0.007, road.pixel.y)));
}

// Tone and gloss across the road between two stop lines: repairs, tracks, oil, seams, rubber before the stop line and dirt by the kerb.
void avenueWear(Avenue road, vec4 bends, float ragged, inout vec3 color, inout float gloss) {
    if (road.along < STOP_LINE) {
        junction(road, ragged, color);
        return;
    }
    if (road.across > KERB) return;
    float clear = smoothstep(STOP_LINE, STOP_LINE + 2.2, road.along) * (1.0 - smoothstep(0.7, 2.0, road.pixel.x));
    float closed = repairs(road, ragged, color);
    float middle = laneMiddle(road.across), wheel = wheelPath(middle), oil = oilStrip(middle);
    float uneven = 0.65 + 1.4 * (bends.a - 0.5);
    color *= 1.0 + clear * (0.15 * wheel - 0.20 * oil * uneven);
    vec2 split = cracks(road, bends, ragged) * clear * (1.0 - closed);
    color = mix(color, vec3(0.15, 0.15, 0.155), 0.82 * split.r);
    color *= 1.0 - 0.55 * split.g;
    if (road.inbound) {
        float braking = smoothstep(STOP_LINE + 0.1, STOP_LINE + 1.2, road.along) * (1.0 - smoothstep(16.0, 27.0, road.along));
        color *= 1.0 - 0.30 * braking * wheel * uneven;
    }
    float dirt = clear * smoothstep(6.1, 7.4, road.across + 1.5 * (bends.r - 0.5));
    color *= mix(vec3(1.0), vec3(0.62, 0.59, 0.53), dirt);
    gloss += clear * (0.05 * wheel + 0.05 * oil) + 0.16 * split.r - 0.05 * dirt;
}
