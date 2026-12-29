#version 330

#include "projection.glsl"
#include "view_depth.glsl"
#include "view_points.glsl"
out vec4 finalColor;

// Keep the direction and the distance of every fourth point for the search in bounce.fs.
void main() {
    ivec2 texel = 4 * ivec2(gl_FragCoord.xy) + 1;
    vec3 center = pointAt(texel);
    finalColor = vec4(normalAt(texel, center), min(-center.z, 60000.0));
}
