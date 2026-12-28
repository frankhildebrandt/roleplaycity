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
