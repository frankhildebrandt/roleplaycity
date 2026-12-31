#version 330

#include "skylight_grid.glsl"
#include "window_reach.glsl"
uniform float slice;
flat in vec3 center;
flat in vec4 pane;
flat in vec2 glow;
flat in vec2 reach;
layout(location = 0) out vec4 light0;
layout(location = 1) out vec4 light1;
layout(location = 2) out vec4 light2;
layout(location = 3) out vec4 light3;

// Warm and cool light at a point, and the level direction it comes from, weighted with its strength. The nearest point
// of the pane stands for all of it, so the patch on the ground takes the width and height of the window. In a
// room the walls send daylight on, the more the larger the pane.
vec4 lightAt(vec2 ground, float rise) {
    float depth = dot(ground, pane.xy);
    vec2 side = vec2(pane.y, -pane.x);
    float across = dot(ground, side);
    across = sign(across) * max(abs(across) - 0.5 * pane.z, 0.0);
    rise = max(abs(rise) - 0.5 * pane.w, 0.0);
    float far = length(vec3(depth, across, rise)), area = pane.z * pane.w;
    float fade = max(1.0 - far * far / (reach.x * reach.x), 0.0);
    float strength = area * depth / (far * (3.1416 * far * far + area)) * fade * fade;
    if (glow.y < 0.0) strength += 0.45 * area / (area + 40.0) * fade;
    if (reach.y > 0.0) strength *= 1.0 - smoothstep(0.0, reach.y, rise);
    vec2 toward = -(pane.xy * depth + side * across) / far;
    return strength * vec4(glow, toward * max(glow.x, glow.x + glow.y));
}

void main() {
    vec2 ground = gl_FragCoord.xy * span / glowCells - center.xz;
    if (dot(ground, pane.xy) <= 0.05) discard;
    vec4 rise = heightOf(slice + vec4(0.0, 1.0, 2.0, 3.0)) - center.y;
    light0 = lightAt(ground, rise.x);
    light1 = lightAt(ground, rise.y);
    light2 = lightAt(ground, rise.z);
    light3 = lightAt(ground, rise.w);
}
