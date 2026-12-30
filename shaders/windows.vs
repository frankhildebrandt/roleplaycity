#version 330

#include "skylight_grid.glsl"
#include "window_reach.glsl"
#include "grain.glsl"
// Three vectors for each lit window: place and number of the room, direction out of the wall and size, tint.
// See native/graphics/lit_windows.hpp.
layout(std140) readonly buffer Windows {
    vec4 windows[];
};
uniform float slice;
flat out vec3 center;
flat out vec4 pane;     // direction out of the wall, size in metres
flat out vec2 glow;     // warm and cool light
vec4 tint;

#include "room_lamp.glsl"

// Split the colour of a bulb into the two that the volume can hold.
vec2 warmAndCool(vec3 bulb) {
    float cool = clamp((bulb.b - warmBulb.b) / (coolBulb.b - warmBulb.b), 0.0, 1.0);
    return vec2(1.0 - cool, cool);
}

// Cover the ground in front of the window as far as its light reaches. Drop it when no slice of this pass gets any.
void main() {
    vec4 place = windows[3 * gl_InstanceID];
    pane = windows[3 * gl_InstanceID + 1];
    tint = windows[3 * gl_InstanceID + 2];
    center = place.xyz;
    float seed = grain(vec2(place.w, 63.4));
    int style = roomStyle();
    glow = bulbPower(seed) * warmAndCool(bulbOf(seed, style, style >= 0));

    vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1);
    vec2 side = vec2(pane.y, -pane.x) * (2.0 * corner.x - 1.0) * (0.5 * pane.z + REACH);
    vec2 at = center.xz + side + pane.xy * corner.y * REACH;
    vec4 heights = heightOf(slice + vec4(0.0, 1.0, 2.0, 3.0));
    bool near = center.y > heights.x - 0.5 * pane.w - REACH && center.y < heights.w + 0.5 * pane.w + REACH;
    gl_Position = near ? vec4(2.0 * at.x / span - 1.0, 1.0 - 2.0 * at.y / span, 0.5, 1.0) : vec4(2.0, 2.0, 2.0, 1.0);
}
