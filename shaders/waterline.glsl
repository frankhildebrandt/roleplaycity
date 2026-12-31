const float BED_SCALE = 0.052, GRIT_SCALE = 0.17;
const float WHEEL_DRAINAGE = 0.035;

struct Puddle {
    float depth, line, edge, pool;
};

// How wet open ground is. Salt keeps wheel paths damp as snow replaces rain.
float moisture(float salted) {
    return snow > 0.0 ? mix(weather.w, max(0.55 * salted, 0.5 * weather.w), cold()) : weather.w;
}

// Ground and tyre spray share the same hollows. Only the ground widens the
// waterline with the footprint of a pixel. A tyre samples its point of contact.
Puddle fillPuddle(vec4 bed, vec4 detail, float soak, float drainage, float pixel) {
    float depth = 0.70 * bed.r + 0.17 * bed.a + 0.13 * detail.a - 0.5 - drainage;
    float line = depth - 0.055 - 0.32 * (1.0 - soak);
    float edge = 0.025 + min(0.08, 0.36 * pixel);
    float pool = smoothstep(-edge, edge, line) * smoothstep(0.45, 0.70, soak);
    return Puddle(depth, line, edge, pool * (1.0 - cold()));
}
