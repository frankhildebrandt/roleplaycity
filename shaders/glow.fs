#version 330

in vec2 corner;
flat in vec3 glow;
flat in vec2 core;
flat in vec2 halo;
out vec4 finalColor;

#include "frame.glsl"
#include "tone.glsl"

// Each pair gives the strength and falloff of one part of the glow. Nearby only the glass shows a bright centre.
void main() {
    float r = dot(corner, corner);
    float ring = max(0.0, 1.0 - r);
    float centre = core.x * exp(-core.y * r);
    float light = centre + halo.x * ring * ring / (halo.y + 2.0 * r);
    vec3 shown = display(glow * light);
    if (linearTarget > 0.0) {
        // Light adds up. In front of a dusky wall this raises the picture as far as the screen blend did.
        const float dusk = 0.12;
        shown = undisplay(shown + dusk * (1.0 - shown)) - undisplay(vec3(dusk));
    }
    finalColor = vec4(shown, 1.0);
}
