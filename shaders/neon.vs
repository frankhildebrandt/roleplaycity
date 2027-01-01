#version 330

#include "skylight_grid.glsl"
#include "neon_light.glsl"
// Four vectors for each light, see native/graphics/neon.hpp.
layout(std140) readonly buffer Neons {
    vec4 neons[];
};
uniform float slice;
flat out vec4 place;    // centre and reach
flat out vec4 light;
flat out vec4 sides;
flat out vec4 levels;   // floor and ceiling, direction of the local X axis

// Cover the ground around a light as far as it reaches. Drop it when no slice of this pass gets any.
void main() {
    place = neons[4 * gl_InstanceID];
    light = neons[4 * gl_InstanceID + 1];
    sides = neons[4 * gl_InstanceID + 2];
    levels = neons[4 * gl_InstanceID + 3];
    vec2 corner = 2.0 * vec2(gl_VertexID & 1, gl_VertexID >> 1) - 1.0;
    vec2 at = place.xz + corner * place.w;
    vec4 heights = neonHeight(slice + vec4(0.0, 1.0, 2.0, 3.0));
    bool near = place.y > heights.x - place.w && place.y < heights.w + place.w;
    gl_Position = near ? vec4(2.0 * at.x / span - 1.0, 1.0 - 2.0 * at.y / span, 0.5, 1.0) : vec4(2.0, 2.0, 2.0, 1.0);
}
