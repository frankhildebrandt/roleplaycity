#include "avenue.glsl"
#include "highway.glsl"

// Water levels the grain of a road. Dry chips stand out, and the pits between them swallow most of the shine.
Grain dryGrain(Grain grain) {
    float dry = 1.0 - smoothstep(0.0, 0.30, reliefWater);
    grain.slope *= 1.0 + 1.3 * dry;
    grain.tone = pow(grain.tone, vec3(1.0 + 0.5 * dry));
    grain.gloss *= 1.0 - 0.5 * dry;
    return grain;
}

// Old and new patches, polished where the wheels run.
void asphalt(float wheel, float near, inout vec3 color, inout Finish finish) {
    vec4 patches = noiseOn(level, 0.023);
    float mottling = noiseOn(level, 0.147).r - 0.5;
    color = mix(color, vec3(dot(color, vec3(0.333))), 0.5) * vec3(0.96, 0.95, 0.93);
    color *= 1.0 + 0.22 * (patches.a - 0.5) + near * 0.10 * mottling + 0.045 * wheel;
    repair(near, color);
    apply(dryGrain(material(ASPHALT, level, vec2(0.0))), level, color, finish);
    finish.gloss += 0.027 * wheel + 0.04 * (patches.r - 0.5);
}

// Decades of sun have bleached the streets of Klint. Water brings back the dark binder.
// The chips come back for the paint on top.
Grain cityAsphalt(bool avenue, bool bridge, inout vec3 color, inout Finish finish) {
    vec4 bends = noiseOn(level, 0.041);
    float ragged = 2.0 * noiseOn(level, 0.43).a - 1.0, gloss = 0.0;
    color *= 1.0 + 0.16 * (bends.a - 0.5) + 0.05 * ragged;
    color *= 1.0 - 0.34 * smoothstep(0.0, 0.35, reliefWater);
    if (avenue || bridge) avenueWear(avenueHere(bridge), bends, ragged, color, gloss);
    else if (isHighway()) highwayWear(bends, color, gloss);
    Grain chips = dryGrain(material(ASPHALT, level, vec2(0.0)));
    apply(chips, level, color, finish);
    finish.gloss = clamp(finish.gloss + gloss, 0.0, 1.0);
    return chips;
}
