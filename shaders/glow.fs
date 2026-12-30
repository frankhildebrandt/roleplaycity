#version 330

in vec2 corner;
flat in vec3 glow;
flat in float spread;
flat in float remote;
out vec4 finalColor;

#include "frame.glsl"
#include "light.glsl"

// A soft ring, which moist air makes wider and stronger. Only from afar it has a bright centre: nearby the glass of the
// lamp shines itself, and a second bright spot would show wherever the light does not hang exactly inside the glass.
void main() {
    float r = dot(corner, corner);
    float ring = max(0.0, 1.0 - r);
    float centre = 0.9 * remote * exp(-mix(70.0, 320.0, spread) * r);
    float light = centre + mix(0.026, 0.022, spread) * ring * ring / (mix(0.6, 0.05, remote) + 2.0 * r);
    vec3 shown = display(glow * light * (1.0 - haloFade));
    if (linearTarget > 0.0) {
        // Light adds up. In front of a dusky wall this raises the picture as far as the screen blend did.
        const float dusk = 0.12;
        shown = undisplay(shown + dusk * (1.0 - shown)) - undisplay(vec3(dusk));
    }
    finalColor = vec4(shown, 1.0);
}
