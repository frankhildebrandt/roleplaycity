#version 330

#include "skylight_grid.glsl"
#include "window_reach.glsl"
#include "grain.glsl"
// Three vectors for each lit window: place and number of the room, direction out of the wall and size, tint.
// See native/graphics/lit_windows.hpp.
layout(std140) readonly buffer Windows {
    vec4 windows[];
};
uniform sampler2D texture0; // height above the block and opacity, seen from above
uniform float slice;
flat out vec3 center;
flat out vec4 pane;     // direction out of the wall, size in metres
flat out vec2 glow;     // warm and cool light, see window_reach.glsl
flat out vec2 reach;    // radius and optional vertical spill past the sill and lintel
vec4 tint;

#include "room_lamp.glsl"

// Split the colour of a bulb into the two that the volume can hold.
vec2 warmAndCool(vec3 bulb) {
    float cool = clamp((bulb.b - warmBulb.b) / (coolBulb.b - warmBulb.b), 0.0, 1.0);
    return vec2(1.0 - cool, cool);
}

vec2 coverAt(vec2 at) {
    return textureLod(texture0, at / span, 0.0).rg;
}

// What is left of a ray that starts below a roof and has to get through it.
float throughRoof(vec2 ray, float rise) {
    float roof = coverAt(center.xz + 0.9 * ray).x;
    if (roof <= center.y) return 1.0;
    vec2 above = coverAt(center.xz + ray * (roof - center.y) / rise);
    return above.x > roof - 0.5 ? 1.0 - above.y : 1.0;
}

// Share of the sky and the open street that a pane sees on one side. Flat rays leave below an awning, but not out of a
// room.
float openness(vec2 way) {
    vec2 aside = vec2(way.y, -way.x);
    float sum = 0.0;
    for (int i = 0; i < 9; ++i) {
        vec2 ray = normalize(way + aside * (float(i % 3) - 1.0));
        float rise = 0.12 + 0.45 * float(i / 3), light = throughRoof(ray, rise);
        for (float far = 3.0; far < 30.0; far *= 1.7) {
            vec2 cover = coverAt(center.xz + ray * far);
            if (cover.x > center.y + rise * far) light *= 1.0 - cover.y;
        }
        sum += light;
    }
    return sum / 9.0;
}

// Turn a clear pane so that its light falls to the darker side. It gives none between two rooms or outside.
void daylight() {
    // See breakers/glazing.lua. Screens have no daylight of their own. Behind solar control glass
    // the useful depth is about two and a half window heights, bounded above and below by slabs.
    ivec3 rgb = ivec3(round(tint.rgb * 255.0));
    ivec2 coating = rgb.rg - rgb.bb;
    if (coating == ivec2(2, -1)) {
        glow = vec2(0.0);
        reach = vec2(0.0);
        return;
    }
    bool solar = coating == ivec2(4, -2);
    float ahead = openness(pane.xy), behind = openness(-pane.xy);
    if (ahead > behind) pane.xy = -pane.xy;
    float light = max(ahead, behind) * (1.0 - min(ahead, behind));
    glow = vec2(light, -light) * (solar ? 0.22 : 1.0);
    reach = solar ? vec2(min(2.5 * pane.w, DAYREACH), 0.5 * voxel) : vec2(DAYREACH, 0.0);
}

// Cover the ground in front of the window as far as its light reaches. Drop it when no slice of this pass gets any.
void main() {
    vec4 place = windows[3 * gl_InstanceID];
    pane = windows[3 * gl_InstanceID + 1];
    tint = windows[3 * gl_InstanceID + 2];
    center = place.xyz;
    if (abs(tint.a - 62.0 / 255.0) < 0.001) {
        daylight();
    } else {
        float seed = grain(vec2(place.w, 63.4));
        int style = roomStyle();
        glow = bulbPower(seed) * warmAndCool(bulbOf(seed, style, style >= 0));
        reach = vec2(REACH, 0.0);
    }

    vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1);
    vec2 side = vec2(pane.y, -pane.x) * (2.0 * corner.x - 1.0) * (0.5 * pane.z + reach.x);
    vec2 at = center.xz + side + pane.xy * corner.y * reach.x;
    vec4 heights = heightOf(slice + vec4(0.0, 1.0, 2.0, 3.0));
    float halfHeight = 0.5 * pane.w + (reach.y > 0.0 ? reach.y : reach.x);
    bool near = center.y > heights.x - halfHeight && center.y < heights.w + halfHeight && glow.x + abs(glow.y) > 0.01;
    gl_Position = near ? vec4(2.0 * at.x / span - 1.0, 1.0 - 2.0 * at.y / span, 0.5, 1.0) : vec4(2.0, 2.0, 2.0, 1.0);
}
