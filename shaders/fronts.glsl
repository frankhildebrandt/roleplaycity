// The weather at a place, from the cells that cross the islands. The same formulas as in
// games/linden/environment/cells.lua, whose view.lua prepares the numbers.
const float CLOUD_BASE = 1290.0;    // metres, the height of the layer in clouds.glsl
const float MIST_TOP = 150.0;
const float DRYING = 240.0, GATHERING = 90.0;

float ease(float t) {
    t = clamp(t, 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

// The share of a cell at this distance in radii, for its cloud, rain, fog and thunder.
vec4 withinFront(float distance) {
    vec4 t = clamp((vec4(1.6, 1.0, 1.2, 0.8) - distance) / vec4(0.7, 0.4, 0.8, 0.4), 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

// The wet ground below a cell and on the trail behind it.
float frontMoisture(vec4 spot, vec4 way, vec2 from, float distance) {
    float speed = length(way.xy), ahead = dot(from, way.xy) / speed;
    float aside2 = max(distance * distance - ahead * ahead, 0.0);
    float chord2 = max(0.36 * spot.z * spot.z - aside2, 0.0);
    float lag = max(-ahead - sqrt(chord2), 0.0) / speed;
    float nearest = lag > 0.0 ? sqrt(aside2 + chord2) : distance;
    return way.w * ease((spot.w - lag) / GATHERING) * max(1.0 - (lag + way.z) / DRYING, 0.0) *
           withinFront(nearest / spot.z).y;
}

// Raise the values of a place to those of the first cells in the list.
void crossCells(int count, vec2 place, inout vec4 air, inout float storms) {
    for (int i = 0; i < count; ++i) {
        vec4 spot = front[3 * i], way = front[3 * i + 1];
        vec2 from = place - spot.xy;
        float distance = length(from);
        if (distance > 1.6 * spot.z + DRYING * length(way.xy)) continue;
        vec4 share = front[3 * i + 2] * withinFront(distance / spot.z);
        air = max(air, vec4(share.xyz, frontMoisture(spot, way, from, distance)));
        storms = max(storms, share.w);
    }
}

// From here on "weather" and "thunder" describe this place instead of the one of the viewer.
void visitWeather(vec2 place) {
    if (frontCount == 0) return;
    weather = baseWeather;
    thunder = baseThunder;
    crossCells(frontCount, place, weather, thunder);
}

// The weather that raises the waves. It ignores the choice of the viewer, so they are equally high for everybody.
// Every vertex passes all cells. Pixels take their colour and foam from visitWeather(), which has already done so.
vec4 weatherAtSea(vec2 place) {
    vec4 air = seaWeather;
    float storms = 0.0;
    crossCells(seaFronts, place, air, storms);
    return air;
}

// How much rain and fog a view crosses on its way, in metres of their full strength. A cell thins out from its middle
// to its edge. Clear air hides the far ones.
vec2 crossedFronts(vec3 ray, float reach) {
    vec2 sum = vec2(0.0);
    float level = max(length(ray.xz), 0.001);
    vec2 ahead = ray.xz / level;
    vec2 roof = vec2(CLOUD_BASE / (max(ray.y, 0.0) + 0.10), 1.0e6), floors = vec2(0.0);
    if (ray.y > 0.0) roof.y = max(MIST_TOP - eye.y, 0.0) / ray.y * level;
    else floors.y = max(eye.y - MIST_TOP, 0.0) / max(-ray.y, 0.0001) * level;
    vec2 last = min(roof, vec2(reach * level));
    for (int i = 0; i < frontCount; ++i) {
        vec4 spot = front[3 * i];
        vec2 from = (eye.xz - spot.xy) / spot.z;
        float middle = -dot(from, ahead), miss2 = dot(from, from) - middle * middle;
        if (miss2 >= 1.0) continue;
        float wide = sqrt(1.0 - miss2);
        vec2 a = clamp(floors / spot.z, middle - wide, middle + wide) - middle;
        vec2 b = clamp(last / spot.z, middle - wide, middle + wide) - middle;
        vec2 depth = max((1.0 - miss2) * (b - a) - (b * b * b - a * a * a) / 3.0, 0.0) * spot.z / level;
        float distant = max(middle - wide, 0.0) * spot.z;
        vec2 share = front[3 * i + 2].yz;
        sum += vec2(share.x, share.y * share.y * share.y) * depth * exp(-0.00016 * distant);
    }
    return sum;
}
