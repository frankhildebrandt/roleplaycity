// The volume of light from windows, on the lower layers of the skylight grid. Keep in step with native/gpu/window_light.hpp.
const float glowCells = 288.0, glowLayers = 20.0;
const float REACH = 7.5, DAYREACH = 13.0;   // metres after which the light of a window has faded, outside and in a room

// Colours are stored as shares of these two bulbs. Daylight counts below zero in the second share and above it in the
// first, so both kinds of light fit into one volume. They only meet below a porch at dusk.
const vec3 warmBulb = vec3(1.56, 0.85, 0.37), coolBulb = vec3(0.71, 0.96, 1.17);

float daylightIn(vec4 stored) {
    return max(-stored.y, 0.0);
}
