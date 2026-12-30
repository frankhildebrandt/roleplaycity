// Drops send sunlight back in a circle around the point opposite the sun. The strength for the viewer comes from
// games/linden/environment/view.lua.

// The colours across a bow, blurred by the width of the sun: blue at zero, red at one.
vec3 bowColors(float place) {
    vec3 from = (place - vec3(0.92, 0.55, 0.08)) / vec3(0.40, 0.33, 0.36);
    return exp(-from * from);
}

// Light from a curtain of rain this thick. The bow stands at 42 degrees with red outside, and the air inside of it is
// brighter. Heavy rain adds a second, fainter bow at 51 degrees with its colours reversed.
vec3 rainbowLight(vec3 ray, float rain) {
    if (rainbow <= 0.0) return vec3(0.0);
    float away = degrees(acos(clamp(-dot(ray, skySun.xyz), -1.0, 1.0)));
    if (away > 57.0) return vec3(0.0);
    vec3 first = bowColors((away - 40.6) / 1.8) + 0.16 * (1.0 - smoothstep(39.0, 42.0, away));
    vec3 second = bowColors((53.4 - away) / 3.0) * smoothstep(1.2, 3.6, rain);
    return throughAir(max(skySun.y, 0.0)) * (0.10 * rainbow) * (first + 0.26 * second);
}
