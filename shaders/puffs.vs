#version 330

#include "frame.glsl"
#include "billow.glsl"
#include "waterline.glsl"
// Five vectors for each puff: place and time of birth, speed and life, colour and cover, glow and grit, then its size,
// growth, rise in metres per second and how much of it depends on a puddle. See native/graphics/puffs.hpp.
layout(std140) readonly buffer Puffs {
    vec4 puffs[];
};

const float DRAG = 2.6;     // share of its speed that a puff loses in a second

// Sample rain and shelter at the contact patch before lifting the cloud.
// Puffs carry no ground normal, so the waterline assumes a level wheel path.
float sprayAt(vec3 contactPoint, out float puddle) {
    position = contactPoint;
    visitWeather(position.xz);
    float exposed = 1.0 - surroundings(vec3(0.0, 1.0, 0.0)).y;
    float film = smoothstep(0.35, 0.45, weather.w * exposed);
    vec4 bed = textureLod(noiseMap, fract(position.xz * BED_SCALE), 0.0);
    vec4 detail = textureLod(noiseMap, fract(position.xz * GRIT_SCALE), 0.0);
    puddle = film * fillPuddle(bed, detail, moisture(1.0) * exposed, WHEEL_DRAINAGE, 0.0).pool;
    return 0.55 * film * (1.0 - cold()) + 0.9 * puddle;
}

// The air stops a puff soon and takes it along with the wind. Rain does not reach the road below a roof.
void main() {
    vec4 place = puffs[5 * gl_InstanceID], way = puffs[5 * gl_InstanceID + 1], look = puffs[5 * gl_InstanceID + 2];
    vec4 shine = puffs[5 * gl_InstanceID + 3], form = puffs[5 * gl_InstanceID + 4];
    float age = max(time - place.w, 0.0), turn = min(age / way.w, 1.0);
    float number = 61.0 * fract(place.w) + 13.0 * fract(dot(place.xyz, vec3(0.37, 0.71, 0.53)));
    float slowed = (1.0 - exp(-DRAG * age)) / DRAG;
    float puddle = 0.0, spray = 1.0;
    if (form.w > 0.0) spray = sprayAt(place.xyz, puddle);
    vec3 middle = place.xyz + way.xyz * slowed;
    middle.y += 0.7 * form.x * form.w + form.z * age;
    middle.xz += downwind * (2.6 * breeze() * (carried(place.xz, time, age) - 0.65 * slowed));
    float radius = (form.x + form.y * sqrt(turn)) * (0.75 + 0.5 * chance(number)) * (1.0 + 0.35 * form.w * puddle);

    cover = look.w * smoothstep(0.0, 0.06, turn) * (1.0 - turn) * sqrt(1.0 - turn) * mix(1.0, spray, form.w);
    grit = shine.w;
    near = clamp(9.0 * (form.x + form.y), 0.6, 3.2);
    if (form.w > 0.0) {
        position = middle;
        cover *= 1.0 - form.w * surroundings(vec3(0.0)).y;
    }
    billow(middle, radius, look.rgb, 6.2832 * chance(number + 0.3) + (chance(number + 0.5) - 0.5) * age, number);
    lit += shine.rgb * pow(form.x / radius, 3.0);
}
