vec3 dented(vec3 n, float height);

int material();
int zoneOf(int role);

// Finishes four and five of the garment surface. Lua adds them above the pattern, see
// games/linden/character/fabrics.lua. Five keeps the collar and cuffs in contrasting rib.
// A zone that the tailor dyed or cut from another material leaves the hide.
bool hide() {
    if (surface != 15 || detail.w <= 4194304.0) return false;
    int role = int(round(secondary.x)), zone = zoneOf(role);
    if (zones[zone].w > (zone == 0 ? 1.0 : 0.0)) return false;
    return detail.w <= 5242880.0 || role != 1;
}

// A cloth chosen for the whole garment brings its own relief and gloss.
bool leather() {
    return hide() && material() == 0;
}

// The hide keeps its dye in the lapels and bindings. Studs, buckles and zips are polished steel.
vec2 leatherFolds();
vec3 leatherColor(int role, vec3 hide) {
    if (role == 4) return vec3(0.56, 0.58, 0.61);
    float worn = 1.0 + 0.16 * tissue(rest * 23.0) + 0.10 * tissue(rest * 71.0) + 0.28 * leatherFolds().x;
    return hide * worn * (role == 0 ? 1.0 : 0.80);
}

// Sleeves crease across the arm, which hangs at a fixed angle in the bind pose. The body folds more softly.
// The ridges lie in x as a share, the height of the hide in y in metres.
vec2 leatherFolds() {
    vec3 p = vec3(abs(rest.x), rest.y, rest.z);
    float along = dot(p, vec3(0.68, -0.68, -0.28)), across = dot(p, vec3(0.70, 0.70, 0.0));
    float bend = tissue(vec3(across * 12.0, along * 8.0, p.z * 12.0) + 5.0);
    float wide = tissue(vec3(along * 33.0 + 1.5 * bend, across * 8.0, p.z * 9.0));
    float narrow = tissue(vec3(along * 68.0 + 2.4 * bend, across * 15.0, p.z * 16.0) + 9.0);
    // Round off the ridges, a hide never folds to a sharp edge.
    float sleeve = 1.05 - 1.4 * sqrt(wide * wide + 0.0024) - 0.9 * sqrt(narrow * narrow + 0.0040);
    float body = tissue(vec3(p.x * 9.0, p.y * 17.0 + p.x * 8.0, p.z * 9.0) + 3.0);
    float arm = smoothstep(0.155, 0.235, p.x);
    return vec2(arm * smoothstep(0.55, 0.95, sleeve), mix(0.0040 * body, 0.0066 * sleeve * sleeve, arm));
}

// Pebbled grain on top of the folds. It fades before its cells get smaller than a pixel.
vec3 leatherNormal(vec3 n) {
    if (int(round(secondary.x)) == 4) return n;
    float close = 1.0 - smoothstep(0.0005, 0.0017, length(fwidth(rest)));
    float height = leatherFolds().y;
    if (close > 0.0) height += 0.00016 * close * (tissue(rest * 560.0) + 0.5 * tissue(rest * 1130.0));
    return dented(n, height);
}

// A waxed hide has a narrow highlight within a broad sheen. Steel only has the narrow one.
float leatherGloss(vec3 n, vec3 v, vec3 l) {
    float light = clamp(dot(n, l) * 4.0, 0.0, 1.0);
    float reflection = max(dot(n, normalize(l + v)), 0.0);
    if (int(round(secondary.x)) == 4) return light * 0.72 * pow(reflection, 64.0);
    return light * (0.17 * pow(reflection, 46.0) + 0.15 * pow(reflection, 9.0));
}
