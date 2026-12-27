// One light for the whole frame, handed from the vertex to the fragment shader.
flat out vec3 sunLight;
flat out vec3 domeLight;
flat out vec3 airLight;
flat out vec3 zenithLight;

void setDaylight() {
    sunLight = sunColor();
    domeLight = domeColor();
    airLight = horizonColor();
    zenithLight = zenithColor();
}
