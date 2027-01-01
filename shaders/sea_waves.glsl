// The shape of the sea, shared by both stages. It depends on the shared clock and on the weather at each place, so all
// players see the same wave. The same formulas as in games/linden/diving/waves.lua.
// The still level matches Terrain.sea in games/linden/island/terrain.lua.
const float SEA = -3.0;
const float SURF_PERIOD = 7.4;

// Long swell outlasts the wind that made it. Short wind waves follow cloud and rain at once.
vec2 seaState(vec4 air) {
    float swell = 0.33 + 0.20 * air.x + 0.32 * air.y + 0.15 * air.w;
    float wind = 0.13 + 0.34 * air.x * (1.0 - 0.65 * air.z) + 0.64 * air.y;
    return clamp(vec2(swell, wind), 0.0, 1.0);
}

// Direction, wave number and angular speed of each train in deep water, then its height from swell and wind.
const int TRAINS = 5;
const vec4 train[TRAINS] = vec4[TRAINS](
    vec4(-0.9600, 0.2800, 0.1208, 1.0887), vec4(-0.9989, -0.0478, 0.1904, 1.3667),
    vec4(-0.7162, 0.6979, 0.3307, 1.8011), vec4(-0.8931, -0.4499, 0.5027, 2.2206),
    vec4(-0.2880, 0.9576, 0.7570, 2.7251));
const vec2 trainHeight[TRAINS] = vec2[TRAINS](
    vec2(0.42, 0.16), vec2(0.24, 0.17), vec2(0.06, 0.27), vec2(0.00, 0.19), vec2(0.00, 0.12));

// Height and slope of the crossing trains. Waves shorter than a pixel would only shimmer, so they fade out.
vec3 openWaves(vec2 p, vec2 state, float pixel) {
    vec3 sum = vec3(0.0);
    for (int i = 0; i < TRAINS; ++i) {
        vec4 wave = train[i];
        float height = dot(trainHeight[i], state) * (1.0 - smoothstep(0.7, 2.2, wave.z * pixel));
        float phase = wave.z * dot(wave.xy, p) - wave.w * time;
        float peak = 0.9 * height * wave.z;
        sum.x += height * (cos(phase) + peak * cos(2.0 * phase));
        sum.yz -= wave.xy * (height * wave.z * (sin(phase) + 2.0 * peak * sin(2.0 * phase)));
    }
    return sum;
}

// Close to the shore every wave turns towards the beach and slows down over the rising bed.
// Whole numbers count the crests. The fraction runs from one trough to the next.
float surfCycle(vec2 p, float offshore) {
    float bend = 0.30 * sin(0.0175 * p.x + 1.3 * sin(0.0120 * p.y)) + 0.24 * sin(0.0244 * p.y - 0.0103 * p.x);
    return time / SURF_PERIOD + 2.41 * (sqrt(offshore + 2.0) - 1.414) / SURF_PERIOD + bend;
}

// Waves come in sets. Some are twice as strong as others, and none has the same height along its crest.
float surfStrength(float number) {
    return 0.64 + 0.36 * sin(2.4 * number) * sin(0.77 * number + 1.0);
}

// How far up the highest waves of this weather run on a beach, in metres above the still water.
float surfTop(vec4 air, float exposure) {
    return mix(0.10, 0.58, seaState(air).x) * exposure;
}

// Each wave reads the noise of its reach at another place.
vec2 surfShift(float number) {
    return fract(number * vec2(0.3719, 0.2137));
}

// The height one wave reaches, from three samples of noise at that place.
float surfPeak(float number, float top, vec3 cloud) {
    float lobes = 0.6 * (0.72 * cloud.x + 0.28 * cloud.y) + 0.4 * cloud.z;
    return top * surfStrength(number) * (0.15 + 1.75 * lobes);
}

struct Surf {
    float height, slope;    // slope towards the shore
    float broken, phase, front;
};

// Shoaling waves rise, lean forward and break where they outgrow the depth of the water.
Surf shoreWave(vec2 p, float offshore, float power) {
    float cycle = surfCycle(p, offshore), number = floor(cycle), phase = cycle - number;
    float along = 0.78 + 0.22 * sin(dot(p, vec2(0.041, 0.033)) + 1.9 * number);
    float swell = power * (1.0 + 0.35 * exp(-0.04 * offshore)) * (1.0 - smoothstep(90.0, 205.0, offshore));
    float wanted = swell * surfStrength(number) * along, limit = 0.060 * offshore + 0.05;
    float height = wanted * limit / sqrt(sqrt(wanted * wanted * wanted * wanted + limit * limit * limit * limit));
    float mean = 0.5 * swell * limit / sqrt(0.25 * swell * swell + limit * limit);
    float front = mix(0.19, 0.44, smoothstep(8.0, 70.0, offshore));
    float u = phase < front ? phase / front : (1.0 - phase) / (1.0 - front);
    float rise = u * u * (3.0 - 2.0 * u), steep = 6.0 * u * (1.0 - u);
    steep *= phase < front ? 1.0 / front : -1.0 / (1.0 - front);
    float slope = -2.0 * height * rise * steep * 1.205 / (SURF_PERIOD * sqrt(offshore + 2.0));
    return Surf(height * rise * rise - 0.3 * mean, slope, smoothstep(0.80, 1.25, wanted / limit), phase, front);
}

// Foam that a wave leaves on the last metres of water and on the sheet behind it.
// It spreads over the rest of the wave before, so no edge shows where the next wave arrives along the shore.
float surfApron(vec2 p) {
    float phase = fract(surfCycle(p, 0.0)), fresh = exp2(-3.0 * phase);
    return 0.10 + 0.50 * fresh * mix(0.125, 1.0, smoothstep(0.0, 0.20, phase));
}

// Trough to crest of the surf in front of the beach.
float surfPower(float swell, float exposure) {
    return mix(0.02, 1.30, swell) * exposure;
}

// The long waves of the open sea hand over to the surf within sight of the shore.
float openShare(float offshore) {
    return mix(0.10, 1.0, smoothstep(35.0, 170.0, offshore)) * smoothstep(1.0, 26.0, offshore);
}

// Coarse distant patches cannot carry waves. Let them sink into a level sheet before the grid changes.
float seaHeight(vec2 p, float offshore, float exposure, float distanceToEye) {
    float reach = 0.040 * (fogDistance > 0.0 ? fogDistance : 3140.0);
    float share = 1.0 - smoothstep(0.55 * reach, reach, distanceToEye);
    if (share <= 0.0) return 0.0;
    vec2 state = seaState(weatherAtSea(p));
    float open = openWaves(p, state, 0.0).x * exposure * openShare(offshore);
    return share * (open + shoreWave(p, offshore, surfPower(state.x, exposure)).height);
}
