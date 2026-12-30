#version 330

// Two vectors for each stamp: the two ends of its way, then radius, strength, life and time of birth. See
// native/graphics/stamps.hpp.
layout(std140) readonly buffer Treads {
    vec4 treads[];
};
uniform vec4 map;           // corner and metres per side
uniform float time;
out vec2 spot;              // metres from the start of the way
flat out vec2 way;
flat out float radius;
flat out vec2 strength;     // how far plants give way and how flat they lie
flat out float fresh;       // one while somebody is there

// Plants rise slowly at first, then quicker, and come to rest without a jerk.
void main() {
    vec4 ends = treads[2 * gl_InstanceID], look = treads[2 * gl_InstanceID + 1];
    way = ends.zw - ends.xy;
    radius = look.x;
    fresh = look.z > 0.0 ? 0.0 : 1.0;
    float rest = look.z > 0.0 ? 1.0 - smoothstep(0.0, 1.0, (time - look.w) / look.z) : 1.0;
    strength = rest * vec2(1.0, look.y);
    float size = length(way);
    vec2 along = size > 0.001 ? way / size : vec2(1.0, 0.0);
    vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.0 - 1.0;
    spot = 0.5 * way + along * corner.x * (0.5 * size + radius) + vec2(-along.y, along.x) * corner.y * radius;
    vec2 at = (ends.xy + spot - map.xy) / map.z;
    gl_Position = vec4(2.0 * at.x - 1.0, 1.0 - 2.0 * at.y, 0.0, 1.0);
}
