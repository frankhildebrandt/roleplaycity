// The volume of light from windows, on the lower layers of the skylight grid. Keep in step with native/gpu/window_light.hpp.
const float glowCells = 288.0, glowLayers = 20.0;
const float REACH = 7.5;    // metres after which the light of a window has faded

// Colours are stored as shares of these two bulbs.
const vec3 warmBulb = vec3(1.56, 0.85, 0.37), coolBulb = vec3(0.71, 0.96, 1.17);
