// Compute from frame constants without moving four extra colours through every triangle.
vec3 sunLight;
vec3 domeLight;
vec3 airLight;      // clear air near the horizon, which ignores passing showers
vec3 zenithLight;
// The sun below or close to the horizon, which ignores passing showers as well.
vec3 lateLight;     // on clouds and in the upper air
vec3 emberLight;    // in the lowest air towards the sun
vec3 coverLight;    // the light below a closed cover of clouds at the current place

void setDaylight() {
    sunLight = sunColor();
    domeLight = domeColor();
    zenithLight = zenithColor();
    coverLight = airLight = horizonColor();
    lateLight = afterglow.rgb * late();
    emberLight = duskGlow.rgb * late();
    if (frontCount == 0) return;
    vec4 local = weather;
    float loud = thunder;
    weather = baseWeather;
    thunder = baseThunder;
    airLight = horizonColor();
    lateLight = afterglow.rgb * late();
    emberLight = duskGlow.rgb * late();
    weather = local;
    thunder = loud;
}

// Clouds stay dark in front of the stars. The light that helps the eye in moonless nights is only for the ground.
vec3 cloudDome() {
    return domeLight * (1.0 - 0.66 * (nightfall() - moonlight()));
}

// The light at a place under its own weather.
void setDaylight(vec2 place) {
    visitWeather(place);
    setDaylight();
}

// Share of the sky that has become one closed cover of cloud.
float closedSky() {
    return smoothstep(0.55, 1.0, weather.x);
}

// Light through a closed cover, whose density varies from place to place. Rain clouds look darkest from dry places.
vec3 overcastLight(float density) {
    return coverLight * (0.80 + 1.05 * (density - 0.45)) * (1.0 - 0.18 * weather.y - 0.34 * max(weather.y - weatherHere.y, 0.0));
}
