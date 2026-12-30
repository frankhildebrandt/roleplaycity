#version 330

// Two vectors for each stamp: its place, first radius and slope, then length of the wave, foam, life and time of birth.
// See native/graphics/stamps.hpp.
layout(std140) readonly buffer Ripples {
    vec4 stamps[];
};
uniform vec4 map;           // corner and metres per side
uniform float time;
out vec2 spot;              // metres from the middle
flat out vec4 ring;         // radius, length of the wave, slope and foam at this moment

const float SPEED = 0.7;    // metres per second, see Ripple::speed

// Rings run outwards at the same pace and lose height on their way.
void main() {
    vec4 start = stamps[2 * gl_InstanceID], look = stamps[2 * gl_InstanceID + 1];
    float age = time - look.w, left = clamp(1.0 - age / look.z, 0.0, 1.0);
    float radius = start.z + SPEED * age;
    ring = vec4(radius, look.x, start.w * left * smoothstep(0.0, 0.15, age) * sqrt(start.z / radius),
                look.y * left * left * smoothstep(0.0, 0.1, age));
    spot = (vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.0 - 1.0) * (radius + 1.6 * look.x);
    vec2 at = (start.xy + spot - map.xy) / map.z;
    gl_Position = vec4(2.0 * at.x - 1.0, 1.0 - 2.0 * at.y, 0.0, 1.0);
}
