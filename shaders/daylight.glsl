// Compute from frame constants without moving four extra colours through every triangle.
vec3 sunLight;
vec3 domeLight;
vec3 airLight;
vec3 zenithLight;

void setDaylight() {
    sunLight = sunColor();
    domeLight = domeColor();
    airLight = horizonColor();
    zenithLight = zenithColor();
}

// Share of the sky that has become one closed cover of cloud.
float closedSky() {
    return smoothstep(0.55, 1.0, weather.x);
}

// Light through a closed cover, whose density varies from place to place.
vec3 overcastLight(float density) {
    return airLight * (0.80 + 1.05 * (density - 0.45)) * (1.0 - 0.18 * weather.y);
}
