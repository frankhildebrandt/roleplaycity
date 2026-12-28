#version 330

in vec2 corner;
flat in vec3 glow;
flat in float spread;
out vec4 finalColor;

#include "frame.glsl"
#include "light.glsl"

// A bright centre and a soft ring, which moist air makes wider and stronger.
void main() {
    float r = dot(corner, corner);
    float ring = max(0.0, 1.0 - r);
    float light = 0.9 * exp(-mix(70.0, 320.0, spread) * r) + mix(0.026, 0.022, spread) * ring * ring / (0.05 + 2.0 * r);
    vec3 shown = display(glow * light * (1.0 - haloFade));
    if (linearTarget > 0.0) {
        // Light adds up. In front of a dusky wall this raises the picture as far as the screen blend did.
        const float dusk = 0.12;
        shown = undisplay(shown + dusk * (1.0 - shown)) - undisplay(vec3(dusk));
    }
    finalColor = vec4(shown, 1.0);
}
