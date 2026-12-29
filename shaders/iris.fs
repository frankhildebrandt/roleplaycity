#version 330

#include "frame.glsl"
#include "light.glsl"
out vec4 finalColor;        // the doublings of light the eye is used to, and the exposure that follows
uniform sampler2D meter;
uniform sampler2D before;   // the same values one frame ago
uniform float seconds;      // since then, negative when there is nothing to remember

// The middle of the picture counts most.
float seen() {
    ivec2 size = textureSize(meter, 0);
    float sum = 0.0, weights = 0.0;
    for (int y = 0; y < size.y; ++y) {
        for (int x = 0; x < size.x; ++x) {
            vec2 place = (vec2(x, y) + 0.5) / vec2(size) * 2.0 - 1.0;
            float weight = exp(-1.6 * dot(place, place));
            sum += weight * texelFetch(meter, ivec2(x, y), 0).r;
            weights += weight;
        }
    }
    return sum / weights;
}

// A usual view of the open country in this light and weather, with the street lamps of a town at night.
float outdoors() {
    return log2(0.17 * luma(domeColor()) + 0.09 * luma(sunColor()) + 0.035 * skySun.w);
}

// Eyes get used to bright light faster than to the dark. A dim room by day gains light. The night is as dark as it
// was made, as is the sea, and only what is brighter than
// expected takes light away.
void main() {
    float now = seen();
    if (seconds >= 0.0) {
        float known = texelFetch(before, ivec2(0), 0).r;
        now = mix(known, now, 1.0 - exp(-seconds * (now > known ? 1.4 : 0.75)));
    }
    float most = fogDistance < 0.0 ? 0.0 : 0.55 * daylight();
    float shift = clamp(0.35 * (outdoors() - now), -0.28, most);
    finalColor = vec4(now, exp2(shift), 0.0, 1.0);
}
